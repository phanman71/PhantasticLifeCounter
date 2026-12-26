import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:my_app/app.dart';
import 'package:my_app/data/game_store.dart';

// The format games are saved in. Changing it would lose games in progress.
const _saved = {
  'startingLife': 30,
  'endSeats': true,
  'endsLeftRight': true,
  'colors': [6, 1, 2, 3, 4, 5],
  'partners': [1],
  'totals': [
    {'life': 30, 'poison': 0, 'commander': <String, int>{}},
    {
      'life': 17,
      'poison': 3,
      'commander': {'1': 4, '11': 9},
    },
    {'life': 25, 'poison': 0, 'commander': <String, int>{}},
  ],
  'history': [
    {
      'player': 2,
      'kind': 'commander',
      'source': 11,
      'before': 26,
      'after': 17,
      'time': 1700000000000,
    },
  ],
};

void main() {
  testWidgets('a saved game loads and saves in the same format', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'game': jsonEncode(_saved)});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(LifeCounterApp(store: GameStore(prefs)));
    expect(find.text('17'), findsOneWidget);
    expect(find.text('B 9'), findsOneWidget);

    // Saving without changing anything must write back what was read.
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(jsonDecode(prefs.getString('game')!), _saved);
  });
}
