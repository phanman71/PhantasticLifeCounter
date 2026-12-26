import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:my_app/app.dart';
import 'package:my_app/data/game_store.dart';
import 'package:my_app/dice/dice_seat.dart';
import 'package:my_app/dice/die_shapes.dart';
import 'package:my_app/models/game.dart';
import 'package:my_app/models/game_settings.dart';
import 'package:my_app/models/seating.dart';
import 'package:my_app/theme/colors.dart';
import 'package:my_app/widgets/player_panel.dart';

late SharedPreferences prefs;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  Finder badge(String name, int value) => find.descendant(
    of: find.byKey(ValueKey('badge-$name')),
    matching: find.text('$value'),
  );

  // Stands in for a page reload: all widget state is thrown away.
  Future<void> reload(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));
  }

  testWidgets('the game survives a reload', (tester) async {
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));
    await tester.tap(find.byIcon(Icons.remove).last);
    await tester.tap(find.text('Counters').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Player 4 add Poison'));
    await tester.tap(find.byTooltip('Player 4 add Cmdr P1'));
    await tester.pump(const Duration(seconds: 3));

    await reload(tester);
    expect(find.text('38'), findsOneWidget);
    expect(badge('poison', 1), findsOneWidget);
    expect(badge('commander-1', 1), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restart game'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restart'));
    await tester.pumpAndSettle();
    await reload(tester);
    expect(find.text('40'), findsNWidgets(4));
    expect(find.byKey(const ValueKey('badge-poison')), findsNothing);
  });

  testWidgets('a damaged save starts a fresh game', (tester) async {
    await prefs.setString('game', '{"totals": 5');
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));
    expect(find.text('40'), findsNWidgets(4));
  });

  testWidgets('tap changes by 1, long press by 10', (tester) async {
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));
    expect(find.text('40'), findsNWidgets(4));

    final minus = find.byIcon(Icons.remove).first;
    await tester.tap(minus);
    await tester.pump();
    expect(find.text('39'), findsOneWidget);
    expect(find.text('-1'), findsOneWidget);

    await tester.longPress(minus);
    await tester.pump();
    expect(find.text('29'), findsOneWidget);

    // The running change clears after a pause.
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('-11'), findsNothing);
  });

  testWidgets('new game settings, out state and restart', (tester) async {
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '2'));
    await tester.tap(find.widgetWithText(ChoiceChip, '20'));
    await tester.pump();
    await tester.tap(find.text('Start new game'));
    await tester.pumpAndSettle();
    expect(find.text('20'), findsNWidgets(2));

    final minus = find.byIcon(Icons.remove).last;
    await tester.longPress(minus);
    await tester.longPress(minus);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('P2 · OUT'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restart game'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restart'));
    await tester.pumpAndSettle();
    expect(find.text('20'), findsNWidgets(2));
  });

  testWidgets('commander damage costs life and 21 knocks out', (tester) async {
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));
    await tester.tap(find.text('Counters').last); // Player 4.
    await tester.pumpAndSettle();

    final hit = find.byTooltip('Player 4 add Cmdr P1');
    for (var i = 0; i < 21; i++) {
      await tester.tap(hit);
      await tester.pump();
    }
    await tester.tap(find.text('Done'));
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('19'), findsOneWidget);
    expect(badge('commander-1', 21), findsOneWidget);

    // Tapping a badge opens the counters without touching life.
    await tester.tap(find.byKey(const ValueKey('badge-commander-1')));
    await tester.pump();
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('19'), findsOneWidget);
    expect(find.text('P4 · OUT'), findsOneWidget);
  });

  testWidgets('10 poison knocks out without costing life', (tester) async {
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));
    await tester.tap(find.text('Counters').last);
    await tester.pumpAndSettle();

    for (var i = 0; i < 10; i++) {
      await tester.tap(find.byTooltip('Player 4 add Poison'));
      await tester.pump();
    }
    await tester.tap(find.text('Done'));
    await tester.pump();

    expect(find.text('40'), findsNWidgets(4));
    expect(find.text('P4 · OUT'), findsOneWidget);
  });

  Future<void> chooseTableEnds(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Table ends at top and bottom'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  List<int> turns(WidgetTester tester) => [
    for (final element in find.byType(PlayerPanel).evaluate())
      element.findAncestorWidgetOfExactType<RotatedBox>()!.quarterTurns,
  ];

  testWidgets('table ends turns seats without resetting', (tester) async {
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));
    expect(turns(tester), [2, 2, 0, 0]);
    await tester.tap(find.byIcon(Icons.remove).first);
    await tester.pump(const Duration(seconds: 3));

    await chooseTableEnds(tester);
    expect(turns(tester), [2, 1, 3, 0]);
    expect(find.text('39'), findsOneWidget);

    await reload(tester);
    expect(turns(tester), [2, 1, 3, 0]);
    expect(find.text('39'), findsOneWidget);
  });

  testWidgets('table ends puts the buttons between the sides', (tester) async {
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));
    await chooseTableEnds(tester);

    Rect panel(int player) =>
        tester.getRect(find.byType(PlayerPanel).at(player - 1));
    for (final name in ['Roll dice', 'History', 'Settings']) {
      final button = tester.getCenter(find.byTooltip(name));
      // Right of P2, left of P3, and level with them.
      expect(button.dx, greaterThan(panel(2).right));
      expect(button.dx, lessThan(panel(3).left));
      expect(button.dy, inInclusiveRange(panel(2).top, panel(2).bottom));
    }
  });

  testWidgets('ends can move to the left and right', (tester) async {
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));
    await chooseTableEnds(tester);
    Offset centre(int player) =>
        tester.getCenter(find.byType(PlayerPanel).at(player - 1));
    expect(centre(1).dy, lessThan(centre(4).dy));

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Table ends at left and right'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    await reload(tester);
    expect(centre(1).dx, greaterThan(600));
    expect(centre(4).dx, lessThan(200));
  });

  testWidgets('side by side can face left and right', (tester) async {
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Side by side, facing left and right'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await reload(tester);

    Rect panel(int player) =>
        tester.getRect(find.byType(PlayerPanel).at(player - 1));
    // P1 and P2 down the right, P3 and P4 down the left.
    expect(panel(1).left, greaterThan(panel(3).right));
    expect(panel(1).bottom, lessThanOrEqualTo(panel(2).top));
    expect(panel(3).bottom, lessThanOrEqualTo(panel(4).top));
    for (final name in ['Roll dice', 'History', 'Settings']) {
      final button = tester.getCenter(find.byTooltip(name));
      expect(button.dx, greaterThan(panel(3).right));
      expect(button.dx, lessThan(panel(1).left));
    }
    double y(String name) => tester.getCenter(find.byTooltip(name)).dy;
    expect(y('Roll dice'), lessThan(y('History')));
    expect(y('History'), lessThan(y('Settings')));
  });

  testWidgets('history records changes for each player', (tester) async {
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));
    Future<void> open() async {
      await tester.tap(find.byTooltip('History'));
      await tester.pumpAndSettle();
    }

    await open();
    expect(find.text('No changes yet.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Three quick taps make one entry; a later tap makes another.
    final p1 = find.byIcon(Icons.remove).first;
    for (var i = 0; i < 3; i++) {
      await tester.tap(p1);
    }
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(p1);
    // A tap that is taken straight back leaves nothing.
    await tester.tap(find.byIcon(Icons.remove).at(1));
    await tester.tap(find.byIcon(Icons.add).at(1));

    await tester.tap(find.text('Counters').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Player 4 add Poison'));
    await tester.tap(find.byTooltip('Player 4 add Cmdr P1'));
    await tester.tap(find.text('Done'));
    await tester.pump(const Duration(seconds: 3));

    await reload(tester);
    await open();
    // Newest first: each changed cell shows the new number and the change.
    List<String> cells(int player) => [
      for (final cell in find.byKey(ValueKey('changed-$player')).evaluate())
        tester
            .widgetList<Text>(
              find.descendant(
                of: find.byWidget(cell.widget),
                matching: find.byType(Text),
              ),
            )
            .map((text) => text.data!.trim())
            .join(' '),
    ];
    expect(cells(1), ['36 -1', '37 -3']);
    expect(cells(4), ['39 -1 P1', '1 +1']);
    expect(cells(2), isEmpty);
    expect(find.text('Start'), findsOneWidget);

    // Oldest at the top, latest at the bottom.
    double top(Finder finder) => tester.getTopLeft(finder).dy;
    final ones = find.byKey(const ValueKey('changed-1'));
    expect(top(find.text('Start')), lessThan(top(ones.last)));
    expect(top(ones.last), lessThan(top(ones.first)));

    await tester.tap(find.widgetWithText(ChoiceChip, 'P4'));
    await tester.pump();
    expect(cells(1), isEmpty);
    expect(find.text('Commander damage from P1'), findsOneWidget);
    expect(find.text('Poison counters'), findsOneWidget);
    expect(find.text('Started at 40, now 39'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restart game'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restart'));
    await tester.pumpAndSettle();
    await open();
    expect(find.text('No changes yet.'), findsOneWidget);
  });

  testWidgets('players hit together share a history row', (tester) async {
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));
    for (var n = 0; n < 4; n++) {
      await tester.tap(find.byIcon(Icons.remove).at(n));
    }
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byTooltip('History'));
    await tester.pumpAndSettle();

    double top(int player) =>
        tester.getTopLeft(find.byKey(ValueKey('changed-$player'))).dy;
    expect({for (var n = 1; n <= 4; n++) top(n)}, hasLength(1));

    // One player alone still says what happened to them.
    await tester.tap(find.widgetWithText(ChoiceChip, 'P3'));
    await tester.pump();
    expect(find.text('Life'), findsOneWidget);
  });

  int? rolled(WidgetTester tester, int player) {
    final result = find.byKey(ValueKey('dice-result-$player'));
    if (result.evaluate().isEmpty) return null;
    return int.tryParse(tester.widget<Text>(result).data!);
  }

  testWidgets('every player can roll their own d20 at once', (tester) async {
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));
    await tester.tap(find.byTooltip('Roll dice'));
    await tester.pumpAndSettle();

    // All four are thrown before any of them lands.
    for (var n = 1; n <= 4; n++) {
      await tester.tap(find.byTooltip('Roll for player $n'));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    final first = [for (var n = 1; n <= 4; n++) rolled(tester, n)];
    for (final result in first) {
      expect(result, inInclusiveRange(1, 20));
    }
    // Each die comes to rest in its own player's area.
    for (var n = 1; n <= 4; n++) {
      final seat = tester.getRect(find.byType(DiceSeat).at(n - 1)).inflate(1);
      final die = tester.getCenter(find.byKey(ValueKey('dice-result-$n')));
      expect(seat.contains(die), isTrue, reason: 'P$n');
    }

    // A second press takes away only that die, and the others don't change.
    await tester.tap(find.byTooltip("Remove player 2's die"));
    await tester.pump();
    expect(rolled(tester, 2), isNull);
    await tester.tap(find.byTooltip('Roll for player 2'));
    await tester.pumpAndSettle();
    expect(rolled(tester, 2), inInclusiveRange(1, 20));
    for (final n in [1, 3, 4]) {
      expect(rolled(tester, n), first[n - 1]);
    }

    // Stray taps leave the dice alone; only the close button ends it.
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(rolled(tester, 1), first[0]);
    await tester.tap(find.byTooltip('Close dice'));
    await tester.pumpAndSettle();
    expect(find.byType(DiceSeat), findsNothing);
  });

  testWidgets('dice fit every seating on a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final seating in Seating.values) {
      await prefs.setString(
        'game',
        jsonEncode(Game.fresh(GameSettings(playerCount: 6, seating: seating))),
      );
      await reload(tester);
      await tester.tap(find.byTooltip('Roll dice'));
      await tester.pumpAndSettle();
      for (var n = 1; n <= 6; n++) {
        await tester.tap(find.byTooltip('Roll for player $n'));
      }
      await tester.pumpAndSettle();
      for (var n = 1; n <= 6; n++) {
        expect(rolled(tester, n), isNotNull, reason: '${seating.name} P$n');
      }
      await tester.tap(find.byTooltip('Close dice'));
      await tester.pumpAndSettle();
    }
  });

  test('the d20 has twenty flat faces', () {
    expect(d20Faces(), hasLength(20));
  });

  testWidgets('partner commanders are counted separately', (tester) async {
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));

    Future<void> togglePartner() async {
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      final chip = find.byTooltip('Player 1 has partners');
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    }

    Future<void> hit(String name, int times) async {
      final add = find.byTooltip('Player 4 add $name');
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      for (var i = 0; i < times; i++) {
        await tester.tap(add);
        await tester.pump();
      }
    }

    await togglePartner();
    await tester.tap(find.text('Counters').last);
    await tester.pumpAndSettle();
    await hit('Cmdr P1 A', 11);
    await hit('Cmdr P1 B', 11);
    await tester.tap(find.text('Done'));
    await tester.pump(const Duration(seconds: 3));

    // 22 between them, but neither has reached 21 alone.
    expect(find.text('18'), findsOneWidget);
    expect(find.text('P4 · OUT'), findsNothing);
    expect(badge('commander-1', 0), findsNothing);
    expect(find.text('A 11'), findsOneWidget);
    expect(find.text('B 11'), findsOneWidget);

    // Turning the setting off must not hide damage already dealt.
    await togglePartner();
    await reload(tester);
    expect(find.text('B 11'), findsOneWidget);
  });

  testWidgets('players can change colour mid-game', (tester) async {
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));
    List<Color> panels() => [
      for (final panel in tester.widgetList<PlayerPanel>(
        find.byType(PlayerPanel),
      ))
        panel.color,
    ];
    final before = panels();
    await tester.tap(find.byIcon(Icons.remove).first);
    await tester.pump(const Duration(seconds: 3));

    Future<void> pick(List<String> colours) async {
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      for (final colour in colours) {
        await tester.ensureVisible(find.byTooltip(colour));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(colour));
        await tester.pump();
      }
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    }

    // Player 1 takes an unused colour, then player 2's, which swaps them.
    await pick(['Pink']);
    expect(panels(), [playerColors[6].color, ...before.skip(1)]);
    await pick(['Blue']);
    expect(panels(), [before[1], playerColors[6].color, before[2], before[3]]);

    await reload(tester);
    expect(panels(), [before[1], playerColors[6].color, before[2], before[3]]);
    expect(find.text('39'), findsOneWidget);
  });

  testWidgets('table ends works for every player count', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final expected = {
      2: [2, 0],
      3: [1, 3, 0],
      4: [2, 1, 3, 0],
      5: [1, 1, 3, 3, 0],
      6: [2, 1, 1, 3, 3, 0],
    };
    for (final (size, ends, turned, entry) in [
      for (final size in const [
        Size(320, 568),
        Size(375, 812),
        Size(568, 320),
        Size(812, 375),
      ])
        for (final (ends, turned) in [
          (true, false),
          (true, true),
          (false, true),
        ])
          for (final entry in expected.entries) (size, ends, turned, entry),
    ]) {
      tester.view.physicalSize = size;
      // Every counter in use, which is the tightest fit.
      await prefs.setString(
        'game',
        jsonEncode({
          'startingLife': 40,
          'endSeats': ends,
          'endsLeftRight': ends && turned,
          'sideways': !ends && turned,
          'partners': [for (var n = 1; n <= entry.key; n++) n],
          'totals': [
            for (var i = 0; i < entry.key; i++)
              {
                'life': 40,
                'poison': 1,
                'commander': {
                  for (var n = 1; n <= entry.key; n++)
                    if (n != i + 1) ...{'$n': 1, '${n + 10}': 1},
                },
              },
          ],
        }),
      );
      await reload(tester);
      if (ends) expect(turns(tester), entry.value);
      // Every life total has to stay big enough to read.
      for (final total in find.text('40').evaluate()) {
        final shown = tester.getRect(find.byWidget(total.widget)).size;
        expect(
          shown.shortestSide,
          greaterThan(18),
          reason: '${entry.key} $size',
        );
      }
      for (final label
          in find.textContaining(RegExp('Counters|OUT')).evaluate()) {
        // The label's own size, before any shrinking to fit.
        expect(label.size!.height, lessThan(30), reason: '${entry.key} $size');
      }
    }
  });

  testWidgets('six players fit on a small phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '6'));
    await tester.pump();
    await tester.tap(find.text('Start new game'));
    await tester.pumpAndSettle();
    expect(find.text('40'), findsNWidgets(6));

    // The fullest counters view has to fit the smallest panel too.
    await tester.tap(find.text('Counters').first);
    await tester.pumpAndSettle();
    expect(find.text('Poison'), findsOneWidget);
    for (final name in ['Poison', for (var n = 2; n <= 6; n++) 'Cmdr P$n']) {
      final add = find.byTooltip('Player 1 add $name');
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pump();
    }
    await tester.tap(find.text('Done'));
    await tester.pump(const Duration(seconds: 3));
    expect(badge('poison', 1), findsOneWidget);
    expect(badge('commander-6', 1), findsOneWidget);
  });
}
