import 'dart:async';
import 'dart:convert';

import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';
import 'dart:js_interop';

import '../../presentation/opa/ui_kit.dart';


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
///   interval   number  poll seconds (default 30; <= 0 disables polling)
///   vars       map     seed values for {{var}} endpoint tokens —
///                      e.g. {"days": "7"} before any data-set fires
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
///   [data-set="var"]          input/change → store the control's value as
///   [data-refresh]            template var {{var}}; with data-refresh also
///                             re-runs the data tick (debounced)
///   [data-cycle]              on a <select> → ArrowUp/ArrowDown steps
///                             through options (wrapping) and fires change;
///                             also works from anywhere in the pane outside
///                             text-entry controls (first data-cycle select)
///   [data-var="k=v;k2=v2"]    click → set widget vars to the (already
///                             template-rendered) values, then re-run the
///                             data tick — declarative navigation/state
///   [data-collect]            on the action element (or its closest
///                             [data-form] ancestor) → gather named
///                             input/select/textarea values into the body
///   [data-detail="/api/path"] click → GET the path and render the JSON
///                             generically into the closest
///                             [data-detail-scope] [data-detail-out]
///                             element (on-demand inspectors: intake
///                             review, node metrics, record detail)
///   [data-upload="/api/path"] click → multipart upload: collects named
///                             fields from the closest [data-form] (or
///                             pane), merges widget {{vars}}, and posts
///                             the scope's first <input type=file> under
///                             its data-file/name (default "file")
///   [data-download="/api/path"] click → authenticated GET streamed to a
///                             browser download; [data-download-as="name"]
///                             overrides the saved filename
HTMLDivElement initializeTemplateWidget(Map<String, dynamic> config) {
  // Bare numbers get px; '%'/'px'/'em' values pass through raw so hosts
  // (OPA tabs) can size widgets to fill their container.
  String dim(dynamic v, String fallback) {
    final s = v?.toString();
    if (s == null || s.isEmpty) return fallback;
    return s.endsWith('%') || s.endsWith('px') || s.endsWith('em')
        ? s
        : '${s}px';
  }

  final String w = dim(config['width'], '560px');
  final String h = dim(config['height'], '420px');
  final String templateKey = config['template']?.toString() ?? '';
  final String title = config['title']?.toString() ?? templateKey;
  // Canonical widget emoji keeps headers consistent across nodes.
  final String headerIcon = widgetMeta(config['_widgetId']?.toString() ??
              '')?.emoji ??
          widgetMeta(templateKey)?.emoji ??
          '📄';
  final int intervalSeconds =
      (config['interval'] is num ? (config['interval'] as num).toInt() : 30);
  // interval <= 0 disables auto-refresh entirely (manual ↻ still works).
  final bool autoPoll = intervalSeconds > 0;
  final int pollSeconds = intervalSeconds.clamp(5, 3600);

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
    ..innerText = '$headerIcon $title');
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
  String? _lastRenderedHtml;
  var templateSource = 'none';
  var disposed = false;

  String? activeTabId;
  // Query vars set by [data-set] controls — substituted into data
  // endpoint paths as {{var}} at fetch time (search boxes, filters).
  // `config.vars` seeds initial values (e.g. {"days": "7"}) so
  // {{var}} tokens resolve before the user touches a control.
  final vars = <String, String>{
    if (config['vars'] is Map)
      for (final e in (config['vars'] as Map).entries)
        e.key.toString(): '${e.value}',
  };
  Timer? varRefreshTimer;

  /// Show the pane matching [id] (null → leave template defaults).
  /// Re-applied after every render so polls don't reset the tab.
  void applyTab(String? id) {
    if (id == null) {
      return;
    }
    final tabs = pane.querySelectorAll('[data-tab]');
    for (var i = 0; i < tabs.length; i++) {
      final t = tabs.item(i) as Element?;
      if (t != null) {
        t.classList.toggle('active',
            t.getAttribute('data-tab') == id);
      }
    }
    final panes = pane.querySelectorAll('[data-tab-pane]');
    for (var i = 0; i < panes.length; i++) {
      final p = panes.item(i) as Element?;
      if (p != null && p.isA<HTMLElement>()) {
        final ph = p as HTMLElement;
        ph.style.display =
            ph.getAttribute('data-tab-pane') == id ? '' : 'none';
      }
    }
  }

  /// Client-side channel probes (diagnostics): elements marked
  /// [data-probe] with data-probe-url are fetched with timing; the row
  /// shows ✓/✗ + latency or the error, mirroring WidgetSmokeService.
  Future<void> _runProbes() async {
    final rows = pane.querySelectorAll('[data-probe-url]');
    if (rows.length == 0) {
      return;
    }
    final api = locator.get<ApiClient>();
    for (var i = 0; i < rows.length; i++) {
      final el = rows.item(i) as Element?;
      if (el == null) {
        continue;
      }
      final url = el.getAttribute('data-probe-url') ?? '';
      final label = el.getAttribute('data-probe-label') ?? url;
      if (url.isEmpty) {
        continue;
      }
      final sw = Stopwatch()..start();
      try {
        await api.get(url).timeout(const Duration(seconds: 10));
        el.setAttribute('class', 'diagnostics-check diagnostics-pass');
        el.textContent = '✓ $label — ${sw.elapsedMilliseconds}ms';
      } catch (e) {
        el.setAttribute('class', 'diagnostics-check diagnostics-fail');
        el.textContent = '✗ $label — ${'$e'.split('\n').first}';
      }
    }
  }

  Future<void> tick() async {
    if (disposed || templateHtml == null) {
      return;
    }
    try {
      final context = await _fetchContext(config, vars);
      TrellisLogger.info('[tpl:$templateKey] tick vars=$vars '
          'users_total=${context['users'] is Map ? (context['users'] as Map)['total'] : '-'}');
      // Widget vars (data-set/data-var state) join the render context so
      // {{var}} resolves in markup AND data-* attributes — e.g. a picked
      // tooth id flows into a PATCH body's fields_merge path. API data
      // wins on key collisions.
      vars.forEach((k, v) => context.putIfAbsent(k, () => v));
      if (disposed) {
        return;
      }
      final rendered = TemplateRenderer.render(templateHtml!, context);
      // Unchanged output → skip the DOM write entirely. Steady-state
      // polls then cost zero layout work: hooks, tab state, focus, and
      // probe results all persist from the previous render.
      if (rendered == _lastRenderedHtml) {
        TrellisLogger.info('[tpl:$templateKey] unchanged len=${rendered.length}');
        return;
      }
      _lastRenderedHtml = rendered;
      // Remember a focused [data-cycle] select across the re-render so
      // arrow-key cycling survives data-refresh ticks.
      String cycleVar = '';
      final active = document.activeElement;
      if (active != null) {
        final focused = active.closest('select[data-cycle]');
        if (focused != null) {
          cycleVar = focused.getAttribute('data-set') ?? '';
        }
      }
      // Parse the fresh render, then morph the existing DOM into it —
      // unchanged nodes keep their identity, so focus, scroll position,
      // and in-progress input state survive data updates. Only nodes
      // that actually differ are touched.
      final tpl = document.createElement('template') as HTMLTemplateElement
        ..innerHTML = rendered.toJS;
      _morphChildren(pane, tpl.content);
      TrellisLogger.info('[tpl:$templateKey] morphed trs=${pane.querySelectorAll('tr').length}');
      applyTab(activeTabId);
      // Wire any rich editors the template rendered (toolbar commands +
      // hidden-input sync so data-collect picks up the HTML).
      OpaRichEditor.mount(pane);
      unawaited(_runProbes());

      // Seed query vars from the rendered controls' initial values so
      // {{var}} tokens in data paths resolve on first load — e.g. a
      // node-picker select pre-selects its first option. Only non-empty
      // values are adopted (config.vars seeds and cleared fields win),
      // and the pass converges after one re-tick.
      var seeded = false;
      final setters = pane.querySelectorAll('[data-set]');
      for (var i = 0; i < setters.length; i++) {
        final setter = setters.item(i) as Element?;
        if (setter == null) {
          continue;
        }
        final name = setter.getAttribute('data-set');
        if (name == null || name.isEmpty) {
          continue;
        }
        // Resolve the editable control: the [data-set] element itself
        // when it's a field, else the first field inside it.
        var control = setter;
        final isField = control.isA<HTMLInputElement>() ||
            control.isA<HTMLSelectElement>() ||
            control.isA<HTMLTextAreaElement>();
        if (!isField) {
          control = setter.querySelector(
                  'input:not([type=hidden]),select,textarea') ??
              setter;
        }
        final inp = control.isA<HTMLInputElement>()
            ? control as HTMLInputElement
            : null;
        final sel = control.isA<HTMLSelectElement>()
            ? control as HTMLSelectElement
            : null;
        final ta = control.isA<HTMLTextAreaElement>()
            ? control as HTMLTextAreaElement
            : null;
        // Anti-autofill guard: browsers ignore autocomplete="off" on
        // fields inside what looks like a credential form (e.g. a
        // template containing email+password inputs) and keep re-filling
        // them — and with DOM morphing the element now persists, so a
        // filled value would pollute vars on the next keystroke. Chrome
        // and Firefox both skip readonly inputs, so arm the control
        // readonly — except while it holds focus, so a render can't
        // re-lock a field mid-edit. The delegated focusin listener
        // below unlocks it on focus. Opt-in via autocomplete="off".
        if (inp != null &&
            inp.type != 'checkbox' &&
            inp.type != 'radio' &&
            inp.getAttribute('autocomplete') == 'off' &&
            document.activeElement != inp) {
          inp.readOnly = true;
        }
        // Restore the user's pick before reading — re-render resets
        // controls to their first option, which would otherwise clobber
        // vars[name] below and snap the widget back to defaults.
        final want = vars[name];
        if (want != null && want.isNotEmpty) {
          if (sel != null) {
            for (var j = 0; j < sel.options.length; j++) {
              final opt = sel.options.item(j) as HTMLOptionElement?;
              if (opt != null && opt.value == want) {
                sel.value = want;
                break;
              }
            }
          } else if (ta != null) {
            ta.value = want;
          } else if (inp != null &&
              inp.type != 'checkbox' &&
              inp.type != 'radio') {
            inp.value = want;
          }
        } else if (inp != null &&
            inp.type != 'checkbox' &&
            inp.type != 'radio' &&
            (inp.getAttribute('value') ?? '').isEmpty &&
            inp.value.isNotEmpty) {
          // No user var and no declared value, yet .value is non-empty —
          // that's browser autofill (Chrome ignores autocomplete="off"
          // and re-fills the input after every innerHTML re-render).
          // Blank it so the box doesn't keep resurrecting.
          inp.value = '';
        }
        String value = '';
        if (sel != null) {
          value = sel.value;
        } else if (inp != null) {
          if (inp.type == 'checkbox' || inp.type == 'radio') {
            value = inp.checked ? '1' : '';
          } else if (vars[name]?.isNotEmpty ?? false) {
            // vars already holds the user's value (restored into
            // .value above) — keep it rather than re-reading markup.
            value = inp.value;
          } else {
            // Read the markup-declared value attribute, not .value —
            // browser autofill sets .value without an attribute, and
            // adopting it would silently filter data endpoints (e.g. a
            // search box autofilled with the user's own email).
            value = inp.getAttribute('value') ?? '';
          }
        } else if (ta != null) {
          value = ta.value;
        }
        if (value.isNotEmpty && vars[name] != value) {
          vars[name] = value;
          seeded = true;
        }
      }
      if (cycleVar.isNotEmpty) {
        final sel = pane.querySelector(
            'select[data-cycle][data-set="$cycleVar"]');
        if (sel.isA<HTMLElement>()) {
          (sel as HTMLElement).focus();
        }
      }
      if (seeded) {
        await tick();
      }
    } catch (e, st) {
      TrellisLogger.error('[tpl:$templateKey] tick failed: $e\n$st');
      // Keep the last good render on transient API failures.
    }
  }


  /// Gather named controls inside the action's [data-form] scope
  /// (or the whole widget pane) into a request body. Checkboxes and
  /// radios contribute '1'/''; everything else contributes .value.
  Map<String, dynamic> _collectFields(Element el) {
    final scope = el.closest('[data-form]') ?? pane;
    final out = <String, dynamic>{};
    final fields = scope.querySelectorAll(
        'input[name],select[name],textarea[name]');
    for (var i = 0; i < fields.length; i++) {
      final f = fields.item(i) as Element?;
      if (f == null) {
        continue;
      }
      final name = f.getAttribute('name');
      if (name == null || name.isEmpty || f.hasAttribute('disabled')) {
        continue;
      }
      final fi = f.isA<HTMLInputElement>() ? f as HTMLInputElement : null;
      final fs = f.isA<HTMLSelectElement>() ? f as HTMLSelectElement : null;
      final ft = f.isA<HTMLTextAreaElement>() ? f as HTMLTextAreaElement : null;
      if (fi != null && fi.type == 'file') {
        continue; // file parts go through data-upload, not text bodies
      }
      // Bracket names (limits[websites]) nest into objects so JSON
      // bodies match what Laravel validation expects.
      void assign(String key, dynamic value) {
        final open = key.indexOf('[');
        if (open < 0) {
          out[key] = value;
          return;
        }
        final close = key.lastIndexOf(']');
        if (close <= open) {
          out[key] = value;
          return;
        }
        final head = key.substring(0, open);
        final sub = key.substring(open + 1, close);
        final parent = out.putIfAbsent(head, () => <String, dynamic>{});
        if (parent is Map<String, dynamic>) {
          parent[sub] = value;
        } else {
          out[key] = value;
        }
      }

      if (fi != null &&
          (fi.type == 'checkbox' || fi.type == 'radio')) {
        assign(name, fi.checked ? '1' : '');
      } else if (fi != null) {
        assign(name, fi.value);
      } else if (fs != null) {
        assign(name, fs.value);
      } else if (ft != null) {
        assign(name, ft.value);
      }
    }
    return out;
  }

  Future<void> _fireAction(Element el, String url,
      {Map<String, dynamic>? extraBody}) async {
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
      if (el.hasAttribute('data-collect')) {
        body = _collectFields(el);
      }
      if ((bodyAttr != null && bodyAttr.trim().isNotEmpty)
          || promptValue != null) {
        body ??= <String, dynamic>{};
        if (bodyAttr != null && bodyAttr.trim().isNotEmpty) {
          final decoded = jsonDecode(bodyAttr);
          if (decoded is Map) {
            final staticBody = Map<String, dynamic>.from(decoded);
            body = {...staticBody, ...body};
          }
        }
        final field = el.getAttribute('data-prompt-field') ?? 'value';
        if (promptValue != null && promptValue.trim().isNotEmpty) {
          body[field] = promptValue.trim();
        }
      } else if (body != null && body.isEmpty) {
        body = null;
      }
      if (extraBody != null) {
        body = {...?body, ...extraBody};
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

  String _humanizeKey(String key) {
    final words = key.replaceAll(RegExp(r'[_\-]+'), ' ').trim();
    if (words.isEmpty) {
      return key;
    }

    return words[0].toUpperCase() + words.substring(1);
  }
  /// Generic JSON → HTML for [data-detail] inspectors: maps become
  /// key/value rows (keys humanized), lists join with separators,
  /// deep nesting falls back to JSON text. Depth-capped at 3.
  String _detailHtml(Object? data, int depth) {
    String esc(Object? v) => (v?.toString() ?? '')
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;');
    if (data == null) {
      return '<span class="tpl-detail-empty">—</span>';
    }
    if (data is Map) {
      if (data.isEmpty) {
        return '<span class="tpl-detail-empty">(empty)</span>';
      }
      final buf = StringBuffer('<div class="tpl-detail">');
      data.forEach((k, v) {
        buf.write('<div class="tpl-detail-row"><span class="tpl-detail-key">'
            '${esc(_humanizeKey(k.toString()))}</span>'
            '<span class="tpl-detail-val">${_detailHtml(v, depth + 1)}</span></div>');
      });
      buf.write('</div>');
      return buf.toString();
    }
    if (data is List) {
      if (data.isEmpty) {
        return '<span class="tpl-detail-empty">(empty)</span>';
      }
      return data.map((e) => _detailHtml(e, depth + 1)).join(', ');
    }
    if (depth > 3) {
      return esc(jsonEncode(data));
    }
    return esc(data);
  }




  /// Multipart upload for [data-upload]: named fields come from the
  /// closest [data-form] scope (same rules as data-collect), widget
  /// vars are merged in (so {{pid}}-style selects reach the body), and
  /// the scope's first <input type=file> is sent under its
  /// data-file/name (default "file").
  Future<void> _fireUpload(Element el, String url) async {
    try {
      final scope = el.closest('[data-form]') ?? pane;
      final fileInput = scope.querySelector('input[type="file"]');
      final fi = fileInput.isA<HTMLInputElement>()
          ? fileInput as HTMLInputElement
          : null;
      if (fi == null ||
          fi.files == null ||
          fi.files!.length == 0) {
        return;
      }
      final file = fi.files!.item(0)!;
      final fieldName = fi.getAttribute('data-file') ??
          fi.getAttribute('name') ??
          'file';
      final fields = <String, String>{};
      _collectFields(el).forEach((k, v) {
        if (v != null) {
          fields[k] = '$v';
        }
      });
      vars.forEach((k, v) => fields[k] = v);
      await locator
          .get<ApiClient>()
          .uploadFile(url, file, fieldName, fields: fields);
      await tick();
    } catch (_) {
      // Upload failed — leave current render.
    }
  }

  /// Authenticated file download for [data-download]: the API requires
  /// a Bearer token, so a plain <a href> won't work — fetch the bytes
  /// and hand them to a blob-URL anchor instead.
  Future<void> _fireDownload(Element el, String url) async {
    try {
      final api = locator.get<ApiClient>();
      final token = api.token;
      if (token == null) {
        return;
      }
      final absolute = url.startsWith('http') ? url : '${api.baseUrl}$url';
      final resp = await window.fetch(
        absolute.toJS,
        RequestInit(
          method: 'GET',
          headers: {'Authorization': 'Bearer $token'}.jsify() as JSObject,
        ),
      ).toDart;
      if (!resp.ok) {
        return;
      }
      final blob = await resp.blob().toDart;
      final objectUrl = URL.createObjectURL(blob);
      final name = el.getAttribute('data-download-as') ??
          url.split('/').where((s) => s.isNotEmpty).lastOrNull ??
          'download';
      final a = document.createElement('a') as HTMLAnchorElement
        ..href = objectUrl
        ..download = name;
      document.body?.appendChild(a);
      a.click();
      a.remove();
      URL.revokeObjectURL(objectUrl);
    } catch (_) {
      // Download failed — leave current render.
    }
  }

  /// Delegated click handler for declarative action hooks rendered
  /// into the template: [data-post] fires an API call then refreshes;
  /// [data-refresh] just re-runs the tick. Registered once on [pane] —
  /// innerHTML replacement doesn't disturb it.
  void _wireActions() {
    pane.addEventListener('click', ((Event event) {
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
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
      if (actionable.isA<HTMLAnchorElement>()) {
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
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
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

    // Declarative state/navigation: [data-var="k=v;k2=v2"] sets widget
    // vars (values arrive template-rendered, so {{field}} resolves
    // per-row) then re-runs the data tick.
    pane.addEventListener('click', ((Event event) {
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
        return;
      }
      final setter = target.closest('[data-var]');
      if (setter == null) {
        return;
      }
      if (setter.isA<HTMLAnchorElement>()) {
        event.preventDefault();
      }
      final spec = setter.getAttribute('data-var');
      if (spec == null || spec.isEmpty) {
        return;
      }
      for (final pair in spec.split(';')) {
        final eq = pair.indexOf('=');
        if (eq <= 0) {
          continue;
        }
        vars[pair.substring(0, eq).trim()] =
            pair.substring(eq + 1).trim();
      }
      unawaited(tick());
    }).toJS);

    // Query vars: [data-set] controls write their value into `vars`
    // (substituted into data endpoint paths as {{var}}); combined
    // with data-refresh they re-run the tick, debounced for typing.
    // 'input' covers text fields, 'change' covers selects.
    void onFieldInput(Event event) {
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
        return;
      }
      final setter = target.closest('[data-set]');
      if (setter == null) {
        return;
      }
      final name = setter.getAttribute('data-set');
      if (name == null || name.isEmpty) {
        return;
      }
      String value = '';
      if (target.isA<HTMLInputElement>()) {
        final ti = target as HTMLInputElement;
        value = ti.type == 'checkbox' || ti.type == 'radio'
            ? (ti.checked ? '1' : '')
            : ti.value;
      } else if (target.isA<HTMLSelectElement>()) {
        value = (target as HTMLSelectElement).value;
      } else if (target.isA<HTMLTextAreaElement>()) {
        value = (target as HTMLTextAreaElement).value;
      }
      vars[name] = value;
      TrellisLogger.info('[tpl:$templateKey] set $name="$value"');
      if (setter.hasAttribute('data-refresh')) {
        varRefreshTimer?.cancel();
        varRefreshTimer = Timer(const Duration(milliseconds: 500), () {
          unawaited(tick());
        });
      }
    }

    // Select-driven actions: [data-change-post] on a <select>/<input>
    // fires the request on change with the picked value merged as
    // {data-change-field: value} (default field "value"), then
    // refreshes — role pickers, status switches.
    pane.addEventListener('change', ((Event event) {
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
        return;
      }
      final sel = target.closest('[data-change-post]');
      if (sel == null) {
        return;
      }
      final url = sel.getAttribute('data-change-post');
      if (url == null || url.isEmpty) {
        return;
      }
      final field = sel.getAttribute('data-change-field') ?? 'value';
      String value = '';
      if (target.isA<HTMLSelectElement>()) {
        value = (target as HTMLSelectElement).value;
      } else if (target.isA<HTMLInputElement>()) {
        value = (target as HTMLInputElement).value;
      }
      unawaited(_fireAction(sel, url, extraBody: {field: value}));
    }).toJS);

    // Arrow-key cycling: a <select data-cycle> steps through its options
    // with ArrowUp/ArrowDown (wrapping) and fires change so data-set +
    // data-refresh flow normally. Works when the select itself is
    // focused; elsewhere in the pane (outside text-entry controls) the
    // first [data-cycle] select is cycled instead.
    pane.addEventListener('keydown', ((Event event) {
      if (!event.isA<KeyboardEvent>()) {
        return;
      }
      final key = (event as KeyboardEvent).key;
      if (key != 'ArrowUp' && key != 'ArrowDown') {
        return;
      }
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
        return;
      }
      HTMLSelectElement? sel;
      final direct = target.closest('select[data-cycle]');
      if (direct.isA<HTMLSelectElement>()) {
        sel = direct as HTMLSelectElement;
      } else if (target.closest(
              'input,textarea,select,[contenteditable="true"]') ==
          null) {
        final first = pane.querySelector('select[data-cycle]');
        if (first.isA<HTMLSelectElement>()) {
          sel = first as HTMLSelectElement;
        }
      }
      if (sel == null) {
        return;
      }
      final opts = sel.options;
      if (opts.length == 0) {
        return;
      }
      event.preventDefault();
      var i = sel.selectedIndex;
      if (i < 0) {
        i = 0;
      }
      i = key == 'ArrowUp'
          ? (i <= 0 ? opts.length - 1 : i - 1)
          : (i >= opts.length - 1 ? 0 : i + 1);
      sel.selectedIndex = i;
      sel.dispatchEvent(Event('change', EventInit(bubbles: true)));
    }).toJS);

    // Drag-to-paint grids (availability_editor): cells carry
    // [data-paint] + data-day/data-min/data-date. mousedown starts a
    // gesture when vars.tool is set (palette buttons use data-var);
    // mouseenter on same-day cells extends it; window mouseup posts
    // {kind: vars.tool, schedule_type: 'date', date, start_min,
    // end_min, ...vars} to the [data-paint-post] container URL.
    // tool 'vacation' posts an immediate full-day block on mousedown.
    Map<String, dynamic>? paintGesture;
    void paintRange() {
      if (paintGesture == null) {
        return;
      }
      final cells = pane.querySelectorAll('[data-paint]');
      final lo = (paintGesture!['lo'] as int);
      final hi = (paintGesture!['hi'] as int);
      final day = paintGesture!['day'];
      for (var i = 0; i < cells.length; i++) {
        final c = cells.item(i);
        if (c == null || !c.isA<HTMLElement>()) {
          continue;
        }
        final ch = c as HTMLElement;
        final inRange = ch.getAttribute('data-day') == day &&
            (int.tryParse(ch.getAttribute('data-min') ?? '') ?? -1) >= lo &&
            (int.tryParse(ch.getAttribute('data-min') ?? '') ?? -1) < hi;
        ch.style.outline =
            inRange ? '1px solid rgba(90,160,90,0.8)' : '';
      }
    }

    pane.addEventListener('mousedown', ((Event event) {
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
        return;
      }
      final cell = target.closest('[data-paint]');
      if (cell == null) {
        return;
      }
      final tool = vars['tool'] ?? '';
      if (tool.isEmpty) {
        return;
      }
      final day = cell.getAttribute('data-day') ?? '';
      final min = int.tryParse(cell.getAttribute('data-min') ?? '') ?? 0;
      final date = cell.getAttribute('data-date') ?? '';
      final post = cell.closest('[data-paint-post]')?.getAttribute('data-paint-post') ??
          pane.querySelector('[data-paint-post]')?.getAttribute('data-paint-post') ?? '';
      if (post.isEmpty) {
        return;
      }
      if (tool == 'vacation') {
        unawaited(_fireAction(cell, post, extraBody: {
          'kind': 'off',
          'schedule_type': 'date',
          'date': date,
          'start_min': 0,
          'end_min': 1440,
          'provider_id': vars['pid'] ?? '',
        }));
        return;
      }
      paintGesture = {
        'day': day,
        'date': date,
        'start': min,
        'cur': min,
        'post': post,
        'kind': tool,
      };
      paintRange();
    }).toJS);

    pane.addEventListener('mouseover', ((Event event) {
      if (paintGesture == null) {
        return;
      }
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
        return;
      }
      final cell = target.closest('[data-paint]');
      if (cell == null ||
          cell.getAttribute('data-day') != paintGesture!['day']) {
        return;
      }
      final min = int.tryParse(cell.getAttribute('data-min') ?? '');
      if (min != null) {
        paintGesture!['cur'] = min;
        final s = paintGesture!['start'] as int;
        final c = min;
        paintGesture!['lo'] = s < c ? s : c;
        paintGesture!['hi'] = (s < c ? c : s) + 30;
        paintRange();
      }
    }).toJS);

    void onPaintMouseUp(Event event) {
      if (paintGesture == null) {
        return;
      }
      final g = paintGesture!;
      paintGesture = null;
      final cells = pane.querySelectorAll('[data-paint]');
      for (var i = 0; i < cells.length; i++) {
        final c = cells.item(i);
        if (c.isA<HTMLElement>()) {
          (c as HTMLElement).style.outline = '';
        }
      }
      unawaited(_fireAction(pane, g['post'] as String, extraBody: {
        'kind': g['kind'],
        'schedule_type': 'date',
        'date': g['date'],
        'start_min': g['lo'] ?? g['start'],
        'end_min': g['hi'] ?? ((g['start'] as int) + 30),
        'provider_id': vars['pid'] ?? '',
      }));
    }

    window.addEventListener('mouseup', onPaintMouseUp.toJS);
    onWidgetRemoved(card, () {
      window.removeEventListener('mouseup', onPaintMouseUp.toJS);
    });

    // Drag-from-palette drops (site_configurator): [data-drag-type]
    // items are draggable and carry their type on dataTransfer;
    // [data-drop-post] zones accept the drop and POST
    // {id: '<type>-<ts>', type, ...data-drop-body} — {{var}} tokens in
    // the URL resolve from widget vars at drop time.
    String resolveDropUrl(String url) {
      return url.replaceAllMapped(
          RegExp(r'\{\{(\w+)\}\}'), (m) => '${vars[m[1] ?? ''] ?? ''}');
    }

    pane.addEventListener('dragstart', ((Event event) {
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
        return;
      }
      final item = target.closest('[data-drag-type]');
      if (item == null) {
        return;
      }
      if (!event.isA<DragEvent>()) {
        return;
      }
      final dragEvent = event as DragEvent;
      final dt = dragEvent.dataTransfer;
      if (dt != null) {
        dt.setData('text/plain', item.getAttribute('data-drag-type')!);
        dt.setData('application/x-trellis-type',
            item.getAttribute('data-drag-type')!);
        dt.effectAllowed = 'copy';
      }
    }).toJS);

    pane.addEventListener('dragover', ((Event event) {
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
        return;
      }
      if (target.closest('[data-drop-post]') != null) {
        event.preventDefault();
        if (!event.isA<DragEvent>()) {
          return;
        }
        final dt = (event as DragEvent).dataTransfer;
        if (dt != null) {
          dt.dropEffect = 'copy';
        }
      }
    }).toJS);

    pane.addEventListener('drop', ((Event event) {
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
        return;
      }
      final zone = target.closest('[data-drop-post]');
      if (zone == null) {
        return;
      }
      event.preventDefault();
      if (!event.isA<DragEvent>()) {
        return;
      }
      final dt = (event as DragEvent).dataTransfer;
      if (dt == null) {
        return;
      }
      final type = dt.getData('application/x-trellis-type');
      final fallback = dt.getData('text/plain');
      final dragged = (type.isNotEmpty) ? type : fallback;
      if (dragged.isEmpty) {
        return;
      }
      final url = resolveDropUrl(zone.getAttribute('data-drop-post') ?? '');
      if (url.isEmpty) {
        return;
      }
      var bodyAttr = zone.getAttribute('data-drop-body');
      Map<String, dynamic> extra = const {};
      if (bodyAttr != null && bodyAttr.trim().isNotEmpty) {
        bodyAttr = resolveDropUrl(bodyAttr);
        final decoded = jsonDecode(bodyAttr);
        if (decoded is Map) {
          extra = Map<String, dynamic>.from(decoded);
        }
      }
      unawaited(_fireAction(zone, url, extraBody: {
        'id': '$dragged-${DateTime.now().millisecondsSinceEpoch}',
        'type': dragged,
        ...extra,
      }));
    }).toJS);

    // Sortable lists: [data-sortable] containers reorder their
    // [data-sort-item] children via drag & drop. Items carry
    // draggable + data-sort-item="<value>"; data-sort-name="field"
    // on the container keeps a hidden input inside the closest
    // [data-form] synced to the ordered values so data-collect
    // submits them on save.
    Element? sortDrag;

    void syncSortOrder(Element list) {
      final name = list.getAttribute('data-sort-name');
      if (name == null || name.isEmpty) {
        return;
      }
      final form = list.closest('[data-form]');
      if (form == null) {
        return;
      }
      final items = list.querySelectorAll('[data-sort-item]');
      final values = <String>[];
      for (var i = 0; i < items.length; i++) {
        final node = items.item(i) as Element?;
        final v = node != null
            ? (node.getAttribute('data-sort-item') ?? '')
            : '';
        if (v.isNotEmpty) {
          values.add(v);
        }
      }
      var input = form.querySelector(
          'input[type="hidden"][name="${name.replaceAll('"', '')}"]')
          as HTMLInputElement?;
      input ??= document.createElement('input') as HTMLInputElement
        ..type = 'hidden'
        ..setAttribute('name', name);
      if (input.parentElement == null) {
        form.appendChild(input);
      }
      input.value = values.join(',');
    }

    pane.addEventListener('dragstart', ((Event event) {
      if (sortDrag != null) {
        return;
      }
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
        return;
      }
      final item = target.closest('[data-sort-item]');
      if (item == null || item.closest('[data-sortable]') == null) {
        return;
      }
      sortDrag = item;
      item.classList.add('sort-dragging');
      if (!event.isA<DragEvent>()) {
        return;
      }
      final dt = (event as DragEvent).dataTransfer;
      if (dt != null) {
        dt.setData('text/plain', item.getAttribute('data-sort-item') ?? '');
        dt.effectAllowed = 'move';
      }
    }).toJS);

    pane.addEventListener('dragover', ((Event event) {
      if (sortDrag == null) {
        return;
      }
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
        return;
      }
      final item = target.closest('[data-sort-item]');
      if (item == null || item == sortDrag) {
        return;
      }
      event.preventDefault();
      if (!event.isA<DragEvent>()) {
        return;
      }
      final dragEvent = event as DragEvent;
      final dt = dragEvent.dataTransfer;
      if (dt != null) {
        dt.dropEffect = 'move';
      }
      final rect = item.getBoundingClientRect();
      final before = dragEvent.clientY < rect.top + rect.height / 2;
      item.classList.toggle('sort-before', before);
      item.classList.toggle('sort-after', !before);
    }).toJS);

    pane.addEventListener('drop', ((Event event) {
      final drag = sortDrag;
      if (drag == null) {
        return;
      }
      final target = event.target as Element?;
      sortDrag = null;
      if (target == null || !target.isA<Element>()) {
        return;
      }
      final item = target.closest('[data-sort-item]');
      final list = item?.closest('[data-sortable]');
      if (item == null || list == null || item == drag) {
        return;
      }
      event.preventDefault();
      if (!event.isA<DragEvent>()) {
        return;
      }
      final rect = item.getBoundingClientRect();
      final before = (event as DragEvent).clientY <
          rect.top + rect.height / 2;
      if (before) {
        list.insertBefore(drag, item);
      } else {
        list.insertBefore(drag, item.nextSibling);
      }
      syncSortOrder(list);
    }).toJS);

    // Keyboard reordering for [data-sortable] lists: with a
    // [data-sort-item] row focused, Alt+ArrowUp/ArrowDown moves it one
    // position (touch devices where HTML5 drag is unreliable, and
    // keyboard users generally). Requires the row be focusable
    // (tabindex) — templates should set it.
    pane.addEventListener('keydown', ((Event event) {
      if (!event.isA<KeyboardEvent>()) {
        return;
      }
      final ke = event as KeyboardEvent;
      if (!ke.altKey) {
        return;
      }
      final key = ke.key;
      if (key != 'ArrowUp' && key != 'ArrowDown') {
        return;
      }
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
        return;
      }
      final item = target.closest('[data-sort-item]');
      final list = item?.closest('[data-sortable]');
      if (item == null || list == null) {
        return;
      }
      // Sibling items only — skip non-item children (placeholders).
      Element? sibling;
      var node = item.nextElementSibling;
      while (node != null) {
        if (node.hasAttribute('data-sort-item')) {
          sibling = node;
          break;
        }
        node = node.nextElementSibling;
      }
      if (key == 'ArrowDown' && sibling != null) {
        list.insertBefore(item, sibling.nextElementSibling);
      } else if (key == 'ArrowUp') {
        node = item.previousElementSibling;
        while (node != null) {
          if (node.hasAttribute('data-sort-item')) {
            sibling = node;
            break;
          }
          node = node.previousElementSibling;
        }
        if (sibling != null) {
          list.insertBefore(item, sibling);
        }
      } else {
        return;
      }
      event.preventDefault();
      syncSortOrder(list);
      (item as HTMLElement).focus();
    }).toJS);

    pane.addEventListener('dragend', ((Event event) {
      sortDrag?.classList.remove('sort-dragging');
      sortDrag = null;
      final marked = pane.querySelectorAll('.sort-before,.sort-after');
      for (var i = 0; i < marked.length; i++) {
        final m = marked.item(i) as Element?;
        if (m != null) {
          m.classList
            ..remove('sort-before')
            ..remove('sort-after');
        }
      }
    }).toJS);

    // On-demand detail inspector: [data-detail] fetches JSON and
    // renders it generically into the scope's [data-detail-out].
    pane.addEventListener('click', ((Event event) {
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
        return;
      }
      final det = target.closest('[data-detail]');
      if (det == null) {
        return;
      }
      if (det.isA<HTMLAnchorElement>()) {
        event.preventDefault();
      }
      final url = det.getAttribute('data-detail');
      if (url == null || url.isEmpty) {
        return;
      }
      final scope = det.closest('[data-detail-scope]') ?? pane;
      final out = scope.querySelector('[data-detail-out]');
      if (out == null) {
        return;
      }
      // Templates may ship the panel hidden — reveal on first use.
      if (out.isA<HTMLElement>()) {
        (out as HTMLElement).style.display = '';
      }
      out.textContent = 'Loading…';
      unawaited(() async {
        try {
          final data = await locator.get<ApiClient>().getJson(url);
          if (!disposed) {
            out.innerHTML = _detailHtml(data, 0).toJS;
          }
        } catch (_) {
          if (!disposed) {
            out.textContent = 'Failed to load detail.';
          }
        }
      }());
    }).toJS);

    // Multipart uploads: [data-upload] posts the scope's file input
    // plus collected fields and widget vars.
    pane.addEventListener('click', ((Event event) {
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
        return;
      }
      final up = target.closest('[data-upload]');
      if (up == null) {
        return;
      }
      if (up.isA<HTMLAnchorElement>()) {
        event.preventDefault();
      }
      final url = up.getAttribute('data-upload');
      if (url == null || url.isEmpty) {
        return;
      }
      unawaited(_fireUpload(up, url));
    }).toJS);

    // Authenticated downloads: [data-download] streams the endpoint
    // through the API token into a browser save dialog.
    pane.addEventListener('click', ((Event event) {
      final target = event.target as Element?;
      if (target == null || !target.isA<Element>()) {
        return;
      }
      final dl = target.closest('[data-download]');
      if (dl == null) {
        return;
      }
      if (dl.isA<HTMLAnchorElement>()) {
        event.preventDefault();
      }
      final url = dl.getAttribute('data-download');
      if (url == null || url.isEmpty) {
        return;
      }
      unawaited(_fireDownload(dl, url));
    }).toJS);

    pane.addEventListener('input', onFieldInput.toJS);
    pane.addEventListener('change', onFieldInput.toJS);

    // Anti-autofill unlock: inputs armed readonly by the seed pass
    // (autocomplete="off" controls) become editable on focus. focusin
    // bubbles, so one delegated listener covers every guarded control.
    pane.addEventListener('focusin', ((Event event) {
      final target = event.target;
      if (target.isA<HTMLInputElement>()) {
        final ti = target as HTMLInputElement;
        if (ti.getAttribute('autocomplete') == 'off' && ti.readOnly) {
          ti.readOnly = false;
        }
      }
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
    if (autoPoll) {
      autoRefreshWidget(card, widgetId,
          Duration(seconds: pollSeconds), tick);
    }
  }());

  // Background template revalidation may deliver a newer version —
  // swap it in and re-render without a reload.
  final templateSub = TemplateService.onTemplateUpdated.listen((updated) {
    if (updated != templateKey || disposed) {
      return;
    }
    final fresh = TemplateService.peekCached(templateKey);
    if (fresh?.html == null) {
      return;
    }
    templateHtml = fresh!.html;
    templateSource = fresh.source;
    unawaited(tick());
  });

  onWidgetRemoved(card, () {
    disposed = true;
    templateSub.cancel();
  });
  return card;
}

