library trellis_shared.presentation.sections.div2d;

import 'dart:js_interop';
import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/logger.dart';
import '../widget_navigation.dart';

/// A dashboard widget mounted inside a [renderDiv2DSection] grid.
///
/// Unlike [Div3DItem], 2D items have no physics — layout is handled entirely
/// by CSS grid/flex. The item only tracks identity, category, and element
/// so category/item focus messages can show, hide, or dim widgets.
class Div2DItem {
  final String id;
  final String category;
  final HTMLDivElement element;

  Div2DItem({required this.id, required this.category, required this.element});
}

/// Render a 2D dashboard section.
///
/// Widgets self-register by broadcasting `register-canvas-item` messages on
/// the `trellis:canvas_orchestration` channel (see the dashboard app's widget
/// loader). This renderer groups widgets into per-category CSS grids inside
/// the viewport and decorates each with a header bar (icon, title).
///
/// Supported channel actions:
/// - `register-canvas-item` — mount a widget into its category grid
/// - `focus` (category) — show only that category's widgets (`all` clears)
/// - `focus-item` (id) — highlight one widget, dim the rest (toggle)
Element renderDiv2DSection(Section section, DesignTokens? designTokens) {
  final viewport = document.createElement('div') as HTMLDivElement;
  viewport.className = 'div2d-viewport';
  viewport.id = section.id;

  final List<Div2DItem> items = [];
  final Map<String, HTMLDivElement> categoryBlocks = {};
  final Map<String, String> categoryTitles = {};
  String? focusedCategory;
  String? focusedItemId;
  // Set once mounted; lets the handler distinguish "not attached yet"
  // (still accept registrations) from "detached by a layout switch"
  // (go inert so we don't mutate widgets owned by another layout).
  bool viewportWasConnected = false;
  final orchestratorChannel = BroadcastChannel('trellis:canvas_orchestration');

  HTMLDivElement categoryBlockFor(String category, String title) {
    final existing = categoryBlocks[category];
    if (existing != null) return existing;

    final block = document.createElement('div') as HTMLDivElement;
    block.className = 'div2d-category';
    block.dataset['category'] = category;

    final heading = document.createElement('div') as HTMLDivElement;
    heading.className = 'div2d-category-title';
    heading.textContent = title;
    block.appendChild(heading);

    final grid = document.createElement('div') as HTMLDivElement;
    grid.className = 'div2d-category-grid';
    block.appendChild(grid);

    viewport.appendChild(block);
    categoryBlocks[category] = block;
    return block;
  }

  /// Show only the focused category's block; `all`/null shows everything.
  void applyCategoryFocus() {
    for (final entry in categoryBlocks.entries) {
      final bool visible = focusedCategory == null ||
          focusedCategory == 'all' ||
          entry.key == focusedCategory;
      entry.value.classList.toggle('div2d-category--hidden', !visible);
    }
  }

  /// Dim every widget except the focused one.
  void applyItemFocus() {
    for (final item in items) {
      final bool active =
          focusedItemId == null || item.id == focusedItemId;
      item.element.classList.toggle('div2d-item--dimmed', !active);
    }
  }

  void focusItem(String itemId) {
    if (focusedItemId == itemId) {
      focusedItemId = null;
    } else {
      focusedItemId = itemId;
      final target = items.where((i) => i.id == itemId).firstOrNull;
      target?.element.scrollIntoView();
    }
    applyItemFocus();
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

      // 0. Category metadata for group headings
      if (action == 'sync-categories' && dartedData['categories'] is List) {
        for (final c in dartedData['categories'] as List) {
          if (c is Map && c['id'] != null) {
            categoryTitles[c['id'].toString()] =
                c['title']?.toString() ?? c['id'].toString();
          }
        }
      }

      // 1. Register and mount a widget into its category grid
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

        // Header bar: icon + title
        final headerBar = document.createElement('div') as HTMLDivElement;
        headerBar.className = 'trellis-widget-header div2d-widget-header';

        final iconEl = document.createElement('i') as HTMLElement;
        iconEl.className = 'widget-header-icon $itemIcon';
        headerBar.appendChild(iconEl);

        final titleEl = document.createElement('span') as HTMLSpanElement;
        titleEl.className = 'widget-header-title';
        titleEl.innerText = itemTitle;
        headerBar.appendChild(titleEl);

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

        // Mount into the widget's category grid
        final categoryTitle = categoryTitles[itemCategory] ??
            itemCategory
                .replaceAll(RegExp(r'[-_]'), ' ')
                .split(' ')
                .map((w) => w.isEmpty
                    ? w
                    : w[0].toUpperCase() + w.substring(1))
                .join(' ');
        final grid = categoryBlockFor(itemCategory, categoryTitle)
            .lastElementChild as HTMLDivElement;
        grid.appendChild(widgetRenderContainer);

        final newItem = Div2DItem(
          id: itemId,
          category: itemCategory,
          element: widgetRenderContainer,
        );
        items.add(newItem);
        applyCategoryFocus();
        applyItemFocus();

        // Clicking the header focuses the widget
        headerBar.addEventListener(
            'click',
            ((Event e) {
              orchestratorChannel.postMessage(Map<Object, Object?>.from(
                  {'action': 'focus-item', 'id': itemId}).jsify());
            }).toJS);
      }

      // 2. Category focus: show only that category's widgets
      if (action == 'focus' && dartedData.containsKey('category')) {
        final dynamic cat = dartedData['category'];
        focusedCategory = cat?.toString();
        focusedItemId = null;
        applyCategoryFocus();
        applyItemFocus();
      }

      // 3. Widget focus: highlight one widget, dim the rest
      if (action == 'focus-item' && dartedData['id'] != null) {
        focusItem(dartedData['id'].toString());
      }
    }
  }).toJS;

  return viewport;
}
