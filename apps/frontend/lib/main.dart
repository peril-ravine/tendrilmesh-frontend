library tendrilmesh_frontend;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart';
import 'package:tendrilmesh_shared/tendrilmesh_shared.dart';
import 'package:tendrilmesh_village/tendrilmesh_village.dart';

import 'wizard.dart';

// Set debug logging for development
void main() {
  final appLogger = AppLogger()
    ..setLevel(TendrilMeshLogger.DEBUG)
    ..addTransport(WebLogTransport());
  locator.register<AppLogger>(appLogger);
  TendrilMeshLogger.attach(appLogger);
  final app = TendrilMeshFrontend();
  app.init().catchError((error, stackTrace) {
    TendrilMeshLogger.error(
        'Failed to initialize TendrilMesh Frontend', error, stackTrace);
  });
}

/// Main frontend application
class TendrilMeshFrontend {
  late ConfigService _configService;
  late ApiClient _apiClient;
  WebSocketClient? _wsClient;
  RealtimeService? _realtime;
  AnalyticsService? _analytics;
  late SectionRegistry _sectionRegistry;
  late SiteConfig _siteConfig;

  /// Exchange a `?magic_token=` query param for a session. Runs once at
  /// boot; strips the param afterwards so refreshes/back-nav don't
  /// re-redeem (tokens are single-use anyway). Failures are non-fatal —
  /// the visitor simply stays anonymous.
  Future<void> _redeemMagicToken(ApiClient apiClient) async {
    final token = Uri.base.queryParameters['magic_token'];
    if (token == null || token.isEmpty) {
      return;
    }
    try {
      final response = await apiClient.post('/auth/magic-login',
          body: {'token': token});
      final data = jsonDecode(response) as Map<String, dynamic>;
      if (data['token'] != null) {
        final storage = window.localStorage;
        storage.setItem('auth_token', data['token'] as String);
        if (data['refresh_token'] != null) {
          storage.setItem('refresh_token', data['refresh_token'] as String);
        }
        if (data['user'] != null) {
          storage.setItem('current_user', jsonEncode(data['user']));
        }
        TendrilMeshLogger.userAction('magic_login_success');
      }
    } catch (error) {
      TendrilMeshLogger.error('Magic-link redemption failed', error);
    } finally {
      // Strip the token from the URL regardless of outcome.
      final uri = Uri.base;
      final params = Map<String, String>.from(uri.queryParameters)
        ..remove('magic_token');
      window.history.replaceState(
          null,
          '',
          params.isEmpty
              ? '${uri.path}${uri.fragment.isEmpty ? '' : '#${uri.fragment}'}'
              : '${uri.path}?${Uri(queryParameters: params).query}${uri.fragment.isEmpty ? '' : '#${uri.fragment}'}');
    }
  }

  /// Initialize the application
  Future<void> init() async {
    TendrilMeshLogger.initStep('Starting TendrilMesh Frontend initialization');

    // Village + social surface (X.3) — registers section/widget renderers
    // into the shared registries; surfaces self-gate via /village/info.
    installVillageSurface();

    try {
      // Get configuration from meta tags
      TendrilMeshLogger.initStep('Reading configuration from meta tags');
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

      TendrilMeshLogger.debug(
          'Configuration loaded: API URL=$apiUrl, WS URL=$wsUrl, Domain=$domain');

      // Initialize services
      TendrilMeshLogger.initStep('Initializing API client');
      final apiClient = ApiClient(baseUrl: apiUrl);
      _apiClient = apiClient;
      // Hydrate any persisted tokens so an authenticated visitor gets
      // DB-merged rendering content (see _renderCurrentPage).
      _apiClient.initializeFromStorage();
      // Public pages also build services (VillageService, SocialService
      // dependents) that resolve ApiClient through the locator.
      locator.register<ApiClient>(apiClient);
      // Declarative data-post/data-collect actions also work in raw body
      // HTML on public pages, not just inside template widgets.
      wireGlobalTemplateActions();
      // Magic-link sign-in: emailed URLs carry ?magic_token=… — redeem
      // before first render so the visitor lands authenticated.
      await _redeemMagicToken(apiClient);
      _configService = ConfigService(apiClient: apiClient);
      // Sections read site.brand/site.social through the locator once
      // config is cached (footer identity, social links, booking CTA).
      locator.register<ConfigService>(_configService);
      TendrilMeshLogger.info('API client initialized');

      // Analytics: begin a session (emits session_start once per browser).
      // Fire-and-forget — never blocks or breaks rendering.
      _analytics = AnalyticsService(apiClient);
      _analytics!.start();

      // Initialize WebSocket (optional - fail gracefully if not available)
      TendrilMeshLogger.initStep('Initializing WebSocket connection');
      try {
        if (wsUrl.isEmpty) {
          throw Exception('ws-url meta tag content is missing');
        }

        TendrilMeshLogger.debug('Connecting to WebSocket: $wsUrl');
        _wsClient = WebSocketClient(url: wsUrl, urls: wsUrls);

        // Subscribe to your channels
        _wsClient!.subscribe('site-updates.$domain');
        _wsClient!.subscribe('page-changes.$domain');
        _wsClient!.subscribe('content-updates.$domain');

        // Listen for WebSocket updates
        _wsClient!.configUpdates.listen(_handleConfigUpdate);
        TendrilMeshLogger.info('WebSocket connection established');
      } catch (e) {
        TendrilMeshLogger.warn('WebSocket connection failed: $e');
        _wsClient = null;
        // Continue without WebSocket - polling fallback below keeps content fresh
      }

      // Real-time with graceful degradation. When no Reverb daemon is present
      // (typical on a cheap LAMP host), poll the page-config endpoint so the
      // rendered site still picks up config changes. See LAMP-Deployment.md.
      _realtime = RealtimeService(apiClient: apiClient, wsClient: _wsClient);
      // Sections (feed, etc.) consume live broadcasts through the locator.
      locator.register<RealtimeService>(_realtime!);
      // pollEndpoint self-gates: it only ticks while the socket is down
      // and disarms the moment it connects — registering unconditionally
      // keeps the fallback armed for mid-session drops too.
      _realtime!.pollEndpoint(
        'page-config',
        '/page-config',
        interval: const Duration(seconds: 30),
      );
      _realtime!.events.listen(_handlePolledConfig);

      // Initialize section registry
      TendrilMeshLogger.initStep('Initializing section registry');
      _sectionRegistry = SectionRegistry();
      final int sectionCount = _registerSections();
      TendrilMeshLogger.info(
          'Section registry initialized with ${sectionCount}sections');

      // Load configuration
      TendrilMeshLogger.initStep('Loading site configuration');
      _siteConfig = await _configService.loadConfig();
      // Seed the dedupe key with the exact bytes just fetched — without
      // this the first content.updated/polled refresh always looks
      // "different" (null baseline) and re-renders the whole page,
      // wiping mounted widgets like the village first-person scene.
      _lastConfigJson = _apiClient.lastPageConfigRaw;
      TendrilMeshLogger.configLoad(domain, true);
      TendrilMeshLogger.info('Loaded ${_siteConfig.pages.length} pages');

      // Set design tokens on section registry
      _sectionRegistry.setDesignTokens(_siteConfig.designTokens);
      TendrilMeshLogger.info('Set design tokens on section registry');

      // Render initial page
      TendrilMeshLogger.initStep('Rendering initial page');
      _renderCurrentPage();

      TendrilMeshLogger.initComplete();
    } catch (e, stackTrace) {
      TendrilMeshLogger.initFailed(e.toString());
      TendrilMeshLogger.error('Initialization error', e, stackTrace);
      rethrow;
    }
  }

  /// Register all available sections
  int _registerSections() {
    return _sectionRegistry.registerAllSections('Any');
  }

  /// Render the current page
  /// Path of the last rendered page — used to detect same-page re-renders
  /// (live updates) vs. real navigation.
  String? _lastRenderedPath;

  /// Render wrapper: preserves scroll position when the same page is
  /// re-rendered in place (content.updated broadcasts rebuild the whole
  /// tree — without this every mutation jumps the viewport to the top).
  void _renderCurrentPage() {
    final container = document.getElementById('app');
    if (container == null) {
      TendrilMeshLogger.error('App container not found');
      return;
    }
    final currentPath = window.location.pathname;
    final preserveScroll = _lastRenderedPath == currentPath;
    final savedScrollY = window.scrollY;
    _lastRenderedPath = currentPath;

    _renderCurrentPageInner();

    if (preserveScroll && savedScrollY > 0) {
      document.scrollingElement?.scrollTop = savedScrollY;
      // Sections fill in asynchronously (images, fetched content) — the
      // document may still be growing, so re-assert once it settles.
      Timer(const Duration(milliseconds: 500), () {
        if (_lastRenderedPath == currentPath) {
          document.scrollingElement?.scrollTop = savedScrollY;
        }
      });
    }
  }

  void _renderCurrentPageInner() {
    final container = document.getElementById('app');
    if (container == null) {
      TendrilMeshLogger.error('App container not found');
      return;
    }

    // Clear existing children
    (container as HTMLElement).innerHTML = ''.toJS;

    // Apply design tokens
    _applyDesignTokens();

    // Generate CSS classes
    _generateStyleClasses();

    final currentPath = window.location.pathname;
    TendrilMeshLogger.pageNavigation('previous', currentPath);

    // Gateway/Domicile swap: the tavern gateway (`/`) is the public face;
    // signed-in villagers get their domicile instead. `/domicile` is
    // members-only — anonymous visitors are sent back to the tavern.
    final hasSession = _apiClient.token != null;
    final hasDomicile =
        _siteConfig.findPageByRoute('/domicile') != null;
    if (hasDomicile && currentPath == '/' && hasSession) {
      window.location.href = '/domicile';
      return;
    }
    if (hasDomicile && currentPath == '/domicile' && !hasSession) {
      window.location.href = '/';
      return;
    }

    // "Build a Website" wizard is a built-in route, not a configured page.
    // `/sitebuilder` is the route the public nav links to; `/build` and
    // `/get-started` are aliases. The interactive wizard supersedes the old
    // static "coming soon" sitebuilder page.
    if (currentPath == '/build' ||
        currentPath == '/get-started' ||
        currentPath == '/sitebuilder') {
      TendrilMeshLogger.info('Rendering Build-a-Website wizard');
      _analytics?.trackPageview('build-wizard');
      final wizard = BuildWebsiteWizard(_apiClient);
      container.appendChild(wizard.render() as Node);
      return;
    }

    Page? page = _siteConfig.findPageByRoute(currentPath);
    Map<String, String>? routeParams;

    // Pattern routes like `/blog/:slug` — resolved after exact matches.
    if (page == null) {
      final match = _siteConfig.matchPagePattern(currentPath);
      if (match != null) {
        page = match.page;
        routeParams = match.params;
      }
    }

    if (page != null) {
      TendrilMeshLogger.info('Rendering page: ${page.title} (${page.slug})');
      // Update page title and SEO meta tags
      _updatePageSeo(page);

      // Record a pageview (fire-and-forget).
      _analytics?.trackPageview(page.slug);

      if (page.dynamicSource != null && routeParams != null) {
        _renderDynamicPage(container, page, routeParams);
        return;
      }

      // Render the static sections immediately so the visitor never waits on
      // the network, then try to enrich with DB-merged content in the
      // background. This keeps first paint fast and degrades gracefully.
      _renderSections(container, page.sections);
      TendrilMeshLogger.info('Rendered ${page.sections.length} static sections');

      _enrichWithRenderingConfig(container, currentPath, page.sections);
    } else {
      TendrilMeshLogger.warn('Page not found for route: $currentPath');
      container.textContent = 'Page not found';
    }
  }

  /// Render a pattern-routed page (e.g. `/blog/:slug`) by fetching its
  /// dynamic content item and injecting it into each section's content as
  /// `item` so detail renderers (postDetail etc.) can display it.
  void _renderDynamicPage(
      HTMLElement container, Page page, Map<String, String> params) {
    final dyn = page.dynamicSource!;
    final collection = dyn['collection']?.toString() ?? '';
    final paramName = dyn['param']?.toString() ?? 'slug';
    final slug = params[paramName] ?? '';

    if (collection.isEmpty || slug.isEmpty) {
      _renderSections(container, page.sections);
      return;
    }

    // Render the shell immediately, then swap in the item when it arrives.
    _renderSections(container, page.sections);

    _apiClient.getJson('/content/$collection/${Uri.encodeComponent(slug)}')
        .then((item) {
      // Navigated away while fetching — drop the result.
      final current = _siteConfig.matchPagePattern(window.location.pathname);
      if (current == null || !identical(current.page, page)) return;

      final dynamicInfo = {'collection': collection, 'slug': slug};
      final sections = page.sections.map((section) {
        final content = section.content;
        if (content is Map) {
          final merged = Map<String, dynamic>.from(
              content.cast<String, dynamic>());
          merged['item'] = item;
          merged['dynamic'] = dynamicInfo;
          return section.copyWith(content: merged);
        }
        return section.copyWith(
            content: {'item': item, 'dynamic': dynamicInfo});
      }).toList();

      _renderSections(container, sections);
      TendrilMeshLogger.info(
          'Rendered dynamic page ${page.slug} with $collection/$slug');
    }).catchError((e) {
      TendrilMeshLogger.warn('Dynamic content fetch failed for $collection/$slug: $e');
    });
  }

  /// Render a list of sections into the container (clearing it first).
  void _renderSections(HTMLElement container, List<Section> sections) {
    container.innerHTML = ''.toJS;
    for (final section in sections) {
      final element = _sectionRegistry.createSection(section);
      container.appendChild(element as Node);
    }
  }

  /// Fetch the DB-merged rendering config for [route] and, if it provides
  /// sections, re-render with them (they carry admin-authored content overrides
  /// that the static bundle doesn't have).
  ///
  /// `GET /rendering-config` is an authenticated endpoint. For anonymous
  /// visitors it returns 401 and we simply keep the already-rendered static
  /// sections — no error surfaced. Any failure is non-fatal.
  void _enrichWithRenderingConfig(
      HTMLElement container, String route, List<Section> rendered) {
    final query = route.isEmpty ? '' : '?route=${Uri.encodeQueryComponent(route)}';
    _apiClient.getJson('/rendering-config$query').then((data) {
      final rawSections = data['sections'];
      if (rawSections is! List || rawSections.isEmpty) return;

      final merged = rawSections
          .whereType<Map>()
          .map((e) => Section.fromJson(e.cast<String, dynamic>()))
          .toList();

      if (merged.isEmpty) return;

      // The endpoint returns the same merged config the static render
      // already used — re-rendering unconditionally would wipe any
      // in-progress form input. Only repaint when the payload actually
      // differs (e.g. an admin saved an override mid-session).
      if (_sectionsEqual(merged, rendered)) {
        TendrilMeshLogger.debug(
            'rendering-config identical to static render — skipping repaint');
        return;
      }

      // Only re-render if the route hasn't changed while we were waiting.
      if (window.location.pathname != route) return;

      _renderSections(container, merged);
      TendrilMeshLogger.info(
          'Enriched with ${merged.length} DB-merged sections from rendering-config');
    }).catchError((e) {
      // Anonymous visitor (401) or offline — static sections already showing.
      TendrilMeshLogger.debug('rendering-config enrichment skipped: $e');
    });
  }

  /// Deep-compare two section lists via their JSON form. Key order is
  /// stable because both sides are built by [Section.fromJson] from the
  /// same API payload shape.
  bool _sectionsEqual(List<Section> a, List<Section> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (jsonEncode(a[i].toJson()) != jsonEncode(b[i].toJson())) {
        return false;
      }
    }
    return true;
  }

