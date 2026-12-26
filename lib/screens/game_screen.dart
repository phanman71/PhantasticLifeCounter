import 'package:material_ui/material_ui.dart';

import '../controllers/game_controller.dart';
import '../data/game_store.dart';
import '../widgets/control_bar.dart';
import '../widgets/player_panel.dart';
import '../widgets/table_layout.dart';
import 'dice_overlay.dart';
import 'history_screen.dart';
import 'settings_dialog.dart';

/// The main screen: a panel for each player, and the buttons between them.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.store});

  final GameStore store;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final _controller = GameController(widget.store);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _rollDice() {
    showDialog<void>(
      context: context,
      // Dark enough for dice to stand out against panels of their own colour.
      barrierColor: Colors.black.withValues(alpha: 0.65),
      // A stray tap mustn't clear everyone's rolls.
      barrierDismissible: false,
      builder: (context) => DiceOverlay(game: _controller.game),
    );
  }

  void _showHistory() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => HistoryScreen(game: _controller.game),
      ),
    );
  }

  Future<void> _showSettings() async {
    final result = await showDialog<SettingsResult>(
      context: context,
      builder: (context) => SettingsDialog(current: _controller.game.settings),
    );
    switch (result) {
      case SettingsSaved(:final settings):
        _controller.applySettings(settings);
      case RestartRequested():
        await _confirmRestart();
      case null:
        break; // Cancelled.
    }
  }

  Future<void> _confirmRestart() async {
    if (!mounted) return;
    final life = _controller.game.settings.startingLife;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restart game?'),
        content: Text(
          'Everyone goes back to $life life and the history is cleared.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Restart'),
          ),
        ],
      ),
    );
    if (confirmed == true) _controller.restart();
  }

  Widget _panel(int number) {
    final game = _controller.game;
    return PlayerPanel(
      // A new key each game throws away anything the panel was showing.
      key: ValueKey('${_controller.round}-$number'),
      number: number,
      player: game.player(number),
      color: game.colorOf(number),
      opponents: game.opponentsOf(number),
      colorOf: game.colorOf,
      onLifeChange: (by) => _controller.changeLife(number, by),
      onPoisonChange: (by) => _controller.changePoison(number, by),
      onCommanderDamage: (commander, by) =>
          _controller.changeCommanderDamage(number, commander, by),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => TableLayout(
            seating: _controller.game.settings.seating,
            playerCount: _controller.game.players.length,
            panelBuilder: _panel,
            barBuilder: (direction, quarterTurns) => ControlBar(
              direction: direction,
              quarterTurns: quarterTurns,
              onRollDice: _rollDice,
              onHistory: _showHistory,
              onSettings: _showSettings,
            ),
          ),
        ),
      ),
    );
  }
}
