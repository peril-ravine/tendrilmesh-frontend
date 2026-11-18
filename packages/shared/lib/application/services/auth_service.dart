import 'dart:convert';
import 'package:web/web.dart';
import '../../domain/models/user_role.dart';
import '../../infrastructure/api_client.dart';

/// Authentication service for managing user authentication.
///
/// Token model aligns with the control server (Phase 1.8.5): login/register
/// return both an access token and a refresh token. Tokens are held by the
/// [ApiClient] (which performs transparent refresh on 401); this service keeps
/// the user profile and delegates token persistence to the client.
///
/// Endpoint note: [ApiClient.baseUrl] already includes the `/api` prefix (it is
/// the `api-url` meta tag), so paths here are `/auth/...`, NOT `/api/auth/...`.
class AuthService {
  final ApiClient _apiClient;
  Map<String, dynamic>? _currentUser;

  AuthService(this._apiClient);

  /// Get current authentication token (delegates to the client).
  String? get token => _apiClient.token;

  /// Get current user data
  Map<String, dynamic>? get currentUser => _currentUser;

  /// Check if user is authenticated
  bool get isAuthenticated => _apiClient.token != null && _currentUser != null;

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
      final response = await _apiClient.post('/auth/login', body: {
        'email': email,
        'password': password,
      });

      final data = jsonDecode(response);
      _persistSession(data);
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
      final response = await _apiClient.post('/auth/register', body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      });

      final data = jsonDecode(response);
      _persistSession(data);
      return data;
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  /// Store access + refresh tokens and the user profile after login/register.
  void _persistSession(Map<String, dynamic> data) {
    _apiClient.persistTokens(
      accessToken: data['token'] as String?,
      refreshToken: data['refresh_token'] as String?,
    );
    _currentUser = data['user'] as Map<String, dynamic>?;
    window.localStorage.setItem('current_user', jsonEncode(_currentUser));
  }

  /// Logout user
  Future<void> logout() async {
    try {
      await _apiClient.post('/auth/logout');
    } catch (e) {
      // Continue with logout even if API call fails
    } finally {
      clearSession();
    }
  }

  /// Clear all local session state (tokens + user + p2p token).
  void clearSession() {
    _currentUser = null;
    _apiClient.clearTokens();
    final storage = window.localStorage;
    storage.removeItem('current_user');
    storage.removeItem('p2p_token');
  }

  /// Get current user from API
  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final response = await _apiClient.get('/auth/me');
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

      final response = await _apiClient.put('/auth/profile', body: body);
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

  /// Initialize authentication from localStorage. Wires the client's
  /// [ApiClient.onUnauthorized] handler so a failed refresh clears the session
  /// and routes to login (global 401 interceptor, roadmap 1.8.1).
  void initializeFromStorage() {
    _apiClient.initializeFromStorage();

    final storage = window.localStorage;
    final userJson = storage.getItem('current_user');
    if (userJson != null) {
      _currentUser = jsonDecode(userJson) as Map<String, dynamic>;
    }

    _apiClient.onUnauthorized ??= () {
      // Only bounce to /dashboard when an actual session expired — a visitor
      // who was never logged in has no session to clear, and reloading would
      // loop forever (every boot's API calls 401 again).
      final hadSession = _apiClient.token != null || _currentUser != null;
      clearSession();
      // Only redirect from within the dashboard; the public renderer stays put.
      final path = window.location.pathname;
      if (hadSession && path.startsWith('/dashboard')) {
        window.location.href = '/dashboard';
      }
    };
  }

  /// Check if user has specific permission
  bool hasPermission(String permission) {
    if (isSuperAdmin) return true;

    if (_currentUser == null) return false;

    final permissions = _currentUser!['permissions'] as List<dynamic>?;
    return permissions != null && permissions.contains(permission);
  }

  // ---------------------------------------------------------------------------
  // P2P token flow (Phase 3.7 — passkey-issued, p2p-ability token).
  //
  // P2P/Digital-Commons/gossip endpoints require a `p2p`-ability token issued
  // after a passkey (WebAuthn) assertion. We hold it separately from the access
  // token and expose it for the reputation-token retrieval + mesh screens.
  // ---------------------------------------------------------------------------

  /// The current p2p-ability token, if a passkey assertion has been completed.
  String? get p2pToken => window.localStorage.getItem('p2p_token');

  /// Whether a valid p2p token is present.
  bool get hasP2PAccess => p2pToken != null;

  /// Store the p2p token returned by POST /auth/passkey/authenticate/finish.
  void storeP2PToken(String token) {
    window.localStorage.setItem('p2p_token', token);
  }

  /// Fetch a fresh reputation token for gossip/mesh handshakes.
  Future<Map<String, dynamic>> fetchReputationToken() async {
    final response = await _apiClient.get('/reputation/token');
    return jsonDecode(response) as Map<String, dynamic>;
  }
}
