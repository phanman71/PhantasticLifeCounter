import 'package:material_ui/material_ui.dart';

import 'icons/d20_icon.dart';

/// The dice, history and settings buttons, in a line.
class ControlBar extends StatelessWidget {
  const ControlBar({
    super.key,
    required this.direction,
    required this.quarterTurns,
    required this.onRollDice,
    required this.onHistory,
    required this.onSettings,
  });

  final Axis direction;

  /// Turns each button, to keep it upright inside a rotated layout.
  final int quarterTurns;

  final VoidCallback onRollDice;
  final VoidCallback onHistory;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final horizontal = direction == Axis.horizontal;
    Widget button(String tooltip, Widget icon, VoidCallback onPressed) =>
        RotatedBox(
          quarterTurns: quarterTurns,
          child: IconButton(tooltip: tooltip, icon: icon, onPressed: onPressed),
        );

    return Center(
      widthFactor: horizontal ? null : 1,
      heightFactor: horizontal ? 1 : null,
      // Shrinks on screens too small for the whole bar.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Flex(
          direction: direction,
          // A turned layout would otherwise show a vertical bar in reverse.
          verticalDirection: quarterTurns == 0
              ? VerticalDirection.down
              : VerticalDirection.up,
          mainAxisSize: MainAxisSize.min,
          spacing: horizontal ? 24 : 8,
          children: [
            button('Roll dice', const D20Icon(), onRollDice),
            button('History', const Icon(Icons.history), onHistory),
            button('Settings', const Icon(Icons.settings), onSettings),
          ],
        ),
      ),
    );
  }
}
