library tendrilmesh_shared.application.bind_service;

import 'dart:async';
import 'dart:js_interop';
import 'dart:math';

import 'package:web/web.dart' as web;

import '../../widgets/templates/template_service.dart';
import '../../infrastructure/logger.dart';
import 'realtime_service.dart';
import 'service_locator.dart';

final _log = TendrilMeshLogger.scope('bind');

/// Fetches bound data for a set of keys — the host app wires this to
/// its API (e.g. `GET /api/bind?keys=…`). Returns the `bind_data`
/// map: `{key: scalar | {template, rows} | chart payload}`.
typedef BindFetcher =
    Future<Map<String, dynamic>> Function(Set<String> keys);

/// Render-on-change data binding — the TendrilMesh port of the 2015–17
/// prototype's `bind-data`/`fetchData`/`update_bind_elements` model
/// (see Roadmap Workstream K).
///
/// Views declare what they want with `[data-bind="key"]` attributes
/// instead of imperatively loading lists and re-rendering shells.
/// [glean] scans the DOM into a key→elements registry; [refresh]
/// pulls all registered keys in one request; [apply] writes each
/// target **only when its content actually differs** — a quiet poll
/// produces zero DOM writes.
///
/// Payload shapes per key:
///   scalar            → textContent (inputs get .value)
///   {template, rows}  → each row rendered through the named
///                       TemplateService fragment, concatenated
///   {items|rows|data} → list payload for a key registered via
///                       [registerRows]; template + row mapping are
///                       client-owned
///   chart payload     → routed to a handler registered via
///                       [registerChart]; no DOM write
///
/// Bound lists are written as innerHTML, so per-row Dart listeners
/// cannot survive — interactive rows declare `data-action` and the
/// service dispatches clicks through [onAction] (the prototype's
/// conductor action bus, reduced to click delegation).
class BindService {
  BindService({
    required BindFetcher fetcher,
    this.stagger = true,
    this.flash = true,
  }) : _fetcher = fetcher {
    // Server-side template updates repaint bound rows in place.
    TemplateService.onTemplateUpdated.listen((_) => reapply());
  }

  final BindFetcher _fetcher;

  /// Prototype behavior: bound updates land with a small random
  /// stagger so a batch feels alive rather than instantaneous.
  final bool stagger;

  /// Adds `.tendrilmesh-bind-flash` to nodes whose content changed.
  final bool flash;

  final Map<String, List<web.Element>> _targets = {};
  final Map<String, void Function(Map<String, dynamic>)> _charts = {};
  final Map<String, void Function(Map<String, dynamic>)> _mapHandlers = {};
  final Map<String, _RowSpec> _rowSpecs = {};
  final Map<String, void Function(web.Element, web.Event)> _actions = {};
  final Map<String, dynamic> _cache = {};

  /// Last content written per element. Comparing against live
  /// `innerHTML` doesn't work — the browser normalizes markup on
  /// read-back (`checked` → `checked=""`, attribute order, entities),
  /// so it never equals the raw rendered string and every poll would
  /// look like a diff. The prototype stored `old_val` for the same
  /// reason; we store it per element.
  final Map<web.Element, String> _written = {};
  final Set<String> _warmingTemplates = {};
  final Set<String> _warmedTemplates = {};
  bool _delegationInstalled = false;
  DateTime? _lastFetch;

  /// Post-render refreshes within this window reuse the cached
  /// payload instead of refetching — view loads `ensure()` first,
  /// then the render hook's refresh applies the same data.
  static const Duration freshWindow = Duration(seconds: 2);
  final Random _rng = Random();
  Timer? _pollTimer;

  /// All currently-bound keys.
  Set<String> get keys => _targets.keys.toSet();

  int get targetCount =>
      _targets.values.fold(0, (n, l) => n + l.length);

  // ------------------------------------------------ registry