  /// Apply design tokens to CSS variables
  void _applyDesignTokens() {
    final root = document.documentElement as HTMLElement?;
    if (root != null) {
      final tokens = _siteConfig.designTokens;

      // Apply color tokens
      tokens.colors.forEach((key, value) {
        root.style.setProperty('--color-$key', value);
      });

      // Apply typography tokens
      tokens.typography.forEach((key, value) {
        root.style.setProperty('--typography-$key', value);
      });

      // Apply spacing tokens
      tokens.spacing.forEach((key, value) {
        root.style.setProperty('--spacing-$key', value);
      });

      // Apply border radius tokens
      tokens.borderRadius.forEach((key, value) {
        root.style.setProperty('--radius-$key', value);
      });

      TendrilMeshLogger.info('Applied design tokens to CSS variables');
    }
  }

  /// Generate CSS classes in the head
  void _generateStyleClasses() {
    final head = document.head;
    if (head == null) {
      TendrilMeshLogger.error('Head element not found');
      return;
    }

    // Remove existing style element if present
    final existingStyle = document.getElementById('tendrilmesh-style-classes');
    if (existingStyle != null) {
      existingStyle.remove();
    }

    // Create style element
    final styleElement = document.createElement('style') as HTMLStyleElement;
    styleElement.id = 'tendrilmesh-style-classes';

    // Generate CSS classes
    final css = _generateCSS();

    styleElement.textContent = css;
    head.appendChild(styleElement);

    TendrilMeshLogger.info('Generated CSS classes in head');
  }

