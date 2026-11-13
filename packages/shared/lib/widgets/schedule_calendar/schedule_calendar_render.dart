import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: month calendar of appointments with day detail
/// and status actions. Backed by /api/booking/admin/calendar.
HTMLDivElement initializeScheduleCalendarRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '800px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';

  final service = ScheduleCalendarService();
  service.refresh();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card schedule-calendar-card $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';

  // --- Header: month nav ---
  final header = document.createElement('div') as HTMLDivElement;
  header.className = 'trellis-widget-header';
  header.style.display = 'flex';
  header.style.alignItems = 'center';
  header.style.justifyContent = 'space-between';

  final nav = document.createElement('div') as HTMLDivElement;
  nav.style.display = 'flex';
  nav.style.alignItems = 'center';
  nav.style.gap = '6px';

  final prev = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '‹';
  prev.addEventListener('click', ((Event e) { service.prevMonth(); }).toJS);
  nav.appendChild(prev);

  final todayBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Today';
  todayBtn.addEventListener('click', ((Event e) { service.goToday(); }).toJS);
  nav.appendChild(todayBtn);

  final next = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '›';
  next.addEventListener('click', ((Event e) { service.nextMonth(); }).toJS);
  nav.appendChild(next);

  final monthLabel = document.createElement('span') as HTMLSpanElement
    ..className = 'trellis-widget-title'
    ..style.marginLeft = '8px';
  nav.appendChild(monthLabel);
  header.appendChild(nav);

  final refreshBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '↻';
  refreshBtn.addEventListener('click', ((Event e) { service.refresh(); }).toJS);
  header.appendChild(refreshBtn);
  card.appendChild(header);

  final body = document.createElement('div') as HTMLDivElement;
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '0 12px 12px';
  body.style.display = 'flex';
  body.style.flexDirection = 'column';
  card.appendChild(body);

  const weekdays = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];
  const months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  void render() {
    body.innerHTML = ''.toJS;
    monthLabel.textContent =
        '${months[service.cursor.month - 1]} ${service.cursor.year}';

    if (service.providers.isEmpty) {
      body.appendChild(_note(
          'No booking provider yet — finish setup to see the calendar.'));
      return;
    }

    if (service.actionError.isNotEmpty) {
      final err = document.createElement('p') as HTMLParagraphElement
        ..textContent = service.actionError
        ..style.cssText =
            'color:#b3261e;font-size:0.82rem;margin:4px 0 8px;';
      body.appendChild(err);
    }

    // Weekday header
    final wrow = document.createElement('div') as HTMLDivElement;
    wrow.style.display = 'grid';
    wrow.style.gridTemplateColumns = 'repeat(7, 1fr)';
    wrow.style.gap = '4px';
    wrow.style.marginBottom = '4px';
    for (final wd in weekdays) {
      final cell = document.createElement('div') as HTMLDivElement
        ..textContent = wd
        ..style.cssText =
            'text-align:center;font-size:0.7rem;opacity:0.6;padding:4px 0;';
      wrow.appendChild(cell);
    }
    body.appendChild(wrow);

    // Day grid: leading blanks then days of month
    final first = DateTime(service.cursor.year, service.cursor.month, 1);
    final daysInMonth = DateTime(service.cursor.year, service.cursor.month + 1, 0).day;
    final today = DateTime.now();

    final grid = document.createElement('div') as HTMLDivElement;
    grid.style.display = 'grid';
    grid.style.gridTemplateColumns = 'repeat(7, 1fr)';
    grid.style.gap = '4px';

    for (var i = 0; i < first.weekday % 7; i++) {
      grid.appendChild(document.createElement('div') as HTMLDivElement);
    }
    for (var d = 1; d <= daysInMonth; d++) {
      final day = DateTime(service.cursor.year, service.cursor.month, d);
      final count = service.countOn(day);
      final isToday = day.year == today.year &&
          day.month == today.month &&
          day.day == today.day;
      final isSel = service.selectedDay != null &&
          service.selectedDay!.year == day.year &&
          service.selectedDay!.month == day.month &&
          service.selectedDay!.day == day.day;

      final cell = document.createElement('button') as HTMLButtonElement;
      cell.style.cssText =
          'min-height:44px;border-radius:6px;border:1px solid rgba(128,128,128,0.25);'
          'background:${isSel ? 'rgba(90,140,90,0.35)' : isToday ? 'rgba(90,140,90,0.15)' : 'transparent'};'
          'cursor:pointer;display:flex;flex-direction:column;align-items:center;justify-content:flex-start;padding:2px;'
          'font-size:0.8rem;color:inherit;';
      final num = document.createElement('span') as HTMLSpanElement
        ..textContent = '$d';
      if (isToday) num.style.fontWeight = '700';
      cell.appendChild(num);
      if (count > 0) {
        final badge = document.createElement('span') as HTMLSpanElement
          ..textContent = '$count'
          ..style.cssText =
              'font-size:0.62rem;background:rgba(90,140,90,0.7);color:#fff;'
              'border-radius:8px;padding:0 5px;margin-top:2px;';
        cell.appendChild(badge);
      }
      cell.addEventListener('click', ((Event e) { service.selectDay(day); }).toJS);
      grid.appendChild(cell);
    }
    body.appendChild(grid);

    // Selected day detail
    final sel = service.selectedDay;
    if (sel != null) {
      final detail = document.createElement('div') as HTMLDivElement;
      detail.style.marginTop = '12px';
      detail.style.borderTop = '1px solid rgba(128,128,128,0.25)';
      detail.style.paddingTop = '8px';

      final dTitle = document.createElement('div') as HTMLDivElement
        ..textContent =
            '${weekdays[sel.weekday % 7]} · ${months[sel.month - 1]} ${sel.day}'
        ..style.cssText = 'font-weight:600;font-size:0.85rem;margin-bottom:6px;';
      detail.appendChild(dTitle);

      final dayAppts = service.appointmentsOn(sel);
      if (dayAppts.isEmpty) {
        detail.appendChild(_note('No appointments this day.'));
      } else {
        for (final a in dayAppts) {
          detail.appendChild(_apptRow(a, service));
        }
      }
      body.appendChild(detail);
    }
  }

  service.addListener(render);
  render();

  autoRefreshWidget(card, 'schedule-calendar', const Duration(seconds: 60),
      service.refresh,
      livePrefixes: const {'/api/booking'});

  return card;
}

