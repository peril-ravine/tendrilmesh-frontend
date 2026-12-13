library trellis_frontend;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import 'package:trellis_village/trellis_village.dart';
import 'package:trellis_shared/presentation/opa/opa_view.dart';
import 'package:trellis_shared/presentation/sections/client_portal_common.dart';

// Set debug logging for development
void main() {
  final appLogger = AppLogger()
    ..setLevel(TrellisLogger.DEBUG)
    ..addTransport(WebLogTransport());
  locator.register<AppLogger>(appLogger);
  TrellisLogger.attach(appLogger);
  final app = TrellisDashboard();
  app.init().catchError((error, stackTrace) {
    TrellisLogger.error(
        'Failed to initialize Trellis Dashboard', error, stackTrace);
  });
}

/// Main frontend application
class TrellisDashboard {
  late ConfigService _configService;
  WebSocketClient? _wsClient;
  late SectionRegistry _sectionRegistry;
  late SiteConfig _siteConfig;

  /// Initialize the application
  Future<void> init() async {
    TrellisLogger.initStep('Starting Trellis Dashboard initialization');

    // Village + social surface (X.3) — registers section/widget renderers
    // into the shared registries; surfaces self-gate via /village/info.
    installVillageSurface();

    try {
      // Get configuration from meta tags
      TrellisLogger.initStep('Reading configuration from meta tags');
      final apiUrl = document
              .querySelector('meta[name="api-url"]')
              ?.getAttribute('content') ??
          '';
      final wsUrl = document
              .querySelector('meta[name="ws-url"]')
              ?.getAttribute('content') ??
          '';
      List<String> wsUrls = const [];
      try {
        wsUrls = (jsonDecode(document
                    .querySelector('meta[name="ws-urls"]')
                    ?.getAttribute('content') ??
                '[]') as List)
            .map((e) => '$e')
            .toList();
      } catch (_) {}
      final domain = document
              .querySelector('meta[name="domain"]')
              ?.getAttribute('content') ??
          window.location.hostname;
      TrellisLogger.debug(
          'Configuration loaded: API URL=$apiUrl, WS URL=$wsUrl, Domain=$domain');

      // 1. Initialize and Register API & Config Services
      TrellisLogger.initStep('Initializing API client');
      final apiClient = ApiClient(baseUrl: apiUrl);
      // Hydrate access + refresh tokens from storage so requests are
      // authenticated from boot and the 401 interceptor can refresh.
      apiClient.initializeFromStorage();
      _configService = ConfigService(apiClient: apiClient);
      locator.register<ConfigService>(_configService); // <--- REGISTER
      locator.register<ApiClient>(apiClient);
      TrellisLogger.info('API client initialized');

      // 2. Initialize other implicit services if applicable
      // locator.register<AuthService>(AuthService(apiClient));
      // locator.register<PermissionService>(PermissionService());

      // 3. Initialize and Register WebSocket Client
      TrellisLogger.initStep('Initializing WebSocket connection');
      try {
        if (wsUrl.isEmpty) {
          throw Exception('ws-url meta tag content is missing');
        }

        TrellisLogger.debug('Connecting to WebSocket: $wsUrl');
        _wsClient = WebSocketClient(url: wsUrl, urls: wsUrls);

        // Subscribe to your channels
        _wsClient!.subscribe('site-updates.$domain');
        _wsClient!.subscribe('page-changes.$domain');
        _wsClient!.subscribe('content-updates.$domain');

        // Listen for WebSocket updates
        _wsClient!.configUpdates.listen(_handleConfigUpdate);
        locator.register<WebSocketClient>(_wsClient!);
        TrellisLogger.info('WebSocket connection established');
      } catch (e) {
        TrellisLogger.warn('WebSocket connection failed: $e');
        _wsClient = null;
        // Continue without WebSocket - RealtimeService will poll instead
      }

      // Unified real-time source: live WS when available, REST polling otherwise
      // (LAMP hosts may not run a Reverb daemon — see LAMP-Deployment.md).
      final realtime =
          RealtimeService(apiClient: apiClient, wsClient: _wsClient);
      locator.register<RealtimeService>(realtime);
      TrellisLogger.info(
          'RealtimeService registered (live=${realtime.isLive})');

      // Initialize section registry
      TrellisLogger.initStep('Initializing section registry');
      _sectionRegistry = SectionRegistry();
      final sectionCount = _registerSections();
      TrellisLogger.info(
          'Section registry initialized with $sectionCount sections');

      // Load configuration
      TrellisLogger.initStep('Loading dashboard configuration');
      _siteConfig = await _configService.loadConfig();
      TrellisLogger.configLoad(domain, true);
      TrellisLogger.info('Loaded ${_siteConfig.pages.length} pages');

      // Built-in dashboard apps (digital commons) must exist before
      // PermissionService snapshots app permissions below.
      ensureBuiltinDashboardApps(_siteConfig.dashboard);
      // Same for the Commons OPA tab — sites with an explicit views
      // list get the entry injected; sites without one get it via the
      // built-in nav registry.
      ensureBuiltinOpaViews(_siteConfig.dashboard);

      // Register AuthService and PermissionService after loading site configuration
      TrellisLogger.initStep('Registering auth and permission services');
      final permissionService =
          PermissionService.fromSiteConfig(_siteConfig.dashboard);
      locator.register<PermissionService>(permissionService);

      final authService = AuthService(apiClient);
      authService.initializeFromStorage();
      locator.register<AuthService>(authService);
      TrellisLogger.info('Auth and permission services registered');

      // Refresh the cached user in the background — localStorage restores
      // the login-time snapshot, so role/permission changes made by an
      // admin (demotions, revocations) would otherwise not apply until
      // the next login. Failures are non-fatal: the 401 interceptor
      // handles expired sessions.
      if (authService.isAuthenticated) {
        unawaited(authService.getCurrentUser().catchError((_) => <String, dynamic>{}));
      }

      // Register StyleResolver for token-based styling
      TrellisLogger.initStep('Registering StyleResolver');
      final styleResolver =
          StyleResolver(designTokens: _siteConfig.designTokens);
      locator.register<StyleResolver>(styleResolver);
      TrellisLogger.info('StyleResolver registered');

      // Register Notification system
      TrellisLogger.initStep('Registering notification service');
      final notify = NotificationService();
      locator.register<NotificationService>(notify);
      TrellisLogger.info('Notification Service registered');

      // Responsive layout: desktop 3D widget area vs mobile flat/stacked +
      // bottom tab bar. Toggles body class + broadcasts to the 3D section.
      TrellisLogger.initStep('Starting layout mode service');
      final layoutMode = LayoutModeService();
      locator.register<LayoutModeService>(layoutMode);
      layoutMode.start();
      TrellisLogger.info('Layout mode: ${layoutMode.mode.name}');

      // Dashboard widget-stage layout preference (3D / 2D / Cockpit).
      // Pages declare every layout pair; only the active one renders.
      final dashboardLayout = DashboardLayoutService();
      locator.register<DashboardLayoutService>(dashboardLayout);
      dashboardLayout.start();
      dashboardLayout.changes.listen((_) => _renderDashboard());
      TrellisLogger.info('Dashboard layout: ${dashboardLayout.layout.name}');

      // Dashboard chrome theme (light/dark) — pure CSS variable swap on
      // <html data-dashboard-theme>; no re-render needed on change.
      final dashboardTheme = DashboardThemeService();
      locator.register<DashboardThemeService>(dashboardTheme);
      dashboardTheme.start();
      TrellisLogger.info('Dashboard theme: ${dashboardTheme.theme.name}');

      // Per-user widget visibility — hidden apps are filtered out of
      // load_widgets; changes re-render the dashboard with the new set.
      final widgetVisibility = WidgetVisibilityService();
      locator.register<WidgetVisibilityService>(widgetVisibility);
      widgetVisibility.start();
      widgetVisibility.changes.listen((_) => _renderDashboard());
      TrellisLogger.info(
          'Hidden dashboard widgets: ${widgetVisibility.hidden.length}');

      // Central live-update scheduler — widgets register refresh
      // callbacks; ticks skip while the tab is hidden.
      final widgetPoller = WidgetPoller();
      locator.register<WidgetPoller>(widgetPoller);
      TrellisLogger.info('WidgetPoller registered');

      // Widget↔server channel smoke battery — surfaced in the
      // diagnostics widget.
      locator.register<WidgetSmokeService>(WidgetSmokeService());
      TrellisLogger.info('WidgetSmokeService registered');

      // Auth gate: every dashboard app requires a role, so an anonymous
      // visitor can only ever see a broken shell firing 401s — show a
      // sign-in prompt instead. The shared modal returns to /dashboard.
      final auth = locator.get<AuthService>();
      if (!auth.isAuthenticated) {
        _renderSignInGate();
        TrellisLogger.initComplete();
        return;
      }

      // Render initial page
      TrellisLogger.initStep('Rendering dashboard');
      _renderDashboard();

      TrellisLogger.initComplete();
    } catch (e, stackTrace) {
      TrellisLogger.initFailed(e.toString());
      TrellisLogger.error('Initialization error', e, stackTrace);
      rethrow;
    }
  }

