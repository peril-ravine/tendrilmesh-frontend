import 'dart:convert';

import 'package:trellis_shared/trellis_shared.dart';

/// Backs the dashboard "Schedule" widget: a month calendar of a
/// provider's appointments with per-day detail and status actions.
/// Backed by /api/booking/admin/calendar + appointments PATCH.
class ScheduleCalendarService {
  List<Map<String, dynamic>> appointments = [];
  List<Map<String, dynamic>> providers = [];
  int? providerId;
  DateTime cursor = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? selectedDay;
  String error = '';
  String actionError = '';
  bool loading = false;

  final List<void Function()> _listeners = [];

  void addListener(void Function() listener) => _listeners.add(listener);

  void _notify() {
    for (final l in List.of(_listeners)) {
      l();
    }
  }

  /// Parse stored UTC 'Y-m-d H:i:s' into a local DateTime.
  static DateTime? utcLocal(String? iso) {
    if (iso == null || iso.isEmpty) return null;
    return DateTime.tryParse('${iso.replaceFirst(' ', 'T')}Z')?.toLocal();
  }

  String get fromDate =>
      '${cursor.year}-${cursor.month.toString().padLeft(2, '0')}-01';

  String get toDate {
    final next = DateTime(cursor.year, cursor.month + 1, 0);
    return '${next.year}-${next.month.toString().padLeft(2, '0')}-${next.day.toString().padLeft(2, '0')}';
  }

  Future<void> refresh() async {
    loading = true;
    error = '';
    actionError = '';
    _notify();
    try {
      final api = locator.get<ApiClient>();
      providers = [
        for (final p in await api.getJsonList('/booking/admin/providers'))
          if (p is Map) p.cast<String, dynamic>(),
      ];
      providerId ??= providers.isEmpty ? null : (providers.first['id'] as num?)?.toInt();
      if (providerId == null) {
        appointments = [];
        return;
      }
      final data = await api.getJson(
          '/booking/admin/calendar?provider_id=$providerId&from=$fromDate&to=$toDate&limit=500');
      appointments = [
        for (final a in (data['appointments'] as List? ?? const []))
          if (a is Map) a.cast<String, dynamic>(),
      ];
    } catch (e) {
      error = 'Failed to load appointments';
      TrellisLogger.error('ScheduleCalendarService.refresh failed', e);
    } finally {
      loading = false;
      _notify();
    }
  }

  void prevMonth() {
    cursor = DateTime(cursor.year, cursor.month - 1);
    selectedDay = null;
    refresh();
  }

  void nextMonth() {
    cursor = DateTime(cursor.year, cursor.month + 1);
    selectedDay = null;
    refresh();
  }

  void goToday() {
    final now = DateTime.now();
    cursor = DateTime(now.year, now.month);
    selectedDay = DateTime(now.year, now.month, now.day);
    refresh();
  }

  void selectDay(DateTime day) {
    selectedDay =
        selectedDay != null && _sameDay(selectedDay!, day) ? null : day;
    _notify();
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Appointments on a given calendar day (local time).
  List<Map<String, dynamic>> appointmentsOn(DateTime day) {
    return [
      for (final a in appointments)
        if (utcLocal(a['starts_at'] as String?) != null &&
            _sameDay(utcLocal(a['starts_at'] as String?)!, day))
          a,
    ];
  }

  /// Count badge per calendar cell.
  int countOn(DateTime day) => appointmentsOn(day).length;

  /// PATCH an appointment. Returns null on success, or the server's error
  /// message on failure (also stored in [actionError] and notified).
  Future<String?> patchAppointment(
      int appointmentId, Map<String, dynamic> patch) async {
    try {
      await locator.get<ApiClient>().patchJson(
          '/booking/admin/appointments/$appointmentId',
          body: patch);
      return null;
    } catch (e) {
      final message = _extractErrorMessage(e) ?? 'Update failed';
      actionError = message;
      TrellisLogger.error('schedule status update failed', e);
      _notify();
      return message;
    }
  }

  /// ApiClient throws `Exception('HTTP <code>: <json body>')` — pull the
  /// `error` field out of the JSON body when present.
  static String? _extractErrorMessage(Object e) {
    final text = e.toString();
    final start = text.indexOf('{');
    if (start < 0) {
      return null;
    }
    try {
      final body = jsonDecode(text.substring(start));
      if (body is Map && body['error'] is String) {
        return body['error'] as String;
      }
    } catch (_) {
      // fall through
    }
    return null;
  }
}
