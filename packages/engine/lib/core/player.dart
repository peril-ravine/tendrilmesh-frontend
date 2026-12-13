import 'math.dart';

/// First-person controller — yaw/pitch look, WASD move, sprint,
/// collision via callback. Render-only: games own the sim; this is
/// the camera-relative locomotion math salvaged from
/// village_first_person.
class FpsController {
  FpsController({
    Vec3? position,
    this.eyeHeight = 1.6,
    this.walkSpeed = 3.0,
    this.sprintSpeed = 6.0,
    this.lookSensitivity = 0.0028,
  }) : position = position ?? const Vec3(0, 0, 0); // feet position

  Vec3 position;
  double yaw = 0; // radians, 0 = -Z forward
  double pitch = 0;
  final double eyeHeight;
  final double walkSpeed;
  final double sprintSpeed;
  final double lookSensitivity;

  /// Collision probe: return true if [candidate] feet position is
  /// walkable. Games plug in their obstacle set.
  bool Function(Vec3 feet)? canStand;

  Vec3 get eye => Vec3(position.x, position.y + eyeHeight, position.z);

  /// Forward direction on the ground plane (yaw only).
  Vec3 get forward {
    final s = _sin(yaw), c = _cos(yaw);
    return Vec3(-s, 0, -c);
  }

  Vec3 get right {
    final f = forward;
    return Vec3(-f.z, 0, f.x);
  }

  /// Advance one frame. [moveX]/[moveZ] are -1..1 input axes,
  /// [lookDX]/[lookDY] are accumulated pointer deltas (pixels).
  void update(
    double dt, {
    double moveX = 0,
    double moveZ = 0,
    bool sprint = false,
    double lookDX = 0,
    double lookDY = 0,
  }) {
    // Look
    yaw -= lookDX * lookSensitivity;
    pitch -= lookDY * lookSensitivity;
    const lim = 1.45; // ~83°
    if (pitch > lim) pitch = lim;
    if (pitch < -lim) pitch = -lim;

    // Move — camera-relative, normalized so diagonals aren't faster.
    final speed = sprint ? sprintSpeed : walkSpeed;
    var mx = moveX, mz = moveZ;
    final len = _sqrt(mx * mx + mz * mz);
    if (len > 1) {
      mx /= len;
      mz /= len;
    }
    final f = forward, r = right;
    final dx = (f.x * -mz + r.x * mx) * speed * dt;
    final dz = (f.z * -mz + r.z * mx) * speed * dt;

    // Axis-separated collision so sliding along walls works.
    final feet = Vec3(position.x, 0, position.z);
    final probe = canStand;
    if (probe == null) {
      position = Vec3(position.x + dx, position.y, position.z + dz);
      return;
    }
    final nx = Vec3(feet.x + dx, 0, feet.z);
    if (probe(nx)) {
      position = Vec3(nx.x, position.y, nx.z);
    }
    final nz = Vec3(position.x, 0, position.z + dz);
    if (probe(nz)) {
      position = Vec3(nz.x, position.y, nz.z);
    }
  }

  /// Camera target point for lookAt.
  Vec3 get target {
    final cp = _cos(pitch), sp = _sin(pitch);
    final f = forward;
    return Vec3(
        eye.x + f.x * cp - sp * 0, // pitch applied below
        eye.y + sp,
        eye.z + f.z * cp);
  }

  static double _sin(double v) {
    var term = v, sum = v;
    final x2 = v * v;
    for (var i = 1; i < 12; i++) {
      term *= -x2 / ((2 * i) * (2 * i + 1));
      sum += term;
    }
    return sum;
  }

  static double _cos(double v) {
    var term = 1.0, sum = 1.0;
    final x2 = v * v;
    for (var i = 1; i < 12; i++) {
      term *= -x2 / ((2 * i - 1) * (2 * i));
      sum += term;
    }
    return sum;
  }

  static double _sqrt(double v) {
    if (v <= 0) return 0;
    var x = v > 1 ? v : 1.0;
    for (var i = 0; i < 24; i++) {
      x = 0.5 * (x + v / x);
    }
    return x;
  }
}