  /// Generate CSS content for style classes
  String _generateCSS() {
    final tokens = _siteConfig.designTokens;
    final buffer = StringBuffer();

    // Background color classes
    tokens.colors.forEach((key, value) {
      buffer.writeln('.bg-$key { background-color: var(--color-$key); }');
    });

    // Text color classes
    tokens.colors.forEach((key, value) {
      buffer.writeln('.text-$key { color: var(--color-$key); }');
    });

    // Padding Y classes
    tokens.spacing.forEach((key, value) {
      buffer.writeln(
          '.padding-y-$key { padding-top: var(--spacing-$key); padding-bottom: var(--spacing-$key); }');
    });

    // Padding X classes
    tokens.spacing.forEach((key, value) {
      buffer.writeln(
          '.padding-x-$key { padding-left: var(--spacing-$key); padding-right: var(--spacing-$key); }');
    });

    // Padding classes
    tokens.spacing.forEach((key, value) {
      buffer.writeln('.padding-$key { padding: var(--spacing-$key); }');
    });

    // Margin Y classes
    tokens.spacing.forEach((key, value) {
      buffer.writeln(
          '.margin-y-$key { margin-top: var(--spacing-$key); margin-bottom: var(--spacing-$key); }');
    });

    // Margin X classes
    tokens.spacing.forEach((key, value) {
      buffer.writeln(
          '.margin-x-$key { margin-left: var(--spacing-$key); margin-right: var(--spacing-$key); }');
    });

    // Margin classes
    tokens.spacing.forEach((key, value) {
      buffer.writeln('.margin-$key { margin: var(--spacing-$key); }');
    });

    // Border radius classes
    tokens.borderRadius.forEach((key, value) {
      buffer.writeln('.rounded-$key { border-radius: var(--radius-$key); }');
    });

    // Text alignment classes
    buffer.writeln('.text-center { text-align: center; }');
    buffer.writeln('.text-left { text-align: left; }');
    buffer.writeln('.text-right { text-align: right; }');

    // Gap classes
    tokens.spacing.forEach((key, value) {
      buffer.writeln('.gap-$key { gap: var(--spacing-$key); }');
    });

    return buffer.toString();
  }