  /// Register all available sections
  int _registerSections() {
    return _sectionRegistry.registerAllSections('Any');
  }

  /// Anonymous dashboard gate — sign-in prompt instead of a shell whose
  /// every widget 401s. Uses the shared portal sign-in modal, which
  /// returns to the current path (/dashboard) on success.
  void _renderSignInGate() {
    final container = document.getElementById('app');
    if (container == null) return;
    (container as HTMLElement).innerHTML = ''.toJS;

    final gate = document.createElement('div') as HTMLDivElement
      ..className = 'dashboard-auth-gate'
      ..style.cssText =
          'display:flex;flex-direction:column;align-items:center;justify-content:center;'
          'min-height:60vh;gap:1rem;text-align:center;padding:2rem;';
    final title = document.createElement('h1') as HTMLHeadingElement
      ..textContent = 'Sign in to open the dashboard'
      ..style.cssText = 'font-size:1.5rem;margin:0;';
    final note = document.createElement('p') as HTMLParagraphElement
      ..textContent =
          'The dashboard is for village members and administrators. '
          'Sign in with your Trellis account to continue.'
      ..style.cssText = 'opacity:.7;max-width:32rem;margin:0;';
    gate.appendChild(title);
    gate.appendChild(note);
    gate.appendChild(portalSignInButton(label: 'Sign in', cls: 'portal-signin-btn'));
    container.appendChild(gate);
  }

