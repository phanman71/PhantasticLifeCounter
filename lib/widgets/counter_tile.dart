import 'package:material_ui/material_ui.dart';

/// One counter, with buttons to remove and add.
class CounterTile extends StatelessWidget {
  const CounterTile({
    super.key,
    required this.playerNumber,
    required this.name,
    required this.color,
    required this.value,
    required this.limit,
    required this.onChange,
    this.mark,
  });

  final int playerNumber;
  final String name;
  final Color color;
  final int value;
  final int limit; // Reaching this knocks the player out.
  final void Function(int by) onChange;
  final Widget? mark;

  Widget _button(int by, IconData icon, String verb) => IconButton(
    tooltip: 'Player $playerNumber $verb $name',
    style: IconButton.styleFrom(
      fixedSize: const Size(32, 32),
      minimumSize: const Size(32, 32),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    icon: Icon(icon, size: 20),
    onPressed: value + by < 0 ? null : () => onChange(by),
  );

  @override
  Widget build(BuildContext context) => Container(
    width: 104,
    padding: const EdgeInsets.symmetric(vertical: 4),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        color: value >= limit ? Colors.white : Colors.white24,
        width: value >= limit ? 2 : 1,
      ),
    ),
    child: Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              if (mark != null) ...[mark!, const SizedBox(width: 4)],
              Text(name, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _button(-1, Icons.remove, 'remove'),
            // Shrinks the number rather than overflowing a narrow panel.
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$value',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            _button(1, Icons.add, 'add'),
          ],
        ),
      ],
    ),
  );
}
