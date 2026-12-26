import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A twenty-sided die seen face on, for use where an icon goes.
class D20Icon extends StatelessWidget {
  const D20Icon({super.key});

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(icon.size ?? 24),
      painter: _D20IconPainter(icon.color ?? Colors.white),
    );
  }
}

class _D20IconPainter extends CustomPainter {
  _D20IconPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(double degrees, double radius) => Offset(
      size.width / 2 + cos(degrees * pi / 180) * radius * size.width,
      size.height / 2 + sin(degrees * pi / 180) * radius * size.height,
    );
    // A six-sided outline around the front triangle.
    final rim = [for (var i = 0; i < 6; i++) at(-90 + i * 60, 0.48)];
    final face = [for (var i = 0; i < 3; i++) at(-90 + i * 120, 0.27)];
    final lines = Path()
      ..addPolygon(rim, true)
      ..addPolygon(face, true);
    for (var i = 0; i < 3; i++) {
      for (final corner in [i * 2 - 1, i * 2, i * 2 + 1]) {
        final to = rim[corner % 6];
        lines
          ..moveTo(face[i].dx, face[i].dy)
          ..lineTo(to.dx, to.dy);
      }
    }
    canvas.drawPath(
      lines,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = size.width / 16,
    );
  }

  @override
  bool shouldRepaint(_D20IconPainter old) => old.color != color;
}
