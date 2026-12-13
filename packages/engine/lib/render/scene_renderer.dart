import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:web/web.dart' as web;
import '../core/camera.dart';
import '../core/math.dart';
import '../scene/scene_graph.dart';
import 'webgl.dart';

/// Scene renderer — walks an [EngineScene], depth-sorts, and draws
/// every node's drawable through [WebGlRenderer]. Replaces the
/// painter's-algorithm software rasterizer: the GPU depth buffer
/// handles occlusion; sorting remains for alpha-blended billboards.
class EngineRenderer {
  EngineRenderer(this.gl);

  final WebGlRenderer gl;
  web.WebGLTexture? _white;

  web.WebGLTexture get whiteTexture {
    final t = _white;
    if (t != null) return t;
    final tex = gl.gl.createTexture()!;
    gl.gl.bindTexture(web.WebGL2RenderingContext.TEXTURE_2D, tex);
    gl.gl.texImage2D(
        web.WebGL2RenderingContext.TEXTURE_2D,
        0,
        web.WebGL2RenderingContext.RGBA,
        1.toJS,
        1.toJS,
        0.toJS,
        web.WebGL2RenderingContext.RGBA,
        web.WebGL2RenderingContext.UNSIGNED_BYTE,
        Uint8List.fromList([255, 255, 255, 255]).toJS);
    for (final p in [
      (web.WebGL2RenderingContext.TEXTURE_MIN_FILTER,
          web.WebGL2RenderingContext.NEAREST),
      (web.WebGL2RenderingContext.TEXTURE_MAG_FILTER,
          web.WebGL2RenderingContext.NEAREST),
      (web.WebGL2RenderingContext.TEXTURE_WRAP_S,
          web.WebGL2RenderingContext.CLAMP_TO_EDGE),
      (web.WebGL2RenderingContext.TEXTURE_WRAP_T,
          web.WebGL2RenderingContext.CLAMP_TO_EDGE),
    ]) {
      gl.gl.texParameteri(
          web.WebGL2RenderingContext.TEXTURE_2D, p.$1, p.$2);
    }
    return _white = tex;
  }

  /// Render one frame. [cameraPos] is used for depth sort + billboard
  /// yaw; pass camera.eye.
  void render(EngineScene scene, Camera camera) {
    if (!gl.ready) return;
    gl.clear(0.53, 0.72, 0.87); // sky-ish default; games may override
    final vp = camera.viewProjection;
    final camPos = camera.eye;

    // Flatten the graph with world transforms.
    final flat = <_DrawItem>[];
    void walk(SceneNode n, Float64List16 parentWorld) {
      final local = Mat4.multiply(parentWorld, n.localModel());
      final d = n.drawable;
      if (d != null) {
        flat.add(_DrawItem(n, local, d));
      }
      for (final c in n.children) {
        walk(c, local);
      }
    }

    final ident = Mat4.identity();
    for (final n in scene.nodes) {
      walk(n, ident);
    }

    // Far → near so alpha billboards composite correctly.
    flat.sort((a, b) => EngineScene.depthKey(camPos, b.node)
        .compareTo(EngineScene.depthKey(camPos, a.node)));

    for (final item in flat) {
      _draw(item, vp, camPos);
    }
  }

  void _draw(_DrawItem item, Float64List16 vp, Vec3 camPos) {
    final d = item.drawable;
    var model = item.world;
    final billboards = switch (d) {
      SpriteQuad(:final billboard) => billboard,
      ColoredQuad(:final billboard) => billboard,
    };
    if (billboards) {
      // Yaw the quad to face the camera ( cylindrical billboard ).
      final n = item.node;
      final dx = camPos.x - n.position.x;
      final dz = camPos.z - n.position.z;
      final yaw = math.atan2(dx, dz);
      model = Mat4.multiply(
          item.world, Mat4.trs(const Vec3(0, 0, 0), yaw, 1));
    }
    switch (d) {
      case SpriteQuad():
        // Texture lookup is the game's job — adapter stores resolved
        // textures on the drawable via [textureFor].
        final tex = textureFor(d.sheet, d.frame);
        if (tex == null) return;
        gl.drawQuad(model, vp, tex,
            d.tintR, d.tintG, d.tintB, d.tintA);
      case ColoredQuad():
        gl.drawQuad(model, vp, whiteTexture, d.r, d.g, d.b, d.a);
    }
  }

  /// sheet → (frame → texture) registry, populated by games.
  /// Keyed `'sheetName:frameName'`.
  final Map<String, web.WebGLTexture> textures = {};

  web.WebGLTexture? textureFor(String sheet, String frame) =>
      textures['$sheet:$frame'];

  void registerTexture(String sheet, String frame, web.WebGLTexture t) {
    textures['$sheet:$frame'] = t;
  }
}

class _DrawItem {
  _DrawItem(this.node, this.world, this.drawable);
  final SceneNode node;
  final Float64List16 world;
  final Drawable drawable;
}
