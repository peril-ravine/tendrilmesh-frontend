/// Built-in dashboard apps injected into every dashboard when the
/// site-def doesn't declare them — the digital commons, the social
/// bulletin board, and the organizations directory.
///
/// Mutable so optional packages can register (or replace) builtins at
/// install time, same pattern as [widgetRegistry] and the section
/// registries. A site-def that declares one of these keys wins —
/// customize the entry there, or set a non-map value to opt out.
library tendrilmesh_shared.widgets.builtin_apps;

import 'widget_registry.dart';

/// key → default app factory. Each factory returns the app map in the
/// same shape a site-def `apps` entry uses.
final Map<String, Map<String, dynamic> Function()> builtinDashboardApps = {
  'digital_commons': _defaultCommonsApp,
  'bulletin_board': _defaultBulletinApp,
  'organizations': _defaultOrgsApp,
};

/// Default `digital_commons` app — same shape PerilRavine's site-def
/// declares, so all nodes get the commons widget without per-site
/// configuration.
Map<String, dynamic> _defaultCommonsApp() => {
      'permissions': ['user', 'admin', 'superAdmin'],
      'category': 'network',
      'content': {
        'title': widgetMeta('digital_commons')!.title,
        'icon': widgetMeta('digital_commons')!.icon,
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

/// Default `bulletin_board` app — injected everywhere; the dependency
/// probe (`widgetDependencies`) keeps it hidden on nodes without the
/// bulletin surface.
Map<String, dynamic> _defaultBulletinApp() => {
      'permissions': ['user', 'admin', 'superAdmin'],
      'category': 'network',
      'content': {
        'title': widgetMeta('bulletin_board')!.title,
        'icon': widgetMeta('bulletin_board')!.icon,
      },
      'config': {'width': 720, 'height': 640},
    };

/// Default `organizations` app — org directory/membership surface.
Map<String, dynamic> _defaultOrgsApp() => {
      'permissions': ['user', 'admin', 'superAdmin'],
      'category': 'network',
      'content': {
        'title': widgetMeta('organizations')!.title,
        'icon': widgetMeta('organizations')!.icon,
      },
      'config': {'width': 720, 'height': 600},
    };
