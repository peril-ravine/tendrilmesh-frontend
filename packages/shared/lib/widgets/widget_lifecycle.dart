import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'package:web/web.dart' as web;
import '../application/services/service_locator.dart';
import '../application/services/realtime_service.dart';
import '../application/services/widget_poller.dart';

/// Run [callback] once when [element] is detached from the document.
///
/// Dashboard re-renders and layout switches remove `widget-render-*`
/// elements wholesale; this is the cleanup hook for per-widget timers,
/// subscriptions, and poller registrations. Moving the element between
/// containers keeps it connected, so only real removals fire.
void onWidgetRemoved(web.HTMLElement element, void Function() callback) {
  final observer = web.MutationObserver(
    ((JSArray<web.MutationRecord> _, web.MutationObserver obs) {
      if (!element.isConnected) {
        obs.disconnect();
        callback();
      }
    }).toJS,
  );
  final init = web.MutationObserverInit()
    ..childList = true
    ..subtree = true;
  observer.observe(web.document.body as web.Node, init);
}

/// Channels already subscribed through [liveUpdateWidget] — pusher
/// subscribe is idempotent server-side but we avoid resending per widget.
final Set<String> _liveChannels = {};

/// Register [id] with the shared [WidgetPoller] so [tick] runs every
/// [interval] while the widget is mounted, and unregisters automatically
/// when [element] leaves the DOM. No-op when the poller isn't registered
/// (e.g. isolated widget tests).
///
/// When [livePrefixes] is provided, [tick] also fires immediately on
/// matching server broadcasts (see [liveUpdateWidget]) — polling remains
/// the fallback for when the realtime transport isn't live.
void autoRefreshWidget(
  web.HTMLElement element,
  String id,
  Duration interval,
  Future<void> Function() tick, {
  Set<String>? livePrefixes,
}) {
  WidgetPoller? poller;
  try {
    poller = locator.get<WidgetPoller>();
  } catch (_) {
    return;
  }
  poller.register(id, interval, tick);
  onWidgetRemoved(element, () => poller!.unregister(id));
  if (livePrefixes != null) {
    liveUpdateWidget(element, '$id-live',
        livePrefixes: livePrefixes, tick: tick);
  }
}

/// Subscribe to realtime mutation broadcasts and run [tick] (debounced)
/// when one matches. Complements [autoRefreshWidget]: the poller covers
/// the no-WebSocket fallback, this gives instant updates while the socket
/// is live. No-op when [RealtimeService] isn't registered or has no live
/// transport.
///
/// [livePrefixes] matches the broadcast payload's `path` (API path prefix)
/// or `collection`/`scope`; null or empty refreshes on any mutation.
/// `config-updated`/`page-changed` broadcasts always refresh.
void liveUpdateWidget(
  web.HTMLElement element,
  String id, {
  Set<String>? livePrefixes,
  Duration debounce = const Duration(milliseconds: 500),
  required Future<void> Function() tick,
}) {
  RealtimeService? realtime;
  try {
    realtime = locator.get<RealtimeService>();
  } catch (_) {
    return;
  }
  // Subscribe regardless of current socket state — WebSocketClient queues
  // channel subs and applies them on (re)connect, and isLive only becomes
  // true after the handshake which may still be in flight here.

  final domain = web.window.location.hostname;
  for (final channel in [
    'content-updates.$domain',
    'site-updates.$domain',
    'social-updates.$domain',
    'orgs-updates.$domain',
  ]) {
    if (_liveChannels.add(channel)) {
      realtime.subscribe(channel);
    }
  }

  Timer? timer;
  final sub = realtime.events.listen((event) {
    final name = (event['event'] ?? event['type'])?.toString() ?? '';
    final isMutation = name == 'content.updated' ||
        name == 'social.updated' ||
        name == 'orgs.updated';
    final isConfig = name == 'config-updated' || name == 'page-changed';
    if (!isMutation && !isConfig) return;
    if (isMutation && !liveEventMatches(event, livePrefixes)) return;

    timer?.cancel();
    timer = Timer(debounce, () {
      unawaited(tick());
    });
  });

  onWidgetRemoved(element, () {
    unawaited(sub.cancel());
    timer?.cancel();
  });
}

/// Does a `content.updated` broadcast payload match [prefixes]?
///
/// Broadcast `data` may arrive as a JSON string (pusher protocol) or an
/// already-decoded map (poll transport). Matching is deliberately loose:
/// API path prefixes (`/api/content/blog`) and bare collection names
/// (`blog`, `statuses`) both work, so node admin routes and control's
/// collection-keyed events are covered by the same widget config.
bool liveEventMatches(Map<String, dynamic> event, Set<String>? prefixes) {
  if (prefixes == null || prefixes.isEmpty) return true;

  final raw = event['data'];
  Map<String, dynamic> data;
  if (raw is String) {
    try {
      data = (jsonDecode(raw) as Map).cast<String, dynamic>();
    } catch (_) {
      return false;
    }
  } else if (raw is Map) {
    data = raw.cast<String, dynamic>();
  } else {
    data = const {};
  }

  final path = '${data['path'] ?? ''}';
  final collection = '${data['collection'] ?? data['scope'] ?? ''}';
  // Social broadcasts carry a `kind` (post.created, org.updated, …)
  // instead of a path — prefix-match it so widgets can subscribe to
  // e.g. {'post.'} or {'org.'} without listing every event name.
  final kind = '${data['kind'] ?? ''}';
  for (final prefix in prefixes) {
    if (path.startsWith(prefix)) return true;
    if (collection == prefix) return true;
    if (kind.isNotEmpty && kind.startsWith(prefix)) return true;
    // A '/api/content/<name>' prefix also matches a bare '<name>'
    // collection — control broadcasts carry the collection, not a path.
    if (prefix.startsWith('/api/content/') &&
        collection == prefix.substring('/api/content/'.length)) {
      return true;
    }
  }
  return false;
}
