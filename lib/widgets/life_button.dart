import 'package:material_ui/material_ui.dart';

/// Half of a panel. A tap changes life by [step], a long press by ten times it.
class LifeButton extends StatelessWidget {
  const LifeButton({
    super.key,
    required this.label,
    required this.icon,
    required this.alignment,
    required this.compact,
    required this.step,
    required this.onChange,
  });

  final String label; // For screen readers.
  final IconData icon;
  final Alignment alignment;
  final bool compact; // For narrow panels.
  final int step;
  final void Function(int by) onChange;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: () => onChange(step),
        onLongPress: () => onChange(step * 10),
        child: Align(
          alignment: alignment,
          child: Padding(
            padding: EdgeInsets.all(compact ? 6 : 12),
            child: Icon(icon, size: compact ? 22 : 32, color: Colors.white70),
          ),
        ),
      ),
    ),
  );
}
