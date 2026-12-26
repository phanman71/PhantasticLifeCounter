import 'package:material_ui/material_ui.dart';

/// The poison mark: a white skull. The eyes, nose and teeth are holes, so
/// whatever is behind shows through them.
class PoisonMark extends StatelessWidget {
  const PoisonMark({super.key, this.size = 16});

  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _SkullPainter());
}

class _SkullPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width, size.height);

    final head = Path.combine(
      PathOperation.union,
      Path()..addOval(const Rect.fromLTRB(0.06, 0.02, 0.94, 0.78)),
      Path()..addRRect(
        RRect.fromLTRBR(0.26, 0.55, 0.74, 0.98, const Radius.circular(0.1)),
      ),
    );
    final holes = Path()
      // Eyes.
      ..addOval(Rect.fromCircle(center: const Offset(0.31, 0.45), radius: 0.14))
      ..addOval(Rect.fromCircle(center: const Offset(0.69, 0.45), radius: 0.14))
      // Nose.
      ..addPolygon(const [
        Offset(0.5, 0.56),
        Offset(0.42, 0.7),
        Offset(0.58, 0.7),
      ], true)
      // The gaps between the teeth.
      ..addRect(const Rect.fromLTRB(0.39, 0.8, 0.44, 1))
      ..addRect(const Rect.fromLTRB(0.56, 0.8, 0.61, 1));

    canvas.drawPath(
      Path.combine(PathOperation.difference, head, holes),
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_SkullPainter oldDelegate) => false;
}
