import 'package:material_ui/material_ui.dart';

import 'data/game_store.dart';
import 'screens/game_screen.dart';

class LifeCounterApp extends StatelessWidget {
  const LifeCounterApp({super.key, required this.store});

  final GameStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Phantastic Life Counter',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(),
    home: GameScreen(store: store),
  );
}