  /// Render the current page
  void _renderDashboard() {
    TrellisLogger.debug('Starting to render dashboard');
    final container = document.getElementById('app');
    if (container == null) {
      TrellisLogger.error('App container not found');
      return;
    }

    // Clear previous render: sections AND mounted widget elements (they are
    // re-created by loadDashboardWidgets below).
    (container as HTMLElement).innerHTML = ''.toJS;
    final staleWidgets = document.querySelectorAll('[id^="widget-render-"]');
    for (var i = 0; i < staleWidgets.length; i++) {
      (staleWidgets.item(i) as Element?)?.remove();
    }

    // Apply color scheme
    TrellisLogger.debug('Applying color scheme');
    _applyColorScheme();

    TrellisLogger.debug('Finding page for current route');
    final currentPath = window.location.pathname;
    TrellisLogger.pageNavigation('previous', currentPath);

    TrellisLogger.debug('Finding page for route: $currentPath');
    final page = _siteConfig.findPageByRoute(currentPath);

    if (page != null) {
      TrellisLogger.info('Rendering page: ${page.title} (${page.slug})');
      // Update page title
      document.title = page.title;

      // Render sections — only the layout pair matching the user's
      // dashboard layout preference is visible; other pairs are filtered out.
      TrellisLogger.debug('Rendering sections for page: ${page.title}');
      final layoutService = locator.get<DashboardLayoutService>();
      final visibleSections = layoutService.visibleSections(page.sections);

      for (final section in visibleSections) {
        TrellisLogger.sectionRender(section.type.toString(), section.id);
        final element = _sectionRegistry.createSection(section);
        container.appendChild(element as Node);
      }
      TrellisLogger.info('Rendered ${visibleSections.length} sections');

      // Hoist chrome controls — the active layout's control bar and the
      // OPA screen nav — directly under the header so all navigation
      // lives in one top strip instead of trailing their viewports.
      final headerEl = container.querySelector('.header-section');
      if (headerEl != null) {
        final chrome = container.querySelectorAll(
            '.div3d-control-bar-section, .div2d-control-bar-section, '
            '.cockpit-control-bar-section, .opa-control-bar-section, '
            '#dashboard-actions');
        final anchor = headerEl.nextSibling;
        for (var i = 0; i < chrome.length; i++) {
          final el = chrome.item(i);
          if (el != null) {
            headerEl.parentNode?.insertBefore(el, anchor);
          }
        }
      }
    } else {
      TrellisLogger.warn('Page not found for route: $currentPath');
      container.textContent = 'Page not found';
    }

    // Load dashboard widgets. The paired control-bar + widget-stage sections
    // may be any of the layout pairs (div3d/div2d/cockpit); all mount widgets
    // through the same canvas_orchestration channel. Only the pair matching
    // the active layout preference was rendered above.
    final Element? canvas_control = document.querySelector(
        '#dashboard-actions, .div3d-control-bar-section, .div2d-control-bar-section, .cockpit-control-bar-section');
    final Element? canvas_stage = document.querySelector(
        '#dashboard-screens, .div3d-viewport-stage, .div2d-viewport, .cockpit-viewport');
    if (canvas_control == null || canvas_stage == null) {
      TrellisLogger.warn(
          'dashboard-actions or dashboard-screens section not found, skipping widget loading');
      return;
    } else {
      TrellisLogger.debug(
          'Found dashboard-actions and dashboard-screens sections, proceeding to load widgets');
    }

    // Dashboard data contains widget permissions
    final dashboardData = _siteConfig.dashboard;

    // Render widgets — scoped pages (nested cockpits) only load their
    // configured subset of apps.
    loadDashboardWidgets(dashboardData, scope: page?.dashboardScope);
  }

  /// Apply color scheme to CSS variables.
  ///
  /// Only accent colors are taken from the site — the dashboard keeps its
  /// own neutral admin palette (dashboard.css `:root`) for background,
  /// surface, text and borders so admin UI stays readable regardless of
  /// the public site's theme.
  void _applyColorScheme() {
    final root = document.documentElement as HTMLElement?;
    if (root != null) {
      root.style.setProperty('--primary', _siteConfig.colorScheme.primary);
      root.style.setProperty('--secondary', _siteConfig.colorScheme.secondary);
    }
  }

  /// Handle configuration updates from WebSocket
  void _handleConfigUpdate(Map<String, dynamic> event) {
    // TrellisLogger.debug('Received config update: $event');

    if (event['type'] == 'config-updated' ||
        event['event'] == 'config-updated') {
      final configData = event['config'] as Map<String, dynamic>?;
      if (configData != null) {
        TrellisLogger.info('Processing config update');
        _siteConfig = SiteConfig.fromJson(configData);
        _configService.updateConfig(_siteConfig);
        _renderDashboard();
      }
    } else if (event['type'] == 'page-changed' ||
        event['event'] == 'page-changed') {
      TrellisLogger.info('Processing page change event');
      _renderDashboard();
    }
  }
}
