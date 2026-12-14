/// Minimal column-major 4x4 + vec helpers — all the engine needs,
/// nothing it doesn't. Column-major matches WebGL's default upload.
library tendrilmesh_engine.core.math;

class Vec3 {
  const Vec3(this.x, this.y, this.z);
  final double x, y, z;
  Vec3 operator +(Vec3 o) => Vec3(x + o.x, y + o.y, z + o.z);
  Vec3 operator -(Vec3 o) => Vec3(x - o.x, y - o.y, z - o.z);
  Vec3 operator *(double s) => Vec3(x * s, y * s, z * s);
  double dot(Vec3 o) => x * o.x + y * o.y + z * o.z;
  Vec3 cross(Vec3 o) => Vec3(
      y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);
  double length() =>
      (x * x + y * y + z * z) > 0 ? _sqrt(x * x + y * y + z * z) : 0;
  Vec3 normalized() {
    final l = length();
    return l == 0 ? this : Vec3(x / l, y / l, z / l);
  }

  static double _sqrt(double v) {
    // dart:math-free sqrt via Newton — keeps this file pure Dart.
    if (v <= 0) return 0;
    var x = v > 1 ? v : 1.0;
    for (var i = 0; i < 24; i++) {
      x = 0.5 * (x + v / x);
    }
    return x;
  }
}

/// Column-major 4x4 math — static namespace over [Float64List16].
abstract final class Mat4 {
  static Float64List16 identity() => Float64List16.fromList(const [
        1, 0, 0, 0, //
        0, 1, 0, 0, //
        0, 0, 1, 0, //
        0, 0, 0, 1,
      ]);

  /// out = a * b
  static Float64List16 multiply(Float64List16 a, Float64List16 b) {
    final o = Float64List16();
    for (var c = 0; c < 4; c++) {
      for (var r = 0; r < 4; r++) {
        var s = 0.0;
        for (var k = 0; k < 4; k++) {
          s += a[k * 4 + r] * b[c * 4 + k];
        }
        o[c * 4 + r] = s;
      }
    }
    return o;
  }

  static Float64List16 perspective(
      double fovyRad, double aspect, double near, double far) {
    final f = 1.0 / _tan(fovyRad / 2);
    final nf = 1.0 / (near - far);
    return Float64List16.fromList([
      f / aspect, 0, 0, 0, //
      0, f, 0, 0, //
      0, 0, (far + near) * nf, -1, //
      0, 0, 2 * far * near * nf, 0,
    ]);
  }

  static Float64List16 ortho(
      double left, double right, double bottom, double top,
      double near, double far) {
    final rl = 1.0 / (right - left);
    final bt = 1.0 / (top - bottom);
    final nf = 1.0 / (far - near);
    return Float64List16.fromList([
      2 * rl, 0, 0, 0, //
      0, 2 * bt, 0, 0, //
      0, 0, -2 * nf, 0, //
      -(right + left) * rl, -(top + bottom) * bt, -(far + near) * nf, 1,
    ]);
  }

  /// Right-handed lookAt view matrix.
  static Float64List16 lookAt(Vec3 eye, Vec3 target, Vec3 up) {
    final f = (target - eye).normalized();
    final s = f.cross(up).normalized();
    final u = s.cross(f);
    return Float64List16.fromList([
      s.x, u.x, -f.x, 0, //
      s.y, u.y, -f.y, 0, //
      s.z, u.z, -f.z, 0, //
      -s.dot(eye), -u.dot(eye), f.dot(eye), 1,
    ]);
  }

  /// Translation * rotationY * scale — the common actor transform.
  static Float64List16 trs(Vec3 pos, double rotY, double scale) {
    final c = _cos(rotY), s = _sin(rotY);
    return Float64List16.fromList([
      c * scale, 0, -s * scale, 0, //
      0, scale, 0, 0, //
      s * scale, 0, c * scale, 0, //
      pos.x, pos.y, pos.z, 1,
    ]);
  }

  /// Translation * rotationY * non-uniform scale.
  static Float64List16 trs3(
      Vec3 pos, double rotY, double sx, double sy, double sz) {
    final c = _cos(rotY), s = _sin(rotY);
    return Float64List16.fromList([
      c * sx, 0, -s * sx, 0, //
      0, sy, 0, 0, //
      s * sz, 0, c * sz, 0, //
      pos.x, pos.y, pos.z, 1,
    ]);
  }

  /// Translation * rotX * rotY * non-uniform scale — for tilted
  /// quads (ground planes, ramps, roof slopes). rotX pitches the
  /// quad's local +Y toward -Z before yaw is applied.
  static Float64List16 trsEuler3(Vec3 pos, double rotX, double rotY,
      double sx, double sy, double sz) {
    final cx = _cos(rotX), sxr = _sin(rotX);
    final cy = _cos(rotY), syr = _sin(rotY);
    // R = Ry * Rx * S, column-major.
    return Float64List16.fromList([
      cy * sx, syr * sxr * sx, -syr * cx * sx, 0, //
      0, cx * sy, sxr * sy, 0, //
      syr * sz, -cy * sxr * sz, cy * cx * sz, 0, //
      pos.x, pos.y, pos.z, 1,
    ]);
  }

  /// Uniform-scale convenience wrapper.
  static Float64List16 trsEuler(
          Vec3 pos, double rotX, double rotY, double scale) =>
      trsEuler3(pos, rotX, rotY, scale, scale, scale);

  static double _tan(double v) => _sin(v) / _cos(v);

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
}

/// Fixed 16-float list — avoids importing dart:typed_data here so the
/// math core stays usable in pure-Dart tests.
class Float64List16 {
  Float64List16([List<double>? init])
      : m = List<double>.filled(16, 0.0) {
    if (init != null) {
      for (var i = 0; i < 16 && i < init.length; i++) {
        m[i] = init[i];
      }
    }
  }
  final List<double> m;

  factory Float64List16.fromList(List<double> l) => Float64List16(l);

  double operator [](int i) => m[i];
  void operator []=(int i, double v) => m[i] = v;
}