  /// Update page SEO meta tags
  void _updatePageSeo(Page page) {
    // Update document title
    document.title = page.title;

    // Use page-specific SEO data, falling back to site-level SEO, then to defaults
    final pageSeo = page.seo;
    final siteSeo = _siteConfig.seo;
    final pageMeta = page.meta;

    // Update description meta tag
    _updateMetaTag('name', 'description',
        pageMeta?.description ?? _siteConfig.description ?? '');

    // Update keywords meta tag
    _updateMetaTag('name', 'keywords', pageMeta?.keywords ?? '');

    // Update Open Graph tags
    _updateMetaTag('property', 'og:title',
        pageSeo?.ogTitle ?? siteSeo?.ogTitle ?? page.title);
    _updateMetaTag(
        'property',
        'og:description',
        pageSeo?.ogDescription ??
            siteSeo?.ogDescription ??
            _siteConfig.description ??
            '');
    _updateMetaTag(
        'property', 'og:image', pageSeo?.ogImage ?? siteSeo?.ogImage ?? '');
    _updateMetaTag(
        'property', 'og:type', pageSeo?.ogType ?? siteSeo?.ogType ?? 'website');

    // Update Twitter Card tag
    _updateMetaTag('name', 'twitter:card',
        pageSeo?.twitterCard ?? siteSeo?.twitterCard ?? '');

    // Update canonical link
    _updateLinkTag('canonical',
        pageSeo?.canonical ?? siteSeo?.canonical ?? window.location.href);

    // Update robots meta tag
    _updateMetaTag('name', 'robots',
        pageSeo?.robots ?? siteSeo?.robots ?? 'index, follow');

    TendrilMeshLogger.debug('Updated SEO meta tags for page: ${page.slug}');
  }

