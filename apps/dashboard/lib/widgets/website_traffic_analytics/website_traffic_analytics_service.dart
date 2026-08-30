import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

class WebsiteTrafficAnalyticsService {
  late final ApiClient _apiClient;

  WebsiteTrafficAnalyticsService() {
    _apiClient = locator.get<ApiClient>();
  }

  void initialize() {
    TrellisLogger.info('Initializing Website Traffic Analytics Service...');
  }
}
