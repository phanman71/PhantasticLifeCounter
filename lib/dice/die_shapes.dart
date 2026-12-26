import 'dart:math';

import 'vector3.dart';

/// A face is its corners, in order around it.
typedef Face = List<Vector3>;

/// The twelve corners of a twenty-sided die.
List<Vector3> _corners() {
  final phi = (1 + sqrt(5)) / 2; // The golden ratio.
  const signs = [-1.0, 1.0];
  return [
    for (final a in signs)
      for (final b in signs) ...[
        // Each point, along with its two cyclic shifts.
        vector3(0, a, b * phi),
        vector3(b * phi, 0, a),
        vector3(a, b * phi, 0),
      ],
  ];
}

/// The faces of a d20 that fits in a sphere of radius 1.
List<Face> d20Faces() {
  final raw = _corners();
  final radius = raw.map((v) => v.length).reduce(max);
  final points = [for (final v in raw) v * (1 / radius)];
  final faces = <Face>[];

  // A face is any plane through three corners with nothing beyond it.
  for (var i = 0; i < points.length; i++) {
    for (var j = i + 1; j < points.length; j++) {
      for (var k = j + 1; k < points.length; k++) {
        var corners = [points[i], points[j], points[k]];
        var normal = (corners[1] - corners[0]).cross(corners[2] - corners[0]);
        if (normal.dot(normal) < 1e-9) continue; // The three are in a line.
        normal = normal.normalized;
        if (normal.dot(corners[0]) < 0) {
          normal = normal * -1;
          corners = corners.reversed.toList(); // Keeps them going one way.
        }
        final height = normal.dot(corners[0]);
        if (points.any((p) => normal.dot(p) > height + 1e-6)) continue;
        faces.add(corners);
      }
    }
  }
  return faces;
}

/// The die turned so that its first face looks straight out of the screen with
/// a corner at the top, ready to show the result.
List<Face> restingD20() {
  final faces = d20Faces();
  final front = vector3(0, 0, 1);
  List<Face> rotate(List<Face> faces, Vector3 axis, double angle) => [
    for (final face in faces) [for (final v in face) v.rotated(axis, angle)],
  ];

  final normal = centreOf(faces.first).normalized;
  var axis = normal.cross(front);
  axis = axis.dot(axis) < 1e-9 ? vector3(1, 0, 0) : axis.normalized;
  final tilted = rotate(faces, axis, acos(normal.dot(front).clamp(-1.0, 1.0)));

  final middle = centreOf(tilted.first);
  final corner = tilted.first.first;
  final spin = pi / 2 - atan2(corner.y - middle.y, corner.x - middle.x);
  return rotate(tilted, front, spin);
}