  /// Helper to update a meta tag
  void _updateMetaTag(String attribute, String key, String content) {
    final selector = 'meta[$attribute="$key"]';
    final metaTag = document.querySelector(selector);
    if (metaTag != null) {
      metaTag.setAttribute('content', content);
    } else {
      TendrilMeshLogger.warn('Meta tag not found: $selector');
    }
  }

  /// Helper to update a link tag
  void _updateLinkTag(String rel, String href) {
    final selector = 'link[rel="$rel"]';
    final linkTag = document.querySelector(selector);
    if (linkTag != null) {
      linkTag.setAttribute('href', href);
    } else {
      TendrilMeshLogger.warn('Link tag not found: $selector');
    }
  }

  /// Handle configuration updates from WebSocket
  void _handleConfigUpdate(Map<String, dynamic> event) {
    // TendrilMeshLogger.debug('Received config update: $event');

    if (event['type'] == 'config-updated' ||
        event['event'] == 'config-updated') {
      final configData = event['config'] as Map<String, dynamic>?;
      if (configData != null) {
        TendrilMeshLogger.info('Processing config update');
        _siteConfig = SiteConfig.fromJson(configData);
        _configService.updateConfig(_siteConfig);
        _renderCurrentPage();
      }
    } else if (event['type'] == 'page-changed' ||
        event['event'] == 'page-changed') {
      TendrilMeshLogger.info('Processing page change event');
      _renderCurrentPage();
    } else if (event['type'] == 'content.updated' ||
        event['event'] == 'content.updated') {
      // Any content mutation — refetch the merged page-config so public
      // pages reflect it immediately (deduped by _lastConfigJson).
      _contentRefreshDebounce?.cancel();
      _contentRefreshDebounce = Timer(const Duration(milliseconds: 500),
          () => unawaited(_refreshPageConfig()));
    }
  }

