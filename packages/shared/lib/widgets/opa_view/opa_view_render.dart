import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import '../../presentation/sections/opa_section.dart'
    show opaViewFactories, opaViewLivePrefixes;
import '../../presentation/opa/opa_view.dart';

/// Dashboard widget that embeds a full OPA view inside a widget card.
///
/// `view` selects the tab id from [opaViewFactories] (blogs, projects,
/// events, media, merch, statuses, series, comments, support, ...). The
/// view owns its data loading and rendering; the card only provides the
/// sized, scrollable frame the grid layouts expect. The view reloads on
/// the shared [WidgetPoller] and [OpaView.destroy] runs when the card
/// leaves the DOM (layout switch / re-render).
HTMLDivElement initializeOpaViewRenderer(Map<String, dynamic> config,
    [String? view]) {
  final viewId = view ?? '${config['view'] ?? ''}';
  final factory = opaViewFactories[viewId];

  final String w = config['width'] != null ? '${config['width']}px' : '800px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card opa-view-card $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';
  card.style.overflow = 'hidden';

  final viewport = document.createElement('div') as HTMLDivElement;
  viewport.className = 'opa-view-widget';
  viewport.style.flex = '1';
  viewport.style.minHeight = '0';
  viewport.style.overflowY = 'auto';
  viewport.style.padding = '12px 16px';
  card.appendChild(viewport);

  if (factory == null) {
    viewport.appendChild(document.createElement('p') as HTMLElement
      ..className = 'opa-error'
      ..textContent = 'Unknown OPA view: $viewId');
    return card;
  }

  final instance = factory();

  void paint() {
    viewport.innerHTML = ''.toJS;
    final host = document.createElement('div') as HTMLDivElement;
    host.className = 'opa-view-host';
    viewport.appendChild(host);
    instance.paint(host);
  }

  instance.rerender = paint;

  Future<void> reload() async {
    try {
      await instance.load();
    } catch (_) {
      // Views capture their own load errors; paint regardless.
    }
    if (card.isConnected) paint();
  }

  unawaited(reload());

  // Live updates + cleanup on unmount. `config.interval` (seconds)
  // controls polling — <= 0 disables it, matching template widgets;
  // realtime broadcasts still refresh via liveUpdateWidget either way.
  final intervalSec = (config['interval'] as num?)?.toInt() ?? 60;
  if (intervalSec > 0) {
    autoRefreshWidget(card, 'opa-view-$viewId',
        Duration(seconds: intervalSec), reload,
        livePrefixes: opaViewLivePrefixes[viewId]);
  } else {
    liveUpdateWidget(card, 'opa-view-$viewId-live',
        livePrefixes: opaViewLivePrefixes[viewId], tick: reload);
  }
  onWidgetRemoved(card, instance.destroy);

  return card;
}
