import 'dart:convert';
import 'package:trellis_shared/trellis_shared.dart';

/// User Manager Service for managing users from dashboard
class UserManagerService {
  late final ApiClient _apiClient;

  UserManagerService(){
    _apiClient = locator.get<ApiClient>();
  }

  void initialize() {
    TrellisLogger.info('Initializing User Manager Service...');
  }

  Future<List<Map<String, dynamic>>> getUsers() async {
    try {
      TrellisLogger.info('Fetching users list');
      final response = await _apiClient.get('/users');
      final users = jsonDecode(response) as List<dynamic>;
      return users.cast<Map<String, dynamic>>();
    } catch (e) {
      TrellisLogger.error('Failed to fetch users', e);
      rethrow;
    }
  }

  Future<void> updateUserRole(String userId, String role) async {
    try {
      TrellisLogger.info(
          'Updating user role', {'user_id': userId, 'role': role});
      await _apiClient.put('/users/$userId/role', body: {'role': role});
      TrellisLogger.info('User role updated successfully');
    } catch (e) {
      TrellisLogger.error('Failed to update user role', e);
      rethrow;
    }
  }

  Future<void> createUser({
    required String name,
    required String email,
    required String password,
    String? role,
  }) async {
    try {
      TrellisLogger.info('Creating new user', {'email': email});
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
      TrellisLogger.info('User created successfully');
    } catch (e) {
      TrellisLogger.error('Failed to create user', e);
      rethrow;
    }
  }

  Future<void> deleteUser(String userId) async {
    try {
      TrellisLogger.info('Deleting user', {'user_id': userId});
      await _apiClient.delete('/users/$userId');
      TrellisLogger.info('User deleted successfully');
    } catch (e) {
      TrellisLogger.error('Failed to delete user', e);
      rethrow;
    }
  }

  void dispose() {
    TrellisLogger.info('User Manager Service disposed');
  }
}
