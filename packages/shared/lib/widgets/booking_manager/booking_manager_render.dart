import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: appointment list with practitioner status actions.
/// Backed by /api/booking/admin/*.
HTMLDivElement initializeBookingManagerRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '800px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';

  final service = BookingManagerService();
  service.refresh();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card booking-manager-card $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';

  // --- Header ---
  final header = document.createElement('div') as HTMLDivElement;
  header.className = 'trellis-widget-header';
  header.style.display = 'flex';
  header.style.alignItems = 'center';
  header.style.justifyContent = 'space-between';

  final title = document.createElement('span') as HTMLSpanElement
    ..className = 'trellis-widget-title'
    ..textContent = 'Bookings';
  header.appendChild(title);

  final refreshBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '↻';
  refreshBtn.addEventListener('click', ((Event e) { service.refresh(); }).toJS);
  header.appendChild(refreshBtn);
  card.appendChild(header);

  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'booking-manager-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '0 12px 12px';
  card.appendChild(body);

  void render() {
    body.innerHTML = ''.toJS;
    if (service.loading && service.appointments.isEmpty) {
      body.appendChild(_note('Loading appointments…'));
      return;
    }
    if (service.error.isNotEmpty) {
      body.appendChild(_note(service.error));
      return;
    }
    if (service.providers.isEmpty) {
      body.appendChild(_note(
          'No booking provider yet — finish setup to start taking appointments.'));
      return;
    }
    if (service.appointments.isEmpty) {
      body.appendChild(_note('No appointments scheduled.'));
      return;
    }
    if (service.actionError.isNotEmpty) {
      final err = document.createElement('p') as HTMLParagraphElement
        ..className = 'booking-manager-error'
        ..textContent = service.actionError
        ..style.cssText =
            'color:#b3261e;font-size:0.82rem;margin:4px 0 8px;';
      body.appendChild(err);
    }
    for (final a in service.appointments) {
      body.appendChild(_appointmentRow(a, service));
    }
  }

  service.addListener(render);
  render();

  autoRefreshWidget(card, 'booking-manager', const Duration(seconds: 60),
      service.refresh,
      livePrefixes: const {'/api/booking'});

  return card;
}

HTMLElement _note(String text) {
  final p = document.createElement('p') as HTMLElement;
  p.className = 'booking-manager-note';
  p.style.padding = '12px 0';
  p.style.opacity = '0.7';
  p.style.fontSize = '0.85rem';
  p.textContent = text;
  return p;
}

HTMLElement _appointmentRow(
    Map<String, dynamic> a, BookingManagerService service) {
  final row = document.createElement('div') as HTMLDivElement;
  row.className = 'booking-manager-row';
  row.style.display = 'flex';
  row.style.alignItems = 'center';
  row.style.gap = '8px';
  row.style.padding = '8px 0';
  row.style.borderBottom = '1px solid rgba(128,128,128,0.15)';

  final when = document.createElement('div') as HTMLDivElement;
  when.style.minWidth = '130px';
  final start = DateTime.tryParse(a['starts_at'] as String? ?? '');
  when.textContent = start == null
      ? (a['starts_at'] as String? ?? '')
      : '${_day(start)} ${_time(start)}';
  when.style.fontSize = '0.85rem';
  row.appendChild(when);

  final who = document.createElement('div') as HTMLDivElement;
  who.style.flex = '1';
  who.style.minWidth = '0';
  final name = document.createElement('div') as HTMLDivElement
    ..textContent =
        '${a['client_name'] ?? 'Client'} · ${a['service_name'] ?? 'Session'}';
  name.style.fontSize = '0.9rem';
  name.style.fontWeight = '600';
  final intake = a['intake_status'] as String? ?? 'none';
  final intakeLabel = intake == 'submitted' || intake == 'waived'
      ? ' · intake ✓'
      : intake == 'required'
          ? ' · intake pending'
          : '';
  final sub = document.createElement('div') as HTMLDivElement
    ..textContent = '${a['status']}$intakeLabel';
  sub.style.fontSize = '0.72rem';
  sub.style.opacity = '0.65';
  who.appendChild(name);
  who.appendChild(sub);
  row.appendChild(who);

  final status = a['status'] as String? ?? 'booked';
  if (status == 'booked' || status == 'confirmed') {
    row.appendChild(_actionBtn('Confirm', () => _set(service, a, 'confirmed')));
    row.appendChild(_actionBtn('Complete', () => _set(service, a, 'completed')));
    row.appendChild(_actionBtn('No-show', () => _set(service, a, 'no_show')));
    row.appendChild(_actionBtn('Cancel', () => _set(service, a, 'cancelled')));
  }
  if (intake == 'required') {
    row.appendChild(_actionBtn('Waive intake',
        () => _patch(service, a, {'intake_status': 'waived'})));
  }
  return row;
}

void _set(BookingManagerService service, Map<String, dynamic> a, String status) {
  _patch(service, a, {'status': status});
}

void _patch(
    BookingManagerService service, Map<String, dynamic> a, Map<String, dynamic> patch) {
  service.patchAppointment((a['id'] as num).toInt(), patch).then((err) {
    if (err == null) {
      service.refresh();
    }
  });
}

HTMLButtonElement _actionBtn(String label, void Function() onTap) {
  final b = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = label;
  b.addEventListener('click', ((Event e) { onTap(); }).toJS);
  return b;
}

String _day(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  return '${months[d.month - 1]} ${d.day}';
}

String _time(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m${d.hour < 12 ? 'am' : 'pm'}';
}
