import 'dart:math';

/// The bit of 3D maths the dice need.
typedef Vector3 = ({double x, double y, double z});

Vector3 vector3(double x, double y, double z) => (x: x, y: y, z: z);

extension Vector3Math on Vector3 {
  Vector3 operator +(Vector3 o) => vector3(x + o.x, y + o.y, z + o.z);
  Vector3 operator -(Vector3 o) => vector3(x - o.x, y - o.y, z - o.z);
  Vector3 operator *(double s) => vector3(x * s, y * s, z * s);

  double dot(Vector3 o) => x * o.x + y * o.y + z * o.z;

  Vector3 cross(Vector3 o) =>
      vector3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);

  double get length => sqrt(dot(this));

  Vector3 get normalized => this * (1 / length);

  /// This vector turned by [angle] around the unit vector [axis].
  Vector3 rotated(Vector3 axis, double angle) {
    final c = cos(angle);
    return this * c +
        axis.cross(this) * sin(angle) +
        axis * (axis.dot(this) * (1 - c));
  }
}

/// The middle of some points.
Vector3 centreOf(List<Vector3> points) =>
    points.reduce((a, b) => a + b) * (1 / points.length);
