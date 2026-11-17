import 'dart:async';
import 'dart:convert';

import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';
import 'dart:js_interop';


/// Generic server-driven widget renderer (G.1).
///
/// Any dashboard app whose config carries `"template": "<key>"` renders
/// through this factory — no per-widget Dart renderer required. The
/// template HTML comes from the node (`/api/templates/{key}`) with
/// bundled fallbacks; data comes from the JSON endpoints declared in
/// config.
///
/// Config contract (merged app config+content):
///   template   string  template key, e.g. "village_social"
///   title      string  header label (falls back to app title)
///   data       map     template-var → API path (GET → JSON), e.g.
///                      {"me": "/social/me", "feed": "/social/feed?limit=5"}
///   dataUrl    string  optional single endpoint merged into the root
///                      context (for widgets whose API already returns
///                      the whole template context)
///   interval   number  poll seconds (default 30)
///   width/height/styles  standard widget chrome
///
/// Interactivity — after each render, the widget wires declarative
/// hooks inside the template HTML (mustache renders the attributes,
/// so per-row values like {{id}} arrive already resolved):
///   [data-post="/api/path"]   click → POST (or data-method verb) then refresh
///   [data-body='{"k":1}']     optional JSON body for the request
///   [data-confirm="msg"]      window.confirm before firing
///   [data-prompt="msg"]       window.prompt before firing; the answer is
///   [data-prompt-field="k"]   merged into the request body under [k]
///                             (empty answers are omitted)
///   [data-refresh]           click → re-run the data tick (no request)
///   [data-tab="pane-id"]      click → show the [data-tab-pane] with that id
///                             and mark the tab active (client-side only)
HTMLDivElement initializeTemplateWidget(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '560px';
  final String h = config['height'] != null ? '${config['height']}px' : '420px';
  final String templateKey = config['template']?.toString() ?? '';
  final String title = config['title']?.toString() ?? templateKey;
  final int intervalSeconds =
      (config['interval'] is num ? (config['interval'] as num).toInt() : 30)
          .clamp(5, 3600);

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card template-widget $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';

  final header = document.createElement('div') as HTMLDivElement
    ..className = 'trellis-widget-header';
  header.append(document.createElement('span') as HTMLSpanElement
    ..innerText = '📄 $title');
  card.append(header);

  final pane = document.createElement('div') as HTMLDivElement
    ..className = 'trellis-widget-content template-body';
  pane.style.flex = '1';
  pane.style.overflowY = 'auto';
  pane.style.padding = '12px 16px';
  card.append(pane);

  if (templateKey.isEmpty) {
    pane.innerHTML = '<p class="tpl-error">No template key configured.</p>'.toJS;
    return card;
  }

  final widgetId = config['_widgetId']?.toString() ?? 'template-$templateKey';
  String? templateHtml;
  var templateSource = 'none';
  var disposed = false;

  String? activeTabId;

  /// Show the pane matching [id] (null → leave template defaults).
  /// Re-applied after every render so polls don't reset the tab.
  void applyTab(String? id) {
    if (id == null) {
      return;
    }
    final tabs = pane.querySelectorAll('[data-tab]');
    for (var i = 0; i < tabs.length; i++) {
      final t = tabs.item(i);
      if (t is Element) {
        t.classList.toggle('active',
            t.getAttribute('data-tab') == id);
      }
    }
    final panes = pane.querySelectorAll('[data-tab-pane]');
    for (var i = 0; i < panes.length; i++) {
      final p = panes.item(i);
      if (p is HTMLElement) {
        p.style.display =
            p.getAttribute('data-tab-pane') == id ? '' : 'none';
      }
    }
  }

  Future<void> tick() async {
    if (disposed || templateHtml == null) {
      return;
    }
    try {
      final context = await _fetchContext(config);
      if (disposed) {
        return;
      }
      pane.innerHTML =
          TemplateRenderer.render(templateHtml!, context).toJS;
      applyTab(activeTabId);
    } catch (e) {
      // Keep the last good render on transient API failures.
    }
  }

  Future<void> _fireAction(Element el, String url) async {
    try {
      final api = locator.get<ApiClient>();
      final method = (el.getAttribute('data-method') ?? 'POST').toUpperCase();
      // Optional prompt → body field (approve domain, reject note…).
      final promptMsg = el.getAttribute('data-prompt');
      String? promptValue;
      if (promptMsg != null && promptMsg.isNotEmpty) {
        promptValue = window.prompt(promptMsg,
            el.getAttribute('data-prompt-default') ?? '');
        if (promptValue == null) {
          return; // cancelled — abort the action entirely
        }
      }
      final bodyAttr = el.getAttribute('data-body');
      Map<String, dynamic>? body;
      if ((bodyAttr != null && bodyAttr.trim().isNotEmpty)
          || promptValue != null) {
        body = <String, dynamic>{};
        if (bodyAttr != null && bodyAttr.trim().isNotEmpty) {
          final decoded = jsonDecode(bodyAttr);
          if (decoded is Map) {
            body = Map<String, dynamic>.from(decoded);
          }
        }
        final field = el.getAttribute('data-prompt-field') ?? 'value';
        if (promptValue != null && promptValue.trim().isNotEmpty) {
          body[field] = promptValue.trim();
        }
      }
      switch (method) {
        case 'GET':
          await api.getJson(url);
        case 'PUT':
          await api.putJson(url, body: body ?? {});
        case 'PATCH':
          await api.patchJson(url, body: body ?? {});
        case 'DELETE':
          await api.delete(url);
        default:
          await api.postJson(url, body: body ?? {});
      }
      await tick();
    } catch (_) {
      // Action failed — leave current render; user can refresh manually.
    }
  }

  /// Delegated click handler for declarative action hooks rendered
  /// into the template: [data-post] fires an API call then refreshes;
  /// [data-refresh] just re-runs the tick. Registered once on [pane] —
  /// innerHTML replacement doesn't disturb it.
  void _wireActions() {
    pane.addEventListener('click', ((Event event) {
      final target = event.target;
      if (target is! Element) {
        return;
      }
      final actionable = target.closest('[data-post],[data-refresh]');
      if (actionable == null) {
        return;
      }
      final url = actionable.getAttribute('data-post');
      if (url == null || url.isEmpty) {
        if (actionable.hasAttribute('data-refresh')) {
          unawaited(tick());
        }
        return;
      }
      if (actionable is HTMLAnchorElement) {
        event.preventDefault();
      }
      final confirmMsg = actionable.getAttribute('data-confirm');
      if (confirmMsg != null &&
          confirmMsg.isNotEmpty &&
          !window.confirm(confirmMsg)) {
        return;
      }
      unawaited(_fireAction(actionable, url));
    }).toJS);

    // Client-side tabs: [data-tab="id"] shows the matching
    // [data-tab-pane="id"] inside this widget and marks the tab
    // active. Pure DOM — no request, no re-render.
    pane.addEventListener('click', ((Event event) {
      final target = event.target;
      if (target is! Element) {
        return;
      }
      final tab = target.closest('[data-tab]');
      if (tab == null) {
        return;
      }
      final id = tab.getAttribute('data-tab');
      if (id == null || id.isEmpty) {
        return;
      }
      activeTabId = id;
      applyTab(id);
    }).toJS);
  }

  _wireActions();

  // Resolve the template, then start polling for data.
  unawaited(() async {
    final result = await TemplateService().fetch(templateKey);
    if (disposed) {
      return;
    }
    if (result.html == null) {
      pane.innerHTML =
          '<p class="tpl-error">Template "$templateKey" unavailable.</p>'.toJS;
      return;
    }
    templateHtml = result.html;
    templateSource = result.source;
    pane.setAttribute('data-template-source', templateSource);
    await tick();
    autoRefreshWidget(card, widgetId,
        Duration(seconds: intervalSeconds), tick);
  }());

  onWidgetRemoved(card, () => disposed = true);
  return card;
}

/// Build the template context from config's `data` map + optional
/// `dataUrl`. Each endpoint is fetched independently; failures yield an
/// empty object for that key rather than killing the whole render.
Future<Map<String, dynamic>> _fetchContext(Map<String, dynamic> config) async {
  final api = locator.get<ApiClient>();
  final context = <String, dynamic>{};

  final data = config['data'];
  if (data is Map) {
    await Future.wait(data.entries.map((e) async {
      final path = e.value?.toString();
      if (path == null || path.isEmpty) {
        return;
      }
      try {
        context[e.key.toString()] = await api.getJson(path);
      } catch (_) {
        context[e.key.toString()] = <String, dynamic>{};
      }
    }));
  }

  final dataUrl = config['dataUrl']?.toString();
  if (dataUrl != null && dataUrl.isNotEmpty) {
    try {
      final merged = await api.getJson(dataUrl);
      merged.forEach((k, v) => context[k] = v);
    } catch (_) {}
  }

  return context;
}
