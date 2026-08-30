import 'dart:convert';
import 'package:web/web.dart';
import '../../domain/models/user_role.dart';
import '../../infrastructure/api_client.dart';

/// Authentication service for managing user authentication
class AuthService {
  final ApiClient _apiClient;
  String? _token;
  Map<String, dynamic>? _currentUser;

  AuthService(this._apiClient);

  /// Get current authentication token
  String? get token => _token;

  /// Get current user data
  Map<String, dynamic>? get currentUser => _currentUser;

  /// Check if user is authenticated
  bool get isAuthenticated => _token != null && _currentUser != null;

  /// Get current user role
  UserRole? get userRole {
    if (_currentUser == null) return null;
    return UserRole.fromString(_currentUser!['role'] as String);
  }

  /// Check if user is admin
  bool get isAdmin {
    final role = userRole;
    return role != null && role.canAccessAdminFeatures();
  }

  /// Check if user is super admin
  bool get isSuperAdmin {
    final role = userRole;
    return role != null && role.canAccessSuperAdminFeatures();
  }

  /// Login user
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiClient.post('/api/auth/login', body: {
        'email': email,
        'password': password,
      });

      final data = jsonDecode(response);
      _token = data['token'] as String;
      _currentUser = data['user'] as Map<String, dynamic>;

      // Store token in localStorage
      final storage = window.localStorage;
      storage.setItem('auth_token', _token!);
      storage.setItem('current_user', jsonEncode(_currentUser));

      return data;
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  /// Register new user
  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final response = await _apiClient.post('/api/auth/register', body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      });

      final data = jsonDecode(response);
      _token = data['token'] as String;
      _currentUser = data['user'] as Map<String, dynamic>;

      // Store token in localStorage
      final storage = window.localStorage;
      storage.setItem('auth_token', _token!);
      storage.setItem('current_user', jsonEncode(_currentUser));

      return data;
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      await _apiClient.post('/api/auth/logout');
    } catch (e) {
      // Continue with logout even if API call fails
    } finally {
      _token = null;
      _currentUser = null;

      // Clear localStorage
      final storage = window.localStorage;
      storage.removeItem('auth_token');
      storage.removeItem('current_user');
    }
  }

  /// Get current user from API
  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final response = await _apiClient.get('/api/auth/me');
      final data = jsonDecode(response);
      _currentUser = data as Map<String, dynamic>;

      // Update localStorage
      final storage = window.localStorage;
      storage.setItem('current_user', jsonEncode(_currentUser));

      return data;
    } catch (e) {
      throw Exception('Failed to get current user: $e');
    }
  }

  /// Update user profile
  Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? email,
    String? password,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (email != null) body['email'] = email;
      if (password != null) {
        body['password'] = password;
        body['password_confirmation'] = password;
      }

      final response = await _apiClient.put('/api/auth/profile', body: body);
      final data = jsonDecode(response);
      _currentUser = data as Map<String, dynamic>;

      // Update localStorage
      final storage = window.localStorage;
      storage.setItem('current_user', jsonEncode(_currentUser));

      return data;
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  /// Initialize authentication from localStorage
  void initializeFromStorage() {
    final storage = window.localStorage;
    _token = storage.getItem('auth_token');
    final userJson = storage.getItem('current_user');
    if (userJson != null) {
      _currentUser = jsonDecode(userJson) as Map<String, dynamic>;
    }
  }

  /// Check if user has specific permission
  bool hasPermission(String permission) {
    if (isSuperAdmin) return true;

    if (_currentUser == null) return false;

    final permissions = _currentUser!['permissions'] as List<dynamic>?;
    return permissions != null && permissions.contains(permission);
  }
}
