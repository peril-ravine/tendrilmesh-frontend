library trellis_shared.widgets.site_configurator_render;

import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import 'section_content_form.dart';
part 'pages_workspace.dart';
part 'website_config_tab.dart';
part 'user_config_tab.dart';


/// Initializes the public site design layout widget panel.
/// Fully optimized with explicit MouseEvent-to-DragEvent casts for WASM runtimes.
HTMLDivElement initializeSiteConfiguratorRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '1200px';
  final String h = config['height'] != null ? '${config['height']}px' : '700px';

  final SiteConfiguratorService service = SiteConfiguratorService();
  service.initialize();
  final notify = locator.get<NotificationService>();

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card site-configurator';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';
  card.style.overflow = 'hidden';

  // Persistent Top Header Control Bar
  final controlBar = document.createElement('div') as HTMLDivElement;
  controlBar.className = 'trellis-widget-header';
  controlBar.style.display = 'flex';
  controlBar.style.justifyContent = 'space-between';
  controlBar.style.alignItems = 'center';
  controlBar.style.padding = '12px 16px';
  controlBar.style.borderBottom = '1px solid var(--border, #e9ecef)';

  final tabHeaderBar = document.createElement('div') as HTMLDivElement
    ..className = 'tab-header-bar';
  tabHeaderBar.style.display = 'flex';
  tabHeaderBar.style.gap = '12px';
  controlBar.append(tabHeaderBar);

  // Changes save per-action against the admin API (validated + broadcast
  // server-side); this button just refreshes the workspace from the server.
  final saveButton = document.createElement('button') as HTMLButtonElement;
  saveButton.className = 'btn-primary';
  saveButton.textContent = '🔄 Refresh';
  saveButton.style.padding = '6px 12px';
  saveButton.style.cursor = 'pointer';
  controlBar.appendChild(saveButton);
  card.appendChild(controlBar);

  // Dynamic Content View Area Container
  final contentArea = document.createElement('div') as HTMLDivElement;
  contentArea.style.flex = '1';
  contentArea.style.display = 'flex';
  contentArea.style.overflow = 'hidden';
  card.appendChild(contentArea);

  // --- TAB 1: Pages and Routes Workspace ---
  final workspaceLayout = document.createElement('div') as HTMLDivElement;
  workspaceLayout.style.display = 'flex';
  workspaceLayout.style.flex = '1';
  workspaceLayout.style.overflow = 'hidden';

  final leftSidebar = document.createElement('div') as HTMLDivElement;
  leftSidebar.style.width = '260px';
  leftSidebar.style.borderRight = '1px solid var(--border, #e9ecef)';
  leftSidebar.style.overflowY = 'auto';
  leftSidebar.style.padding = '16px';

  final centerCanvas = document.createElement('div') as HTMLDivElement;
  centerCanvas.style.flex = '1';
  centerCanvas.style.overflowY = 'auto';
  centerCanvas.style.padding = '20px';

  final rightPalette = document.createElement('div') as HTMLDivElement;
  rightPalette.style.width = '280px';
  rightPalette.style.overflowY = 'auto';
  rightPalette.style.padding = '16px';
  rightPalette.style.borderLeft = '1px solid var(--border, #e9ecef)';

  workspaceLayout.appendChild(leftSidebar);
  workspaceLayout.appendChild(centerCanvas);
  workspaceLayout.appendChild(rightPalette);

  // --- TAB 2: User Configuration Workspace ---
  // How users are organized (departments / teams / design groups), distinct
  // from the User Manager tool (accounts / roles / permissions). Populated by
  // _renderUserConfigTab on first view.
  final userConfigLayout = document.createElement('div') as HTMLDivElement;
  userConfigLayout.style.padding = '24px';
  userConfigLayout.style.flex = '1';
  userConfigLayout.style.overflowY = 'auto';
  var userConfigLoaded = false;

  // --- TAB 3: Website Configuration Workspace ---
  // Populated on config load by _renderWebsiteConfigTab (General settings,
  // Theme & Design Tokens, SEO).
  final websiteConfigLayout = document.createElement('div') as HTMLDivElement;
  websiteConfigLayout.style.padding = '24px';
  websiteConfigLayout.style.flex = '1';
  websiteConfigLayout.style.overflowY = 'auto';
  websiteConfigLayout.textContent = 'Loading website configuration…';

  // Tab Selection Navigation Engine
  void switchTab(String tabName, HTMLButtonElement selectedButton) {
    // Clear active styling from all tab buttons
    final buttons = tabHeaderBar.querySelectorAll('button');
    for (int i = 0; i < buttons.length; i++) {
      final btn = buttons.item(i) as HTMLButtonElement;
      btn.className = 'tab-button';
    }

    // Highlight selected tab button
    selectedButton.className = 'tab-button active';

    // Swap content view DOM node
    contentArea.textContent = '';
    if (tabName == 'Pages and Routes') {
      contentArea.appendChild(workspaceLayout);
    } else if (tabName == 'User configuration') {
      contentArea.appendChild(userConfigLayout);
      if (!userConfigLoaded) {
        userConfigLoaded = true;
        _renderUserConfigTab(userConfigLayout, service);
      }
    } else if (tabName == 'Website configuration') {
      contentArea.appendChild(websiteConfigLayout);
    }
  }

  // Generate Tab Buttons
  final List<String> tabNames = [
    'Website configuration',
    'Pages and Routes',
    'User configuration'
  ];

  for (final name in tabNames) {
    final tabButton = document.createElement('button') as HTMLButtonElement;
    tabButton.textContent = name;
    tabButton.className = 'tab-button';

    tabButton.onClick.listen((MouseEvent event) {
      switchTab(name, tabButton);
    });

    tabHeaderBar.appendChild(tabButton);

    // Default initialization view state
    if (name == 'Pages and Routes') {
      switchTab(name, tabButton);
    }
  }

  // --- Maintain Original Logic Flow for Pages data bindings ---
  Map<String, dynamic>? selectedPageRef;

  void triggerWorkspaceRefresh() {
    if (selectedPageRef != null) {
      _renderCanvasPage(
          centerCanvas, selectedPageRef!, service, triggerWorkspaceRefresh);
    }
  }

  service.loadSiteConfig().then((_) {
    final siteData = service.getSiteConfig();
    final pagesData = siteData['pages'] ??
        (siteData['site'] != null ? siteData['site']['pages'] : null);

    if (pagesData is List) {
      final publicPages = pagesData
          .where((page) {
            if (page is! Map) return false;
            final slug = page['slug']?.toString();
            return slug != 'dashboard' && slug != 'users';
          })
          .cast<Map<String, dynamic>>()
          .toList();

      _renderLeftNavigation(leftSidebar, publicPages, service, (chosenPage) {
        selectedPageRef = chosenPage;
        triggerWorkspaceRefresh();
      });

      _renderRightPalette(rightPalette);

      if (publicPages.isNotEmpty) {
        selectedPageRef = publicPages.first;
        triggerWorkspaceRefresh();
      }
    }

    // Populate the Website-configuration tab (General + Theme + SEO).
    _renderWebsiteConfigTab(websiteConfigLayout, service);
  });

  // Live reload: when the server broadcasts a config change (from any admin
  // action, including our own writes), refresh the workspace. Uses the unified
  // RealtimeService so it also works under the LAMP polling fallback.
  try {
    final realtime = locator.get<RealtimeService>();
    realtime.events.listen((event) {
      final name = (event['event'] ?? event['type'])?.toString() ?? '';
      if (name == 'config-updated') {
        TrellisLogger.info('Site configurator: applying live config update');
        service.loadSiteConfig().then((_) => triggerWorkspaceRefresh());
      }
    });
  } catch (_) {
    // RealtimeService not registered (e.g. isolated widget test) — skip.
  }

  saveButton.onClick.listen((MouseEvent event) {
    service.loadSiteConfig().then((_) {
      triggerWorkspaceRefresh();
      notify.announce('Configuration reloaded from server.');
    });
  });

  return card;
}
