library trellis_frontend;

import 'dart:js_interop';

import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

// Set debug logging for development
void main() {
  TrellisLogger.setLevel(TrellisLogger.DEBUG);
  final app = TrellisFrontend();
  app.init().catchError((error, stackTrace) {
    TrellisLogger.error(
        'Failed to initialize Trellis Frontend', error, stackTrace);
  });
}

/// Main frontend application
class TrellisFrontend {
  late ConfigService _configService;
  late WebSocketClient _wsClient;
  late SectionRegistry _sectionRegistry;
  late SiteConfig _siteConfig;

  /// Initialize the application
  Future<void> init() async {
    TrellisLogger.initStep('Starting Trellis Frontend initialization');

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
      final domain = document
              .querySelector('meta[name="domain"]')
              ?.getAttribute('content') ??
          window.location.hostname;

      TrellisLogger.debug(
          'Configuration loaded: API URL=$apiUrl, WS URL=$wsUrl, Domain=$domain');

      // Initialize services
      TrellisLogger.initStep('Initializing API client');
      final apiClient = ApiClient(baseUrl: apiUrl);
      _configService = ConfigService(apiClient: apiClient);
      TrellisLogger.info('API client initialized');

      // Initialize WebSocket (optional - fail gracefully if not available)
      TrellisLogger.initStep('Initializing WebSocket connection');
      try {
        if (wsUrl.isEmpty) {
          throw Exception('ws-url meta tag content is missing');
        }

        TrellisLogger.debug('Connecting to WebSocket: $wsUrl');
        _wsClient = WebSocketClient(url: wsUrl);

        // Subscribe to your channels
        _wsClient.subscribe('site-updates.$domain');
        _wsClient.subscribe('page-changes.$domain');

        // Listen for WebSocket updates
        _wsClient.configUpdates.listen(_handleConfigUpdate);
        TrellisLogger.info('WebSocket connection established');
      } catch (e) {
        TrellisLogger.warn('WebSocket connection failed: $e');
        // Continue without WebSocket - app will still work with polling
      }

      // Initialize section registry
      TrellisLogger.initStep('Initializing section registry');
      _sectionRegistry = SectionRegistry();
      final int sectionCount = _registerSections();
      TrellisLogger.info(
          'Section registry initialized with ${sectionCount}sections');

      // Load configuration
      TrellisLogger.initStep('Loading site configuration');
      _siteConfig = await _configService.loadConfig();
      TrellisLogger.configLoad(domain, true);
      TrellisLogger.info('Loaded ${_siteConfig.pages.length} pages');

      // Set design tokens on section registry
      _sectionRegistry.setDesignTokens(_siteConfig.designTokens);
      TrellisLogger.info('Set design tokens on section registry');

      // Render initial page
      TrellisLogger.initStep('Rendering initial page');
      _renderCurrentPage();

      TrellisLogger.initComplete();
    } catch (e, stackTrace) {
      TrellisLogger.initFailed(e.toString());
      TrellisLogger.error('Initialization error', e, stackTrace);
      rethrow;
    }
  }

  /// Register all available sections
  int _registerSections() {
    return _sectionRegistry.registerAllSections('Frontend');
  }

  /// Render the current page
  void _renderCurrentPage() {
    final container = document.getElementById('app');
    if (container == null) {
      TrellisLogger.error('App container not found');
      return;
    }

    // Clear existing children
    (container as HTMLElement).innerHTML = ''.toJS;

    // Apply design tokens
    _applyDesignTokens();

    // Generate CSS classes
    _generateStyleClasses();

    final currentPath = window.location.pathname;
    TrellisLogger.pageNavigation('previous', currentPath);

    final page = _siteConfig.findPageByRoute(currentPath);

    if (page != null) {
      TrellisLogger.info('Rendering page: ${page.title} (${page.slug})');
      // Update page title and SEO meta tags
      _updatePageSeo(page);

      // Render sections
      for (final section in page.sections) {
        final element = _sectionRegistry.createSection(section);
        container.appendChild(element as Node);
      }
      TrellisLogger.info('Rendered ${page.sections.length}sections');
    } else {
      TrellisLogger.warn('Page not found for route: $currentPath');
      container.textContent = 'Page not found';
    }
  }

  /// Apply design tokens to CSS variables
  void _applyDesignTokens() {
    final root = document.documentElement;
    if (root is HTMLElement) {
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

      TrellisLogger.info('Applied design tokens to CSS variables');
    }
  }

  /// Generate CSS classes in the head
  void _generateStyleClasses() {
    final head = document.head;
    if (head == null) {
      TrellisLogger.error('Head element not found');
      return;
    }

    // Remove existing style element if present
    final existingStyle = document.getElementById('trellis-style-classes');
    if (existingStyle != null) {
      existingStyle.remove();
    }

    // Create style element
    final styleElement = document.createElement('style') as HTMLStyleElement;
    styleElement.id = 'trellis-style-classes';

    // Generate CSS classes
    final css = _generateCSS();

    styleElement.textContent = css;
    head.appendChild(styleElement);

    TrellisLogger.info('Generated CSS classes in head');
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

    TrellisLogger.debug('Updated SEO meta tags for page: ${page.slug}');
  }

  /// Helper to update a meta tag
  void _updateMetaTag(String attribute, String key, String content) {
    final selector = 'meta[$attribute="$key"]';
    final metaTag = document.querySelector(selector);
    if (metaTag != null) {
      metaTag.setAttribute('content', content);
    } else {
      TrellisLogger.warn('Meta tag not found: $selector');
    }
  }

  /// Helper to update a link tag
  void _updateLinkTag(String rel, String href) {
    final selector = 'link[rel="$rel"]';
    final linkTag = document.querySelector(selector);
    if (linkTag != null) {
      linkTag.setAttribute('href', href);
    } else {
      TrellisLogger.warn('Link tag not found: $selector');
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
        _renderCurrentPage();
      }
    } else if (event['type'] == 'page-changed' ||
        event['event'] == 'page-changed') {
      TrellisLogger.info('Processing page change event');
      _renderCurrentPage();
    }
  }
}