/// Build the template context from config's `data` map + optional
/// `dataUrl`. Each endpoint is fetched independently; failures yield an
/// empty object for that key rather than killing the whole render.
Future<Map<String, dynamic>> _fetchContext(
    Map<String, dynamic> config, Map<String, String> vars) async {
  final api = locator.get<ApiClient>();
  final context = <String, dynamic>{};

  // Substitute {{var}} tokens in endpoint paths — e.g. a search box
  // bound via data-set="q" turns "/admin/venues?search={{q}}" into a
  // live-filtered fetch. Values are query-encoded.
  String resolvePath(String path) {
    var out = path;
    vars.forEach((k, v) {
      out = out.replaceAll('{{${k}}}',
          Uri.encodeQueryComponent(v));
    });
    // Unresolved vars (e.g. provider_id={{pid}} before the user picks
    // one) collapse to empty — backends treat empty as "default".
    return out.replaceAll(RegExp(r'\{\{[^}]+\}\}'), '');
  }

  final data = config['data'];
  if (data is Map) {
    await Future.wait(data.entries.map((e) async {
      final raw = e.value?.toString();
      if (raw == null || raw.isEmpty) {
        return;
      }
      try {
        // Decode generically — endpoints like /booking/admin/providers
        // return a bare JSON array, which getJson() (Map-only) rejects.
        context[e.key.toString()] =
            jsonDecode(await api.get(resolvePath(raw)));
      } catch (_) {
        context[e.key.toString()] = <String, dynamic>{};
      }
    }));
  }

  final dataUrl = config['dataUrl']?.toString();
  if (dataUrl != null && dataUrl.isNotEmpty) {
    try {
      final merged = await api.getJson(resolvePath(dataUrl));
      merged.forEach((k, v) => context[k] = v);
    } catch (_) {}
  }

  return context;
}

