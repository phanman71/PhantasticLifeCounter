import 'package:flutter_test/flutter_test.dart';

import 'package:my_app/models/commander.dart';
import 'package:my_app/models/game.dart';
import 'package:my_app/models/game_settings.dart';
import 'package:my_app/models/history_recorder.dart';
import 'package:my_app/models/history_rows.dart';
import 'package:my_app/models/life_event.dart';

// The rules on their own, with no screen involved.
void main() {
  test('a partner commander has its own saved number', () {
    final partner = CommanderId.partner(3);
    expect(partner.key, 13);
    expect(partner.owner, 3);
    expect(partner.isPartner, isTrue);
    expect(CommanderId.first(3).isPartner, isFalse);
  });

  test('each way of losing', () {
    final game = Game.fresh(const GameSettings());
    game.player(1).life = 0;
    game.player(2).poison = 10;
    game.player(3).commanderDamage[CommanderId.first(1)] = 21;
    game.player(4).commanderDamage[CommanderId.first(1)] = 20;
    expect(
      [for (var n = 1; n <= 4; n++) game.player(n).isOut],
      [true, true, true, false],
    );
  });

  test('taking a colour swaps it with its owner', () {
    const settings = GameSettings();
    expect(settings.withColor(1, 1).colorIndexes, [1, 0, 2, 3, 4, 5]);
    expect(settings.withColor(1, 6).colorIndexes, [6, 1, 2, 3, 4, 5]);
  });

  test('only player count and starting life need a new game', () {
    const settings = GameSettings();
    expect(settings.copyWith(playerCount: 3).needsNewGame(settings), isTrue);
    expect(settings.copyWith(startingLife: 20).needsNewGame(settings), isTrue);
    expect(settings.withPartner(1, true).needsNewGame(settings), isFalse);
  });

  test('changes at about the same time share a history row', () {
    LifeEvent at(int player, int seconds) => LifeEvent(
      player: player,
      kind: ChangeKind.life,
      commander: null,
      before: 40,
      after: 39,
      time: DateTime(2026).add(Duration(seconds: seconds)),
    );
    final rows = groupIntoRows([
      at(1, 0),
      at(2, 4),
      at(3, 10),
      at(4, 11), // Too long after the row's first change.
      at(1, 12),
      at(1, 13), // The same player again.
    ]);
    expect(
      [
        for (final row in rows) [for (final event in row) event.player],
      ],
      [
        [1, 2, 3],
        [4, 1],
        [1],
      ],
    );
  });

  testWidgets('quick changes share a history entry', (tester) async {
    final recorder = HistoryRecorder();
    final history = <LifeEvent>[];
    void life(int before, int after) => recorder.record(
      history,
      player: 1,
      kind: ChangeKind.life,
      before: before,
      after: after,
    );

    life(40, 39);
    life(39, 38);
    expect(history.single.change, -2);

    await tester.pump(HistoryRecorder.mergeWindow);
    life(38, 37);
    expect(history, hasLength(2));

    life(37, 38); // Taken straight back.
    expect(history, hasLength(1));
    recorder.closeAll();
  });
}
