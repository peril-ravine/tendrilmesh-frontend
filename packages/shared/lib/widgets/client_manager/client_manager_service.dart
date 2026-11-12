import 'package:trellis_shared/trellis_shared.dart';

/// Backs the dashboard "Client Manager" widget: lists a provider's
/// clients with visit stats and intake status, and loads a client's
/// submitted intake form for review via /api/booking/admin/*.
class ClientManagerService {
  List<Map<String, dynamic>> clients = [];
  List<Map<String, dynamic>> providers = [];
  int? providerId;
  String error = '';
  bool loading = false;

  /// Currently reviewed client's intake payload (null = none submitted).
  Map<String, dynamic>? intakePayload;
  String intakeStatus = '';
  String? intakeClientName;
  bool intakeLoading = false;

  final List<void Function()> _listeners = [];

  void addListener(void Function() listener) => _listeners.add(listener);

  void _notify() {
    for (final l in List.of(_listeners)) {
      l();
    }
  }

  Future<void> refresh() async {
    loading = true;
    error = '';
    _notify();
    try {
      final api = locator.get<ApiClient>();
      providers = [
        for (final p in await api.getJsonList('/booking/admin/providers'))
          if (p is Map) p.cast<String, dynamic>(),
      ];
      providerId ??= providers.isEmpty ? null : (providers.first['id'] as num?)?.toInt();
      if (providerId == null) {
        clients = [];
        return;
      }
      clients = [
        for (final c in (await api.getJson('/booking/admin/clients?provider_id=$providerId'))['clients'] as List? ?? const [])
          if (c is Map) c.cast<String, dynamic>(),
      ];
    } catch (e) {
      error = 'Failed to load clients';
      TrellisLogger.error('ClientManagerService.refresh failed', e);
    } finally {
      loading = false;
      _notify();
    }
  }

  /// Load a client's intake form for review.
  Future<void> reviewIntake(int clientUserId) async {
    intakeLoading = true;
    intakePayload = null;
    intakeStatus = '';
    intakeClientName = null;
    _notify();
    try {
      final data = await locator.get<ApiClient>().getJson(
          '/booking/admin/intake?provider_id=$providerId&client_user_id=$clientUserId');
      intakeClientName = data['client_name']?.toString();
      final intake = data['intake'];
      if (intake is Map) {
        intakeStatus = intake['status']?.toString() ?? '';
        final payload = intake['payload'];
        intakePayload = payload is Map
            ? payload.map((k, v) => MapEntry(k.toString(), v))
            : null;
      } else {
        intakeStatus = 'none';
      }
    } catch (e) {
      TrellisLogger.error('ClientManagerService.reviewIntake failed', e);
      intakeStatus = 'error';
    } finally {
      intakeLoading = false;
      _notify();
    }
  }

  void clearIntake() {
    intakePayload = null;
    intakeStatus = '';
    intakeClientName = null;
    _notify();
  }
}