// ---------------------------------------------------------------------------
// Global declarative actions — same hook vocabulary as template widgets,
// but for elements rendered OUTSIDE a widget pane (e.g. raw HTML in `body`
// sections on public pages). Elements inside `.template-widget` cards are
// ignored; their pane-scoped handler owns them (including refresh).
// ---------------------------------------------------------------------------

bool _globalActionsWired = false;

/// Install the document-level [data-post] delegate once per app.
/// Safe to call repeatedly.
void wireGlobalTemplateActions() {
  if (_globalActionsWired) {
    return;
  }
  _globalActionsWired = true;
  document.addEventListener('click', ((Event event) {
    final target = event.target as Element?;
    if (target == null || !target.isA<Element>()) {
      return;
    }
    final actionable = target.closest('[data-post]');
    if (actionable == null) {
      return;
    }
    if (actionable.closest('.template-widget') != null) {
      return;
    }
    final url = actionable.getAttribute('data-post');
    if (url == null || url.isEmpty) {
      return;
    }
    if (actionable.isA<HTMLAnchorElement>()) {
      event.preventDefault();
    }
    final confirmMsg = actionable.getAttribute('data-confirm');
    if (confirmMsg != null &&
        confirmMsg.isNotEmpty &&
        !window.confirm(confirmMsg)) {
      return;
    }
    unawaited(_fireGlobalAction(actionable, url));
  }).toJS);
}

