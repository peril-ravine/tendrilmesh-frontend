library trellis_shared.presentation.widget_navigation;

import 'package:web/web.dart';

/// Resolve a widget's navigation target from its canvas item payload.
///
/// Targets can be declared at the app entry's top level (`target`), inside
/// `content.target`, or inside `config.target` — the first non-empty string
/// wins. A target is a site route (e.g. `/blog/post-slug` or a nested
/// cockpit page like `/dashboard/content`).
String? widgetTargetOf(Map<dynamic, dynamic> itemRaw) {
  for (final candidate in [
    itemRaw['target'],
    itemRaw['content'] is Map ? (itemRaw['content'] as Map)['target'] : null,
    itemRaw['config'] is Map ? (itemRaw['config'] as Map)['target'] : null,
  ]) {
    final value = candidate?.toString();
    if (value != null && value.isNotEmpty) {
      return value;
    }
  }
  return null;
}

/// Navigate the browser to [target].
void navigateToWidgetTarget(String target) {
  window.location.href = target;
}

/// Reset a widget card element for mounting into a grid layout.
///
/// Clears inline styles and removes header bars / state classes left behind
/// by a previous layout (3D physics transforms, cockpit/3D maximize overlays,
/// stale span/dim classes). Layout-injected headers are direct children with
/// the `trellis-widget-header` class — widget-owned headers live inside
/// `.trellis-widget-content` and are untouched.
void resetWidgetForGridMount(HTMLDivElement element) {
  final staleHeaders =
      element.querySelectorAll(':scope > .trellis-widget-header');
  for (var i = staleHeaders.length - 1; i >= 0; i--) {
    (staleHeaders.item(i) as Element?)?.remove();
  }

  const styleProps = [
    'position',
    'left',
    'top',
    'right',
    'bottom',
    'inset',
    'transform',
    'transform-origin',
    'z-index',
    'width',
    'height',
    'max-width',
    'display',
    'flex-direction',
    'background',
    'backface-visibility',
  ];
  for (final prop in styleProps) {
    element.style.removeProperty(prop);
  }
  element.style.removeProperty('--widget-content-max');

  for (final cls in [
    'widget-span2',
    'widget-spanfull',
    'div2d-item--dimmed',
    'cockpit-item--dimmed',
    'cockpit-item--active',
    'cockpit-item--maximized',
  ]) {
    element.classList.remove(cls);
  }
}

/// Resolve a widget's declared canvas size from its item payload.
///
/// `config.width`/`config.height` accept numbers (pixels) or the strings
/// `wide`/`full` for width. [spanClass] maps the width onto a grid span
/// class for the 2D layouts: widgets up to ~620px stay in one column,
/// ~620–1000px span two, and anything larger (or `full`) takes the row.
({double? width, double? height, String spanClass}) widgetSizeOf(
    Map<dynamic, dynamic> itemRaw) {
  final cfg =
      itemRaw['config'] is Map ? itemRaw['config'] as Map : const {};
  double? num_(dynamic v) =>
      v is num ? v.toDouble() : (v is String ? double.tryParse(v) : null);

  final wRaw = cfg['width'];
  final w = num_(wRaw);
  final h = num_(cfg['height']);

  var span = '';
  if (wRaw == 'wide' || (w != null && w > 620 && w <= 1000)) {
    span = 'widget-span2';
  }
  if (wRaw == 'full' || (w != null && w > 1000)) {
    span = 'widget-spanfull';
  }
  return (width: w, height: h, spanClass: span);
}
