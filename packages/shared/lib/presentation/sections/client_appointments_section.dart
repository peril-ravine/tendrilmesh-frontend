library tendrilmesh_shared.presentation.sections.client_appointments;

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
    final prompt = portalSignInPrompt(content);
    if (prompt != null) container.appendChild(prompt);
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
      // starts_at is naive UTC from the API — parseApiUtc appends Z so
      // it isn't silently treated as local time.
      DateTime? start;
      try {
        final raw = a['starts_at'] as String? ?? '';
        start = raw.isEmpty ? null : parseApiUtc(raw);
      } catch (_) {
        start = null;
      }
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
  final title = document.createElement('div') as HTMLElement;
  title.className = 'portal-row-title';
  title.textContent = '${a['service_name'] ?? 'Session'} · ${appointmentWhen(a)}';
  // Flag appointments happening today (in the viewer's local time).
  final startLocal = _localStart(a);
  final now = DateTime.now();
  if (startLocal != null &&
      startLocal.year == now.year &&
      startLocal.month == now.month &&
      startLocal.day == now.day) {
    final badge = document.createElement('span') as HTMLElement;
    badge.className = 'portal-badge-today';
    badge.textContent = 'Today';
    title.appendChild(badge);
  }
  main.appendChild(title);
  final bits = <String>[
    a['status'] as String? ?? '',
    if (a['intake_status'] == 'submitted') 'intake complete',
  ];
  main.appendChild(portalEl('div', 'portal-row-meta', bits.join(' · ')));
  row.appendChild(main);

  final status = a['status'] as String? ?? '';
  final canAct = upcoming && (status == 'booked' || status == 'confirmed');
  if (canAct) {
    final actions = document.createElement('div') as HTMLElement;
    actions.className = 'portal-row-actions';

    final reschedBtn = document.createElement('button') as HTMLButtonElement;
    reschedBtn.className = 'portal-btn';
    reschedBtn.textContent = content['rescheduleText'] as String? ?? 'Reschedule';
    reschedBtn.onClick.listen((event) {
      final existing = row.querySelector('.portal-reschedule');
      if (existing != null) {
        existing.remove();
        return;
      }
      row.appendChild(_reschedulePicker(a, client, onChanged));
    });
    actions.appendChild(reschedBtn);

    final btn = document.createElement('button') as HTMLButtonElement;
    btn.className = 'portal-btn portal-btn-danger';
    btn.textContent = content['cancelText'] as String? ?? 'Cancel';
    btn.onClick.listen((event) async {
      // Confirm before cancelling — a stray tap shouldn't lose a booking.
      final ok = window.confirm(
          'Cancel this appointment? You can book a new time afterwards.');
      if (!ok) return;
      btn.disabled = true;
      final original = btn.textContent;
      btn.textContent = 'Cancelling…';
      try {
        await client.postJson(
            '/booking/appointments/${a['id']}/cancel', body: {});
        await onChanged();
      } catch (_) {
        btn.disabled = false;
        btn.textContent = original;
        window.alert(
            'Could not cancel the appointment — please try again or contact the practice.');
      }
    });
    actions.appendChild(btn);
    row.appendChild(actions);
  }
  return row;
}

/// Local-time start of an appointment, or null when unparseable.
DateTime? _localStart(Map<String, dynamic> a) {
  final raw = a['starts_at'] as String? ?? '';
  if (raw.isEmpty) return null;
  try {
    return parseApiUtc(raw).toLocal();
  } catch (_) {
    return null;
  }
}

/// Inline day/time picker for moving an appointment, backed by the public
/// availability endpoint + the client reschedule PATCH.
HTMLElement _reschedulePicker(Map<String, dynamic> a, ApiClient client,
    Future<void> Function() onChanged) {
  final box = document.createElement('div') as HTMLElement;
  box.className = 'portal-reschedule';
  box.appendChild(portalEl('p', 'portal-note', 'Loading availability…'));

  final providerId = a['provider_id'];
  final serviceId = a['service_id'];
  final apptStart = DateTime.tryParse(a['starts_at'] as String? ?? '');
  final apptEnd = DateTime.tryParse(a['ends_at'] as String? ?? '');
  final durationMin = (apptStart != null && apptEnd != null)
      ? apptEnd.difference(apptStart).inMinutes
      : 60;

  () async {
    if (providerId == null) {
      box.textContent = 'Rescheduling is unavailable for this appointment.';
      return;
    }
    final now = DateTime.now();
    final from = now.toIso8601String().substring(0, 10);
    final to = now.add(const Duration(days: 14)).toIso8601String().substring(0, 10);
    var url = '/booking/availability?provider_id=$providerId&from=$from&to=$to';
    if (serviceId != null) url += '&service_id=$serviceId';
    Map<String, dynamic> avail;
    try {
      avail = await client.getJson(url);
    } catch (_) {
      clearChildren(box);
      box.appendChild(portalEl('p', 'portal-note',
          'Could not load availability — please try again.'));
      return;
    }
    clearChildren(box);
    final dates = (avail['dates'] as List?) ?? const [];
    var any = false;
    for (final raw in dates) {
      final d = (raw as Map).cast<String, dynamic>();
      final windows = (d['windows'] as List?) ?? const [];
      if (windows.isEmpty) continue;
      any = true;
      final dayBtn = document.createElement('button') as HTMLButtonElement;
      dayBtn.className = 'portal-btn';
      dayBtn.textContent = formatDayLabel(d['date'] as String);
      dayBtn.onClick.listen((event) {
        clearChildren(box);
        box.appendChild(dayBtn);
        _slotGrid(box, windows, durationMin, a, client, onChanged);
      });
      box.appendChild(dayBtn);
    }
    if (!any) {
      box.appendChild(portalEl('p', 'portal-note',
          'No openings in the next two weeks.'));
    }
  }();
  return box;
}

void _slotGrid(HTMLElement box, List windows, int durationMin,
    Map<String, dynamic> a, ApiClient client,
    Future<void> Function() onChanged) {
  final grid = document.createElement('div') as HTMLElement;
  grid.className = 'portal-slots';
  final note = portalEl('p', 'portal-note', '');
  var count = 0;
  for (final raw in windows) {
    final w = (raw as Map).cast<String, dynamic>();
    var cursor = parseApiUtc(w['start'] as String);
    final winEnd = parseApiUtc(w['end'] as String);
    while (!cursor.add(Duration(minutes: durationMin)).isAfter(winEnd)) {
      count++;
      final slotStart = cursor;
      final slotEnd = cursor.add(Duration(minutes: durationMin));
      final btn = document.createElement('button') as HTMLButtonElement;
      btn.className = 'portal-btn portal-slot';
      btn.textContent = formatTimeLabel(slotStart.toIso8601String());
      btn.onClick.listen((event) async {
        grid.style.display = 'none';
        note.textContent = 'Moving appointment…';
        try {
          await client.patchJson(
              '/booking/appointments/${a['id']}',
              body: {
                'starts_at': slotStart.toIso8601String(),
                'ends_at': slotEnd.toIso8601String(),
              });
          await onChanged();
        } catch (_) {
          note.textContent = 'That time is no longer available — pick another.';
          grid.style.display = '';
        }
      });
      grid.appendChild(btn);
      cursor = cursor.add(const Duration(minutes: 15));
    }
  }
  if (count == 0) {
    note.textContent = 'No times fit this appointment length.';
  }
  box.appendChild(note);
  box.appendChild(grid);
}
