import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';
import 'dart:convert';

class MyContentService {
  late final ApiClient _apiClient;

  MyContentService() {
    _apiClient = locator.get<ApiClient>();
  }

  void initialize() {
    TrellisLogger.info('Initializing My Content Service...');
  }

  Future<List<Map<String, dynamic>>> loadAssets() async {
    try {
      final response = await _apiClient.get('/assets/user');
      final data = jsonDecode(response) as List<dynamic>;
      return data.cast<Map<String, dynamic>>();
    } catch (e) {
      TrellisLogger.error('Failed to load assets', e);
      rethrow;
    }
  }

  Future<bool> deleteAsset(int asset_id) async {
    try {
      TrellisLogger.info('Deleting asset');
      await _apiClient.delete('/assets/user/${asset_id}');
      TrellisLogger.info('Asset deleted successfully');
      return true;
    } catch (e) {
      TrellisLogger.error('Failed to delete asset', e);
      return false;
    }
  }
}
