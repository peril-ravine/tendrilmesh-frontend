library tendrilmesh_shared.application.services;

import '../../domain/entities/site_config.dart';
import '../../infrastructure/api_client.dart';

/// Service for managing configuration
class ConfigService {
  final ApiClient _apiClient;
  SiteConfig? _cachedConfig;

  ConfigService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Load site configuration
  Future<SiteConfig> loadConfig() async {
    if (_cachedConfig != null) {
      return _cachedConfig!;
    }
    _cachedConfig = await _apiClient.fetchPageConfig();
    return _cachedConfig!;
  }

  SiteConfig get cachedConfig => _cachedConfig!;
  
  /// Update cached configuration
  void updateConfig(SiteConfig config) {
    _cachedConfig = config;
  }

  /// Clear cached configuration
  void clearCache() {
    _cachedConfig = null;
  }
}
