library tendrilmesh_shared.presentation.sections.cockpit;

import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart';
import '../../application/services/service_locator.dart';
import '../../application/services/widget_visibility_service.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import '../../widgets/widget_lifecycle.dart';
import '../opa/overview_rep.dart';
import '../widget_navigation.dart';
import '../dom.dart';

/// A dashboard widget mounted inside a [renderCockpitSection] grid.
///
/// Cockpit items have no physics — layout is handled by CSS grid. X.6
/// tile-first redesign: the grid shows small representative tiles (OPA
/// overview reps when the app declares an `overview` spec, an icon tile
/// otherwise); the full widget element lives in [stage], a fixed overlay
/// opened on tile click. The item tracks identity, category, and open
/// state so category-focus and item-focus messages can restyle the grid.
class CockpitItem {
  final String id;
  final String category;
  final HTMLDivElement element;
  final HTMLDivElement stage;
  final List<HTMLElement> tiles = [];

  bool isMaximized = false;

  CockpitItem({
    required this.id,
    required this.category,
    required this.element,
    required this.stage,
  });
}

/// Render a cockpit dashboard section.
///
/// Widgets self-register by broadcasting `register-canvas-item` messages on
/// the `tendrilmesh:canvas_orchestration` channel (see the dashboard app's widget
/// loader). This renderer mounts a small tile per app into a flat CSS grid;
/// clicking a tile opens the app's full widget in a stage overlay. Apps
/// with an `overview` spec in the site config get live OPA overview rep
/// cards as their tiles (fetched once, then polled); the rest get an icon
/// tile. Category focus dims non-matching tiles.
///
/// Supported channel actions:
/// - `register-canvas-item` — mount a widget tile into the grid
/// - `focus` (category) — highlight one category, dim the rest (`all` clears)
/// - `focus-item` (id) — open one widget's stage overlay
/// - `maximize-item` (id, maximize) — toggle a widget's stage overlay
Element renderCockpitSection(Section section, DesignTokens? designTokens) {
  final viewport = document.createElement('div') as HTMLDivElement;
  viewport.className = 'cockpit-viewport';
  viewport.id = section.id;

  final List<CockpitItem> items = [];
  String? focusedCategory;
  // Set once mounted; lets the handler distinguish "not attached yet"
  // (still accept registrations) from "detached by a layout switch"
  // (go inert so we don't mutate widgets owned by another layout).
  bool viewportWasConnected = false;
  final orchestratorChannel = BroadcastChannel('tendrilmesh:canvas_orchestration');

  /// Live overview reps backing the tiles — rep → its tile element, so a
  /// poll can patch each card in place without touching the DOM structure.
  final Map<OpaOverviewRep, HTMLElement> repTiles = {};

  /// Dim every tile that doesn't match the focused category.
  void applyFocus() {
    for (final item in items) {
      if (item.isMaximized) continue;
      final bool active = focusedCategory == null ||
          focusedCategory == 'all' ||
          item.category == focusedCategory;
      for (final tile in item.tiles) {
        tile.classList.toggle('cockpit-item--dimmed', !active);
        tile.classList.toggle('cockpit-item--active', active);
      }
    }
  }

  /// Open or close an item's stage overlay. Only one stage is open at a
  /// time — opening one closes the rest.
  void setItemOpen(CockpitItem target, bool shouldOpen) {
    for (final item in items) {
      final btn =
          document.getElementById('max-btn-${item.id}') as HTMLButtonElement?;
      if (item.id == target.id) {
        item.isMaximized = shouldOpen;
        item.stage.classList.toggle('cockpit-stage--open', shouldOpen);
        if (btn != null) {
          btn.innerText = shouldOpen ? '🗕' : '🗖';
          btn.title = shouldOpen ? 'Close' : 'Open';
        }
      } else if (shouldOpen && item.isMaximized) {
        item.isMaximized = false;
        item.stage.classList.remove('cockpit-stage--open');
        if (btn != null) {
          btn.innerText = '🗖';
          btn.title = 'Open';
        }
      }
    }
    applyFocus();
  }

  void maximizeItem(String itemId) {
    final target = items.where((i) => i.id == itemId).firstOrNull;
    if (target == null || target.isMaximized) return;
    setItemOpen(target, true);
  }

  /// Parse an app's `overview` spec into cockpit tile reps, honoring the
  /// per-user rep-visibility toggles from the OPA customize picker.
  List<OpaOverviewRep> repsFor(
      String appId, String title, String icon, dynamic spec) {
    if (spec == null) return const [];
    List<OpaOverviewRep> parsed;
    try {
      parsed = OpaOverviewRep.parse(appId, title, icon, spec);
    } catch (e) {
      TendrilMeshLogger.debug('Cockpit rep parse failed for $appId: $e');
      return const [];
    }
    WidgetVisibilityService? vis;
    try {
      vis = locator.get<WidgetVisibilityService>();
    } catch (_) {}
    final out = <OpaOverviewRep>[];
    for (var i = 0; i < parsed.length; i++) {
      parsed[i].slot = i;
      if (vis != null && vis.isRepHidden(parsed[i].repId)) continue;
      out.add(parsed[i]);
    }
    return out;
  }

  /// Plain icon tile for apps without an `overview` spec.
  HTMLElement plainTile(CockpitItem item, String title, String icon) {
    final tile = document.createElement('div') as HTMLDivElement;
    tile.className = 'cockpit-tile cockpit-tile--plain';

    final head = document.createElement('div') as HTMLDivElement;
    head.className = 'cockpit-tile-head';
    final iconEl = document.createElement('i') as HTMLElement;
    iconEl.className = 'widget-header-icon $icon';
    head.appendChild(iconEl);
    final titleEl = document.createElement('span') as HTMLSpanElement;
    titleEl.className = 'cockpit-tile-title';
    titleEl.textContent = title;
    head.appendChild(titleEl);
    tile.appendChild(head);

    final hint = document.createElement('div') as HTMLDivElement;
    hint.className = 'cockpit-tile-hint';
    hint.textContent = 'Open →';
    tile.appendChild(hint);
    return tile;
  }

  /// Fetch every live rep and patch its tile in place — render-on-change:
  /// unchanged polls produce zero DOM writes (rep.updateDom diffs).
  Future<void> refreshReps() async {
    if (repTiles.isEmpty) return;
    try {
      final api = locator.get<ApiClient>();
      await Future.wait(repTiles.keys.map((r) => r.fetch(api)));
      repTiles.forEach((rep, tile) {
        if (tile.isConnected) rep.updateDom(tile);
      });
    } catch (e) {
      TendrilMeshLogger.debug('Cockpit rep refresh failed: $e');
    }
  }

  void openItem(CockpitItem item) {
    setItemOpen(item, true);
    orchestratorChannel.postMessage(Map<Object, Object?>.from(
        {'action': 'focus-item', 'id': item.id}).jsify());
  }

  orchestratorChannel.onmessage = ((MessageEvent event) {
    // Once this viewport is detached (layout switch), go inert — otherwise
    // stale listeners keep mutating widget elements mounted elsewhere.
    if (viewport.isConnected) {
      viewportWasConnected = true;
    } else if (viewportWasConnected) {
      return;
    }
    final JSAny? jsData = event.data;
    if (jsData == null) return;

    final data = messageDataMap(jsData);
    if (data != null) {
      final String action = data['action']?.toString() ?? '';

      // 1. Register and mount a widget into the grid
      if (action == 'register-canvas-item' && data['item'] != null) {
        final dynamic itemRaw = data['item'];
        if (itemRaw is! Map) return;
        final String itemId = itemRaw['id']?.toString() ?? '';
        if (itemId.isEmpty) return;

        // Avoid double-mounting if the message is re-broadcast
        if (items.any((i) => i.id == itemId)) return;

        final String itemCategory =
            itemRaw['category']?.toString() ?? 'uncategorized';
        final String itemTitle = itemRaw['title']?.toString() ?? 'Widget';
        final String itemIcon = itemRaw['icon']?.toString() ?? 'ph ph-icon';

        final widgetRenderContainer =
            document.getElementById('widget-render-$itemId') as HTMLDivElement?;
        if (widgetRenderContainer == null) {
          TendrilMeshLogger.error(
              'Missing registered widget element id: widget-render-$itemId');
          return;
        }

        // Clear inline styles / headers / state classes left by a previous
        // layout (3D transforms, maximize overlays, stale span classes).
        resetWidgetForGridMount(widgetRenderContainer);

        // X.6 tile-first: the widget element lives in a stage overlay,
        // opened on tile click — the grid only shows small tiles.
        final stage = document.createElement('div') as HTMLDivElement;
        stage.className = 'cockpit-stage';
        stage.appendChild(widgetRenderContainer);
        viewport.appendChild(stage);

        // Honor the app's declared canvas width — wide widgets span
        // multiple grid columns instead of being crushed to 500px.
        final spanClass = widgetSizeOf(itemRaw).spanClass;
        if (spanClass.isNotEmpty) {
          widgetRenderContainer.classList.add(spanClass);
        }

        // Per-widget height cap (falls back to the CSS default).
        final declaredHeight = widgetSizeOf(itemRaw).height;
        if (declaredHeight != null) {
          widgetRenderContainer.style
              .setProperty('--widget-content-max', '${declaredHeight}px');
        }

        // Header bar: icon + title on the left, maximize control on the right
        final headerBar = document.createElement('div') as HTMLDivElement;
        headerBar.className = 'tendrilmesh-widget-header cockpit-widget-header';

        final leftSection = document.createElement('div') as HTMLDivElement;
        leftSection.className = 'cockpit-widget-header-left';

        final iconEl = document.createElement('i') as HTMLElement;
        iconEl.className = 'widget-header-icon $itemIcon';
        leftSection.appendChild(iconEl);

        final titleEl = document.createElement('span') as HTMLSpanElement;
        titleEl.className = 'widget-header-title';
        titleEl.innerText = itemTitle;
        leftSection.appendChild(titleEl);
        headerBar.appendChild(leftSection);

        final maxButton =
            document.createElement('button') as HTMLButtonElement;
        maxButton.id = 'max-btn-$itemId';
        maxButton.className = 'tendrilmesh-widget-control-btn maximize';
        maxButton.innerText = '🗖';
        maxButton.title = 'Maximize';
        headerBar.appendChild(maxButton);

        // Open button: widgets with a `target` route navigate to a page or
        // a nested cockpit scoped to a widget subset.
        final target = widgetTargetOf(itemRaw);
        if (target != null) {
          final openButton =
              document.createElement('button') as HTMLButtonElement;
          openButton.className = 'tendrilmesh-widget-control-btn open';
          openButton.innerText = '↗';
          openButton.title = 'Open $itemTitle';
          openButton.addEventListener(
              'click',
              ((Event e) {
                e.stopPropagation();
                navigateToWidgetTarget(target);
              }).toJS);
          headerBar.appendChild(openButton);
        }

        widgetRenderContainer.insertBefore(
            headerBar, widgetRenderContainer.firstChild);

        final newItem = CockpitItem(
          id: itemId,
          category: itemCategory,
          element: widgetRenderContainer,
          stage: stage,
        );
        items.add(newItem);

        // Tiles: one per visible overview rep, or a plain icon tile.
        final reps = repsFor(itemId, itemTitle, itemIcon, itemRaw['overview']);
        if (reps.isEmpty) {
          final tile = plainTile(newItem, itemTitle, itemIcon);
          tile.addEventListener('click',
              ((Event e) => openItem(newItem)).toJS);
          viewport.appendChild(tile);
          newItem.tiles.add(tile);
        } else {
          for (final rep in reps) {
            final tile = document.createElement('div') as HTMLDivElement;
            tile.className = 'cockpit-tile';
            tile.innerHTML = rep.renderCard().toJS;
            tile.addEventListener('click',
                ((Event e) => openItem(newItem)).toJS);
            viewport.appendChild(tile);
            newItem.tiles.add(tile);
            repTiles[rep] = tile;
          }
        }
        applyFocus();
        unawaited(refreshReps());

        // Clicking the header focuses the widget (same UX as the 3D stage)
        headerBar.addEventListener(
            'click',
            ((Event e) {
              if (!newItem.isMaximized) {
                orchestratorChannel.postMessage(Map<Object, Object?>.from(
                    {'action': 'focus-item', 'id': itemId}).jsify());
              }
            }).toJS);

        maxButton.addEventListener(
            'click',
            ((Event e) {
              e.stopPropagation();
              setItemOpen(newItem, !newItem.isMaximized);
              orchestratorChannel.postMessage(Map<Object, Object?>.from({
                'action': 'maximize-item',
                'id': itemId,
                'maximize': newItem.isMaximized
              }).jsify());
            }).toJS);
      }

      // 2. Category focus: highlight matching widgets, dim the rest
      if (action == 'focus' && data.containsKey('category')) {
        final dynamic cat = data['category'];
        focusedCategory = cat?.toString();
        applyFocus();
      }

      // 3. Direct widget focus → maximize overlay
      if (action == 'focus-item' && data['id'] != null) {
        maximizeItem(data['id'].toString());
      }

      // 4. Remote maximize state changes (echo from another control surface)
      if (action == 'maximize-item' && data['id'] != null) {
        final String targetId = data['id'].toString();
        final bool shouldMaximize = data['maximize'] == true;
        final target = items.where((i) => i.id == targetId).firstOrNull;
        if (target != null) {
          setItemOpen(target, shouldMaximize);
        }
      }
    }
  }).toJS;

  // Poll live rep tiles; liveUpdateWidget (empty prefix set = any
  // mutation) refreshes them instantly while the socket is up. Both are
  // cleaned up when the viewport is removed on a layout switch.
  autoRefreshWidget(
    viewport,
    'cockpit-reps',
    const Duration(seconds: 60),
    refreshReps,
    livePrefixes: const <String>{},
  );

  return viewport;
}
