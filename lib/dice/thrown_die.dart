import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'dice_throw.dart';
import 'die_painter.dart';
import 'die_shapes.dart';
import 'vector3.dart';

/// One d20, thrown when it first appears and then left showing [result].
///
/// It stays within its own area, so dice never affect or hide one another.
class ThrownDie extends StatefulWidget {
  const ThrownDie({
    super.key,
    required this.playerNumber,
    required this.color,
    required this.result,
    required this.path,
  });

  final int playerNumber;
  final Color color;

  /// Decided before the throw starts; the animation has no say in it.
  final int result;
  final DiceThrow path;

  @override
  State<ThrownDie> createState() => _ThrownDieState();
}

class _ThrownDieState extends State<ThrownDie>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  final _faces = restingD20();
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The throw waits until here, where MediaQuery can be read.
    if (_started) return;
    _started = true;
    // Skip the throw for people who have turned animations off.
    if (MediaQuery.disableAnimationsOf(context)) {
      _animation.value = 1;
    } else {
      _animation.forward();
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, space) => AnimatedBuilder(
      animation: _animation,
      builder: (context, _) => _frame(space.biggest),
    ),
  );

  // The die and its shadow, at the current point of the throw.
  Widget _frame(Size area) {
    final size = min(150.0, area.shortestSide * 0.75);
    Offset place(Offset fraction) => Offset(
      size / 2 + fraction.dx * (area.width - size),
      size / 2 + fraction.dy * (area.height - size),
    );

    final path = widget.path;
    final t = _animation.value;
    final travel = Curves.easeOutCubic.transform(t);
    final centre = place(Offset.lerp(path.from, path.to, travel)!);
    final height = DiceThrow.height(t);
    // Nearer the eye looks bigger.
    final shown = size * (1 + 0.6 * height);
    // Spin about the axis lying across the direction of travel, so the die
    // tumbles the way it is moving.
    final line = place(path.to) - place(path.from);
    final axis = vector3(
      line.dy,
      line.dx,
      line.distance * path.twist,
    ).normalized;

    return Stack(
      clipBehavior: Clip.none, // The throw starts outside the area.
      children: [
        _shadow(centre, size, height),
        Positioned(
          left: centre.dx - shown / 2,
          top: centre.dy - shown / 2 - size * 0.45 * height,
          width: shown,
          height: shown,
          child: _die(size, axis, -5 * pi * (1 - travel)),
        ),
      ],
    );
  }

  // Drifts away and fades as the die leaves the table.
  Widget _shadow(Offset centre, double size, double height) => Positioned(
    left: centre.dx - size * 0.36 + size * 0.35 * height,
    top: centre.dy - size * 0.1 + size * 0.55 * height,
    width: size * 0.72,
    height: size * 0.6,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.65 - 0.35 * height),
            blurRadius: 18 + 30 * height,
          ),
        ],
      ),
    ),
  );

  Widget _die(double size, Vector3 axis, double angle) {
    final done = _animation.isCompleted;
    return Semantics(
      liveRegion: true,
      label: done
          ? 'Player ${widget.playerNumber} rolled ${widget.result}'
          : 'Rolling for player ${widget.playerNumber}',
      excludeSemantics: true,
      child: CustomPaint(
        painter: DiePainter(
          faces: _faces,
          color: widget.color,
          axis: axis,
          angle: angle,
        ),
        child: Center(
          child: AnimatedOpacity(
            opacity: done ? 1 : 0,
            duration: const Duration(milliseconds: 150),
            child: Text(
              done ? '${widget.result}' : '',
              key: ValueKey('dice-result-${widget.playerNumber}'),
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