  /// Scan [root] (default: whole document) for `[data-bind]`
  /// attributes and (re)build the key→elements registry. Elements may
  /// carry several space-separated keys. Detached elements are
  /// pruned first so removed rows stop receiving writes.
  int glean([web.Element? root]) {
    prune();
    final scope = root ?? web.document.documentElement!;
    final nodes = scope.querySelectorAll('[data-bind]');
    for (var i = 0; i < nodes.length; i++) {
      final el = nodes.item(i);
      if (el is! web.Element) continue;
      final spec = el.getAttribute('data-bind') ?? '';
      for (final key in spec.split(RegExp(r'\s+'))) {
        if (key.isEmpty) continue;
        final list = _targets[key] ??= <web.Element>[];
        if (!list.contains(el)) list.add(el);
      }
    }
    return _targets.length;
  }

  /// Drop registry entries whose elements left the DOM.
  void prune() {
    _targets.removeWhere((_, els) {
      els.removeWhere((el) => !el.isConnected);
      return els.isEmpty;
    });
    _written.removeWhere((el, _) => !el.isConnected);
  }

  /// Register a chart handler for [key] — the payload is passed
  /// through untouched; the handler owns its own change detection
  /// (prototype's `chartCtl.update` contract).
  void registerChart(
      String key, void Function(Map<String, dynamic>) handler) {
    _charts[key] = handler;
  }

  void unregisterChart(String key) => _charts.remove(key);

  /// Register a handler for composite map payloads (e.g. the calendar's
  /// `{events, feeds}`). Unlike [registerChart], the key is fetched
  /// only while a `[data-bind]` target for it is on screen — the
  /// handler owns change detection and repainting; the target element
  /// itself is never written.
  void registerMapHandler(
      String key, void Function(Map<String, dynamic>) handler) {
    _mapHandlers[key] = handler;
  }

  void unregisterMapHandler(String key) => _mapHandlers.remove(key);

  /// Register how a list key renders: [template] is the
  /// TemplateService fragment; [mapRow] transforms each raw row into
  /// template vars (computed labels, client state like `selected`).
  /// Rows may carry `data-action` for delegated clicks.
  void registerRows(
    String key, {
    required String template,
    Map<String, dynamic> Function(Map<String, dynamic> row)? mapRow,
  }) {
    _rowSpecs[key] = _RowSpec(template, mapRow);
  }

  void unregisterRows(String key) => _rowSpecs.remove(key);

  /// Delegated action handler — bound rows put `data-action="name"`
  /// on interactive elements; clicks bubble to one document listener.
  /// The element is passed so the handler can read `data-*` args.
  void onAction(
      String action, void Function(web.Element el, web.Event ev) handler) {
    _actions[action] = handler;
    _installDelegation();
  }

  void _installDelegation() {
    if (_delegationInstalled) return;
    _delegationInstalled = true;
    web.document.addEventListener('click', ((web.Event ev) {
      final target = ev.target;
      // nodeType == 1 (Element) — `is web.Element` doesn't
      // discriminate under dart2wasm, but nodeType is a real read.
      web.Element? el;
      if (target is web.Node && target.nodeType == 1) {
        el = target as web.Element;
      } else if (target is web.Node) {
        el = target.parentElement;
      }
      final hit = el?.closest('[data-action]');
      if (hit == null) return;
      final action = hit.getAttribute('data-action');
      final handler = action == null ? null : _actions[action];
      if (handler != null) handler(hit, ev);
    }).toJS);
  }

  // ------------------------------------------------ fetch + apply

  /// Fetch every registered key and apply the result. Safe to call
  /// from poll timers and realtime events; failures keep the last
  /// applied state. Within [freshWindow] of the last fetch, cached
  /// payloads are re-applied without a request unless [force].
  Future<void> refresh({bool force = false}) =>
      _sync(force: force);

  /// Fetch [keys] even without DOM targets — preloads view data
  /// before first render; results are cached so the post-render
  /// [refresh] applies them without a second request.
  Future<void> ensure(Set<String> keys) =>
      _sync(extra: keys, force: true);

  /// Re-apply cached payloads with no fetch — for client-state
  /// changes (selection, computed flags) that alter row rendering.
  void reapply() => apply(_cache);

  /// Drop a key's cached payload so the next [refresh] fetches it —
  /// call after imperative mutations that bypass the bind channel.
  void invalidate(String key) => _cache.remove(key);

