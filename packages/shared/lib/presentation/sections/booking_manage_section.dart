library tendrilmesh_shared.presentation.sections.booking_manage;

import 'package:web/web.dart';
import 'dart:js_interop';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import 'client_portal_common.dart' show parseApiUtc;

/// Guest booking management — view, reschedule, or cancel an appointment
/// via its manage token (the capability link emailed at booking).
///
/// Token resolution order:
///   1. Path segment on pattern routes like `/book/manage/{token}`
///   2. `?token=` query parameter (fallback for static routes)
///
/// Backed by `/api/booking/appointments/manage/{token}` — no account
/// required; whoever holds the link may manage the appointment.
Element renderBookingManageSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div') as HTMLElement;
  container.className = 'booking-picker booking-manage';

  final meta = document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
  if (meta == null) {
    container.textContent = 'Booking management is unavailable.';
    return container;
  }
  final client = ApiClient(baseUrl: meta.content);
  client.initializeFromStorage();

  final token = _tokenFromLocation();
  if (token == null) {
    _el(container, 'p', 'booking-picker-note',
        'This booking link is missing its token — use the full link from your confirmation email.');
    return container;
  }

  Map<String, dynamic>? appt;
  String? error;

  void render() {
    container.innerHTML = ''.toJS;
    if (appt == null) {
      _el(container, 'p', 'booking-picker-note',
          error ?? 'Loading your appointment…');
      return;
    }
    _renderAppointment(container, client, token, appt!, render, (e) {
      error = e;
      appt = null;
      render();
    });
  }

  render();
  client.getJson('/booking/appointments/manage/$token').then((res) {
    appt = (res['appointment'] as Map?)?.cast<String, dynamic>();
    error = appt == null ? 'Appointment not found.' : null;
    render();
  }).catchError((_) {
    error = 'This booking link is invalid or has expired.';
    render();
  });

  return container;
}

/// 48-char hex manage tokens appear as the last path segment on
/// `/book/manage/{token}`; `?token=` covers static manage routes.
String? _tokenFromLocation() {
  final path = window.location.pathname;
  final segs = path.split('/').where((s) => s.isNotEmpty).toList();
  if (segs.isNotEmpty) {
    final last = segs.last;
    if (RegExp(r'^[a-f0-9]{48}$').hasMatch(last)) return last;
  }
  final q = window.location.search;
  for (final pair in q.replaceFirst('?', '').split('&')) {
    final kv = pair.split('=');
    if (kv.length == 2 && kv[0] == 'token') {
      return Uri.decodeComponent(kv[1]);
    }
  }
  return null;
}

void _renderAppointment(
  HTMLElement container,
  ApiClient client,
  String token,
  Map<String, dynamic> appt,
  void Function() render,
  void Function(String) fail,
) {
  _el(container, 'h2', 'booking-picker-title', 'Your appointment');

  final status = appt['status'] as String? ?? '';
  final when = _formatWhen(appt['starts_at'] as String?, appt['ends_at'] as String?);
  final service = appt['service_name'] as String? ?? 'Appointment';
  final provider = appt['provider_name'] as String?;
  final price = appt['price_cents'] is num
      ? ' · \$${((appt['price_cents'] as num) / 100).toStringAsFixed(0)}'
      : '';

  final summary = document.createElement('div') as HTMLElement;
  summary.className = 'booking-picker-summary';
  summary.innerHTML =
      '<strong>${_esc(service)}</strong><br>${_esc(when)}'
      '${provider != null ? '<br>' + _esc(provider) : ''}'
      '${_esc(price)}<br><em>${_esc(status)}</em>'
          .toJS;
  container.appendChild(summary);

  final cancellable = !['cancelled', 'completed', 'no_show'].contains(status);
  final reschedulable = ['booked', 'confirmed'].contains(status);
  if (!cancellable && !reschedulable) {
    _el(container, 'p', 'booking-picker-note',
        'This appointment can no longer be changed online.');
    return;
  }

  final error = document.createElement('p') as HTMLElement;
  error.className = 'booking-picker-error';
  error.style.display = 'none';

  if (reschedulable) {
    _rescheduleForm(container, client, token, appt, render, fail, error);
  }

  if (cancellable) {
    final btn = document.createElement('button') as HTMLButtonElement;
    btn.className = 'cta-button booking-picker-cancel';
    btn.textContent = 'Cancel appointment';
    btn.onClick.listen((event) async {
      if (!window.confirm('Cancel this appointment? This cannot be undone.')) {
        return;
      }
      btn.disabled = true;
      try {
        await client.postJson('/booking/appointments/manage/$token/cancel', body: {});
        appt['status'] = 'cancelled';
        render();
      } catch (e) {
        error.textContent = 'Could not cancel — please try again.';
        error.style.display = '';
        btn.disabled = false;
      }
    });
    container.appendChild(btn);
  }
  container.appendChild(error);
}

