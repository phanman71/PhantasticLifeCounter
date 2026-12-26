import 'package:material_ui/material_ui.dart';

import '../models/player.dart';
import '../theme/colors.dart';
import 'icons/poison_mark.dart';

/// A counter in use, shown on the main panel.
class CounterBadge extends StatelessWidget {
  const CounterBadge._({
    super.key,
    required this.semanticLabel,
    required this.icon,
    required this.color,
    required this.text,
    required this.isLethal,
  });

  factory CounterBadge.poison({Key? key, required int value}) => CounterBadge._(
    key: key,
    semanticLabel: 'Poison: $value',
    icon: const PoisonMark(size: 18),
    color: poisonColor,
    text: '$value',
    isLethal: value >= poisonToLose,
  );

  /// Takes the [color] of the opponent who dealt the damage.
  factory CounterBadge.commander({
    Key? key,
    required int owner,
    required String tag,
    required Color color,
    required int damage,
  }) => CounterBadge._(
    key: key,
    semanticLabel: 'Commander $tag damage from player $owner: $damage',
    icon: const Icon(Icons.shield, size: 16, color: Colors.white),
    color: color,
    text: '$tag $damage'.trim(),
    isLethal: damage >= commanderDamageToLose,
  );

  final String semanticLabel;
  final Widget icon;
  final Color color;
  final String text;
  final bool isLethal;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isLethal ? Colors.white : Colors.white54,
          width: isLethal ? 3 : 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 3),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );
}
