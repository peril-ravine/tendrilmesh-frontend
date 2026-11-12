library trellis_shared.presentation.opa.views.widget_view;

import 'package:web/web.dart' as web;

import '../../../widgets/load_widgets.dart';
import '../opa_view.dart';

/// OPA tab backed by a dashboard widget (booking_manager,
/// treatment_notes, client_manager, ...). Lets site definitions put
/// purpose-built tools — a practice's booking widgets, Control's network
/// tools — inside the standard OPA dashboard instead of the experimental
/// widget-grid layouts.
///
/// Widgets own their data loading and refresh; this view just hosts the
/// widget element for the tab's lifetime.
class OpaWidgetView extends OpaView {
  OpaWidgetView(this.widgetId, this.widgetConfig);

  final String widgetId;
  final Map<String, dynamic> widgetConfig;

  web.HTMLElement? _widget;

  @override
  String render() {
    return '<div class="opa-widget-host" style="height:100%;overflow:auto;padding:12px"></div>';
  }

  @override
  void mount() {
    final host = root.querySelector('.opa-widget-host');
    if (host == null) return;

    final entry = availableWidgets[widgetId];
    final dynamic renderer = entry?['renderer'];
    if (renderer is! Function) {
      host.textContent = 'Unknown dashboard widget: $widgetId';
      return;
    }

    // Widgets size themselves in px; give the host room and let it scroll.
    final el = renderer(widgetConfig) as web.HTMLElement;
    _widget = el;
    host.appendChild(el);
  }

  @override
  void destroy() {
    _widget?.remove();
    _widget = null;
  }
}
