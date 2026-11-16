import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';
import 'dart:js_interop';
import 'dart:async';

final Map<String, Map<String, dynamic>> availableWidgets = {
  'ui_log_viewer': {
    'renderer': (Map<String, dynamic> config) {
      return initializeLogViewerRenderer(config);
    }
  },
  'server_log_viewer': {
    'renderer': (Map<String, dynamic> config) {
      return initializeServerLogViewerRenderer(config);
    }
  },
  // content_manager deprecated - use individual content widgets instead
  'user_management': {
    'renderer': (Map<String, dynamic> config) {
      return initializeUserManagerRenderer(config);
    }
  },
  'profile': {
    'renderer': (Map<String, dynamic> config) {
      return initializeProfileManagerRenderer(config);
    }
  },
  'site_configurator': {
    'renderer': (Map<String, dynamic> config) {
      return initializeSiteConfiguratorRenderer(config);
    }
  },
  'node_monitor': {
    'renderer': (Map<String, dynamic> config) {
      return initializeNodeMonitorRenderer(config);
    }
  },
  'diagnostics': {
    'renderer': (Map<String, dynamic> config) {
      return initializeDiagnosticsRenderer(config);
    }
  },
  'website_traffic_analytics': {
    'renderer': (Map<String, dynamic> config) {
      return initializeWebsiteTrafficAnalyticsRenderer(config);
    }
  },
  'digital_commons': {
    'renderer': (Map<String, dynamic> config) {
      return initializeDigitalCommonsRenderer(config);
    }
  },
  'reputation_trust': {
    'renderer': (Map<String, dynamic> config) {
      return initializeReputationTrustRenderer(config);
    }
  },
  'website_requests': {
    'renderer': (Map<String, dynamic> config) {
      return initializeWebsiteRequestsRenderer(config);
    }
  },
  'messages': {
    'renderer': (Map<String, dynamic> config) {
      return initializeMessagesRenderer(config);
    }
  },
  'commerce_admin': {
    'renderer': (Map<String, dynamic> config) {
      return initializeCommerceAdminRenderer(config);
    }
  },
  'timeline_manager': {
    'renderer': (Map<String, dynamic> config) {
      return initializeTimelineManagerRenderer(config);
    }
  },
  'booking_manager': {
    'renderer': (Map<String, dynamic> config) {
      return initializeBookingManagerRenderer(config);
    }
  },
  'treatment_notes': {
    'renderer': (Map<String, dynamic> config) {
      return initializeTreatmentNotesRenderer(config);
    }
  },
  'client_manager': {
    'renderer': (Map<String, dynamic> config) {
      return initializeClientManagerRenderer(config);
    }
  },
  'documents': {
    'renderer': (Map<String, dynamic> config) {
      return initializeDocumentsRenderer(config);
    }
  },
  'page_sections': {
    'renderer': (Map<String, dynamic> config) {
      return initializePageSectionsRenderer(config);
    }
  },
  'schedule_calendar': {
    'renderer': (Map<String, dynamic> config) {
      return initializeScheduleCalendarRenderer(config);
    }
  },
  'availability_editor': {
    'renderer': (Map<String, dynamic> config) {
      return initializeAvailabilityEditorRenderer(config);
    }
  },
  'venues': {
    'renderer': (Map<String, dynamic> config) {
      return initializeVenuesRenderer(config);
    }
  },
  'music_manager': {
    'renderer': (Map<String, dynamic> config) {
      return initializeMusicManagerRenderer(config);
    }
  },
  // OPA-view widgets — each card embeds the full OPA tab view (tile
  // grid + CRUD modal) inside the grid layouts. The backing view is
  // selected per key; `statuses`/`series`/`comments`/`support` map onto
  // their OPA tab equivalents.
  'blogs': {
    'renderer': (Map<String, dynamic> config) {
      return initializeOpaViewRenderer(config, 'blogs');
    }
  },
  'projects': {
    'renderer': (Map<String, dynamic> config) {
      return initializeOpaViewRenderer(config, 'projects');
    }
  },
  'events': {
    'renderer': (Map<String, dynamic> config) {
      return initializeOpaViewRenderer(config, 'events');
    }
  },
  'media': {
    'renderer': (Map<String, dynamic> config) {
      return initializeOpaViewRenderer(config, 'media');
    }
  },
  'merch': {
    'renderer': (Map<String, dynamic> config) {
      return initializeOpaViewRenderer(config, 'merch');
    }
  },
  'statuses': {
    'renderer': (Map<String, dynamic> config) {
      return initializeOpaViewRenderer(config, 'statuses');
    }
  },
  'series_admin': {
    'renderer': (Map<String, dynamic> config) {
      return initializeOpaViewRenderer(config, 'series');
    }
  },
  'comments_admin': {
    'renderer': (Map<String, dynamic> config) {
      return initializeOpaViewRenderer(config, 'comments');
    }
  },
  'support_admin': {
    'renderer': (Map<String, dynamic> config) {
      return initializeOpaViewRenderer(config, 'support');
    }
  },
  'village_avatar': {
    'renderer': (Map<String, dynamic> config) {
      return initializeVillageRenderer(config);
    }
  },
  'village_control': {
    'renderer': (Map<String, dynamic> config) {
      return initializeVillageRenderer(config);
    }
  },
  'village_widget': {
    'renderer': (Map<String, dynamic> config) {
      return initializeVillageRenderer(config);
    }
  },
  'remote_admin': {
    'renderer': (Map<String, dynamic> config) {
      return initializeRemoteAdminRenderer(config);
    }
  }
};

