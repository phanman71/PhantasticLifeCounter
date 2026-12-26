import 'package:material_ui/material_ui.dart';

import '../data/game_store.dart';
import '../models/commander.dart';
import '../models/game.dart';
import '../models/game_settings.dart';
import '../models/history_recorder.dart';
import '../models/life_event.dart';

/// The only place the game is changed. Every change is recorded, saved and
/// announced to listeners.
class GameController extends ChangeNotifier {
  GameController(this._store)
    : _game = _store.load() ?? Game.fresh(const GameSettings());

  final GameStore _store;
  final _recorder = HistoryRecorder();
  Game _game;
  int _round = 0;

  Game get game => _game;

  /// Goes up with each new game.
  int get round => _round;

  void changeLife(int player, int by) {
    final totals = _game.player(player);
    final before = totals.life;
    totals.life += by;
    _record(player, ChangeKind.life, before, totals.life);
  }

  void changePoison(int player, int by) {
    final totals = _game.player(player);
    final before = totals.poison;
    totals.poison += by;
    _record(player, ChangeKind.poison, before, totals.poison);
  }

  /// Commander damage is also ordinary damage, so life moves with it.
  void changeCommanderDamage(int player, CommanderId commander, int by) {
    final totals = _game.player(player);
    final before = totals.life;
    totals.commanderDamage[commander] = totals.damageFrom(commander) + by;
    totals.life -= by;
    _record(player, ChangeKind.commander, before, totals.life, commander);
  }

  void applySettings(GameSettings settings) {
    if (settings.needsNewGame(_game.settings)) {
      _startGame(settings);
    } else {
      _game.settings = settings;
      _changed();
    }
  }

  void restart() => _startGame(_game.settings);

  void _startGame(GameSettings settings) {
    _recorder.closeAll();
    _game = Game.fresh(settings);
    _round++;
    _changed();
  }

  void _record(
    int player,
    ChangeKind kind,
    int before,
    int after, [
    CommanderId? commander,
  ]) {
    _recorder.record(
      _game.history,
      player: player,
      kind: kind,
      before: before,
      after: after,
      commander: commander,
    );
    _changed();
  }

  void _changed() {
    _store.save(_game);
    notifyListeners();
  }

  @override
  void dispose() {
    _recorder.closeAll();
    super.dispose();
  }
}
