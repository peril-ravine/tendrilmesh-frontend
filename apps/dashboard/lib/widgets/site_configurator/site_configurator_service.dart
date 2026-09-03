import 'package:trellis_shared/trellis_shared.dart';

/// Site Configurator Service.
///
/// Uses the admin site-config API (Phase 1.4): granular page/section/design-token
/// endpoints rather than PUTing the whole config blob. Each write is validated,
/// cache-cleared, and broadcast (`config-updated`) server-side, so the dashboard
/// live-reloads through the RealtimeService.
///
/// baseUrl (api-url meta) already includes `/api`, so paths are `/admin/...`.
class SiteConfiguratorService {
  late final ApiClient _apiClient;
  Map<String, dynamic>? _siteConfig;

  SiteConfiguratorService() {
    _apiClient = locator.get<ApiClient>();
  }

  void initialize() {
    TrellisLogger.info('Initializing Site Configurator Service...');
  }

  Map<String, dynamic> getSiteConfig() => _siteConfig ?? {};

  /// Load the full raw admin config (superAdmin only).
  Future<void> loadSiteConfig() async {
    try {
      TrellisLogger.info('Loading admin site configuration');
      _siteConfig = await _apiClient.getJson('/admin/site-config');
      TrellisLogger.info('Site configuration loaded');
    } catch (e) {
      TrellisLogger.error('Failed to load site configuration', e);
      _siteConfig = {};
    }
  }

  /// The pages array from the loaded config (handles optional `site` wrapper).
  List<Map<String, dynamic>> getPages() {
    final config = _siteConfig;
    if (config == null) return [];
    final raw = config['pages'] ??
        (config['site'] is Map ? (config['site'] as Map)['pages'] : null);
    if (raw is List) {
      return raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
    }
    return [];
  }

  // --- Pages ------------------------------------------------------------

  Future<void> createPage({
    required String slug,
    required String title,
    required String route,
    Map<String, dynamic>? auth,
    Map<String, dynamic>? meta,
  }) async {
    final body = <String, dynamic>{
      'slug': slug,
      'title': title,
      'route': route,
      if (auth != null) 'auth': auth,
      if (meta != null) 'meta': meta,
    };
    await _apiClient.post('/admin/pages', body: body);
    await loadSiteConfig();
  }

  Future<void> updatePage(String slug, Map<String, dynamic> changes) async {
    await _apiClient.put('/admin/pages/$slug', body: changes);
    await loadSiteConfig();
  }

  Future<void> deletePage(String slug) async {
    await _apiClient.delete('/admin/pages/$slug');
    await loadSiteConfig();
  }

  // --- Sections ---------------------------------------------------------

  Future<List<Map<String, dynamic>>> getSections(String slug) async {
    final data = await _apiClient.getJson('/admin/pages/$slug/sections');
    final raw = data['sections'];
    if (raw is List) {
      return raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
    }
    return [];
  }

  Future<void> addSection(
    String slug, {
    required String id,
    required String type,
    Map<String, dynamic>? config,
    dynamic content,
  }) async {
    final body = <String, dynamic>{
      'id': id,
      'type': type,
      if (config != null) 'config': config,
      if (content != null) 'content': content,
    };
    await _apiClient.post('/admin/pages/$slug/sections', body: body);
    await loadSiteConfig();
  }

  Future<void> updateSection(
    String slug,
    String sectionId,
    Map<String, dynamic> changes,
  ) async {
    await _apiClient.put('/admin/pages/$slug/sections/$sectionId',
        body: changes);
    await loadSiteConfig();
  }

  Future<void> deleteSection(String slug, String sectionId) async {
    await _apiClient.delete('/admin/pages/$slug/sections/$sectionId');
    await loadSiteConfig();
  }

  // --- Design tokens ----------------------------------------------------

  Future<Map<String, dynamic>> getDesignTokens() async {
    final data = await _apiClient.getJson('/admin/design-tokens');
    final raw = data['design_tokens'];
    return raw is Map ? raw.cast<String, dynamic>() : <String, dynamic>{};
  }

  Future<void> updateDesignTokens(Map<String, dynamic> tokens) async {
    await _apiClient
        .put('/admin/design-tokens', body: {'design_tokens': tokens});
    await loadSiteConfig();
  }
}