HTMLElement _note(String text) {
  final p = document.createElement('p') as HTMLElement;
  p.style.padding = '8px 0';
  p.style.opacity = '0.7';
  p.style.fontSize = '0.85rem';
  p.textContent = text;
  return p;
}

HTMLElement _apptRow(
    Map<String, dynamic> a, ScheduleCalendarService service) {
  final row = document.createElement('div') as HTMLDivElement;
  row.style.display = 'flex';
  row.style.alignItems = 'center';
  row.style.gap = '8px';
  row.style.padding = '6px 0';
  row.style.borderBottom = '1px solid rgba(128,128,128,0.12)';

  final start = ScheduleCalendarService.utcLocal(a['starts_at'] as String?);
  final time = document.createElement('div') as HTMLDivElement
    ..textContent = start == null ? '' : _time(start)
    ..style.cssText = 'min-width:52px;font-size:0.8rem;';
  row.appendChild(time);

  final intake = a['intake_status'] as String? ?? 'none';
  final intakeTag = intake == 'required' ? ' · intake pending' : '';
  final who = document.createElement('div') as HTMLDivElement
    ..textContent =
        '${a['client_name'] ?? 'Client'} · ${a['service_name'] ?? 'Session'} (${a['status']}$intakeTag)'
    ..style.cssText = 'flex:1;font-size:0.8rem;';
  row.appendChild(who);

  final status = a['status'] as String? ?? 'booked';
  if (status == 'booked' || status == 'confirmed') {
    for (final s in const ['confirmed', 'completed', 'no_show', 'cancelled']) {
      final label = switch (s) {
        'no_show' => 'No-show',
        'completed' => 'Done',
        _ => s[0].toUpperCase() + s.substring(1),
      };
      final b = document.createElement('button') as HTMLButtonElement
        ..className = 'trellis-btn trellis-btn-sm'
        ..textContent = label;
      b.addEventListener('click', ((Event e) {
        unawaited(service
            .patchAppointment((a['id'] as num).toInt(), {'status': s})
            .then((err) {
          if (err == null) service.refresh();
        }));
      }).toJS);
      row.appendChild(b);
    }
  }
  return row;
}

String _time(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m${d.hour < 12 ? 'am' : 'pm'}';
}