  Future<void> _sync({Set<String>? extra, bool force = false}) async {
    final wanted = <String>{..._targets.keys, ..._charts.keys, ...?extra};
    if (wanted.isEmpty) return;
    // Warm row templates up front so the apply below can render —
    // renderFragmentCached is synchronous and returns null while cold.
    for (final key in wanted) {
      final spec = _rowSpecs[key];
      if (spec != null) _warmTemplate(spec.template);
    }
    final fresh = !force &&
        _lastFetch != null &&
        DateTime.now().difference(_lastFetch!) < freshWindow &&
        wanted.every(_cache.containsKey);
    if (fresh) {
      apply(_cache);
      return;
    }
    try {
      final data = await _fetcher(wanted);
      data.forEach((k, v) => _cache[k] = v);
      _lastFetch = DateTime.now();
      apply(data);
    } catch (e) {
      _log.warn('bind refresh failed: $e');
    }
  }

  /// Apply a `bind_data` map — the same shape the fetcher returns.
  /// Only keys present in the registry are touched; unknown keys are
  /// ignored. DOM writes happen only on content diff.
  void apply(Map<String, dynamic> data) {
    data.forEach((key, payload) {
      _cache[key] = payload;
      final chart = _charts[key];
      if (chart != null && payload is Map) {
        chart(payload.cast<String, dynamic>());
        return;
      }
      final mapHandler = _mapHandlers[key];
      if (mapHandler != null && payload is Map) {
        mapHandler(payload.cast<String, dynamic>());
        return;
      }
      final els = _targets[key];
      if (els == null || els.isEmpty) return;
      final spec = _rowSpecs[key];
      final rendered = spec != null
          ? _renderRows(spec, payload)
          : _renderPayload(key, payload);
      if (rendered == null) return;
      // Row specs and {template,…} payloads are trusted HTML;
      // scalars go through textContent so user data can't inject.
      final isHtml = spec != null ||
          (payload is Map && payload['template'] != null);
      for (final el in List.of(els)) {
        _scheduleWrite(el, rendered, isHtml: isHtml);
      }
    });
  }

  /// Render one bind payload to the string a target should display.
  /// Returns null for shapes we don't handle.
  String? _renderPayload(String key, dynamic payload) {
    if (payload == null) return '';
    if (payload is String || payload is num || payload is bool) {
      return '$payload';
    }
    if (payload is Map) {
      final tpl = payload['template'];
      final rows = payload['rows'] ?? payload['data'];
      if (tpl is String && rows is List) {
        _warmTemplate(tpl);
        final buf = StringBuffer();
        var rendered = 0;
        for (final row in rows) {
          if (row is Map) {
            final html = TemplateService.renderFragmentCached(
                tpl, row.cast<String, dynamic>());
            if (html != null) {
              buf.write(html);
              rendered++;
            }
          }
        }
        if (rows.isNotEmpty && rendered == 0) return null;
        return buf.toString();
      }
      if (payload['html'] != null) return '${payload['html']}';
      if (payload['value'] != null) return '${payload['value']}';
    }
    _log.warn('bind "$key": unhandled payload $payload');
    return null;
  }

  /// Render a registered row-spec payload to concatenated row HTML.
  /// Accepts a bare list or a map carrying `items`/`rows`/`data`.
  String? _renderRows(_RowSpec spec, dynamic payload) {
    List<dynamic>? rows;
    if (payload is List) {
      rows = payload;
    } else if (payload is Map) {
      for (final k in const ['items', 'rows', 'data']) {
        final v = payload[k];
        if (v is List) {
          rows = v;
          break;
        }
      }
    }
    if (rows == null) {
      _log.warn('bind rows: no list in payload ${payload.runtimeType}');
      return null;
    }
    _warmTemplate(spec.template);
    final buf = StringBuffer();
    var rendered = 0;
    for (final row in rows) {
      if (row is! Map) continue;
      final vars = spec.mapRow?.call(row.cast<String, dynamic>()) ??
          row.cast<String, dynamic>();
      final html = TemplateService.renderFragmentCached(
          spec.template, vars);
      if (html != null) {
        buf.write(html);
        rendered++;
      }
    }
    // Rows present but template still cold — skip the write entirely
    // rather than painting an empty list; _warmTemplate's reapply()
    // fills it in when the template lands. A genuinely empty list
    // (rows == []) still renders '' so empty-state hints can show.
    if (rows.isNotEmpty && rendered == 0) return null;
    return buf.toString();
  }

