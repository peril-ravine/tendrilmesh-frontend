import 'package:test/test.dart';
import 'package:tendrilmesh_engine/core/math.dart';
import 'package:tendrilmesh_engine/scene/scene_graph.dart';

void main() {
  group('Mat4', () {
    test('identity multiply is a no-op', () {
      final a = Mat4.trs(const Vec3(1, 2, 3), 0.5, 2);
      final i = Mat4.identity();
      final r = Mat4.multiply(i, a);
      for (var k = 0; k < 16; k++) {
        expect(r[k], closeTo(a[k], 1e-9));
      }
    });

    test('trs translation lands in last column', () {
      final m = Mat4.trs(const Vec3(4, 5, 6), 0, 1);
      expect(m[12], 4);
      expect(m[13], 5);
      expect(m[14], 6);
    });

    test('perspective and ortho produce finite matrices', () {
      final p = Mat4.perspective(1.2, 1.5, 0.1, 100);
      final o = Mat4.ortho(-10, 10, -5, 5, -50, 50);
      for (final m in [p, o]) {
        for (var i = 0; i < 16; i++) {
          expect(m[i].isFinite, isTrue, reason: 'element $i');
        }
      }
      // Ortho top-left scale = 2/(right-left) = 0.1
      expect(o[0], closeTo(0.1, 1e-9));
      // Perspective y-scale = 1/tan(fov/2)
      expect(p[5], greaterThan(0));
    });

    test('lookAt at origin looking down -z gives identity-ish view', () {
      final v = Mat4.lookAt(
          const Vec3(0, 0, 5), const Vec3(0, 0, 0), const Vec3(0, 1, 0));
      // Translation column should move world +5z to eye → -5 offset
      expect(v[14], closeTo(-5, 1e-9));
    });
  });

  group('EngineScene', () {
    test('depthKey orders nearer nodes smaller', () {
      final cam = const Vec3(0, 0, 0);
      final near = SceneNode(id: 'n', position: const Vec3(0, 0, 1));
      final far = SceneNode(id: 'f', position: const Vec3(0, 0, 10));
      expect(EngineScene.depthKey(cam, near),
          lessThan(EngineScene.depthKey(cam, far)));
    });
  });
}
