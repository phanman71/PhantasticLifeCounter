import 'package:material_ui/material_ui.dart';

import '../models/seating.dart';

/// Arranges the player panels around the screen, with the button bar between
/// them. The seating icons in the settings draw the same arrangements.
class TableLayout extends StatelessWidget {
  const TableLayout({
    super.key,
    required this.seating,
    required this.playerCount,
    required this.panelBuilder,
    required this.barBuilder,
  });

  final Seating seating;
  final int playerCount;
  final Widget Function(int number) panelBuilder;

  /// Builds the button bar, laid out along [direction]. [quarterTurns] turns
  /// each button to keep it upright on the screen.
  final Widget Function(Axis direction, int quarterTurns) barBuilder;

  // Undoes the turn made in build, for the buttons.
  int get _upright => seating.isTurned ? 3 : 0;

  @override
  Widget build(BuildContext context) {
    // Both arrangements are laid out with players facing top and bottom. A
    // quarter turn moves them to the left and right.
    return RotatedBox(
      quarterTurns: seating.isTurned ? 1 : 0,
      child: seating.hasTableEnds ? _tableEnds() : _sideBySide(),
    );
  }

  Widget _seat(int number, int quarterTurns) => Expanded(
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: RotatedBox(
        quarterTurns: quarterTurns,
        child: panelBuilder(number),
      ),
    ),
  );

  // Two rows facing each other. The far side reads upside down from here.
  Widget _sideBySide() {
    final farCount = playerCount ~/ 2;
    Widget row(int first, int last, int turns) => Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (var n = first; n <= last; n++) _seat(n, turns)],
      ),
    );
    return Column(
      children: [
        row(1, farCount, 2),
        barBuilder(Axis.horizontal, _upright),
        row(farCount + 1, playerCount, 0),
      ],
    );
  }

  // Someone at the head of the table (two people if the count is even), and
  // everyone else split between the long sides, facing outward.
  Widget _tableEnds() {
    final hasFarEnd = playerCount.isEven;
    final perSide = (playerCount - (hasFarEnd ? 2 : 1)) ~/ 2;
    final firstLeft = hasFarEnd ? 2 : 1;

    Widget side(int first, int turns) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var n = first; n < first + perSide; n++) _seat(n, turns),
        ],
      ),
    );
    Widget end(int number, int turns) => Expanded(
      flex: 2,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [_seat(number, turns)],
      ),
    );

    return Column(
      children: [
        if (hasFarEnd) end(1, 2),
        // With nobody on the long sides, the bar divides the two ends.
        if (perSide == 0)
          barBuilder(Axis.horizontal, _upright)
        else
          Expanded(
            flex: perSide + 2,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                side(firstLeft, 1),
                // Down the middle, between the players facing each other.
                barBuilder(Axis.vertical, _upright),
                side(firstLeft + perSide, 3),
              ],
            ),
          ),
        end(playerCount, 0),
      ],
    );
  }
}
