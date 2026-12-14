import 'dart:async';
import 'package:tendrilmesh_shared/tendrilmesh_shared.dart';

/// One server channel a dashboard widget depends on.
class WidgetSmokeProbe {
  const WidgetSmokeProbe(this.id, this.label, this.endpoint, this.group);

  /// Widget key or channel name this probe represents.
  final String id;
  final String label;
  final String endpoint;

  /// Display group: session / content / community / network.
  final String group;
}

/// Outcome of a single probe.
class WidgetSmokeResult {
  WidgetSmokeResult(this.probe,
      {required this.ok, this.latencyMs = 0, this.error});

  final WidgetSmokeProbe probe;
  final bool ok;
  final int latencyMs;
  final String? error;
}

/// Client-side smoke battery for every widget↔server channel.
///
/// Each dashboard widget talks to a small set of REST endpoints; this
/// service pings the primary endpoint of every channel the widget set
/// uses and reports ok/fail + latency. The diagnostics widget renders the
/// results next to the server-side health checks, so a broken widget
/// channel is visible at a glance.
class WidgetSmokeService {
  WidgetSmokeService() {
    _apiClient = locator.get<ApiClient>();
  }

  late final ApiClient _apiClient;

  static const Duration _timeout = Duration(seconds: 10);
  static const int _concurrency = 4;

  /// Probe catalog — one entry per widget channel. Keep in sync with the
  /// endpoints each widget service calls (see widgets/*/[a-z]*_service.dart).
  static const List<WidgetSmokeProbe> probes = [
    // ── Session & site ──────────────────────────────────────────
    WidgetSmokeProbe('profile', 'Profile', '/profile', 'session'),
    WidgetSmokeProbe('page_config', 'Page config', '/page-config', 'session'),
    WidgetSmokeProbe('rendering_config', 'Rendering config',
        '/rendering-config', 'session'),
    WidgetSmokeProbe('stats', 'Site stats', '/stats', 'session'),
    WidgetSmokeProbe('users', 'User management', '/users', 'session'),
    WidgetSmokeProbe('user_assets', 'Media library', '/assets/user', 'session'),

    // ── Content collections ─────────────────────────────────────
    WidgetSmokeProbe('blogs', 'Blog', '/content/blog', 'content'),
    WidgetSmokeProbe('projects', 'Projects', '/content/projects', 'content'),
    WidgetSmokeProbe('events', 'Events', '/content/events', 'content'),
    WidgetSmokeProbe('media', 'Media gallery', '/content/gallery', 'content'),
    WidgetSmokeProbe('merch', 'Merch', '/content/merch', 'content'),
    WidgetSmokeProbe('statuses', 'Statuses', '/content/statuses', 'content'),
    WidgetSmokeProbe('songs', 'Music library', '/content/songs', 'content'),
    WidgetSmokeProbe('venues', 'Venues', '/content/venues', 'content'),
    WidgetSmokeProbe('timeline', 'Timeline', '/content/timeline', 'content'),
    WidgetSmokeProbe('series', 'Series', '/admin/series', 'content'),

    // ── Community & admin ───────────────────────────────────────
    WidgetSmokeProbe('comments', 'Comments', '/admin/comments', 'community'),
    WidgetSmokeProbe(
        'messages', 'Messages', '/admin/messages', 'community'),
    WidgetSmokeProbe('fans', 'Fans', '/admin/fans', 'community'),
    WidgetSmokeProbe(
        'fan_groups', 'Fan groups', '/admin/fan-groups', 'community'),
    WidgetSmokeProbe(
        'newsletter', 'Newsletter', '/admin/newsletter-subscribers', 'community'),
    WidgetSmokeProbe(
        'merch_sales', 'Merch sales', '/admin/merch-sales', 'community'),
    WidgetSmokeProbe('donations', 'Donations', '/admin/donations', 'community'),
    WidgetSmokeProbe(
        'payment_settings', 'Payment settings', '/admin/payment-settings', 'community'),
    WidgetSmokeProbe(
        'website_requests', 'Website requests', '/admin/website-requests', 'community'),
    WidgetSmokeProbe('site_config', 'Site config', '/admin/site-config', 'community'),
    WidgetSmokeProbe('analytics', 'Analytics', '/admin/analytics/summary', 'community'),
    WidgetSmokeProbe('logs', 'Log viewer', '/dashboard/logs', 'community'),

    // ── Support & network ───────────────────────────────────────
    WidgetSmokeProbe('support', 'Support tickets', '/support/tickets', 'network'),
    WidgetSmokeProbe('nodes', 'Node monitor', '/admin/nodes', 'network'),
    WidgetSmokeProbe(
        'node_metrics', 'Node metrics', '/admin/nodes/metrics/summary', 'network'),
    WidgetSmokeProbe(
        'reputation', 'Reputation', '/reputation/token', 'network'),
    WidgetSmokeProbe(
        'digital_commons', 'Digital commons', '/digital-commons/resources', 'network'),
    WidgetSmokeProbe(
        'diagnostics', 'Diagnostics', '/admin/diagnostics', 'network'),
  ];

  /// Run every probe with bounded concurrency; results preserve catalog
  /// order. Never throws — failures are captured per probe.
  Future<List<WidgetSmokeResult>> run() async {
    final results = List<WidgetSmokeResult?>.filled(probes.length, null);
    var next = 0;

    Future<void> worker() async {
      while (true) {
        final i = next++;
        if (i >= probes.length) return;
        results[i] = await _probe(probes[i]);
      }
    }

    await Future.wait([
      for (var w = 0; w < _concurrency; w++) worker(),
    ]);
    return results.cast<WidgetSmokeResult>();
  }

  Future<WidgetSmokeResult> _probe(WidgetSmokeProbe probe) async {
    final sw = Stopwatch()..start();
    try {
      await _apiClient.get(probe.endpoint).timeout(_timeout);
      return WidgetSmokeResult(probe,
          ok: true, latencyMs: sw.elapsedMilliseconds);
    } catch (e) {
      final msg = '$e'.replaceAll('\n', ' ');
      return WidgetSmokeResult(probe,
          ok: false,
          latencyMs: sw.elapsedMilliseconds,
          error: msg.length > 120 ? '${msg.substring(0, 120)}…' : msg);
    }
  }
}
