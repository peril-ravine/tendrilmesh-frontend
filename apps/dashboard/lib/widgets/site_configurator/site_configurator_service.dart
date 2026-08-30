import 'dart:convert';
import 'package:trellis_shared/trellis_shared.dart';

/// Site Configurator Service for managing standard JSON site configuration profiles
class SiteConfiguratorService {
  late final ApiClient _apiClient;
  Map<String, dynamic>? _siteConfig;

  SiteConfiguratorService() {
    _apiClient = locator.get<ApiClient>();
  }

  void initialize() {
    TrellisLogger.info('Initializing Site Configurator Service...');
  }

  Map<String, dynamic> getSiteConfig() {
    return _siteConfig ?? {};
  }

  Future<void> loadSiteConfig() async {
    try {
      TrellisLogger.info('Loading site configuration');
      final response = await _apiClient.get('/site-config');
      _siteConfig = jsonDecode(response) as Map<String, dynamic>;
      TrellisLogger.info('Site configuration loaded successfully');
    } catch (e) {
      TrellisLogger.error('Failed to load site configuration', e);
      _siteConfig = {};
    }
  }

  /// Appends a new section matching the JSON specification to a specific page route array
  Future<void> appendSectionToRoute(
      String route, Map<String, dynamic> newSection) async {
    try {
      final config = _siteConfig;
      if (config != null) {
        final pagesList = config['pages'] ??
            (config['site'] != null ? config['site']['pages'] : null);
        if (pagesList is List) {
          for (final page in pagesList) {
            if (page is Map<String, dynamic> && page['route'] == route) {
              final sectionsList = page['sections'] as List<dynamic>? ?? [];
              sectionsList.add(newSection);
              page['sections'] = sectionsList;
              break;
            }
          }
        }
        await _apiClient.put('/site-config', body: config);
        await loadSiteConfig();
      }
    } catch (e) {
      TrellisLogger.error('Failed to append section layout block', e);
      rethrow;
    }
  }

  /// Removes a section from a specific page route layout array by its ID string
  Future<void> removeSectionFromRoute(String route, String sectionId) async {
    try {
      final config = _siteConfig;
      if (config != null) {
        final pagesList = config['pages'] ??
            (config['site'] != null ? config['site']['pages'] : null);
        if (pagesList is List) {
          for (final page in pagesList) {
            if (page is Map<String, dynamic> && page['route'] == route) {
              final sectionsList = page['sections'] as List<dynamic>?;
              if (sectionsList != null) {
                sectionsList.removeWhere(
                    (item) => item is Map && item['id'] == sectionId);
                page['sections'] = sectionsList;
              }
              break;
            }
          }
        }
        await _apiClient.put('/site-config', body: config);
        await loadSiteConfig();
      }
    } catch (e) {
      TrellisLogger.error('Failed to eliminate section layout block', e);
      rethrow;
    }
  }
}
