import 'dart:convert';

import 'package:trellis_shared/trellis_shared.dart';

/// Backs the dashboard "Commerce" widget: merch orders, donations, and
/// payment/checkout link settings — all admin-gated node endpoints.
class CommerceAdminService {
  List<Map<String, dynamic>> sales = [];
  List<Map<String, dynamic>> donations = [];
  List<Map<String, dynamic>> settings = [];
  int salesTotal = 0;
  int donationsTotal = 0;
  String saleStatusFilter = '';
  String error;

  final List<void Function()> _listeners = [];

  CommerceAdminService() : error = '';

  void addListener(void Function() listener) => _listeners.add(listener);

  void _notify() {
    for (final l in List.of(_listeners)) {
      l();
    }
  }

  Future<void> refresh() async {
    error = '';
    try {
      final api = locator.get<ApiClient>();
      final results = await Future.wait([
        api.getJson('/admin/merch-sales?per_page=100'
            '${saleStatusFilter.isEmpty ? '' : '&status=$saleStatusFilter'}'),
        api.getJson('/admin/donations?per_page=100'),
        api.getJson('/admin/payment-settings'),
      ]);
      sales = _rows(results[0]);
      salesTotal = (results[0]['total'] as num?)?.toInt() ?? sales.length;
      donations = _rows(results[1]);
      donationsTotal =
          (results[1]['total'] as num?)?.toInt() ?? donations.length;
      settings = _rows(results[2]);
    } catch (e) {
      error = 'Failed to load commerce data';
      TrellisLogger.error('CommerceAdminService.refresh failed', e);
    }
    _notify();
  }

  static List<Map<String, dynamic>> _rows(Map<String, dynamic> data) {
    final raw = data['data'];
    if (raw is! List) return const [];
    return [
      for (final r in raw)
        if (r is Map) _normalize(r.cast<String, dynamic>()),
    ];
  }

  /// Store rows may carry JSON strings (customer_info/donor_info/config).
  static Map<String, dynamic> _normalize(Map<String, dynamic> row) {
    for (final key in ['customer_info', 'donor_info', 'config']) {
      final v = row[key];
      if (v is String && v.isNotEmpty) {
        try {
          final decoded = jsonDecode(v);
          if (decoded is Map) row[key] = decoded;
        } catch (_) {}
      }
    }
    if (row['acknowledged'] is num) {
      row['acknowledged'] = (row['acknowledged'] as num) != 0;
    }
    if (row['is_active'] is num) {
      row['is_active'] = (row['is_active'] as num) != 0;
    }
    return row;
  }

  Future<bool> updateSale(int id, Map<String, dynamic> fields) async {
    try {
      await locator.get<ApiClient>().putJson('/admin/merch-sales/$id',
          body: fields);
      return true;
    } catch (e) {
      TrellisLogger.error('updateSale failed', e);
      return false;
    }
  }

  Future<bool> updateDonation(int id, Map<String, dynamic> fields) async {
    try {
      await locator.get<ApiClient>().putJson('/admin/donations/$id',
          body: fields);
      return true;
    } catch (e) {
      TrellisLogger.error('updateDonation failed', e);
      return false;
    }
  }

  Future<bool> saveSetting(Map<String, dynamic> fields) async {
    try {
      await locator.get<ApiClient>().putJson('/admin/payment-settings',
          body: fields);
      return true;
    } catch (e) {
      TrellisLogger.error('saveSetting failed', e);
      return false;
    }
  }
}