  void _warmTemplate(String tpl) {
    // Warm once per session — TemplateService revalidates stale
    // copies itself and emits onTemplateUpdated, which we subscribe
    // to in the constructor. Refetching here would loop: fetch →
    // reapply → renderRows → warm → fetch…
    if (_warmedTemplates.contains(tpl) ||
        !_warmingTemplates.add(tpl)) {
      return;
    }
    unawaited(TemplateService().fetch(tpl).then((_) {
      _warmingTemplates.remove(tpl);
      _warmedTemplates.add(tpl);
      // Rows that rendered empty while the template was cold get
      // repainted as soon as it lands — no waiting for the next poll.
      reapply();
    }));
  }

  // ------------------------------------------------ DOM writes

  void _scheduleWrite(web.Element el, String content,
      {required bool isHtml}) {
    // Mark targets as bound-once-applied so views can distinguish
    // "loading" from "genuinely empty" (e.g. :empty + .office-bind-empty).
    if (!el.classList.contains('tendrilmesh-bind-loaded')) {
      el.classList.add('tendrilmesh-bind-loaded');
    }
    final delay = stagger ? _rng.nextInt(250) : 0;
    if (delay == 0) {
      _write(el, content, isHtml: isHtml);
    } else {
      Timer(Duration(milliseconds: delay),
          () => _write(el, content, isHtml: isHtml));
    }
  }

  /// The prototype's core rule: touch the DOM only when the rendered
  /// content differs from what's already there.
  void _write(web.Element el, String content, {required bool isHtml}) {
    if (!el.isConnected) return;
    // NB: `is web.HTMLInputElement` does NOT discriminate in
    // dart2wasm — every DOM object passes. Dispatch on tagName, which
    // is a real string read, then cast for the typed .value setter.
    final tag = el.tagName.toUpperCase();
    if (tag == 'INPUT' || tag == 'TEXTAREA' || tag == 'SELECT') {
      final input = el as web.HTMLInputElement;
      if (input.value != content) {
        input.value = content;
        _flashEl(el);
      }
      return;
    }
    if (isHtml) {
      // Fast path: we already wrote exactly this — zero DOM ops.
      if (_written[el] == content) return;
      // First write: skip if the DOM already shows it (e.g. SSR).
      if (el.innerHTML != content) {
        el.innerHTML = content.toJS;
        _flashEl(el);
      }
      _written[el] = content;
    } else {
      if (_written[el] == content) return;
      if (el.textContent != content) {
        el.textContent = content;
        _flashEl(el);
      }
      _written[el] = content;
    }
  }

  void _flashEl(web.Element el) {
    if (!flash) return;
    el.classList.add('tendrilmesh-bind-flash');
    Timer(const Duration(seconds: 4), () {
      if (el.isConnected) el.classList.remove('tendrilmesh-bind-flash');
    });
  }

  // ------------------------------------------------ polling

  /// Start periodic refresh — skips hidden tabs like WidgetPoller and
  /// stays dormant while the realtime socket is live (mutations already
  /// arrive as broadcasts; polling is the no-socket fallback).
  /// Call [refresh] manually from realtime events for instant updates.
  void startPolling({Duration interval = const Duration(seconds: 30)}) {
    stopPolling();
    _pollTimer = Timer.periodic(interval, (_) {
      if (web.document.hidden || _socketLive()) return;
      unawaited(refresh());
    });
  }

  /// Whether the realtime transport is currently connected. Missing
  /// locator/service (isolated tests) reads as "not live" so polling
  /// still runs.
  bool _socketLive() {
    try {
      return locator.get<RealtimeService>().isLive;
    } catch (_) {
      return false;
    }
  }

  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  void dispose() {
    stopPolling();
    _targets.clear();
    _charts.clear();
    _mapHandlers.clear();
    _rowSpecs.clear();
    _cache.clear();
  }
}

/// Client-side render spec for a list bind key.
class _RowSpec {
  const _RowSpec(this.template, this.mapRow);

  final String template;
  final Map<String, dynamic> Function(Map<String, dynamic> row)? mapRow;
}
