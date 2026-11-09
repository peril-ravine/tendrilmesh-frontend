import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart' as web;
import '../application/services/service_locator.dart';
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

/// Register [id] with the shared [WidgetPoller] so [tick] runs every
/// [interval] while the widget is mounted, and unregisters automatically
/// when [element] leaves the DOM. No-op when the poller isn't registered
/// (e.g. isolated widget tests).
void autoRefreshWidget(
  web.HTMLElement element,
  String id,
  Duration interval,
  Future<void> Function() tick,
) {
  WidgetPoller? poller;
  try {
    poller = locator.get<WidgetPoller>();
  } catch (_) {
    return;
  }
  poller.register(id, interval, tick);
  onWidgetRemoved(element, () => poller!.unregister(id));
}
