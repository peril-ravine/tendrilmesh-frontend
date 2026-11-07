import 'dart:convert';
import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

/// Digital Commons Service (Phase 3.4).
///
/// Wraps the resource repository API: browse/search, CRUD, upload/download,
/// versioning, rating, sharing to the P2P mesh, and groups. Access requires
/// reputation >= 10.0 (enforced server-side → 403). baseUrl includes `/api`,
/// so paths are `/digital-commons/...`.
class DigitalCommonsService {
  late final ApiClient _apiClient;

  DigitalCommonsService() {
    _apiClient = locator.get<ApiClient>();
  }

  void initialize() {
    TrellisLogger.info('Initializing Digital Commons Service...');
  }

  // --- Browse / search ---

  Future<Map<String, dynamic>> listResources({
    String? type,
    String? category,
    int perPage = 20,
  }) async {
    final params = <String>['per_page=$perPage'];
    if (type != null && type.isNotEmpty) {
      params.add('type=${Uri.encodeQueryComponent(type)}');
    }
    if (category != null && category.isNotEmpty) {
      params.add('category=${Uri.encodeQueryComponent(category)}');
    }
    return _apiClient.getJson('/digital-commons/resources?${params.join('&')}');
  }

  Future<List<Map<String, dynamic>>> search({
    String? q,
    String? type,
    String? tags,
    String? license,
    double? minRating,
  }) async {
    final params = <String>[];
    if (q != null && q.isNotEmpty) params.add('q=${Uri.encodeQueryComponent(q)}');
    if (type != null && type.isNotEmpty) params.add('type=$type');
    if (tags != null && tags.isNotEmpty) {
      params.add('tags=${Uri.encodeQueryComponent(tags)}');
    }
    if (license != null && license.isNotEmpty) params.add('license=$license');
    if (minRating != null) params.add('min_rating=$minRating');

    final qs = params.isEmpty ? '' : '?${params.join('&')}';
    final data = await _apiClient.getJson('/digital-commons/search$qs');
    final raw = data['results'];
    return _asList(raw);
  }

  Future<List<Map<String, dynamic>>> trending() async {
    final data = await _apiClient.getJson('/digital-commons/trending');
    return _asList(data['trending']);
  }

  Future<List<Map<String, dynamic>>> tags() async {
    final data = await _apiClient.getJson('/digital-commons/tags');
    return _asList(data['tags']);
  }

  Future<List<Map<String, dynamic>>> categories() async {
    final data = await _apiClient.getJson('/digital-commons/categories');
    return _asList(data['categories']);
  }

  // --- Resource CRUD ---

  Future<Map<String, dynamic>> getResource(String id) =>
      _apiClient.getJson('/digital-commons/resources/$id');

  Future<Map<String, dynamic>> createResource({
    required String name,
    required String type,
    String? category,
    String? description,
    String? license,
    String permissionLevel = 'public',
    List<String>? tags,
  }) {
    return _apiClient.postJson('/digital-commons/resources', body: {
      'name': name,
      'type': type,
      if (category != null) 'category': category,
      if (description != null) 'description': description,
      if (license != null) 'license': license,
      'permission_level': permissionLevel,
      if (tags != null) 'tags': tags,
    });
  }

  Future<void> updateResource(String id, Map<String, dynamic> changes) async {
    await _apiClient.put('/digital-commons/resources/$id', body: changes);
  }

  Future<void> deleteResource(String id) async {
    await _apiClient.delete('/digital-commons/resources/$id');
  }

  // --- File upload / download ---

  Future<Map<String, dynamic>> uploadFile(String id, File file) async {
    final response = await _apiClient.uploadFile(
        '/digital-commons/resources/$id/upload', file, 'file');
    return _decodeObject(response);
  }

  /// Download URL for a resource (opened directly by the browser with auth).
  String downloadUrl(String id) =>
      '${_apiClient.baseUrl}/digital-commons/resources/$id/download';

  // --- Versioning ---

  Future<List<Map<String, dynamic>>> getVersions(String id) async {
    final data =
        await _apiClient.getJson('/digital-commons/resources/$id/versions');
    return _asList(data['versions']);
  }

  Future<void> createVersion(String id, String bump, List<String> changes) async {
    await _apiClient.post('/digital-commons/resources/$id/versions',
        body: {'bump': bump, 'changes': changes});
  }

  Future<void> rollbackVersion(String id, String version) async {
    await _apiClient.post(
        '/digital-commons/resources/$id/versions/$version/rollback');
  }

  // --- Social: rating + share ---

  Future<void> rate(String id, int rating) async {
    await _apiClient
        .post('/digital-commons/resources/$id/rate', body: {'rating': rating});
  }

  Future<Map<String, dynamic>> share(String id) async {
    return _apiClient.postJson('/digital-commons/resources/$id/share');
  }

  // --- Permissions + groups ---

  Future<Map<String, dynamic>> getPermissions(String id) =>
      _apiClient.getJson('/digital-commons/resources/$id/permissions');

  Future<void> setPermissions(String id, Map<String, dynamic> body) async {
    await _apiClient.post('/digital-commons/resources/$id/permissions',
        body: body);
  }

  Future<List<Map<String, dynamic>>> getGroups() async {
    final data = await _apiClient.getJson('/digital-commons/groups');
    return _asList(data['groups']);
  }

  Future<Map<String, dynamic>> createGroup(String name,
      {String? description}) {
    return _apiClient.postJson('/digital-commons/groups', body: {
      'name': name,
      if (description != null) 'description': description,
    });
  }

  Future<void> manageGroupMember(
      int groupId, String action, int userId, {String? role}) async {
    await _apiClient.post('/digital-commons/groups/$groupId/members', body: {
      'action': action,
      'user_id': userId,
      if (role != null) 'role': role,
    });
  }

  // --- helpers ---

  List<Map<String, dynamic>> _asList(dynamic raw) {
    if (raw is List) {
      return raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
    }
    return <Map<String, dynamic>>[];
  }

  Map<String, dynamic> _decodeObject(String response) {
    // uploadFile returns the raw JSON string body.
    final decoded = jsonDecode(response);
    return decoded is Map ? decoded.cast<String, dynamic>() : <String, dynamic>{};
  }
}
