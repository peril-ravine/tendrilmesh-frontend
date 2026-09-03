import 'package:trellis_shared/trellis_shared.dart';

/// User Manager Service for managing users from the dashboard.
///
/// Uses the Phase 1.1 admin user API. `GET /users` returns a Laravel paginator
/// (`{data: [...], current_page, last_page, total, ...}`), so [getUsers]
/// unwraps `data` and [getUsersPage] returns the full paginator for controls.
/// baseUrl includes `/api`, so paths are `/users...`.
class UserManagerService {
  late final ApiClient _apiClient;

  UserManagerService() {
    _apiClient = locator.get<ApiClient>();
  }

  void initialize() {
    TrellisLogger.info('Initializing User Manager Service...');
  }

  /// Fetch a page of users with optional filters. Returns the raw paginator.
  Future<Map<String, dynamic>> getUsersPage({
    String? search,
    String? role,
    int perPage = 20,
  }) async {
    final params = <String>['per_page=$perPage'];
    if (search != null && search.isNotEmpty) {
      params.add('search=${Uri.encodeQueryComponent(search)}');
    }
    if (role != null && role.isNotEmpty) {
      params.add('role=${Uri.encodeQueryComponent(role)}');
    }
    final query = params.join('&');
    return _apiClient.getJson('/users?$query');
  }

  /// Convenience: just the users list for the current filters.
  Future<List<Map<String, dynamic>>> getUsers({
    String? search,
    String? role,
  }) async {
    try {
      final page = await getUsersPage(search: search, role: role);
      final data = page['data'];
      if (data is List) {
        return data
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList();
      }
      return [];
    } catch (e) {
      TrellisLogger.error('Failed to fetch users', e);
      rethrow;
    }
  }

  Future<void> updateUserRole(String userId, String role) async {
    try {
      await _apiClient.put('/users/$userId/role', body: {'role': role});
      TrellisLogger.info('User role updated');
    } catch (e) {
      TrellisLogger.error('Failed to update user role', e);
      rethrow;
    }
  }

  /// Full user edit (superAdmin): name, email, bio, permissions.
  Future<void> updateUser(String userId, Map<String, dynamic> changes) async {
    try {
      await _apiClient.put('/users/$userId', body: changes);
      TrellisLogger.info('User updated');
    } catch (e) {
      TrellisLogger.error('Failed to update user', e);
      rethrow;
    }
  }

  Future<List<String>> getUserPermissions(String userId) async {
    final data = await _apiClient.getJson('/users/$userId/permissions');
    final raw = data['permissions'];
    return raw is List ? raw.map((e) => e.toString()).toList() : <String>[];
  }

  Future<void> updateUserPermissions(
      String userId, List<String> permissions) async {
    try {
      await _apiClient
          .put('/users/$userId/permissions', body: {'permissions': permissions});
      TrellisLogger.info('User permissions updated');
    } catch (e) {
      TrellisLogger.error('Failed to update user permissions', e);
      rethrow;
    }
  }

  /// The site's dynamic profile-field schema (for rendering profile forms).
  Future<List<Map<String, dynamic>>> getProfileSchema() async {
    final data = await _apiClient.getJson('/users/profile-schema');
    final raw = data['profile_fields'];
    if (raw is List) {
      return raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList();
    }
    return [];
  }

  Future<void> createUser({
    required String name,
    required String email,
    required String password,
    String? role,
  }) async {
    try {
      final body = <String, dynamic>{
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      };
      if (role != null) {
        body['role'] = role;
      }
      await _apiClient.post('/users', body: body);
      TrellisLogger.info('User created');
    } catch (e) {
      TrellisLogger.error('Failed to create user', e);
      rethrow;
    }
  }

  Future<void> deleteUser(String userId) async {
    try {
      await _apiClient.delete('/users/$userId');
      TrellisLogger.info('User deleted');
    } catch (e) {
      TrellisLogger.error('Failed to delete user', e);
      rethrow;
    }
  }

  void dispose() {
    TrellisLogger.info('User Manager Service disposed');
  }
}
