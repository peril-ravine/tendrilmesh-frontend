/// TendrilMesh Engine — standalone game/rendering engine (Workstream X.3f).
///
/// Zero tendrilmesh dependencies: games (tendrilmesh-village today) feed the
/// engine scene descriptions; the engine owns cameras, the RAF loop,
/// input, the WebGL renderer, and the sprite pipeline.
library tendrilmesh_engine;

export 'core/camera.dart';
export 'core/input.dart';
export 'core/loop.dart';
export 'core/math.dart';
export 'core/player.dart';
export 'render/scene_renderer.dart';
export 'render/webgl.dart';
export 'scene/scene_graph.dart';
export 'sprite/sprite_sheet.dart';
