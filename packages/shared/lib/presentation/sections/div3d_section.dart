library trellis_shared.presentation.sections.div3d;

import 'dart:js_interop';
import 'dart:math' as math;
import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/logger.dart';
import '../widget_navigation.dart';

class Div3DItem {
  final String id;
  final String category;
  final HTMLDivElement element;

  double x = 0.0;
  double y = 0.0;
  double z = 0.0;
  double targetX = 0.0;
  double targetY = 0.0;
  double targetZ = 0.0;
  double vx = 0.0;
  double vy = 0.0;
  double vz = 0.0;

  double originalWidth = 600;
  double originalHeight = 600;

  bool isFocused = false;
  bool isMaximized = false;

  double radius = 100.0;

  Div3DItem({required this.id, required this.category, required this.element});
}

Element renderDiv3DSection(Section section, DesignTokens? designTokens) {
  final viewport = document.createElement('div') as HTMLDivElement;
  const double perspectiveMax = 8000.0;
  const double scaleMax = 0.75;
  final double xSpread = 500.0;
  final double ySpread = 70.0;

  viewport.className = 'div3d-viewport-stage';
  viewport.id = section.id;

  viewport.style.position = 'relative';
  viewport.style.overflow = 'hidden';
  viewport.style.width = '100%';
  viewport.style.height = '100%';

  viewport.style.perspective = '8000px';
  viewport.style.perspectiveOrigin = '50% 50%';
  viewport.style.transformStyle = 'preserve-3d';

  final List<Div3DItem> items = [];
  final orchestratorChannel = BroadcastChannel('trellis:canvas_orchestration');
  final random = math.Random();

  // Responsive: on mobile the 3D physics/transform loop is suspended and the
  // widget cards are laid out flat by CSS (.layout-mobile). Updated by the
  // 'layout-mode' broadcast from LayoutModeService.
  bool isMobileLayout = false;

  // Set once the stage has been attached to the document. Used to
  // distinguish "not mounted yet" from "detached by a layout switch" so
  // the message handler and RAF loop can go inert only in the latter case.
  bool stageWasConnected = false;

  // Helper to internalize maximization state updates immediately
  void toggleMaximizeItem(Div3DItem targetItem, bool shouldMaximize) {
    for (var item in items) {
      final btn =
          document.getElementById('max-btn-${item.id}') as HTMLButtonElement?;
      if (item.id == targetItem.id) {
        item.isMaximized = shouldMaximize;
        if (shouldMaximize) {
          item.isFocused = true;
        }
        if (btn != null) {
          btn.innerText = shouldMaximize ? '🗗' : '🗖';
        }
      } else {
        if (shouldMaximize) {
          item.isMaximized = false; // Collapse other widgets
        }
        if (btn != null) {
          btn.innerText = '🗖';
        }
      }
    }
  }

  void executeFocusItem(String targetId) {
    int unfocusedIdx = 0;
    final targetItem = items.firstWhere(
      (qitem) => qitem.id == targetId,
    );
    if (targetItem.isMaximized)
      return; // Prevent breaking maximized layout context

    if (!targetItem.isFocused) {
      for (var item in items) {
        if (item.id == targetId) {
          item.targetX = 0.0;
          item.targetY = 0.0;
          item.targetZ = perspectiveMax - 1;
          item.isFocused = true;
        } else {
          // PUSH BACK: Send background items deep out of the way
          item.targetZ = 200.0;

          double angle = unfocusedIdx * (2 * math.pi / 8) + 0.5;
          item.targetX = math.cos(angle) * (xSpread * 1.5);
          item.targetY = math.sin(angle) * (ySpread * 3.75);
          item.isFocused = false;
          unfocusedIdx++;
        }
      }
    }
  }

  orchestratorChannel.onmessage = ((MessageEvent event) {
    // Once this stage has been mounted and is then detached (layout
    // switch), go inert — otherwise stale listeners keep mutating widget
    // elements that a different layout has reparented.
    if (stageWasConnected && !viewport.isConnected) return;
    final Object? jsData = event.data;
    if (jsData == null) return;

    if (jsData is JSObject) {
      final dynamic dartedData = jsData.dartify();

      if (dartedData is Map) {
        final String action = dartedData['action']?.toString() ?? '';

        // 1. Handle incoming widget panel registration
        if (action == 'register-canvas-item' && dartedData['item'] != null) {
          final dynamic itemRaw = dartedData['item'];
          if (itemRaw is Map) {
            final String itemId = itemRaw['id']?.toString() ?? '';

            final String itemCategory =
                itemRaw['category']?.toString() ?? 'uncategorized';
            final String itemTitle = itemRaw['title']?.toString() ?? 'Widget';
            final String itemIcon = itemRaw['icon']?.toString() ?? 'ph ph-icon';

            final widgetRenderContainer = document
                .getElementById('widget-render-$itemId') as HTMLDivElement?;

            if (widgetRenderContainer != null) {
              TrellisLogger.info(
                  'Found DOM node for element id: widget-render-$itemId');

              // Honor the app's declared canvas size — the 3D physics uses
              // originalWidth/originalHeight for spacing, repulsion, and
              // projection scale. Declared sizes are used directly; only
              // widgets without them fall back to measuring the DOM.
              final declaredSize = widgetSizeOf(itemRaw);
              if (declaredSize.width != null) {
                widgetRenderContainer.style.width =
                    '${declaredSize.width}px';
              }
              if (declaredSize.height != null) {
                widgetRenderContainer.style.height =
                    '${declaredSize.height}px';
              }

              double origWidth = declaredSize.width ?? 600.0;
              double origHeight = declaredSize.height ?? 450.0;
              final bool needsMeasure =
                  declaredSize.width == null || declaredSize.height == null;

              widgetRenderContainer.style.position = 'absolute';
              widgetRenderContainer.style.left = '50%';
              widgetRenderContainer.style.top = '50%';
              widgetRenderContainer.style.transformOrigin = 'center center';
              widgetRenderContainer.style.backfaceVisibility = 'hidden';
              widgetRenderContainer.style.display = 'flex';
              widgetRenderContainer.style.flexDirection = 'column';
              // Opaque card background — widgets stay in document.body
              // (positioned in 3D space), so scoped CSS can't reach them
              // and the translucent content fill lets cards bleed through.
              widgetRenderContainer.style.background =
                  'var(--surface, #22262c)';

              final headerBar = document.createElement('div') as HTMLDivElement;
              headerBar.className = 'trellis-widget-header';
              headerBar.style.display = 'flex';
              headerBar.style.alignItems = 'center';
              headerBar.style.justifyContent = 'space-between';
              headerBar.style.padding = '8px 12px';
              headerBar.style.background = 'var(--color-surface)';
              headerBar.style.borderBottom = '1px solid var(--color-border)';
              headerBar.style.userSelect = 'none';
              headerBar.style.cursor = 'pointer';

              final leftSection =
                  document.createElement('div') as HTMLDivElement;
              leftSection.style.display = 'flex';
              leftSection.style.alignItems = 'center';
              leftSection.style.gap = '8px';

              final iconEl = document.createElement('span');
              iconEl.className = 'widget-header-icon';
              iconEl.appendChild(
                  document.createElement('i')..className = itemIcon);
              leftSection.appendChild(iconEl);

              final titleEl = document.createElement('span') as HTMLSpanElement;
              titleEl.className = 'widget-header-title';
              titleEl.style.fontWeight = '600';
              titleEl.innerText = itemTitle;
              leftSection.appendChild(titleEl);
              headerBar.appendChild(leftSection);

              final controlSection =
                  document.createElement('div') as HTMLDivElement;
              controlSection.style.display = 'flex';
              controlSection.style.alignItems = 'center';
              controlSection.style.gap = '6px';

              final maxButton =
                  document.createElement('button') as HTMLButtonElement;
              maxButton.id = 'max-btn-$itemId';
              maxButton.className = 'trellis-widget-control-btn maximize';
              maxButton.innerText = '🗖';
              maxButton.style.background = 'none';
              maxButton.style.border = 'none';
              maxButton.style.cursor = 'pointer';
              maxButton.style.padding = '2px 6px';

              controlSection.appendChild(maxButton);

              // Open button: widgets with a `target` route navigate to a
              // page or a nested cockpit scoped to a widget subset.
              final target = widgetTargetOf(itemRaw);
              if (target != null) {
                final openButton =
                    document.createElement('button') as HTMLButtonElement;
                openButton.className = 'trellis-widget-control-btn open';
                openButton.innerText = '↗';
                openButton.title = 'Open $itemTitle';
                openButton.style.background = 'none';
                openButton.style.border = 'none';
                openButton.style.cursor = 'pointer';
                openButton.style.padding = '2px 6px';
                openButton.addEventListener(
                    'click',
                    ((Event e) {
                      e.stopPropagation();
                      navigateToWidgetTarget(target);
                    }).toJS);
                controlSection.appendChild(openButton);
              }

              headerBar.appendChild(controlSection);

              widgetRenderContainer.insertBefore(
                  headerBar, widgetRenderContainer.firstChild);

              final newItem = Div3DItem(
                id: itemId,
                category: itemCategory,
                element: widgetRenderContainer,
              );

              newItem.originalWidth = origWidth;
              newItem.originalHeight = origHeight;

              // Widgets without declared dimensions still need real
              // measurements — but reading layout before the page's `load`
              // event forces synchronous layout and triggers a browser
              // warning, so defer until load when necessary.
              if (needsMeasure) {
                void measure() {
                  final rect =
                      widgetRenderContainer.getBoundingClientRect();
                  if (rect.width > 0) {
                    newItem.originalWidth = rect.width;
                  }
                  if (rect.height > 0) {
                    newItem.originalHeight = rect.height;
                  }
                }

                if (document.readyState == 'complete') {
                  measure();
                } else {
                  window.addEventListener(
                      'load',
                      ((Event _) => measure()).toJS,
                      AddEventListenerOptions(once: true));
                }
              }

              headerBar.addEventListener(
                  'click',
                  ((Event e) {
                    if (!newItem.isMaximized) {
                      executeFocusItem(itemId);
                      orchestratorChannel.postMessage(Map<Object, Object?>.from(
                          {'action': 'focus-item', 'id': itemId}).jsify());
                    }
                  }).toJS);

              // Maximize Button Specific Event
              maxButton.addEventListener(
                  'click',
                  ((Event e) {
                    e.stopPropagation(); // Stop parent header bar single-click timers
                    final bool targetState = !newItem.isMaximized;
                    toggleMaximizeItem(newItem, targetState);
                    orchestratorChannel.postMessage(Map<Object, Object?>.from({
                      'action': 'maximize-item',
                      'id': itemId,
                      'maximize': targetState
                    }).jsify());
                  }).toJS);

              newItem.x = (random.nextDouble() - 0.5) * xSpread;
              newItem.y = (random.nextDouble() - 0.5) * ySpread;
              newItem.z = (random.nextDouble() * (perspectiveMax * .9));

              newItem.targetX = newItem.x;
              newItem.targetY = newItem.y;
              newItem.targetZ = newItem.z;

              items.add(newItem);
            } else {
              TrellisLogger.error(
                  'Missing registered widget element id: widget-render-$itemId');
            }
          }
        }

        // 2. Handle category focus shifts safely
        if (action == 'focus' && dartedData['category'] != null) {
          final String targetCat = dartedData['category'].toString();

          List<Div3DItem> focusedItems = items
              .where((item) => !item.isMaximized && item.category == targetCat)
              .toList();
          int focusedCount = focusedItems.length;

          // 1. Calculate structural columns and rows
          int columns = math.max(1, math.sqrt(focusedCount).ceil());
          int actualRows = (focusedCount / columns).ceil();

          // 2. DYNAMIC Z DEPTH & SCALE:
          // If we have 1 row, bring them right up front.
          // If we have 2+ rows, push the entire grid backward so it fits cleanly on screen!
          double zDepthFactor = 0.8;
          if (actualRows > 1) {
            zDepthFactor =
                0.45; // Pushes multi-row grids deeper back into the 3D frustum
          } else if (columns > 2) {
            zDepthFactor =
                0.65; // Slightly back if it's just a really wide single row
          }

          // Base spacing matching their actual physical aspect ratios
          double itemW = focusedItems.isNotEmpty
              ? focusedItems.first.originalWidth
              : 600.0;
          double itemH = focusedItems.isNotEmpty
              ? focusedItems.first.originalHeight
              : 450.0;

          // Base spacing: item dimension + a healthy pixel gap
          double baseSpacingX = itemW + 100.0;
          double baseSpacingY = itemH + 40.0;

          // Scale spacing dynamically based on how far back they are pushed
          double gridSpacingX = baseSpacingX * zDepthFactor + 160;
          double gridSpacingY = baseSpacingY * zDepthFactor + 60;

          int focusedIdx = 0;
          int unfocusedIdx = 0;

          for (var item in items) {
            if (item.isMaximized) continue;
            item.isFocused = false;

            if (item.category == targetCat) {
              item.isFocused = false;

              // Calculate grid positions (centered around 0,0)
              int row = focusedIdx ~/ columns;
              int col = focusedIdx % columns;

              double totalGridWidth = (columns - 1) * gridSpacingX;
              double totalGridHeight = (actualRows - 1) * gridSpacingY;

              item.targetX = (col * gridSpacingX) - (totalGridWidth / 2);
              item.targetY = (row * gridSpacingY) - (totalGridHeight / 2);

              // STAGGER DEPTH: Base front position
              double frontZ = (perspectiveMax - 500.0) * zDepthFactor;

              // Push subsequent items/rows slightly back in 3D space (e.g., 150px per row/index)
              // This gives them clear depth layers so they don't fight on a flat plane
              double depthStagger = (row * 150.0) + (col * 50.0);

              item.targetZ = frontZ - depthStagger;

              focusedIdx++;
            } else {
              // PUSH BACK: Send background items deep out of the way
              item.targetZ = 200.0;

              double angle = unfocusedIdx * (2 * math.pi / 8) + 0.5;
              item.targetX = math.cos(angle) * (xSpread * 1.5);
              item.targetY = math.sin(angle) * (ySpread * 3.75);

              unfocusedIdx++;
            }
          }
        }

        // 3. Handle direct widget focus transitions safely
        if (action == 'focus-item' && dartedData['id'] != null) {
          final String targetId = dartedData['id'].toString();
          int unfocusedIdx = 0;

          for (var item in items) {
            if (item.isMaximized) continue;
            if (item.id == targetId) {
              item.targetX = 0.0;
              item.targetY = 0.0;
              item.targetZ = perspectiveMax - 1;
              item.isFocused = true;
            } else {
              item.targetZ = 200.0; // Deep background

              // Scatter them widely along the periphery so they don't block the grid
              double angle = unfocusedIdx * (2 * math.pi / 8) + 0.5;
              item.targetX = math.cos(angle) * (xSpread * 1.5);
              item.targetY = math.sin(angle) * (ySpread * 3.75);

              item.isFocused = false;
              unfocusedIdx++;
            }
          }
        }

        // 4. Handle remote item maximization state changes
        if (action == 'maximize-item' && dartedData['id'] != null) {
          final String targetId = dartedData['id'].toString();
          final bool shouldMaximize = dartedData['maximize'] == true;
          final targetItem = items.firstWhere((item) => item.id == targetId);
          toggleMaximizeItem(targetItem, shouldMaximize);
        }

        // 5. Responsive layout-mode switch (from LayoutModeService).
        // On mobile we suspend the 3D loop and strip inline transforms so the
        // .layout-mobile CSS can lay the widget cards out in a flat stack.
        if (action == 'layout-mode' && dartedData['mode'] != null) {
          final bool goingMobile = dartedData['mode'].toString() == 'mobile';
          isMobileLayout = goingMobile;

          if (goingMobile) {
            for (var item in items) {
              // Clear the 3D positioning so CSS flow layout applies.
              item.element.style.position = 'relative';
              item.element.style.left = '';
              item.element.style.top = '';
              item.element.style.width = '';
              item.element.style.height = '';
              item.element.style.transform = '';
              item.element.style.zIndex = '';
            }
          }
        }
      }
    }
  }).toJS;

  // High-performance projection render loop
  void animate(double time) {
    final bool connected = viewport.isConnected;
    if (connected) {
      stageWasConnected = true;
    } else if (stageWasConnected) {
      // The stage was mounted and is now detached — stop the loop so it
      // stops writing 3D transforms onto widgets another layout owns.
      return;
    } else {
      // Rendered but not yet attached to the document — keep waiting.
      window.requestAnimationFrame(animate.toJS);
      return;
    }

    // On mobile the widgets are laid out flat by CSS; skip all 3D physics and
    // transforms but keep the RAF alive so desktop resumes seamlessly.
    if (isMobileLayout) {
      window.requestAnimationFrame(animate.toJS);
      return;
    }

    int len = items.length;

    // 1. Calculate Repulsion Forces (AABB Rectangular box approach)
    for (int i = 0; i < len; i++) {
      var itemA = items[i];
      if (itemA.isMaximized) continue;

      for (int j = i + 1; j < len; j++) {
        var itemB = items[j];
        if (itemB.isMaximized) continue;

        double dx = itemB.x - itemA.x;
        double dy = itemB.y - itemA.y;
        double dz = itemB.z - itemA.z;

        // Account for 3D scale reduction in depth
        double scaleA =
            ((itemA.z / perspectiveMax) * scaleMax) + (1 - scaleMax);
        double scaleB =
            ((itemB.z / perspectiveMax) * scaleMax) + (1 - scaleMax);

        // Get actual scaled half-widths and half-heights
        double halfW_A = (itemA.originalWidth * scaleA) / 2.0;
        double halfH_A = (itemA.originalHeight * scaleA) / 2.0;
        double halfW_B = (itemB.originalWidth * scaleB) / 2.0;
        double halfH_B = (itemB.originalHeight * scaleB) / 2.0;

        // Calculate minimum distance required to clear boundaries (plus 20px padding)
        double minClearX = halfW_A + halfW_B + 20.0;
        double minClearY = halfH_A + halfH_B + 20.0;
        double minClearZ = 300.0; // Depth padding layer

        // Check if rectangles overlap on X, Y, and Z planes
        double overlapX = minClearX - dx.abs();
        double overlapY = minClearY - dy.abs();
        double overlapZ = minClearZ - dz.abs();

        if (overlapX > 0 && overlapY > 0 && overlapZ > 0) {
          // If they overlap on all three axes, push them away along the shallowest intersection axis
          // This keeps physics stable and prevents strange circular drifting
          double repulsionStrength = 0.05;

          if (overlapZ < overlapX && overlapZ < overlapY) {
            double sign = dz == 0 ? 1.0 : dz.sign;
            itemA.vz -= sign * overlapZ * repulsionStrength * 2.0;
            itemB.vz += sign * overlapZ * repulsionStrength * 2.0;
          } else if (overlapX < overlapY) {
            double sign = dx == 0 ? 1.0 : dx.sign;
            itemA.vx -= sign * overlapX * repulsionStrength;
            itemB.vx += sign * overlapX * repulsionStrength;
          } else {
            double sign = dy == 0 ? 1.0 : dy.sign;
            itemA.vy -= sign * overlapY * repulsionStrength * 0.3;
            itemB.vy += sign * overlapY * repulsionStrength * 0.3;
          }
        }
      }
    }

    // 2. Existing movement and rendering logic
    for (var item in items) {
      // Standard spring towards target
      item.vx += (item.targetX - item.x) * 0.1;
      item.vy += (item.targetY - item.y) * 0.1;
      item.vz += (item.targetZ - item.z) * 0.1;

      // Friction
      item.vx *= 0.75;
      item.vy *= 0.75;
      item.vz *= 0.75;

      if (!item.vx.isNaN && !item.vx.isInfinite) item.x += item.vx;
      if (!item.vy.isNaN && !item.vy.isInfinite) item.y += item.vy;
      if (!item.vz.isNaN && !item.vz.isInfinite) item.z += item.vz;

      // Clamp Z so items don't fly past your camera or out of bounds
      if (item.z < 0) item.z = 0;
      if (item.z > perspectiveMax - 1) item.z = perspectiveMax - 1;

      if (item.isMaximized) {
        item.element.style.zIndex = '99999';
        item.element.style.position = 'fixed';
        item.element.style.left = '0px';
        item.element.style.top = '0px';
        item.element.style.width = '100%';
        item.element.style.height = '100%';
        item.element.style.transform = 'none';
      } else {
        item.element.style.position = 'absolute';
        item.element.style.left = '50%';
        item.element.style.top = '50%';
        item.element.style.width = '${item.originalWidth}px';
        item.element.style.height = '${item.originalHeight}px';

        int zIndexValue = (item.z + 2000).round();
        item.element.style.zIndex = zIndexValue.toString();

        double screenX = item.x;
        double screenY = item.y;
        double scale = ((item.z / perspectiveMax) * scaleMax) + (1 - scaleMax);

        item.element.style.transform =
            'translate(-50%, -50%) translate3d(${screenX}px, ${screenY}px, ${item.z}px) scale(${scale})';
      }
    }

    window.requestAnimationFrame(animate.toJS);
  }

  window.requestAnimationFrame(animate.toJS);

  return viewport;
}
