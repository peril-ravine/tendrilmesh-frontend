library tendrilmesh_shared.presentation.opa.views.widget_view;

import 'package:web/web.dart' as web;

import '../../../application/services/config_service.dart';
import '../../../application/services/service_locator.dart';
import '../../../widgets/load_widgets.dart';
import '../../../widgets/templates/template_widget.dart';
import '../opa_view.dart';

/// OPA tab backed by a dashboard widget (booking_manager,
/// treatment_notes, client_manager, ...). Lets site definitions put
/// purpose-built tools — a practice's booking widgets, Control's network
/// tools — inside the standard OPA dashboard instead of the experimental
/// widget-grid layouts.
///
/// Widgets own their data loading and refresh; this view just hosts the
/// widget element for the tab's lifetime.
///
/// Resolution order for [widgetId]:
///   1. `availableWidgets` registry (geo_map, village_*, ...)
///   2. `site.dashboard.apps[widgetId]` — a dashboard app whose config
///      declares `template` renders through the generic template widget
///   3. `widgetId` as a bare template key (bundled/server templates like
///      booking_manager, schedule_calendar)
class OpaWidgetView extends OpaView {
  OpaWidgetView(this.widgetId, this.widgetConfig);

  final String widgetId;
  final Map<String, dynamic> widgetConfig;

  web.HTMLElement? _widget;

  @override
  String render() {
    return '<div class="opa-widget-host" style="height:100%;overflow:auto;padding:12px"></div>';
  }

  /// Merged config for a dashboard app named [widgetId], or null.
  Map<String, dynamic>? _appConfig() {
    try {
      final dash = locator.get<ConfigService>().cachedConfig.dashboard;
      final apps = dash['apps'];
      if (apps is! Map) return null;
      final app = apps[widgetId];
      if (app is! Map) return null;
      final merged = <String, dynamic>{};
      if (app['config'] is Map) {
        merged.addAll((app['config'] as Map).cast<String, dynamic>());
      }
      if (app['content'] is Map) {
        merged.addAll((app['content'] as Map).cast<String, dynamic>());
      }
      merged['_widgetId'] = widgetId;
      merged.addAll(widgetConfig);
      return merged;
    } catch (_) {
      return null;
    }
  }

  @override
  void mount() {
    final host = root.querySelector('.opa-widget-host');
    if (host == null) return;

    // OPA tabs are full-bleed — default widgets to fill the host;
    // explicit width/height in the tab config still wins. Polling is
    // off by default here: dashboard apps declare intervals for the
    // widget grid, but OPA tabs shouldn't periodically redraw — the
    // widget's own ↻/refresh controls still work. A tab config can opt
    // back in with an explicit interval.
    final sized = <String, dynamic>{
      'width': '100%',
      'height': '100%',
      'interval': 0,
      ...widgetConfig,
    };

    final entry = availableWidgets[widgetId];
    final dynamic renderer = entry?['renderer'];
    if (renderer is Function) {
      final el = renderer(sized) as web.HTMLElement;
      _widget = el;
      host.appendChild(el);
      return;
    }

    // Template paths: dashboard app config first (it carries the data
    // endpoints), then a bare template key for bundled templates.
    final appConfig = _appConfig();
    final templateConfig =
        appConfig != null && appConfig['template'] != null
            ? <String, dynamic>{...appConfig, ...sized}
            : <String, dynamic>{
                'template': widgetId,
                ...sized,
                '_widgetId': widgetId,
              };
    _widget = initializeTemplateWidget(templateConfig);
    host.appendChild(_widget!);
  }

  @override
  void destroy() {
    _widget?.remove();
    _widget = null;
  }
}
