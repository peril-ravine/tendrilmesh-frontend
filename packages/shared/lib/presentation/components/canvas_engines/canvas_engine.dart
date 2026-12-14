library tendrilmesh_shared.presentation.components.canvas_engines.base;

import 'package:web/web.dart';
import '../../../domain/value_objects/design_tokens.dart';

/// Strategy interface for pluggable canvas rendering systems
abstract class CanvasEngine {
  /// Invoked when the canvas mounts to kick off loops, attach listeners, and draw
  void initialize({
    required HTMLCanvasElement canvas,
    required Map<String, dynamic> config,
    required DesignTokens? designTokens,
    required String backgroundColor,
  });

  /// Invoked to gracefully detach resources or stop loops during hot-reloads
  void dispose();
}