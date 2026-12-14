library tendrilmesh_shared.presentation.components.canvas_engines.registry;

import 'canvas_engine.dart';
import 'procedural_tree_engine.dart';

/// Central Hub managing pluggable animation execution runtimes
class CanvasEngineRegistry {
  /// Matches section config target keys to fresh component instances
  static CanvasEngine? createEngine(String type) {
    switch (type) {
      case 'procedural-tree':
        return ProceduralTreeEngine();
      // Future extensions can slide in seamlessly here:
      // case 'geometric-logo': return GeometricLogoEngine();
      default:
        return null;
    }
  }
}
