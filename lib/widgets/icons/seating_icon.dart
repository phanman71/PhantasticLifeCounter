import 'package:material_ui/material_ui.dart';

import '../../models/seating.dart';

/// A small picture of where the panels go for this many players. It mirrors
/// the arrangements in `TableLayout`.
class SeatingIcon extends StatelessWidget {
  const SeatingIcon(this.seating, {super.key, required this.playerCount});

  final Seating seating;
  final int playerCount;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(30),
    painter: _SeatingPainter(
      seating,
      playerCount,
      IconTheme.of(context).color ?? Colors.white,
    ),
  );
}

class _SeatingPainter extends CustomPainter {
  _SeatingPainter(this.seating, this.playerCount, this.color);

  final Seating seating;
  final int playerCount;
  final Color color;

  // Seats are rectangles in a square one unit across.

  List<Rect> get _sideBySide {
    final farCount = playerCount ~/ 2;
    final nearCount = playerCount - farCount;
    // A gap across the middle leaves room for the button bar, which is what
    // tells the two side-by-side icons apart.
    return [
      for (var i = 0; i < farCount; i++)
        Rect.fromLTWH(i / farCount, 0, 1 / farCount, 0.4),
      for (var i = 0; i < nearCount; i++)
        Rect.fromLTWH(i / nearCount, 0.6, 1 / nearCount, 0.4),
    ];
  }

  List<Rect> get _endsTopBottom {
    const endHeight = 0.27;
    final hasFarEnd = playerCount.isEven;
    final perSide = (playerCount - (hasFarEnd ? 2 : 1)) ~/ 2;
    final top = hasFarEnd ? endHeight : 0.0;
    final sideHeight = (1 - endHeight - top) / perSide;
    return [
      if (hasFarEnd) const Rect.fromLTWH(0, 0, 1, endHeight),
      for (var side = 0; side < 2; side++)
        for (var i = 0; i < perSide; i++)
          Rect.fromLTWH(side * 0.5, top + i * sideHeight, 0.5, sideHeight),
      const Rect.fromLTWH(0, 1 - endHeight, 1, endHeight),
    ];
  }

  List<Rect> get _seats {
    final seats = seating.hasTableEnds ? _endsTopBottom : _sideBySide;
    if (!seating.isTurned) return seats;
    // A quarter turn clockwise.
    return [
      for (final r in seats)
        Rect.fromLTWH(1 - r.bottom, r.left, r.height, r.width),
    ];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final seat in _seats) {
      final rect = Rect.fromLTRB(
        seat.left * size.width,
        seat.top * size.height,
        seat.right * size.width,
        seat.bottom * size.height,
      ).deflate(1);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        paint,
      );
    }
    if (seating.hasTableEnds) return;
    // Three dots standing for the button bar.
    for (final along in const [0.3, 0.5, 0.7]) {
      final centre = seating.isTurned
          ? Offset(size.width / 2, along * size.height)
          : Offset(along * size.width, size.height / 2);
      canvas.drawCircle(centre, 1.5, paint);
    }
  }

  @override
  bool shouldRepaint(_SeatingPainter old) =>
      old.seating != seating ||
      old.playerCount != playerCount ||
      old.color != color;
}
