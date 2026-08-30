import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

class NodeMonitorService {
  late final ApiClient _apiClient;

  NodeMonitorService() {
    _apiClient = locator.get<ApiClient>();
  }

  void initialize() {
    TrellisLogger.info('Initializing Node Monitor Service...');
  }
}
