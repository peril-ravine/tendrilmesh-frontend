library tendrilmesh_shared.application.analytics_service;

import 'dart:math';
import 'package:web/web.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';

/// Emits analytics events from the public renderer to the ingestion endpoint
/// (`POST /analytics/event`, public + rate-limited server-side).
///
/// Fire-and-forget: analytics must never block or break page rendering, so all
/// failures are swallowed with a debug log. A per-browser session id is kept in
/// localStorage so the backend can compute unique sessions.
class AnalyticsService {
  final ApiClient _apiClient;

  /// Valid event types accepted by the backend (mirror of AnalyticsEvent).
  static const Set<String> eventTypes = {
    'pageview',
    'click',
    'session_start',
    'session_end',
  };

  AnalyticsService(this._apiClient);

  /// Stable per-browser session id (generated once, persisted). Pure getter —
  /// no side effects (call [start] to emit session_start).
  String get sessionId {
    final storage = window.localStorage;
    var id = storage.getItem('tendrilmesh_session_id');
    if (id == null) {
      id = _generateSessionId();
      storage.setItem('tendrilmesh_session_id', id);
    }
    return id;
  }

  /// Begin an analytics session: ensures the session id exists and, if this is
  /// a brand-new session, emits `session_start`. Safe to call on every load.
  void start() {
    final storage = window.localStorage;
    final isNew = storage.getItem('tendrilmesh_session_id') == null;
    // Touch the getter to lazily create the id.
    final _ = sessionId;
    if (isNew) {
      track('session_start');
    }
  }

  /// Record a pageview for the current path.
  void trackPageview([String? pageSlug]) {
    track('pageview', pageSlug: pageSlug ?? window.location.pathname);
  }

  /// Emit an analytics event. Unknown types are ignored.
  void track(String eventType, {String? pageSlug, Map<String, dynamic>? metadata}) {
    if (!eventTypes.contains(eventType)) {
      TendrilMeshLogger.debug('Ignoring unknown analytics event: $eventType');
      return;
    }

    final body = <String, dynamic>{
      'event_type': eventType,
      'session_id': sessionId,
      if (pageSlug != null) 'page_slug': pageSlug,
      if (window.document.referrer.isNotEmpty)
        'referrer': window.document.referrer,
      if (metadata != null) 'metadata': metadata,
    };

    // Fire-and-forget; never surface errors to the caller.
    _apiClient.post('/analytics/event', body: body).catchError((e) {
      TendrilMeshLogger.debug('Analytics event failed (ignored): $e');
      return '';
    });
  }

  String _generateSessionId() {
    final rand = Random();
    final ts = DateTime.now().millisecondsSinceEpoch.toRadixString(16);
    final suffix = List.generate(8, (_) => rand.nextInt(16).toRadixString(16))
        .join();
    return '$ts-$suffix';
  }
}
