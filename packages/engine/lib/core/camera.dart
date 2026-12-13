import 'math.dart';

/// Camera — perspective (first-person) or orthographic (top-down/2.5D).
/// Render-only: games position it, the engine consumes view/proj.
class Camera {
  Camera.perspective({
    required this.eye,
    required this.target,
    Vec3? up,
    this.fovyDeg = 70,
    this.aspect = 1.0,
    this.near = 0.1,
    this.far = 200,
  })  : up = up ?? const Vec3(0, 1, 0),
        orthoBounds = null;

  Camera.ortho({
    required this.eye,
    required this.target,
    Vec3? up,
    required double viewWidth,
    required double viewHeight,
    this.near = -50,
    this.far = 50,
  })  : up = up ?? const Vec3(0, 1, 0),
        fovyDeg = 0,
        aspect = viewWidth / (viewHeight == 0 ? 1 : viewHeight),
        orthoBounds = (viewWidth, viewHeight);

  final Vec3 eye;
  final Vec3 target;
  final Vec3 up;
  final double fovyDeg;
  final double aspect;
  final double near;
  final double far;
  final (double, double)? orthoBounds;

  bool get isOrtho => orthoBounds != null;

  Float64List16 get view => Mat4.lookAt(eye, target, up);

  Float64List16 get projection {
    if (orthoBounds != null) {
      final (w, h) = orthoBounds!;
      return Mat4.ortho(-w / 2, w / 2, -h / 2, h / 2, near, far);
    }
    return Mat4.perspective(
        fovyDeg * 3.141592653589793 / 180, aspect, near, far);
  }

  /// view * projection — the MVP prefix games prepend to model matrices.
  Float64List16 get viewProjection =>
      Mat4.multiply(view, projection);
}
