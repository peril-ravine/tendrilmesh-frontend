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
  // content_manager deprecated - use individual content widgets instead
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
  'availability_editor': {
    'renderer': (Map<String, dynamic> config) {
      return initializeOpaViewRenderer(config, 'availability');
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
    },
    'requires': {'endpoint': '/village/info', 'path': 'hosted', 'expect': true},
  },
  'village_control': {
    'renderer': (Map<String, dynamic> config) {
      return initializeVillageRenderer(config);
    },
    'requires': {'endpoint': '/village/info', 'path': 'hosted', 'expect': true},
  },
  'village_widget': {
    'renderer': (Map<String, dynamic> config) {
      return initializeVillageRenderer(config);
    },
    'requires': {'endpoint': '/village/info', 'path': 'hosted', 'expect': true},
  },
  'village_social': {
    'renderer': (Map<String, dynamic> config) {
      return initializeVillageSocialRenderer(config);
    }
  },
  'geo_map': {
    'renderer': (Map<String, dynamic> config) {
      return initializeGeoMapRenderer(config);
    }
  },
  'zoom_viewer': {
    'renderer': (Map<String, dynamic> config) {
      return initializeZoomViewerRenderer(config);
    }
  },
};

void loadDashboardWidgets(Map<String, dynamic> dashboardConfig,
    {Map<String, dynamic>? scope}) {
  unawaited(_loadDashboardWidgets(dashboardConfig, scope: scope));
}

/// Inject built-in dashboard apps the site-def doesn't declare.
///
/// The digital commons is a mesh-wide surface — every node carries the
/// widget. Apps must be present before [PermissionService] snapshots
/// site-config permissions, so hosts call this right after loading the
/// site config; [loadDashboardWidgets] calls it again as a safety net.
/// A site-def that declares the `digital_commons` key wins — customize
/// the entry there, or set a non-map value to opt out.
void ensureBuiltinDashboardApps(Map<String, dynamic> dashboardConfig) {
  final apps = dashboardConfig['apps'];
  if (apps is! Map) {
    dashboardConfig['apps'] = <String, dynamic>{'digital_commons': _defaultCommonsApp()};
    return;
  }
  if (!apps.containsKey('digital_commons')) {
    apps['digital_commons'] = _defaultCommonsApp();
  }
}

/// Default `digital_commons` app injected into every dashboard — same
/// shape PerilRavine's site-def declares, so all nodes get the commons
/// widget without per-site configuration.
Map<String, dynamic> _defaultCommonsApp() => {
      'permissions': ['user', 'admin', 'superAdmin'],
      'category': 'network',
      'content': {
        'title': 'Digital Commons',
        'icon': 'ph ph-package',
        'target': '/dashboard/network',
      },
      'config': {
        'width': 900,
        'height': 650,
        'template': 'digital_commons',
        'interval': 45,
        'vars': {'sq': '', 'stype': '', 'stags': ''},
        'data': {
          'browse': '/digital-commons/resources?per_page=50',
          'trending': '/digital-commons/trending',
          'search':
              '/digital-commons/search?q={{sq}}&type={{stype}}&tags={{stags}}',
          'tags': '/digital-commons/tags',
          'groups': '/digital-commons/groups',
          'guilds': '/village/guilds',
          'market': '/village/market',
        },
      },
    };

/// `requires` spec for an app: site-def `content.requires`/`config.requires`
/// wins (content overrides config, matching the config merge below), then
/// the registry entry's built-in spec. Null = always shown.
Map<String, dynamic>? _appRequires(String key, Map<String, dynamic> value) {
  final cfg = value['config'] is Map
      ? (value['config'] as Map).cast<String, dynamic>()
      : const <String, dynamic>{};
  final content = value['content'] is Map
      ? (value['content'] as Map).cast<String, dynamic>()
      : const <String, dynamic>{};
  for (final source in [content['requires'], cfg['requires']]) {
    if (source is Map) return source.cast<String, dynamic>();
  }
  final builtin = widgetDependencies[key];
  if (builtin != null) return builtin;
  final registry = availableWidgets[key]?['requires'];
  return registry is Map ? registry.cast<String, dynamic>() : null;
}

/// Remove [element] when its `requires` dependency flips off. The
/// widget reappears on the next dashboard render once the dependency
/// holds again — live re-mounting would fight the canvas stages.
void _watchDependency(HTMLDivElement element, Map<String, dynamic> spec,
    String widgetId) {
  liveUpdateWidget(element, 'widget-dep-$widgetId', tick: () async {
    final met = await DependencyService.instance.evaluate(spec);
    if (!met && element.isConnected) {
      element.remove();
    }
  });
}

Future<void> _loadDashboardWidgets(Map<String, dynamic> dashboardConfig,
    {Map<String, dynamic>? scope}) async {
  // Built-in apps (digital commons) — normally injected at config load
  // by ensureBuiltinDashboardApps; repeated here for callers that skip it.
  ensureBuiltinDashboardApps(dashboardConfig);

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
  // Dependency-gated apps (`requires` spec): evaluate every spec up
  // front so unmet widgets never mount — same treatment as a denied
  // permission or a user-hidden widget.
  final depSpecs = <String, Map<String, dynamic>>{};
  dashAppData.forEach((key, value) {
    if (value is Map<String, dynamic>) {
      final spec = _appRequires(key, value);
      if (spec != null) depSpecs[key] = spec;
    }
  });
  final unmetDeps = <String>{};
  if (depSpecs.isNotEmpty) {
    final deps = DependencyService.instance;
    await Future.wait(depSpecs.entries.map((e) async {
      if (!await deps.evaluate(e.value)) unmetDeps.add(e.key);
    }));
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

      // Dependency-gated widgets whose backend state doesn't hold are
      // unavailable — skip them like hidden widgets.
      if (unmetDeps.contains(key)) {
        TrellisLogger.debug('Widget dependency unmet: $key');
        return;
      }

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

        // Live dependency watch: if the backing state flips off while
        // mounted (e.g. village unhosted), remove the widget element —
        // onWidgetRemoved inside liveUpdateWidget cleans up its
        // poller/subscriptions.
        final spec = depSpecs[key];
        if (spec != null) {
          _watchDependency(element, spec, key);
        }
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
      // Template-driven apps have no registry renderer but still mount a
      // widget element — they must self-register with the canvas stages
      // exactly like imperative widgets, or they orphan at document.body.
      final hasTemplate = value is Map &&
          ((value['config'] is Map &&
                  (value['config'] as Map)['template'] != null) ||
              (value['content'] is Map &&
                  (value['content'] as Map)['template'] != null));
      if ((availableWidgets.containsKey(key) || hasTemplate) &&
          !unmetDeps.contains(key) &&
          value is Map) {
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
