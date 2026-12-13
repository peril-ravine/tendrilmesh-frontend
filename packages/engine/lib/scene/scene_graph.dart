import '../core/math.dart';

/// Scene graph — the render-only contract games fill each frame.
/// Nodes carry a world transform; renderers depth-sort billboard
/// actors (painter's-algorithm equivalent, now GPU-side via depth).

/// What a node draws as.
sealed class Drawable {
  const Drawable();
}

/// A textured quad billboard (figures, props). [frame] selects a
/// sprite-sheet frame; [tint] multiplies the texture color.
class SpriteQuad extends Drawable {
  const SpriteQuad({
    required this.sheet,
    required this.frame,
    this.tintR = 1,
    this.tintG = 1,
    this.tintB = 1,
    this.tintA = 1,
    this.billboard = true,
  });
  final String sheet;
  final String frame;
  final double tintR, tintG, tintB, tintA;
  final bool billboard;
}

/// Flat colored quad (terrain tiles, debug volumes, placeholder
/// geometry). [billboard] yaws it toward the camera like SpriteQuad.
class ColoredQuad extends Drawable {
  const ColoredQuad(this.r, this.g, this.b,
      [this.a = 1, this.billboard = false]);
  final double r, g, b, a;
  final bool billboard;
}

/// One renderable entity in the scene.
class SceneNode {
  SceneNode({
    required this.id,
    required this.position,
    this.rotationY = 0,
    this.rotationX = 0,
    this.scale = const Vec3(1, 1, 1),
    this.drawable,
    this.children = const [],
  });

  final String id;
  Vec3 position;
  double rotationY;

  /// Pitch for ground planes/ramps; 0 for upright billboards.
  double rotationX;
  Vec3 scale;
  Drawable? drawable;
  final List<SceneNode> children;

  /// Model matrix for this node (world = parent * local, resolved by
  /// the renderer walk).
  Float64List16 localModel() => rotationX == 0
      ? Mat4.trs3(position, rotationY, scale.x, scale.y, scale.z)
      : Mat4.trsEuler3(position, rotationX, rotationY,
          scale.x, scale.y, scale.z);
}

/// A frame of scene state a game hands to the renderer.
class EngineScene {
  EngineScene({required this.nodes});
  final List<SceneNode> nodes;

  /// Depth key for painter-order: farther from camera = drawn first.
  /// (WebGL depth buffer makes this advisory, but keeping it stable
  /// helps alpha-blended billboards.)
  static double depthKey(Vec3 camPos, SceneNode n) {
    final dx = n.position.x - camPos.x;
    final dy = n.position.y - camPos.y;
    final dz = n.position.z - camPos.z;
    return dx * dx + dy * dy + dz * dz;
  }
}
