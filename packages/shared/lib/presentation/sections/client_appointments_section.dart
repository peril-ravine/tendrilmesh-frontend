library trellis_shared.presentation.sections.client_appointments;

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import 'client_portal_common.dart';

/// Client portal: the signed-in user's appointments with cancel action.
/// Backed by /api/booking/appointments/mine + /{id}/cancel.
Element renderClientAppointmentsSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div') as HTMLElement;
  container.className = 'client-appointments';
  final content = portalContent(section);

  final client = portalApiClient();
  if (client == null) {
    container.appendChild(portalEl('p', 'portal-note', 'Booking is unavailable.'));
    return container;
  }
  if (client.token == null) {
    container.appendChild(portalSignInPrompt(content));
    return container;
  }

  container.appendChild(portalEl('h2', 'portal-section-title',
      content['title'] as String? ?? 'Your appointments'));
  final list = document.createElement('div') as HTMLElement;
  list.className = 'portal-list';
  container.appendChild(list);

  Future<void> refresh() async {
    clearChildren(list);
    list.appendChild(portalEl('p', 'portal-note', 'Loading…'));
    List<dynamic> appts;
    try {
      appts = await client.getJsonList('/booking/appointments/mine');
    } catch (_) {
      clearChildren(list);
      list.appendChild(portalEl('p', 'portal-note', 'Could not load appointments.'));
      return;
    }
    clearChildren(list);
    final now = DateTime.now().toUtc();
    final upcoming = <Map<String, dynamic>>[];
    final past = <Map<String, dynamic>>[];
    for (final raw in appts) {
      if (raw is! Map) continue;
      final a = raw.cast<String, dynamic>();
      final start = DateTime.tryParse(a['starts_at'] as String? ?? '');
      final cancelled = a['status'] == 'cancelled' || a['status'] == 'no_show';
      if (!cancelled && start != null && start.isAfter(now)) {
        upcoming.add(a);
      } else {
        past.add(a);
      }
    }
    upcoming.sort((x, y) => (x['starts_at'] as String).compareTo(y['starts_at'] as String));
    past.sort((x, y) => (y['starts_at'] as String).compareTo(x['starts_at'] as String));

    if (upcoming.isEmpty && past.isEmpty) {
      list.appendChild(portalEl('p', 'portal-note',
          content['emptyText'] as String? ?? 'No appointments yet — book your first visit.'));
      return;
    }
    for (final a in upcoming) {
      list.appendChild(_row(a, client, upcoming: true, content: content, onChanged: refresh));
    }
    if (past.isNotEmpty) {
      list.appendChild(portalEl('h3', 'portal-subtitle', 'Past visits'));
      for (final a in past.take(10)) {
        list.appendChild(_row(a, client, upcoming: false, content: content, onChanged: refresh));
      }
    }
  }

  refresh();
  return container;
}

HTMLElement _row(Map<String, dynamic> a, ApiClient client,
    {required bool upcoming,
    required Map<String, dynamic> content,
    required Future<void> Function() onChanged}) {
  final row = document.createElement('div') as HTMLElement;
  row.className = 'portal-row';

  final main = document.createElement('div') as HTMLElement;
  main.className = 'portal-row-main';
  main.appendChild(portalEl('div', 'portal-row-title',
      '${a['service_name'] ?? 'Session'} · ${appointmentWhen(a)}'));
  final bits = <String>[
    a['status'] as String? ?? '',
    if (a['intake_status'] == 'submitted') 'intake complete',
  ];
  main.appendChild(portalEl('div', 'portal-row-meta', bits.join(' · ')));
  row.appendChild(main);

  final status = a['status'] as String? ?? '';
  final canCancel = upcoming && (status == 'booked' || status == 'confirmed');
  if (canCancel) {
    final btn = document.createElement('button') as HTMLButtonElement;
    btn.className = 'portal-btn portal-btn-danger';
    btn.textContent = content['cancelText'] as String? ?? 'Cancel';
    btn.onClick.listen((event) async {
      btn.disabled = true;
      try {
        await client.postJson(
            '/booking/appointments/${a['id']}/cancel', body: {});
        await onChanged();
      } catch (_) {
        btn.disabled = false;
      }
    });
    row.appendChild(btn);
  }
  return row;
}