void loadDashboardWidgets(Map<String, dynamic> dashboardConfig,
    {Map<String, dynamic>? scope}) {
  // 1. Correctly extract apps and categories from the dashboard block
  final Map<String, dynamic> dashAppData = dashboardConfig['apps'] is Map
      ? Map<String, dynamic>.from(
          (dashboardConfig['apps'] as Map).cast<String, dynamic>())
      : {};

  // Page-level widget scope (nested cockpits): `categories` and/or
  // `widgets` restrict which apps load on this page.
  if (scope != null) {
    final List? scopeCategories = scope['categories'] is List
        ? scope['categories'] as List
        : null;
    final List? scopeWidgets =
        scope['widgets'] is List ? scope['widgets'] as List : null;
    dashAppData.removeWhere((key, value) {
      if (scopeWidgets != null &&
          scopeWidgets.isNotEmpty &&
          !scopeWidgets.contains(key)) {
        return true;
      }
      if (scopeCategories != null && scopeCategories.isNotEmpty) {
        final cat = value is Map ? value['category']?.toString() : null;
        if (!scopeCategories.contains(cat)) {
          return true;
        }
      }
      return false;
    });
  }
  final Map<String, dynamic> rawCategories =
      dashboardConfig['categories'] is Map
          ? dashboardConfig['categories'] as Map<String, dynamic>
          : {};

  final List<String> activeCategories = [];
  final List<Map<String, dynamic>> activeWidgetsList = [];

  dashAppData.forEach((key, value) {
    // G.1: an app with no dedicated renderer still loads when its config
    // declares a server-driven `template`.
    final hasTemplate = value is Map &&
        ((value['config'] is Map &&
                (value['config'] as Map)['template'] != null) ||
            (value['content'] is Map &&
                (value['content'] as Map)['template'] != null));
    if (availableWidgets.containsKey(key) || hasTemplate) {
      // Check if user has permission for this widget
      try {
        final permissionService = locator.get<PermissionService>();
        final authService = locator.get<AuthService>();
        final currentUserRole = authService.userRole;

        if (!permissionService.canAccessSection(key, currentUserRole)) {
          TrellisLogger.warn(
              'Widget permission denied: widget=$key, user_role=$currentUserRole');
          return; // Skip widget loading
        }
      } catch (e) {
        TrellisLogger.error('Permission service error', e);
        // Fallback: load widget if permission service fails
      }

      // Record id → title before the hidden check so the visibility picker
      // can list every permitted app, including hidden ones.
      try {
        final vis = locator.get<WidgetVisibilityService>();
        final vc = value is Map && value['content'] is Map
            ? (value['content'] as Map).cast<String, dynamic>()
            : <String, dynamic>{};
        vis.registerApp(key, vc['title']?.toString() ?? key);
      } catch (_) {}

      // Per-user hidden widgets — role permissions above still apply first;
      // a hidden widget is skipped even when permitted.
      try {
        final visibility = locator.get<WidgetVisibilityService>();
        if (visibility.isHidden(key)) {
          TrellisLogger.debug('Widget hidden by user preference: $key');
          return;
        }
      } catch (_) {
        // Visibility service not registered (e.g. frontend app) — show all.
      }

      TrellisLogger.debug('Loading widget: $key');
      if (value is! Map<String, dynamic>) return;
      final String category = value['category'] as String? ?? 'general';

      // Safeguard extraction of the nested content configuration map
      final contentMap = value['content'] is Map
          ? (value['content'] as Map).cast<String, dynamic>()
          : <String, dynamic>{};

      if (!activeCategories.contains(category)) {
        activeCategories.add(category);
      }

      activeWidgetsList.add({
        'id': key,
        'title': contentMap['title']?.toString() ??
            key.toUpperCase().replaceAll('_', ' '),
        'icon': contentMap['icon']?.toString() ?? '',
        'category': category
      });
      try {
        final config_config = value['config'] is Map
            ? (value['config'] as Map).cast<String, dynamic>()
            : <String, dynamic>{};
        final config_content = value['content'] is Map
            ? (value['content'] as Map).cast<String, dynamic>()
            : <String, dynamic>{};
        final configMap = {...config_config, ...config_content};
        configMap['_widgetId'] = key;

        // G.1: `config.template` takes precedence over the registry —
        // any app (new or migrated) can render server-driven chrome.
        // Apps with no renderer at all still load when they declare a
        // template, so new widgets ship as site-def + template alone.
        final templateEntry = {
          'renderer': (Map<String, dynamic> c) =>
              initializeTemplateWidget(c),
        };
        final widgetEntry = configMap['template'] != null
            ? templateEntry
            : availableWidgets[key];
        if (widgetEntry == null) {
          TrellisLogger.warn('No renderer for widget: $key');
          return;
        }

        // 2. Instantiate element nodes
        final Function renderFactory = widgetEntry['renderer'] as Function;
        final HTMLDivElement element =
            renderFactory(configMap) as HTMLDivElement;
        element.id = 'widget-render-$key';

        document.body?.appendChild(element);
      } catch (e) {
        TrellisLogger.error('Failed executing layout wrapper for $key: $e');
      }
    }
  });

  // 2. Build a flat category transport payload list matching your active apps
  final List<Map<String, dynamic>> flatCategoryPayload = [];
  for (var catKey in activeCategories) {
    if (rawCategories.containsKey(catKey)) {
      final catMeta = rawCategories[catKey] as Map;
      flatCategoryPayload.add({
        'id': catKey,
        'title': catMeta['title']?.toString() ?? catKey.toUpperCase(),
        'icon': catMeta['icon']?.toString() ?? ''
      });
    } else {
      TrellisLogger.debug('No metadata found for category $catKey');
      flatCategoryPayload
          .add({'id': catKey, 'title': catKey.toUpperCase(), 'icon': ''});
    }
  }

  // 3. Dispatch over the broadcast channel
  Future.microtask(() {
    final orchestratorChannel =
        BroadcastChannel('trellis:canvas_orchestration');
    TrellisLogger.debug(
        'Posting category and widget data to canvas orchestration channel: Categories - ${flatCategoryPayload.length}, Widgets - ${activeWidgetsList.length}');

    // Send the control bar sync package
    orchestratorChannel.postMessage(Map<Object, Object?>.from({
      'action': 'sync-categories',
      'categories': flatCategoryPayload,
      'widgets': activeWidgetsList,
      'scoped': scope != null,
    }).jsify());

    // FIX: Loop through dashAppData to send the complete, unmutated application map blocks to the 3D stage
    dashAppData.forEach((key, value) {
      if (availableWidgets.containsKey(key) && value is Map) {
        // 1. Build the internal item configuration structure
        final Map<String, dynamic> itemMap = {
          'id': key,
        };

        // Copy permissions, category, content, and config fields straight into the item map
        value.forEach((k, v) {
          itemMap[k.toString()] = v;
        });

        // --- EXTRACT TITLE AND ICON FOR THE HEADER HERE ---
        final contentMap = value['content'] is Map
            ? (value['content'] as Map).cast<String, dynamic>()
            : <String, dynamic>{};

        // Attach explicit fallbacks matching your control bar sync data
        itemMap['title'] = contentMap['title']?.toString() ??
            key.toUpperCase().replaceAll('_', ' ');
        itemMap['icon'] = contentMap['icon']?.toString() ?? '📦';

        // 2. Wrap it properly in the outer payload object under the 'item' key
        final Map<String, dynamic> finalPayload = {
          'action': 'register-canvas-item',
          'item': itemMap
        };

        orchestratorChannel
            .postMessage(Map<Object, Object?>.from(finalPayload).jsify());
      }
    });

    orchestratorChannel.close();
  });
}
