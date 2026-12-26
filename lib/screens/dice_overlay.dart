import 'package:material_ui/material_ui.dart';

import '../dice/dice_seat.dart';
import '../models/game.dart';
import '../widgets/table_layout.dart';

/// Dice mode: a layer over the game with a d20 for each player, placed the
/// same way as their panels.
class DiceOverlay extends StatelessWidget {
  const DiceOverlay({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: TableLayout(
      seating: game.settings.seating,
      playerCount: game.players.length,
      panelBuilder: (number) =>
          DiceSeat(playerNumber: number, color: game.colorOf(number)),
      // Takes the place of the button bar.
      barBuilder: (direction, quarterTurns) => Center(
        widthFactor: direction == Axis.vertical ? 1 : null,
        heightFactor: direction == Axis.horizontal ? 1 : null,
        child: IconButton.filledTonal(
          tooltip: 'Close dice',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
    ),
  );
}