Map<String, dynamic> _globalCollectFields(Element el) {
  final scope = el.closest('[data-form]') ?? el.parentElement ?? el;
  final out = <String, dynamic>{};
  final fields =
      scope.querySelectorAll('input[name],select[name],textarea[name]');
  for (var i = 0; i < fields.length; i++) {
    final f = fields.item(i) as Element?;
    if (f == null) {
      continue;
    }
    final name = f.getAttribute('name');
    if (name == null || name.isEmpty || f.hasAttribute('disabled')) {
      continue;
    }
    final fi = f.isA<HTMLInputElement>() ? f as HTMLInputElement : null;
    final fs = f.isA<HTMLSelectElement>() ? f as HTMLSelectElement : null;
    final ft = f.isA<HTMLTextAreaElement>() ? f as HTMLTextAreaElement : null;
    if (fi != null && fi.type == 'file') {
      continue;
    }
    if (fi != null && (fi.type == 'checkbox' || fi.type == 'radio')) {
      out[name] = fi.checked ? '1' : '';
    } else if (fi != null) {
      out[name] = fi.value;
    } else if (fs != null) {
      out[name] = fs.value;
    } else if (ft != null) {
      out[name] = ft.value;
    }
  }
  return out;
}

Future<void> _fireGlobalAction(Element el, String url) async {
  try {
    final api = locator.get<ApiClient>();
    final method = (el.getAttribute('data-method') ?? 'POST').toUpperCase();
    final promptMsg = el.getAttribute('data-prompt');
    String? promptValue;
    if (promptMsg != null && promptMsg.isNotEmpty) {
      promptValue = window.prompt(
          promptMsg, el.getAttribute('data-prompt-default') ?? '');
      if (promptValue == null) {
        return;
      }
    }
    Map<String, dynamic>? body;
    if (el.hasAttribute('data-collect')) {
      body = _globalCollectFields(el);
    }
    final bodyAttr = el.getAttribute('data-body');
    if ((bodyAttr != null && bodyAttr.trim().isNotEmpty) ||
        promptValue != null) {
      body ??= <String, dynamic>{};
      if (bodyAttr != null && bodyAttr.trim().isNotEmpty) {
        try {
          final decoded = jsonDecode(bodyAttr);
          if (decoded is Map) {
            body = {...Map<String, dynamic>.from(decoded), ...body};
          }
        } catch (_) {}
      }
      if (promptValue != null && promptValue.trim().isNotEmpty) {
        body![el.getAttribute('data-prompt-field') ?? 'value'] =
            promptValue.trim();
      }
    } else if (body != null && body.isEmpty) {
      body = null;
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
    // Optional success feedback: data-done swaps the element's label;
    // data-redirect navigates (post-login landing, etc.).
    final redirect = el.getAttribute('data-redirect');
    if (redirect != null && redirect.isNotEmpty) {
      window.location.href = redirect;
      return;
    }
    final done = el.getAttribute('data-done');
    if (done != null && done.isNotEmpty) {
      el.textContent = done;
    }
    window.dispatchEvent(CustomEvent('trellis:action-done',
        CustomEventInit(detail: {'url': url}.jsify())));
  } catch (_) {
    // Optional failure feedback: data-fail swaps the element's label.
    final fail = el.getAttribute('data-fail');
    if (fail != null && fail.isNotEmpty) {
      el.textContent = fail;
    }
  }
}

// ---------------------------------------------------------------------------
// DOM morphing — reconcile [oldParent]'s children against [newParent]'s
// (a parsed template fragment) in place. Elements with the same tag are
// updated attribute-by-attribute and recursed into; text/comment nodes
// update their data; anything else is inserted, removed, or replaced.
// A short lookahead lets pure insertions/deletions reuse the existing
// subtree instead of rebuilding it, which preserves focus, scroll
// position, and input state across data refreshes.
// ---------------------------------------------------------------------------

bool _sameNode(Node a, Node b) {
  if (a.nodeType != b.nodeType) {
    return false;
  }
  // package:web types erase to JSObject on dart2wasm — `is Element` is
  // true for every node, so type tests must go through isA (instanceof).
  if (a.isA<Element>() && b.isA<Element>()) {
    return (a as Element).tagName == (b as Element).tagName;
  }
  return true;
}

void _morphNode(Node oldNode, Node newNode) {
  if (oldNode.isA<Element>() && newNode.isA<Element>()) {
    _morphAttributes(oldNode as Element, newNode as Element);
    _morphChildren(oldNode, newNode);
  } else if (oldNode.isA<CharacterData>() &&
      newNode.isA<CharacterData>()) {
    final oldData = (oldNode as CharacterData).data;
    final newData = (newNode as CharacterData).data;
    if (oldData != newData) {
      // ignore: unnecessary_cast
      (oldNode as CharacterData).data = newData;
    }
  }
}

void _morphAttributes(Element oldEl, Element newEl) {
  final oldAttrs = oldEl.attributes;
  final stale = <String>[];
  for (var i = 0; i < oldAttrs.length; i++) {
    final a = oldAttrs.item(i);
    if (a != null && !newEl.hasAttribute(a.name)) {
      stale.add(a.name);
    }
  }
  for (final name in stale) {
    oldEl.removeAttribute(name);
  }
  final newAttrs = newEl.attributes;
  for (var i = 0; i < newAttrs.length; i++) {
    final a = newAttrs.item(i);
    if (a != null && oldEl.getAttribute(a.name) != a.value) {
      oldEl.setAttribute(a.name, a.value);
    }
  }
}

void _morphChildren(Node oldParent, Node newParent) {
  // Snapshot — childNodes is live and nodes move as we adopt them.
  final newKids = <Node>[];
  final nn = newParent.childNodes;
  for (var i = 0; i < nn.length; i++) {
    final n = nn.item(i);
    if (n != null) {
      newKids.add(n);
    }
  }

  Node? oldChild = oldParent.firstChild;
  for (final newChild in newKids) {
    if (oldChild == null) {
      oldParent.appendChild(newChild);
      continue;
    }
    if (_sameNode(oldChild, newChild)) {
      _morphNode(oldChild, newChild);
      oldChild = oldChild.nextSibling;
      continue;
    }
    // Look ahead a few siblings for a structural match — distinguishes
    // "this node was inserted" (keep walking) from "this node changed"
    // (replace). Avoids discarding subtrees on pure insertions.
    Node? match = oldChild.nextSibling;
    var look = 0;
    while (match != null && look < 6 && !_sameNode(match, newChild)) {
      match = match.nextSibling;
      look++;
    }
    if (match != null) {
      while (oldChild != match) {
        final next = oldChild?.nextSibling;
        if (oldChild != null) {
          oldParent.removeChild(oldChild);
        }
        oldChild = next;
      }
      final matched = oldChild!;
      _morphNode(matched, newChild);
      oldChild = matched.nextSibling;
    } else {
      oldParent.insertBefore(newChild, oldChild);
    }
  }
  while (oldChild != null) {
    final next = oldChild.nextSibling;
    oldParent.removeChild(oldChild);
    oldChild = next;
  }
}

