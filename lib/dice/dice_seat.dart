import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../widgets/icons/d20_icon.dart';
import 'dice_throw.dart';
import 'thrown_die.dart';

/// One player's place in dice mode: their button, at the edge they sit at, and
/// their die once they have rolled.
class DiceSeat extends StatefulWidget {
  const DiceSeat({super.key, required this.playerNumber, required this.color});

  final int playerNumber;
  final Color color;

  @override
  State<DiceSeat> createState() => _DiceSeatState();
}

class _DiceSeatState extends State<DiceSeat> {
  final _random = Random();

  /// The die on the table, or null if this player hasn't rolled.
  ({int result, DiceThrow path})? _roll;

  // The button rolls a die, and the next press takes it away again.
  void _press() => setState(() {
    _roll = _roll == null
        ? (result: _random.nextInt(20) + 1, path: DiceThrow.random(_random))
        : null;
  });

  Widget get _button {
    final rolled = _roll != null;
    final number = widget.playerNumber;
    return IconButton(
      tooltip: rolled
          ? "Remove player $number's die"
          : 'Roll for player $number',
      onPressed: _press,
      style: IconButton.styleFrom(
        backgroundColor: widget.color,
        foregroundColor: Colors.white,
        fixedSize: const Size.square(52),
        side: const BorderSide(color: Colors.white, width: 2),
      ),
      icon: rolled ? const Icon(Icons.close) : const D20Icon(),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: switch (_roll) {
          null => const SizedBox.expand(),
          (:final result, :final path) => IgnorePointer(
            child: ThrownDie(
              playerNumber: widget.playerNumber,
              color: widget.color,
              result: result,
              path: path,
            ),
          ),
        },
      ),
      Padding(padding: const EdgeInsets.only(bottom: 6), child: _button),
    ],
  );
}
