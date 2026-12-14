library tendrilmesh_shared.application.dependency_service;

import 'dart:async';
import 'dart:convert';

import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import 'realtime_service.dart';
import 'service_locator.dart';

/// Built-in dependency specs for dashboard widget app ids — surfaces
/// that only exist while a node feature is enabled. Explicit site-def
/// `requires` and registry specs take precedence over these.
const Map<String, Map<String, dynamic>> widgetDependencies = {
  'digital_commons': {
    'endpoint': '/digital-commons/enabled',
    'path': 'enabled',
    'expect': true,
  },
  // Bulletin is a site-def opt-in (`bulletin: true`) or rides the
  // social flag — the probe 404s on gated nodes so the widget hides.
  'bulletin_board': {
    'endpoint': '/social/bulletin/info',
    'path': 'enabled',
    'expect': true,
  },
};

/// Generic "requires" dependency for dashboard widgets and OPA tabs.
///
/// A widget or tab can declare that it only exists while some backend
/// state holds — e.g. the village surfaces only make sense while the
/// village is hosted. The spec is plain JSON so site definitions can
/// express it without code changes:
///
/// ```json
/// "requires": { "endpoint": "/village/info", "path": "hosted", "expect": true }
/// ```
///
/// - `endpoint` (required): GET path polled for the dependency state.
/// - `path` (optional): dotted path into the JSON response
///   (`"village.hosted"`, `"summary.total"`). Absent → any successful
///   response counts as met.
/// - `expect` (optional, default `true`): the value at [path] must equal
///   this (bool/num/string/null compare). The literal `'nonempty'`
///   matches any non-empty List/Map/String (or any num) — for "the
///   surface exists only while the backend has data" probes. With no
///   `path`, the response root itself is the value (bare-list
///   endpoints like `/api/booking/services` work).
///
/// Results are cached briefly; any server mutation broadcast invalidates
/// the cache so a toggle (host/unhost, feature flag, …) propagates
/// without a reload. Endpoint errors evaluate as unmet — same fail
/// semantics as the OPA tab probes.
class DependencyService {
  DependencyService._();
  static final DependencyService instance = DependencyService._();

  static const Duration _ttl = Duration(seconds: 30);

  final Map<String, ({bool met, DateTime at})> _cache = {};
  bool _liveWired = false;

  /// Last known state for [spec] without fetching — null when the spec
  /// has never been evaluated (or the cache expired).
  bool? peek(Map<String, dynamic> spec) {
    final entry = _cache[_key(spec)];
    if (entry == null) return null;
    if (DateTime.now().difference(entry.at) >= _ttl) return null;
    return entry.met;
  }

  /// Evaluate [spec] against the live API, using the cache unless
  /// [force] is set. Returns false for malformed specs and request
  /// failures.
  Future<bool> evaluate(Map<String, dynamic> spec,
      {bool force = false}) async {
    final key = _key(spec);
    if (!force) {
      final entry = _cache[key];
      if (entry != null &&
          DateTime.now().difference(entry.at) < _ttl) {
        return entry.met;
      }
    }

    _wireLiveInvalidation();

    var met = false;
    final endpoint = spec['endpoint']?.toString() ?? '';
    if (endpoint.isNotEmpty) {
      try {
        final api = locator.get<ApiClient>();
        final body = await api.get(endpoint);
        met = _matches(body, spec);
      } catch (e) {
        TendrilMeshLogger.debug('Dependency check failed ($endpoint): $e');
        met = false;
      }
    }

    _cache[key] = (met: met, at: DateTime.now());
    return met;
  }

  /// Drop all cached states — called on mutation broadcasts and after
  /// local actions that flip a dependency (e.g. the host toggle).
  void invalidate() => _cache.clear();

  /// Does the spec hold for a cached evaluation? Convenience for sync
  /// call sites that already ran [evaluate].
  bool cachedMet(Map<String, dynamic> spec) => peek(spec) ?? false;

  String _key(Map<String, dynamic> spec) =>
      '${spec['endpoint']}|${spec['path'] ?? ''}|${spec['expect']}';

  bool _matches(String body, Map<String, dynamic> spec) {
    final path = spec['path']?.toString();
    final hasPath = path != null && path.isNotEmpty;
    final hasExpect = spec.containsKey('expect');

    // No path and no expect → any successful response counts as met.
    if (!hasPath && !hasExpect) return true;

    final dynamic decoded;
    try {
      decoded = jsonDecode(body);
    } catch (_) {
      return false;
    }

    Object? value = decoded;
    if (hasPath) {
      if (value is! Map) return false;
      for (final seg in path.split('.')) {
        if (value is! Map || !value.containsKey(seg)) return false;
        value = value[seg];
      }
    }

    // Documented default: absent `expect` means `true`.
    final expect = hasExpect ? spec['expect'] : true;
    if (expect == 'nonempty') return _isNonEmpty(value);
    return _looseEquals(value, expect);
  }

  /// The `'nonempty'` expect: a List/Map/String with items, or any
  /// num (0 is still a value). Null/empty/bool-false do not count.
  bool _isNonEmpty(Object? v) {
    if (v is List) return v.isNotEmpty;
    if (v is Map) return v.isNotEmpty;
    if (v is String) return v.isNotEmpty;
    return v is num;
  }

  /// JSON values compare loosely: `1` matches `1.0`, `"true"` does not
  /// match `true`.
  bool _looseEquals(Object? a, Object? b) {
    if (a is num && b is num) return a == b;
    return a == b;
  }

  /// Invalidate cached states whenever the server broadcasts a mutation
  /// or config change, so dependency flips propagate without reloads.
  void _wireLiveInvalidation() {
    if (_liveWired) return;
    _liveWired = true;
    RealtimeService? realtime;
    try {
      realtime = locator.get<RealtimeService>();
    } catch (_) {
      return;
    }
    if (!realtime.isLive) return;
    final domain = Uri.base.host;
    for (final channel in [
      'content-updates.$domain',
      'site-updates.$domain',
      'social-updates.$domain',
      'orgs-updates.$domain',
      'village-updates.$domain',
    ]) {
      realtime.subscribe(channel);
    }
    realtime.events.listen((event) {
      final name = (event['event'] ?? event['type'])?.toString() ?? '';
      if (name == 'content.updated' ||
          name == 'config-updated' ||
          name == 'page-changed' ||
          name == 'social.updated' ||
          name == 'orgs.updated' ||
          name == 'village-updated') {
        invalidate();
      }
    });
  }
}
