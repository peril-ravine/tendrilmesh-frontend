import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: appointment calendar with month/week/day views,
/// per-day detail and status actions. Backed by
/// /api/booking/admin/calendar.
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

  // --- Header: view switcher + period nav ---
  final header = document.createElement('div') as HTMLDivElement;
  header.className = 'trellis-widget-header';
  header.style.display = 'flex';
  header.style.alignItems = 'center';
  header.style.justifyContent = 'space-between';

  final views = document.createElement('div') as HTMLDivElement;
  views.style.display = 'flex';
  views.style.gap = '4px';
  final viewBtns = <String, HTMLButtonElement>{};
  for (final v in const ['month', 'week', 'day']) {
    final b = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = v[0].toUpperCase() + v.substring(1);
    b.addEventListener('click', ((Event e) { service.setView(v); }).toJS);
    viewBtns[v] = b;
    views.appendChild(b);
  }
  header.appendChild(views);

  final nav = document.createElement('div') as HTMLDivElement;
  nav.style.display = 'flex';
  nav.style.alignItems = 'center';
  nav.style.gap = '6px';

  final prev = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '‹';
  prev.addEventListener('click', ((Event e) { service.prev(); }).toJS);
  nav.appendChild(prev);

  final todayBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Today';
  todayBtn.addEventListener('click', ((Event e) { service.goToday(); }).toJS);
  nav.appendChild(todayBtn);

  final next = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '›';
  next.addEventListener('click', ((Event e) { service.next(); }).toJS);
  nav.appendChild(next);

  final periodLabel = document.createElement('span') as HTMLSpanElement
    ..className = 'trellis-widget-title'
    ..style.marginLeft = '8px';
  nav.appendChild(periodLabel);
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
  const monthShort = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  String dayTitle(DateTime d) =>
      '${weekdays[d.weekday % 7]} ${months[d.month - 1]} ${d.day}';

  String periodText() {
    switch (service.view) {
      case 'week':
        final d = service.weekDays();
        final sameMonth = d.first.month == d.last.month;
        return sameMonth
            ? '${monthShort[d.first.month - 1]} ${d.first.day} – ${d.last.day}, ${d.last.year}'
            : '${monthShort[d.first.month - 1]} ${d.first.day} – ${monthShort[d.last.month - 1]} ${d.last.day}, ${d.last.year}';
      case 'day':
        return dayTitle(service.cursor);
      default:
        return '${months[service.cursor.month - 1]} ${service.cursor.year}';
    }
  }

  void _weekdayHeader(HTMLElement parent) {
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
    parent.appendChild(wrow);
  }

  bool _isToday(DateTime day) {
    final t = DateTime.now();
    return day.year == t.year && day.month == t.month && day.day == t.day;
  }

  bool _isSelected(DateTime day) {
    final s = service.selectedDay;
    return s != null &&
        s.year == day.year &&
        s.month == day.month &&
        s.day == day.day;
  }

  void _dayDetail(HTMLElement parent, DateTime day) {
    final detail = document.createElement('div') as HTMLDivElement;
    detail.style.marginTop = '12px';
    detail.style.borderTop = '1px solid rgba(128,128,128,0.25)';
    detail.style.paddingTop = '8px';

    final dTitle = document.createElement('div') as HTMLDivElement
      ..textContent = dayTitle(day)
      ..style.cssText = 'font-weight:600;font-size:0.85rem;margin-bottom:6px;';
    detail.appendChild(dTitle);

    final dayAppts = service.appointmentsOn(day)
      ..sort((a, b) => (a['starts_at'] as String? ?? '')
          .compareTo(b['starts_at'] as String? ?? ''));
    if (dayAppts.isEmpty) {
      detail.appendChild(_note('No appointments this day.'));
    } else {
      for (final a in dayAppts) {
        detail.appendChild(_apptRow(a, service));
      }
    }
    parent.appendChild(detail);
  }

  // --- Month view ---
  void _renderMonth(HTMLElement parent) {
    _weekdayHeader(parent);

    final first = DateTime(service.cursor.year, service.cursor.month, 1);
    final daysInMonth =
        DateTime(service.cursor.year, service.cursor.month + 1, 0).day;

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
      final isToday = _isToday(day);
      final isSel = _isSelected(day);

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
    parent.appendChild(grid);

    final sel = service.selectedDay;
    if (sel != null) {
      _dayDetail(parent, sel);
    }
  }

  // --- Week view: time-positioned grid ---
  void _renderWeek(HTMLElement parent) {
    final days = service.weekDays();
    const pxPerHour = 44.0;

    // Local start/end for every appointment in the week.
    final byDay = <int, List<Map<String, dynamic>>>{};
    var minMin = 24 * 60;
    var maxMin = 0;
    for (var di = 0; di < 7; di++) {
      final list = <Map<String, dynamic>>[];
      for (final a in service.appointmentsOn(days[di])) {
        final s = ScheduleCalendarService.utcLocal(a['starts_at'] as String?);
        if (s == null) continue;
        final e = ScheduleCalendarService.utcLocal(a['ends_at'] as String?) ??
            s.add(const Duration(minutes: 30));
        list.add({...a, '_s': s, '_e': e});
        final sMin = s.hour * 60 + s.minute;
        final eMin = e.hour * 60 + e.minute;
        if (sMin < minMin) minMin = sMin;
        if (eMin > maxMin) maxMin = eMin;
      }
      byDay[di] = list;
    }

    // Visible hour range: data ± 1h, clamped to the day; default 8–19.
    var startHour = minMin == 24 * 60 ? 8 : (minMin ~/ 60 - 1).clamp(0, 23);
    var endHour = maxMin == 0 ? 19 : ((maxMin + 59) ~/ 60 + 1).clamp(1, 24);
    if (endHour <= startHour) endHour = startHour + 1;
    final rangeStart = startHour * 60;
    final gridHeight = (endHour - startHour) * pxPerHour;

    double yForMin(int m) => (m - rangeStart) / 60 * pxPerHour;

    final wrap = document.createElement('div') as HTMLDivElement;
    wrap.style.display = 'flex';
    wrap.style.gap = '4px';
    wrap.style.flex = '1';
    wrap.style.minHeight = '0';

    // Time gutter
    final gutter = document.createElement('div') as HTMLDivElement;
    gutter.style.width = '38px';
    gutter.style.flexShrink = '0';
    gutter.style.position = 'relative';
    for (var h = startHour; h < endHour; h++) {
      final lbl = document.createElement('div') as HTMLDivElement
        ..textContent = _time(DateTime(2000, 1, 1, h))
        ..style.cssText =
            'position:absolute;top:${yForMin(h * 60) - 6}px;right:4px;'
            'font-size:0.6rem;opacity:0.55;';
      gutter.appendChild(lbl);
    }
    wrap.appendChild(gutter);

    for (var di = 0; di < 7; di++) {
      final day = days[di];
      final col = document.createElement('div') as HTMLDivElement;
      col.style.cssText = 'flex:1;min-width:0;display:flex;flex-direction:column;';

      final head = document.createElement('button') as HTMLButtonElement;
      head.style.cssText =
          'border:none;background:${_isSelected(day) ? 'rgba(90,140,90,0.3)' : _isToday(day) ? 'rgba(90,140,90,0.15)' : 'transparent'};'
          'border-radius:8px 8px 0 0;padding:4px 2px;cursor:pointer;'
          'font-size:0.75rem;color:inherit;display:flex;flex-direction:column;'
          'align-items:center;';
      head.appendChild(document.createElement('span') as HTMLSpanElement
        ..textContent = weekdays[day.weekday % 7]
        ..style.cssText = 'font-size:0.62rem;opacity:0.6;');
      head.appendChild(document.createElement('span') as HTMLSpanElement
        ..textContent = '${day.day}'
        ..style.cssText = _isToday(day) ? 'font-weight:700;' : '');
      head.addEventListener(
          'click', ((Event e) { service.selectDay(day); }).toJS);
      col.appendChild(head);

      final gridArea = document.createElement('div') as HTMLDivElement;
      gridArea.style.cssText =
          'position:relative;flex:1;border:1px solid rgba(128,128,128,0.2);'
          'border-radius:0 0 8px 8px;height:${gridHeight}px;overflow:hidden;';

      // Hour lines
      for (var h = startHour + 1; h < endHour; h++) {
        final line = document.createElement('div') as HTMLDivElement;
        line.style.cssText =
            'position:absolute;left:0;right:0;top:${yForMin(h * 60)}px;'
            'border-top:1px solid rgba(128,128,128,0.12);pointer-events:none;';
        gridArea.appendChild(line);
      }

      // Appointment bars positioned by time and duration
      for (final a in byDay[di]!) {
        final s = a['_s'] as DateTime;
        final e = a['_e'] as DateTime;
        final sMin = (s.hour * 60 + s.minute).clamp(rangeStart, rangeStart + ((endHour - startHour) * 60));
        final eMin = (e.hour * 60 + e.minute)
            .clamp(sMin + 15, rangeStart + ((endHour - startHour) * 60));
        final status = '${a['status'] ?? 'booked'}';
        final cancelled = status == 'cancelled' || status == 'no_show';
        final bar = document.createElement('button') as HTMLButtonElement;
        bar.style.cssText =
            'position:absolute;left:2px;right:2px;'
            'top:${yForMin(sMin) + 1}px;height:${(yForMin(eMin) - yForMin(sMin) - 2).clamp(16.0, 200.0)}px;'
            'border:none;border-left:3px solid ${cancelled ? 'rgba(180,80,80,0.7)' : 'rgba(90,140,90,0.8)'};'
            'border-radius:4px;font-size:0.6rem;text-align:left;padding:1px 4px;'
            'overflow:hidden;cursor:pointer;color:inherit;'
            'background:${cancelled ? 'rgba(180,80,80,0.12)' : status == 'completed' ? 'rgba(90,140,90,0.15)' : 'rgba(90,140,90,0.28)'};'
            '${cancelled ? 'opacity:0.55;' : ''}';
        bar.textContent =
            '${_time(s)} ${a['client_name'] ?? 'Client'}';
        bar.title =
            '${a['client_name'] ?? 'Client'} · ${a['service_name'] ?? 'Session'} · $status';
        bar.addEventListener('click', ((Event e) {
          service.selectDay(day);
        }).toJS);
        gridArea.appendChild(bar);
      }
      col.appendChild(gridArea);
      wrap.appendChild(col);
    }
    parent.appendChild(wrap);

    final sel = service.selectedDay;
    if (sel != null) {
      _dayDetail(parent, sel);
    }
  }

  // --- Day view ---
  void _renderDay(HTMLElement parent) {
    final day = DateTime(service.cursor.year, service.cursor.month,
        service.cursor.day);
    _dayDetail(parent, day);
  }

  void render() {
    body.innerHTML = ''.toJS;
    periodLabel.textContent = periodText();
    for (final e in viewBtns.entries) {
      e.value.style.opacity = e.key == service.view ? '1' : '0.55';
      e.value.style.fontWeight = e.key == service.view ? '700' : '400';
    }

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

    switch (service.view) {
      case 'week':
        _renderWeek(body);
      case 'day':
        _renderDay(body);
      default:
        _renderMonth(body);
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
