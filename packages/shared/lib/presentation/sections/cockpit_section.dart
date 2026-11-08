library trellis_shared.presentation.sections.cockpit;

import 'dart:js_interop';
import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/logger.dart';
import '../widget_navigation.dart';

/// A dashboard widget mounted inside a [renderCockpitSection] grid.
///
/// Cockpit items have no physics — layout is handled by CSS grid. The item
/// tracks identity, category, and maximize state so category-focus and
/// item-focus messages can restyle the grid and overlay widgets.
class CockpitItem {
  final String id;
  final String category;
  final HTMLDivElement element;

  bool isMaximized = false;

  CockpitItem({required this.id, required this.category, required this.element});
}

/// Render a cockpit dashboard section.
///
/// Widgets self-register by broadcasting `register-canvas-item` messages on
/// the `trellis:canvas_orchestration` channel (see the dashboard app's widget
/// loader). This renderer mounts each `widget-render-{id}` element into a
/// flat CSS grid and decorates it with a header bar (icon, title, maximize
/// button). Clicking a header or using the control bar maximizes a widget
/// as a fixed overlay; category focus dims non-matching widgets.
///
/// Supported channel actions:
/// - `register-canvas-item` — mount a widget into the grid
/// - `focus` (category) — highlight one category, dim the rest (`all` clears)
/// - `focus-item` (id) — maximize one widget as an overlay (toggle)
/// - `maximize-item` (id, maximize) — toggle a widget's overlay state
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
  final orchestratorChannel = BroadcastChannel('trellis:canvas_orchestration');

  /// Dim every widget that doesn't match the focused category.
  void applyFocus() {
    for (final item in items) {
      if (item.isMaximized) continue;
      final bool active = focusedCategory == null ||
          focusedCategory == 'all' ||
          item.category == focusedCategory;
      item.element.classList.toggle('cockpit-item--dimmed', !active);
      item.element.classList.toggle('cockpit-item--active', active);
    }
  }

  /// Maximize or restore a single item as a fixed overlay.
  void toggleMaximizeItem(CockpitItem target, bool shouldMaximize) {
    for (final item in items) {
      final btn =
          document.getElementById('max-btn-${item.id}') as HTMLButtonElement?;
      if (item.id == target.id) {
        item.isMaximized = shouldMaximize;
        if (btn != null) {
          btn.innerText = shouldMaximize ? '🗗' : '🗖';
        }
      } else if (shouldMaximize) {
        item.isMaximized = false;
        if (btn != null) {
          btn.innerText = '🗖';
        }
      }

      if (item.isMaximized) {
        item.element.classList.add('cockpit-item--maximized');
        item.element.style.position = 'fixed';
        item.element.style.inset = '0';
        item.element.style.width = '100%';
        item.element.style.height = '100%';
        item.element.style.zIndex = '99999';
        item.element.classList.remove('cockpit-item--dimmed');
      } else {
        item.element.classList.remove('cockpit-item--maximized');
        item.element.style.position = '';
        item.element.style.inset = '';
        item.element.style.width = '';
        item.element.style.height = '';
        item.element.style.zIndex = '';
        applyFocus();
      }
    }
  }

  void maximizeItem(String itemId) {
    final target = items.where((i) => i.id == itemId).firstOrNull;
    if (target == null || target.isMaximized) return;
    toggleMaximizeItem(target, true);
  }

  orchestratorChannel.onmessage = ((MessageEvent event) {
    // Once this viewport is detached (layout switch), go inert — otherwise
    // stale listeners keep mutating widget elements mounted elsewhere.
    if (viewport.isConnected) {
      viewportWasConnected = true;
    } else if (viewportWasConnected) {
      return;
    }
    final Object? jsData = event.data;
    if (jsData == null) return;

    if (jsData is JSObject) {
      final dynamic dartedData = jsData.dartify();
      if (dartedData is! Map) return;

      final String action = dartedData['action']?.toString() ?? '';

      // 1. Register and mount a widget into the grid
      if (action == 'register-canvas-item' && dartedData['item'] != null) {
        final dynamic itemRaw = dartedData['item'];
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
          TrellisLogger.error(
              'Missing registered widget element id: widget-render-$itemId');
          return;
        }

        // Clear inline styles / headers / state classes left by a previous
        // layout (3D transforms, maximize overlays, stale span classes).
        resetWidgetForGridMount(widgetRenderContainer);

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
        headerBar.className = 'trellis-widget-header cockpit-widget-header';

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
        maxButton.className = 'trellis-widget-control-btn maximize';
        maxButton.innerText = '🗖';
        maxButton.title = 'Maximize';
        headerBar.appendChild(maxButton);

        // Open button: widgets with a `target` route navigate to a page or
        // a nested cockpit scoped to a widget subset.
        final target = widgetTargetOf(itemRaw);
        if (target != null) {
          final openButton =
              document.createElement('button') as HTMLButtonElement;
          openButton.className = 'trellis-widget-control-btn open';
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

        // Move the widget element from document.body into the grid
        viewport.appendChild(widgetRenderContainer);

        final newItem = CockpitItem(
          id: itemId,
          category: itemCategory,
          element: widgetRenderContainer,
        );
        items.add(newItem);
        applyFocus();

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
              final bool targetState = !newItem.isMaximized;
              toggleMaximizeItem(newItem, targetState);
              orchestratorChannel.postMessage(Map<Object, Object?>.from({
                'action': 'maximize-item',
                'id': itemId,
                'maximize': targetState
              }).jsify());
            }).toJS);
      }

      // 2. Category focus: highlight matching widgets, dim the rest
      if (action == 'focus' && dartedData.containsKey('category')) {
        final dynamic cat = dartedData['category'];
        focusedCategory = cat?.toString();
        applyFocus();
      }

      // 3. Direct widget focus → maximize overlay
      if (action == 'focus-item' && dartedData['id'] != null) {
        maximizeItem(dartedData['id'].toString());
      }

      // 4. Remote maximize state changes (echo from another control surface)
      if (action == 'maximize-item' && dartedData['id'] != null) {
        final String targetId = dartedData['id'].toString();
        final bool shouldMaximize = dartedData['maximize'] == true;
        final target = items.where((i) => i.id == targetId).firstOrNull;
        if (target != null) {
          toggleMaximizeItem(target, shouldMaximize);
        }
      }
    }
  }).toJS;

  return viewport;
}
