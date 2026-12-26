import 'package:material_ui/material_ui.dart';

/// The big number, with the player's name and the latest change.
class LifeTotal extends StatelessWidget {
  const LifeTotal({
    super.key,
    required this.playerNumber,
    required this.life,
    required this.recentChange,
    required this.isOut,
  });

  final int playerNumber;
  final int life;
  final int recentChange;
  final bool isOut;

  @override
  Widget build(BuildContext context) {
    // Shrinks rather than wrapping on a very narrow panel.
    final name = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(isOut ? 'P$playerNumber · OUT' : 'P$playerNumber'),
    );
    final sign = recentChange > 0 ? '+' : '';
    final recent = Text(
      recentChange == 0 ? '' : '$sign$recentChange',
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
    final total = Expanded(
      child: FittedBox(
        child: Text(
          '$life',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, space) {
        // Short, wide panels put the labels beside the number, so that it keeps
        // the full height.
        if (space.maxHeight < 110 && space.maxWidth > space.maxHeight * 2) {
          return Row(
            children: [
              SizedBox(width: 56, child: name),
              total,
              SizedBox(width: 56, child: recent),
            ],
          );
        }
        return Column(
          children: [
            name,
            total,
            SizedBox(height: 24, child: recent),
          ],
        );
      },
    );
  }
}
