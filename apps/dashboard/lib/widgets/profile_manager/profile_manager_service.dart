import 'dart:convert';
import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

/// Profile Manager Service for managing user profiles from dashboard
class ProfileManagerService {
  late final ApiClient _apiClient;
  late final SiteConfig _siteConfig;
  late final ConfigService _configService;

  ProfileManagerService() {
    _apiClient = locator.get<ApiClient>();
    _configService = locator.get<ConfigService>();
    _siteConfig = _configService.cachedConfig;
  }

  void initialize() {
    TrellisLogger.info('Initializing Profile Manager Service...');
  }

  List<Map<String, dynamic>> getProfileFields() {
    // ‹--- Accessing directly through the new clean typed structure
    final profileFields = _siteConfig.users['profileFields'] as List<dynamic>?;
    return profileFields?.cast<Map<String, dynamic>>() ?? [];
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      TrellisLogger.info('Fetching current user');
      // Prefer the dedicated profile endpoint — it returns a fully-resolved
      // avatar_url (public disk aware). Falls back to /auth/me if unavailable.
      try {
        return await _apiClient.getJson('/profile');
      } catch (_) {
        final response = await _apiClient.get('/auth/me');
        return jsonDecode(response) as Map<String, dynamic>;
      }
    } catch (e) {
      TrellisLogger.error('Failed to fetch current user', e);
      rethrow;
    }
  }

  Future<void> updateProfile(Map<String, dynamic> profileData) async {
    try {
      TrellisLogger.info('Updating user profile');
      await _apiClient.put('/auth/profile', body: profileData);
      TrellisLogger.info('Profile updated successfully');
    } catch (e) {
      TrellisLogger.error('Failed to update profile', e);
      rethrow;
    }
  }

  Future<String> uploadAvatar(dynamic file) async {
    TrellisLogger.debug("Uploading avatar file ...");
    try {
      TrellisLogger.info('Uploading avatar');
      final response = await _apiClient.uploadFile(
          '/profile/avatar', file as File, 'avatar');
      final data = jsonDecode(response) as Map<String, dynamic>;
      return data['avatar_url'] as String;
    } catch (e) {
      TrellisLogger.error('Failed to upload avatar', e);
      rethrow;
    }
  }

  Future<String> setAvatar(int assetId) async {
    try {
      TrellisLogger.info('Setting avatar from asset', {'asset_id': assetId});
      final response = await _apiClient
          .post('/profile/avatar/set', body: {'asset_id': assetId});
      final data = jsonDecode(response) as Map<String, dynamic>;
      return data['avatar_url'] as String;
    } catch (e) {
      TrellisLogger.error('Failed to set avatar', e);
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> loadImageAssets() async {
    try {
      TrellisLogger.info('Loading user image assets');
      final response = await _apiClient.get('/assets/user?asset_type=image');
      final data = jsonDecode(response) as List<dynamic>;
      return data.cast<Map<String, dynamic>>();
    } catch (e) {
      TrellisLogger.error('Failed to load image assets', e);
      rethrow;
    }
  }

  Future<void> deleteAvatar() async {
    try {
      TrellisLogger.info('Deleting avatar');
      await _apiClient.delete('/profile/avatar');
      TrellisLogger.info('Avatar deleted successfully');
    } catch (e) {
      TrellisLogger.error('Failed to delete avatar', e);
      rethrow;
    }
  }

  void dispose() {
    TrellisLogger.info('Profile Manager Service disposed');
  }
}