  Timer? _contentRefreshDebounce;

  /// Refetch `/page-config` after a content broadcast and run it through
  /// the same apply path as the polling fallback.
  Future<void> _refreshPageConfig() async {
    try {
      final raw = await _apiClient.get('/page-config');
      _handlePolledConfig({'event': 'page-config', 'data': raw});
    } catch (e) {
      TendrilMeshLogger.debug('Content-update refresh failed: $e');
    }
  }

  /// Last-seen serialized config, so polling only re-renders on real changes.
  String? _lastConfigJson;

  /// Handle a polled page-config payload (RealtimeService fallback).
  ///
  /// The event carries the raw response string under `data`. We only re-render
  /// when the config actually changed to avoid a churny 30s repaint.
  void _handlePolledConfig(Map<String, dynamic> event) {
    if (event['event'] != 'page-config') return;

    final raw = event['data'] as String?;
    if (raw == null || raw == _lastConfigJson) return;
    _lastConfigJson = raw;

    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final updated = SiteConfig.fromJson(json);
      _siteConfig = updated;
      _configService.updateConfig(updated);
      TendrilMeshLogger.info('Applied polled config update');
      _renderCurrentPage();
    } catch (e, st) {
      TendrilMeshLogger.error('Failed to apply polled config', e, st);
    }
  }
}
