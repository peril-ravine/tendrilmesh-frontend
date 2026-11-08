import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import '../../presentation/sections/opa_section.dart' show opaViewFactories;
import '../../presentation/opa/opa_view.dart';

/// Dashboard widget that embeds a full OPA view inside a widget card.
///
/// `view` selects the tab id from [opaViewFactories] (blogs, projects,
/// events, media, merch, statuses, series, comments, support, ...). The
/// view owns its data loading and rendering; the card only provides the
/// sized, scrollable frame the grid layouts expect. [OpaView.destroy] is
/// called when the card leaves the DOM (layout switch / re-render) so
/// view timers and channel listeners don't leak.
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

  unawaited(instance.load().then((_) {
    if (card.isConnected) paint();
  }).catchError((_) {
    if (card.isConnected) paint();
  }));

  // Destroy the view when the card is detached — layout switches and
  // dashboard re-renders remove widget-render-* elements wholesale.
  final observer = web.MutationObserver(
    ((JSArray<web.MutationRecord> _, web.MutationObserver obs) {
      if (!card.isConnected) {
        obs.disconnect();
        instance.destroy();
      }
    }).toJS,
  );
  final init = web.MutationObserverInit()
    ..childList = true
    ..subtree = true;
  observer.observe(document.body as Node, init);

  return card;
}
