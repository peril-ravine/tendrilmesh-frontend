import 'dart:async';
import 'dart:convert';

import 'package:web/web.dart' as web;
import 'package:tendrilmesh_shared/tendrilmesh_shared.dart';

import 'bundled_templates.dart';

/// Result of resolving a widget template.
class TemplateResult {
  const TemplateResult(this.html, this.source);

  /// Null when neither server nor bundle has the template.
  final String? html;

  /// Where the template came from: `site`, `file`, `cache`, `peer`,
  /// `bundled`, or `none`.
  final String source;
}

/// A template cached client-side, persisted to localStorage so dashboard
/// reloads render instantly instead of refetching every template.
class _CachedTemplate {
  const _CachedTemplate(
      {required this.v, required this.html, required this.source});

  /// Server content hash (`v` from /templates/{key}); empty for bundled.
  final String v;
  final String html;
  final String source;

  Map<String, dynamic> toJson() =>
      {'v': v, 'html': html, 'source': source};

  static _CachedTemplate? fromJson(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final html = raw['html'];
    if (html is! String || html.isEmpty) {
      return null;
    }
    return _CachedTemplate(
      v: raw['v']?.toString() ?? '',
      html: html,
      source: raw['source']?.toString() ?? 'cache',
    );
  }
}

/// Fetches server-driven widget templates (G.1), cached in localStorage.
///
/// Cache hits return immediately; a background revalidation (deduped to
/// once per [_revalidateAfter] per key) fetches `/templates/{key}` and,
/// when the server's `v` hash differs, updates the cache and emits
/// [onTemplateUpdated] so mounted widgets re-render in place. The node
/// resolves site-definition overrides → local files → trusted peers;
/// bundled copies remain the offline/first-load fallback.
class TemplateService {
  static const _lsPrefix = 'tendrilmesh_tpl_';
  static const _revalidateAfter = Duration(seconds: 30);

  static final Map<String, _CachedTemplate> _memory = {};
  static final Map<String, DateTime> _lastRevalidate = {};

  /// Extra bundled templates registered by optional packages
  /// (e.g. tendrilmesh_village) — merged over [bundledTemplates] so server
  /// fetches still win and package templates fill gaps.
  static final Map<String, String> extraBundled = {};
  static final StreamController<String> _updates =
      StreamController<String>.broadcast();

  /// Emits a template key when revalidation finds a newer version.
  static Stream<String> get onTemplateUpdated => _updates.stream;

  late final ApiClient _apiClient;

  TemplateService() {
    _apiClient = locator.get<ApiClient>();
  }

  /// Fetch [key]'s template HTML. Cache hits resolve instantly while a
  /// background revalidation refreshes stale entries. Never throws —
  /// misses degrade to the bundled copy, then to null html/`none`.
  Future<TemplateResult> fetch(String key) async {
    final cached = _read(key);
    if (cached != null) {
      _maybeRevalidate(key, cached);
      return TemplateResult(cached.html, cached.source);
    }
    return _fetchRemote(key);
  }

  /// Synchronous cache peek — used by widgets re-rendering after
  /// [onTemplateUpdated].
  static TemplateResult? peekCached(String key) {
    final c = _memory[key] ?? _readStorage(key);
    return c == null ? null : TemplateResult(c.html, c.source);
  }

  /// Render a **mini-template** — a cached fragment template filled with
  /// caller-supplied data. This is the service-side counterpart to
  /// [TemplateWidget]'s whole-pane rendering: a service (journal feed,
  /// chat line, notification row) fetches its data, calls this per item,
  /// and inserts the returned HTML into an existing DOM node — no widget
  /// re-render, no full redraw. Returns null when the template is
  /// unavailable (caller should skip or degrade gracefully).
  Future<String?> renderFragment(
      String key, Map<String, dynamic> context) async {
    final res = await fetch(key);
    final html = res.html;
    if (html == null || html.isEmpty) {
      return null;
    }
    return TemplateRenderer.render(html, context);
  }

  /// Synchronous fragment render against the warm cache — for hot paths
  /// (realtime events) where awaiting a fetch would add latency. Returns
  /// null when the template hasn't been fetched yet; callers should
  /// `await fetch(key)` once up front, then use this per event.
  static String? renderFragmentCached(
      String key, Map<String, dynamic> context) {
    final res = peekCached(key);
    final html = res?.html;
    if (html == null || html.isEmpty) {
      return null;
    }
    return TemplateRenderer.render(html, context);
  }

  Future<TemplateResult> _fetchRemote(String key) async {
    try {
      final data = await _apiClient.getJson('/templates/$key');
      final html = data['html'];
      if (html is String && html.isNotEmpty) {
        final source = data['source']?.toString() ?? 'server';
        _write(key, data['v']?.toString() ?? '', html, source);
        return TemplateResult(html, source);
      }
    } catch (_) {
      // Node unreachable or template unknown — try the bundle.
    }
    final bundled = bundledTemplates[key] ?? extraBundled[key];
    if (bundled != null) {
      // Cache the fallback too — revalidation upgrades it to the server
      // copy (and notifies listeners) when the node is reachable.
      _write(key, '', bundled, 'bundled');
      return TemplateResult(bundled, 'bundled');
    }
    return const TemplateResult(null, 'none');
  }

  void _maybeRevalidate(String key, _CachedTemplate cached) {
    final last = _lastRevalidate[key];
    if (last != null &&
        DateTime.now().difference(last) < _revalidateAfter) {
      return;
    }
    _lastRevalidate[key] = DateTime.now();
    unawaited(() async {
      try {
        final data = await _apiClient.getJson('/templates/$key');
        final html = data['html'];
        if (html is! String || html.isEmpty) {
          return;
        }
        final v = data['v']?.toString() ?? '';
        if (v == cached.v && cached.source != 'bundled') {
          return;
        }
        _write(key, v, html, data['source']?.toString() ?? 'server');
        _updates.add(key);
      } catch (_) {
        // Offline or unknown — keep serving the cached copy.
      }
    }());
  }

  static _CachedTemplate? _read(String key) {
    final m = _memory[key];
    if (m != null) {
      return m;
    }
    final s = _readStorage(key);
    if (s != null) {
      _memory[key] = s;
    }
    return s;
  }

  static _CachedTemplate? _readStorage(String key) {
    try {
      final raw = web.window.localStorage.getItem('$_lsPrefix$key');
      if (raw == null) {
        return null;
      }
      return _CachedTemplate.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  static void _write(String key, String v, String html, String source) {
    final c = _CachedTemplate(v: v, html: html, source: source);
    _memory[key] = c;
    try {
      web.window.localStorage
          .setItem('$_lsPrefix$key', jsonEncode(c.toJson()));
    } catch (_) {
      // Storage full/unavailable — the in-memory copy still serves.
    }
  }
}
