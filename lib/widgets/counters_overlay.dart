import 'package:material_ui/material_ui.dart';

import '../models/commander.dart';
import '../models/player.dart';
import '../theme/colors.dart';
import 'counter_tile.dart';
import 'icons/poison_mark.dart';

/// Covers a panel with its poison and commander damage counters.
class CountersOverlay extends StatelessWidget {
  const CountersOverlay({
    super.key,
    required this.playerNumber,
    required this.player,
    required this.opponents,
    required this.colorOf,
    required this.onPoisonChange,
    required this.onCommanderDamage,
    required this.onDone,
  });

  final int playerNumber;
  final Player player;
  final List<OpposingCommander> opponents;
  final Color Function(int number) colorOf;
  final void Function(int by) onPoisonChange;
  final void Function(CommanderId commander, int by) onCommanderDamage;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xF2121212),
    child: Column(
      children: [
        // Shrinks, so the word never breaks on a very narrow panel.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: TextButton.icon(
            onPressed: onDone,
            icon: const Icon(Icons.close, size: 18),
            label: const Text('Done'),
          ),
        ),
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 8),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: [
                  CounterTile(
                    playerNumber: playerNumber,
                    name: 'Poison',
                    mark: const PoisonMark(size: 14),
                    color: poisonColor,
                    value: player.poison,
                    limit: poisonToLose,
                    onChange: onPoisonChange,
                  ),
                  for (final (:id, :tag) in opponents)
                    CounterTile(
                      playerNumber: playerNumber,
                      name: 'Cmdr P${id.owner} $tag'.trim(),
                      color: colorOf(id.owner),
                      value: player.damageFrom(id),
                      limit: commanderDamageToLose,
                      onChange: (by) => onCommanderDamage(id, by),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
