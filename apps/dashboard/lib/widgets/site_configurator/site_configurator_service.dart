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

  /// The `site` block from the loaded config (handles optional wrapper).
  Map<String, dynamic> getSiteBlock() {
    final config = _siteConfig;
    if (config == null) return {};
    final raw = config['site'] ?? config;
    return raw is Map ? raw.cast<String, dynamic>() : <String, dynamic>{};
  }

  /// Apply a partial config update. The backend recursively merges this into
  /// the existing config (`PUT /admin/site-config {config: partial}`),
  /// schema-validates the result, and broadcasts `config-updated`.
  ///
  /// Pass the partial rooted at the config top level, e.g.
  /// `{ 'site': { 'title': 'X', 'seo': { ... } } }`.
  Future<void> updateSiteConfig(Map<String, dynamic> partial) async {
    await _apiClient.put('/admin/site-config', body: {'config': partial});
    await loadSiteConfig();
  }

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

  // --- Section content (contents DB table) ------------------------------
  //
  // Section *structure* (id/type/config) lives in the site-definition file and
  // is edited via the /admin/pages/{slug}/sections endpoints above. Section
  // *content* (the editable text/media a visitor sees) lives in the `contents`
  // table and is edited here. `getRenderingConfig` merges the two at read time,
  // matching a content row to a section by `section_id` (published rows only).

  /// All content rows for a page, keyed by `section_id` for quick prefill.
  /// Returns `{ sectionId: contentRow }`.
  Future<Map<String, Map<String, dynamic>>> getPageContent(
      String pageSlug) async {
    // /content returns a bare JSON array of content rows for the page.
    final rows = await _apiClient
        .getJsonList('/content?page_slug=${Uri.encodeQueryComponent(pageSlug)}');

    final bySection = <String, Map<String, dynamic>>{};
    for (final row in rows) {
      if (row is Map) {
        final r = row.cast<String, dynamic>();
        final sid = r['section_id']?.toString();
        if (sid != null) bySection[sid] = r;
      }
    }
    return bySection;
  }

  /// Save a section's content. Creates a new published content row (POST) or
  /// updates the existing one (PUT). Returns nothing; live-reload fires
  /// server-side via ConfigurationUpdated.
  Future<void> saveSectionContent({
    required String pageSlug,
    required String sectionId,
    required String type,
    required Map<String, dynamic> data,
    int? contentId,
  }) async {
    if (contentId != null) {
      await _apiClient.put('/content/$contentId', body: {
        'data': data,
        'status': 'published',
      });
    } else {
      await _apiClient.post('/content', body: {
        'page_slug': pageSlug,
        'section_id': sectionId,
        'type': type,
        'data': data,
        'status': 'published',
        'share_scope': 'public',
      });
    }
  }

  // --- User organization (departments / teams / groups) -----------------

  /// All organization units with member counts.
  Future<List<Map<String, dynamic>>> getOrganizationUnits() async {
    final data = await _apiClient.getJson('/admin/organization-units');
    final raw = data['organization_units'];
    if (raw is List) {
      return raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
    }
    return [];
  }

  /// A single unit with its members.
  Future<Map<String, dynamic>> getOrganizationUnit(int id) =>
      _apiClient.getJson('/admin/organization-units/$id');

  Future<void> createOrganizationUnit({
    required String name,
    required String type,
    String? description,
    int? parentId,
  }) async {
    await _apiClient.post('/admin/organization-units', body: {
      'name': name,
      'type': type,
      if (description != null && description.isNotEmpty) 'description': description,
      if (parentId != null) 'parent_id': parentId,
    });
  }

  Future<void> updateOrganizationUnit(
      int id, Map<String, dynamic> changes) async {
    await _apiClient.put('/admin/organization-units/$id', body: changes);
  }

  Future<void> deleteOrganizationUnit(int id) async {
    await _apiClient.delete('/admin/organization-units/$id');
  }

  Future<void> addOrgMember(int unitId, int userId, {String? title}) async {
    await _apiClient.post('/admin/organization-units/$unitId/members', body: {
      'user_id': userId,
      if (title != null && title.isNotEmpty) 'title': title,
    });
  }

  Future<void> removeOrgMember(int unitId, int userId) async {
    await _apiClient.delete('/admin/organization-units/$unitId/members/$userId');
  }

  /// Users for the membership picker. Unwraps the Laravel paginator `data`.
  Future<List<Map<String, dynamic>>> getUsers() async {
    final data = await _apiClient.getJson('/users');
    final raw = data['data'] ?? data['users'];
    if (raw is List) {
      return raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
    }
    return [];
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
