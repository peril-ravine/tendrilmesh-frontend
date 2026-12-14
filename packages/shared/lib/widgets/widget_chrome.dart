library tendrilmesh_shared.widgets.widget_chrome;

import 'package:web/web.dart' as web;

import 'widget_registry.dart';

/// Server-driven widget chrome (Workstream L).
///
/// Dashboard apps may declare a `chrome` block in their merged
/// site-def config (`dashboard.apps.<id>.chrome` or under `content`/
/// `config`, which merge before renderers see them):
///
/// ```json
/// "chrome": {
///   "title": "Upcoming shows",
///   "icon": "🎸",
///   "subtitle": "next 30 days",
///   "empty_text": "Nothing scheduled.",
///   "error_text": "Couldn't load — retrying."
/// }
/// ```
///
/// Renderers call these helpers instead of hardcoding title/icon so a
/// site-def can own chrome copy without a WASM rebuild. Fields fall
/// back to the existing config title/widgetMeta defaults, so apps
/// without a `chrome` block render exactly as before.
Map<String, dynamic>? widgetChromeSpec(Map<String, dynamic> config) {
  final c = config['chrome'];
  return c is Map ? c.cast<String, dynamic>() : null;
}

/// chrome.title ?? config.title ?? registry title ?? widget id.
String widgetChromeTitle(Map<String, dynamic> config) {
  final chrome = widgetChromeSpec(config);
  final t = chrome?['title']?.toString();
  if (t != null && t.isNotEmpty) return t;
  final cfg = config['title']?.toString();
  if (cfg != null && cfg.isNotEmpty) return cfg;
  final id = config['_widgetId']?.toString() ?? '';
  return widgetMeta(id)?.title ??
      id.toUpperCase().replaceAll('_', ' ');
}

/// chrome.icon (emoji or short glyph) ?? registry emoji ?? '📄'.
/// Accepts a phosphor class too — returned verbatim for callers that
/// render icon fonts; template widgets display it as text.
String widgetChromeIcon(Map<String, dynamic> config,
    {String fallback = '📄'}) {
  final chrome = widgetChromeSpec(config);
  final i = chrome?['icon']?.toString();
  if (i != null && i.isNotEmpty) return i;
  final id = config['_widgetId']?.toString() ?? '';
  return widgetMeta(id)?.emoji ?? fallback;
}

String? widgetChromeSubtitle(Map<String, dynamic> config) {
  final s = widgetChromeSpec(config)?['subtitle']?.toString();
  return s == null || s.isEmpty ? null : s;
}

String? widgetChromeEmptyText(Map<String, dynamic> config) {
  final s = widgetChromeSpec(config)?['empty_text']?.toString();
  return s == null || s.isEmpty ? null : s;
}

String? widgetChromeErrorText(Map<String, dynamic> config) {
  final s = widgetChromeSpec(config)?['error_text']?.toString();
  return s == null || s.isEmpty ? null : s;
}

/// Standard widget header — icon + title (+ optional subtitle line).
/// Used by template widgets and opt-in imperative cards; returns a
/// `.tendrilmesh-widget-header` element matching existing chrome styles.
web.HTMLElement widgetChromeHeader(Map<String, dynamic> config,
    {String? title, String? icon}) {
  final header = web.document.createElement('div') as web.HTMLDivElement
    ..className = 'tendrilmesh-widget-header';
  final line = web.document.createElement('span') as web.HTMLSpanElement
    ..innerText =
        '${icon ?? widgetChromeIcon(config)} ${title ?? widgetChromeTitle(config)}';
  header.appendChild(line);
  final subtitle = widgetChromeSubtitle(config);
  if (subtitle != null) {
    final sub = web.document.createElement('span') as web.HTMLSpanElement
      ..className = 'tendrilmesh-widget-subtitle'
      ..innerText = subtitle;
    header.appendChild(sub);
  }
  return header;
}
