import 'dart:math';
import 'dart:ui' show Offset;

/// The path of one throw within a player's area, as that player sees it.
class DiceThrow {
  const DiceThrow({required this.from, required this.to, required this.twist});

  /// In from the player's side, to somewhere near the middle of their area.
  factory DiceThrow.random(Random random) {
    double spread(double size) => (random.nextDouble() - 0.5) * size;
    return DiceThrow(
      from: Offset(0.5 + spread(1), 1.8),
      to: Offset(0.5 + spread(0.5), 0.5 + spread(0.3)),
      twist: spread(0.8),
    );
  }

  /// Where the throw starts and ends, as fractions of the room the die has to
  /// move in. From 0 to 1 is inside the area.
  final Offset from;
  final Offset to;
  final double twist; // How far the spin leans away from the line of travel.

  /// How far the die is off the table at time [t], from 0 to 1: three bounces,
  /// each lower than the last.
  static double height(double t) {
    const bounces = [(0.0, 0.42, 1.0), (0.42, 0.7, 0.4), (0.7, 0.86, 0.14)];
    for (final (start, end, high) in bounces) {
      if (t >= start && t < end) {
        return high * sin(pi * (t - start) / (end - start));
      }
    }
    return 0;
  }
}