void _rescheduleForm(
  HTMLElement container,
  ApiClient client,
  String token,
  Map<String, dynamic> appt,
  void Function() render,
  void Function(String) fail,
  HTMLElement error,
) {
  final label = document.createElement('label') as HTMLLabelElement;
  label.className = 'booking-picker-field';
  label.textContent = 'Reschedule to (your local time)';

  final startInput = document.createElement('input') as HTMLInputElement
    ..type = 'datetime-local'
    ..className = 'booking-picker-notes';
  label.appendChild(startInput);
  container.appendChild(label);

  final btn = document.createElement('button') as HTMLButtonElement;
  btn.className = 'cta-button booking-picker-confirm';
  btn.textContent = 'Reschedule';
  btn.onClick.listen((event) async {
    final local = startInput.value;
    if (local.isEmpty) {
      error.textContent = 'Pick a new date and time.';
      error.style.display = '';
      return;
    }
    // datetime-local is local time; the API expects UTC ISO instants.
    final start = DateTime.parse(local).toUtc();
    // Preserve the original duration.
    final oldStart = parseApiUtc(appt['starts_at'] as String? ?? '');
    final oldEnd = parseApiUtc(appt['ends_at'] as String? ?? '');
    final durationMin = oldEnd.difference(oldStart).inMinutes;
    final end = start.add(Duration(minutes: durationMin > 0 ? durationMin : 60));

    btn.disabled = true;
    btn.textContent = 'Rescheduling…';
    error.style.display = 'none';
    try {
      final res = await client.postJson(
          '/booking/appointments/manage/$token/reschedule',
          body: {
            'starts_at': start.toIso8601String(),
            'ends_at': end.toIso8601String(),
          });
      final updated = (res['appointment'] as Map?)?.cast<String, dynamic>();
      if (updated != null) {
        appt
          ..['starts_at'] = updated['starts_at']
          ..['ends_at'] = updated['ends_at']
          ..['status'] = updated['status'];
      }
      render();
    } catch (e) {
      error.textContent = e.toString().contains('409')
          ? 'That time is outside available hours or already taken — pick another.'
          : 'Could not reschedule — please try again.';
      error.style.display = '';
      btn.disabled = false;
      btn.textContent = 'Reschedule';
    }
  });
  container.appendChild(btn);
}

String _formatWhen(String? startIso, String? endIso) {
  if (startIso == null || startIso.isEmpty) return '—';
  final start = parseApiUtc(startIso).toLocal();
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final h = start.hour % 12 == 0 ? 12 : start.hour % 12;
  final m = start.minute.toString().padLeft(2, '0');
  final ap = start.hour < 12 ? 'am' : 'pm';
  var label =
      '${days[start.weekday - 1]} ${months[start.month - 1]} ${start.day} · $h:$m$ap';
  if (endIso != null && endIso.isNotEmpty) {
    final end = parseApiUtc(endIso).toLocal();
    final eh = end.hour % 12 == 0 ? 12 : end.hour % 12;
    final em = end.minute.toString().padLeft(2, '0');
    final eap = end.hour < 12 ? 'am' : 'pm';
    label += ' – $eh:$em$eap';
  }
  return label;
}

HTMLElement _el(HTMLElement parent, String tag, String className, String text) {
  final el = document.createElement(tag) as HTMLElement;
  el.className = className;
  el.textContent = text;
  parent.appendChild(el);
  return el;
}

String _esc(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');
