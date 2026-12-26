import 'package:material_ui/material_ui.dart';

import '../../models/life_event.dart';
import '../icons/poison_mark.dart';

/// A line of the history table: the time, then equal columns.
class HistoryLine extends StatelessWidget {
  const HistoryLine({super.key, required this.time, required this.cells});

  final Widget time;
  final List<Widget> cells;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: SizedBox(
      height: 52,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 68, child: HistoryCell(child: time)),
          for (final cell in cells) Expanded(child: cell),
        ],
      ),
    ),
  );
}

/// A bordered box in the table.
class HistoryCell extends StatelessWidget {
  const HistoryCell({
    super.key,
    required this.child,
    this.color,
    this.shrink = true,
  });

  final Widget child;
  final Color? color;
  final bool shrink; // Scales the content down to fit, instead of wrapping it.

  @override
  Widget build(BuildContext context) => Container(
    alignment: Alignment.center,
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(
      color: color,
      border: Border.all(color: Colors.white24, width: 0.5),
    ),
    child: shrink ? FittedBox(fit: BoxFit.scaleDown, child: child) : child,
  );
}

/// The cell for the player a change happened to: the new number, with what
/// changed it underneath.
class ChangedCell extends StatelessWidget {
  const ChangedCell({super.key, required this.event, required this.color});

  final LifeEvent event;
  final Color color;

  static const _big = TextStyle(
    color: Colors.white,
    fontSize: 18,
    fontWeight: FontWeight.bold,
  );
  static const _small = TextStyle(color: Colors.white, fontSize: 12);

  @override
  Widget build(BuildContext context) {
    final signed = '${event.change > 0 ? '+' : ''}${event.change}';
    final total = Text('${event.after}', style: _big);
    return HistoryCell(
      color: color,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: switch (event.kind) {
          ChangeKind.life => [total, Text(signed, style: _small)],
          ChangeKind.commander => [
            total,
            Row(
              children: [
                const Icon(Icons.shield, size: 12, color: Colors.white),
                Text(
                  '$signed P${event.commander!.owner}'
                  '${event.commander!.isPartner ? ' B' : ''}',
                  style: _small,
                ),
              ],
            ),
          ],
          // Poison leaves life alone, so show the counter instead.
          ChangeKind.poison => [
            Row(
              children: [
                const PoisonMark(size: 18),
                Text(' ${event.after}', style: _big),
              ],
            ),
            Text(signed, style: _small),
          ],
        },
      ),
    );
  }
}
