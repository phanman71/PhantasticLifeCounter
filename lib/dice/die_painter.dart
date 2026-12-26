import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'die_shapes.dart';
import 'vector3.dart';

/// Draws a die turned by [angle] around [axis].
class DiePainter extends CustomPainter {
  DiePainter({
    required this.faces,
    required this.color,
    required this.axis,
    required this.angle,
  });

  final List<Face> faces;
  final Color color;
  final Vector3 axis;
  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    final light = vector3(-0.4, 0.6, 0.7).normalized;
    final shaded = Color.lerp(Colors.black, color, 0.55)!;
    final lighted = Color.lerp(color, Colors.white, 0.3)!;
    const eye = 5.0; // Distance to the viewer, for a little perspective.
    Offset project(Vector3 v) {
      final s = size.shortestSide * 0.42 * eye / (eye - v.z);
      return Offset(size.width / 2 + v.x * s, size.height / 2 - v.y * s);
    }

    // Furthest first, so that nearer faces are painted over them.
    final turned = [
      for (final face in faces) [for (final v in face) v.rotated(axis, angle)],
    ]..sort((a, b) => centreOf(a).z.compareTo(centreOf(b).z));
    final edge = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.5;

    for (final face in turned) {
      final normal = centreOf(face).normalized;
      if (normal.z < 0) continue; // Faces away from the viewer.
      final path = Path()..addPolygon([for (final v in face) project(v)], true);
      final lit = max(0.0, normal.dot(light));
      canvas.drawPath(path, Paint()..color = Color.lerp(shaded, lighted, lit)!);
      canvas.drawPath(path, edge);
    }
  }

  @override
  bool shouldRepaint(DiePainter old) =>
      old.angle != angle ||
      old.faces != faces ||
      old.axis != axis ||
      old.color != color;
}
