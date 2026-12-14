library tendrilmesh_shared.presentation.opa.views.events;

import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../ui_kit.dart';
import 'content_view.dart';

/// Events tab — the generic content CRUD [OpaContentView] rendered as a
/// calendar with day / week / month / upcoming views. Event chips reuse
/// the parent's `edit-item`/`delete-item`/`new-item` actions, and day
/// cells offer `new-item` with `data-date` to prefill the form.
class OpaEventsView extends OpaContentView {
  OpaEventsView()
      : super(const OpaContentConfig(
          id: 'events',
          title: 'Events',
          icon: '📅',
          collection: 'events',
          subtitle: 'Shows, releases and appearances',
          detailPath: '/events',
          fields: [
            OpaFieldDef('title', 'Title', required: true),
            OpaFieldDef('slug', 'Slug'),
            OpaFieldDef('date', 'Date'),
            OpaFieldDef('start_date', 'Start date'),
            OpaFieldDef('venue', 'Venue'),
            OpaFieldDef('location', 'Location'),
            OpaFieldDef('image', 'Image', type: 'image'),
            OpaFieldDef('excerpt', 'Excerpt', type: 'textarea'),
            OpaFieldDef('body', 'Body', type: 'rich'),
            OpaFieldDef('status', 'Status', type: 'select', options: {
              'published': 'Published',
              'draft': 'Draft',
            }),
          ],
        ));

  String _view = 'month'; // month | week | day | upcoming
  DateTime _cursor = DateTime.now();
  DateTime _day = DateTime.now();

  // ------------------------------------------------------------------
  // Date helpers
  // ------------------------------------------------------------------

  static const _dateKeys = [
    'date',
    'start_date',
    'startDate',
    'start',
    'metadata.date',
    'metadata.start_date',
  ];

  /// Event start as (date, timed) — `timed` is false for date-only
  /// values ("2026-03-04"), which render in the all-day strip.
  static ({DateTime date, bool timed})? _eventTiming(
      Map<String, dynamic> item) {
    for (final key in _dateKeys) {
      final raw = OpaContentView.getPath(item, key);
      if (raw == null) continue;
      final s = '$raw'.trim();
      if (s.isEmpty) continue;
      var d = DateTime.tryParse(s.replaceFirst(' ', 'T'));
      if (d == null) continue;
      final timed = s.length > 10;
      // "YYYY-MM-DD" parses as UTC midnight — reinterpret as local so the
      // event lands on the right calendar day regardless of timezone.
      if (!timed) d = DateTime(d.year, d.month, d.day);
      return (date: d, timed: timed);
    }
    return null;
  }

  /// First parseable event date, or null for undated items.
  static DateTime? eventDate(Map<String, dynamic> item) =>
      _eventTiming(item)?.date;

  static const _endKeys = [
    'end_date',
    'endDate',
    'end',
    'metadata.end_date',
  ];

  /// Parsed end datetime, or null when the event has no end.
  static DateTime? _endTime(Map<String, dynamic> item) {
    for (final key in _endKeys) {
      final raw = OpaContentView.getPath(item, key);
      if (raw == null) continue;
      final s = '$raw'.trim();
      if (s.isEmpty) continue;
      final d = DateTime.tryParse(s.replaceFirst(' ', 'T'));
      if (d != null) return d;
    }
    return null;
  }

  static String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime _startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Events bucketed by day key, each list sorted by time-of-day.
  Map<String, List<Map<String, dynamic>>> _byDay() {
    final map = <String, List<Map<String, dynamic>>>{};
    for (final item in items) {
      final d = eventDate(item);
      if (d == null) continue;
      map.putIfAbsent(_dayKey(d), () => []).add(item);
    }
    for (final list in map.values) {
      list.sort((a, b) => (eventDate(a) ?? DateTime(0))
          .compareTo(eventDate(b) ?? DateTime(0)));
    }
    return map;
  }

  static const _monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  static const _weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _weekdayFull = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
  ];

  String _periodLabel() {
    switch (_view) {
      case 'week':
        final start = _cursor.subtract(Duration(days: (_cursor.weekday - 1) % 7));
        final end = start.add(const Duration(days: 6));
        final sameMonth = start.month == end.month;
        return '${_monthNames[start.month - 1].substring(0, 3)} ${start.day} – '
            '${sameMonth ? '' : '${_monthNames[end.month - 1].substring(0, 3)} '}'
            '${end.day}, ${end.year}';
      case 'day':
        return '${_weekdayFull[_day.weekday - 1]}, ${_monthNames[_day.month - 1]} ${_day.day}, ${_day.year}';
      case 'upcoming':
        return 'Upcoming events';
      default:
        return '${_monthNames[_cursor.month - 1]} ${_cursor.year}';
    }
  }

  void _shift(int dir) {
    switch (_view) {
      case 'week':
        _cursor = _cursor.add(Duration(days: 7 * dir));
        _day = _cursor;
      case 'day':
        _day = _day.add(Duration(days: dir));
        _cursor = _day;
      case 'upcoming':
        return;
      default:
        _cursor = DateTime(_cursor.year, _cursor.month + dir, 1);
    }
    rerender();
  }

  // ------------------------------------------------------------------
  // Render
  // ------------------------------------------------------------------

  @override
  String render() {
    final buf = StringBuffer();
    buf.write(OpaWidgets.pageHeader('${config.icon} ${config.title}',
        subtitle: config.subtitle,
        actions: OpaWidgets.button(
            'New ${OpaContentView.singularTitle(config.title)}',
            action: 'new-item')));

    // View switcher + period navigation.
    buf.write('<div class="opa-toolbar opa-cal-toolbar">');
    buf.write('<div class="opa-subtabs" style="margin-bottom:0">');
    for (final v in ['month', 'week', 'day', 'upcoming']) {
      buf.write(OpaWidgets.button(_viewLabel(v),
          action: 'cal-view',
          variant: _view == v ? 'primary' : 'ghost',
          data: {'view': v}));
    }
    buf.write('</div>');
    if (_view != 'upcoming') {
      buf.write('''
        <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="cal-nav" data-dir="-1">‹ Prev</button>
        <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="cal-today">Today</button>
        <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="cal-nav" data-dir="1">Next ›</button>
        <span class="opa-count">${OpaDom.esc(_periodLabel())}</span>''');
    } else {
      buf.write('<span class="opa-count">${OpaDom.esc(_periodLabel())}</span>');
    }
    buf.write('</div>');

    if (error != null) {
      buf.write(OpaWidgets.card('<p class="opa-error">${OpaDom.esc(error!)}</p>'));
    } else {
      final byDay = _byDay();
      switch (_view) {
        case 'week':
          buf.write(_weekHtml(byDay));
        case 'day':
          buf.write(_dayHtml(byDay));
        case 'upcoming':
          buf.write(_upcomingHtml(byDay));
        default:
          buf.write(_monthHtml(byDay));
      }
    }
    return buf.toString();
  }

  static String _viewLabel(String v) =>
      {'month': 'Month', 'week': 'Week', 'day': 'Day', 'upcoming': 'Upcoming'}[v]!;

  String _monthHtml(Map<String, List<Map<String, dynamic>>> byDay) {
    final first = DateTime(_cursor.year, _cursor.month, 1);
    final start = first.subtract(Duration(days: (first.weekday - 1) % 7));
    final today = _dayKey(DateTime.now());
    final buf = StringBuffer('<div class="opa-cal-month">');
    for (final w in _weekdayNames) {
      buf.write('<div class="opa-cal-dow">${OpaDom.esc(w)}</div>');
    }
    for (var i = 0; i < 42; i++) {
      final d = start.add(Duration(days: i));
      final key = _dayKey(d);
      final events = byDay[key] ?? const <Map<String, dynamic>>[];
      final cls = <String>['opa-cal-day'];
      if (d.month != _cursor.month) cls.add('opa-cal-outside');
      if (key == today) cls.add('opa-cal-today');
      final chips = StringBuffer();
      for (final e in events.take(3)) {
        chips.write(_chip(e));
      }
      if (events.length > 3) {
        chips.write('<span class="opa-cal-more">+${events.length - 3} more</span>');
      }
      buf.write('''<div class="${cls.join(' ')}" data-action="cal-day" data-date="$key">
        <div class="opa-cal-daynum">${d.day}</div>
        <button type="button" class="opa-cal-add" data-action="new-item" data-date="$key" title="New event">+</button>
        <div class="opa-cal-events">$chips</div>
      </div>''');
    }
    buf.write('</div>');
    return buf.toString();
  }

  String _chip(Map<String, dynamic> item) {
    final slug = '${item['slug'] ?? ''}';
    final title = titleOf(item);
    final timing = _eventTiming(item);
    final d = timing?.date;
    final time = (timing?.timed ?? false) && d != null
        ? '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')} '
        : '';
    final venue = '${OpaContentView.getPath(item, 'venue') ?? ''}';
    return '''<button type="button" class="opa-cal-chip" data-action="edit-item" data-slug="${OpaDom.esc(slug)}"
      title="${OpaDom.esc('$time$title${venue.isEmpty ? '' : ' — $venue'}')}">${OpaDom.esc(time + title)}</button>''';
  }

  // ------------------------------------------------------------------
  // Time-grid views — 48 half-hour slots per day, events as positioned
  // blocks; date-only events sit in an all-day strip above the grid.
  // ------------------------------------------------------------------

  static const double _pxPerMin = 0.8; // 24px per 30-minute slot
  static const int _slotCount = 48;

  /// Split a day's events into all-day (untimed) and timed lists.
  static ({List<Map<String, dynamic>> allDay, List<Map<String, dynamic>> timed})
      _splitDay(List<Map<String, dynamic>> events) {
    final allDay = <Map<String, dynamic>>[];
    final timed = <Map<String, dynamic>>[];
    for (final e in events) {
      (_eventTiming(e)?.timed ?? false ? timed : allDay).add(e);
    }
    return (allDay: allDay, timed: timed);
  }

  /// One timed event as an absolutely-positioned block inside the slots
  /// container. Returns '' when the event can't be placed.
  String _eventBlock(Map<String, dynamic> e) {
    final timing = _eventTiming(e);
    if (timing == null || !timing.timed) return '';
    final start = timing.date;
    final startMin = start.hour * 60 + start.minute;
    final end = _endTime(e);
    int endMin;
    if (end == null) {
      endMin = startMin + 60;
    } else if (end.year == start.year &&
        end.month == start.month &&
        end.day == start.day) {
      endMin = end.hour * 60 + end.minute;
    } else {
      endMin = 24 * 60; // spills past midnight — clamp to end of day
    }
    if (endMin <= startMin) endMin = startMin + 30;
    endMin = endMin.clamp(startMin + 15, 24 * 60);
    final top = (startMin * _pxPerMin * 10).round() / 10;
    final height =
        ((endMin - startMin) * _pxPerMin * 10).round() / 10;
    final slug = '${e['slug'] ?? ''}';
    final d = start;
    final time =
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    return '''<button type="button" class="opa-cal-eventblock" data-action="edit-item"
      data-slug="${OpaDom.esc(slug)}"
      style="top:${top}px;height:${height}px"
      title="${OpaDom.esc('$time — ${titleOf(e)}')}">${OpaDom.esc('$time ${titleOf(e)}')}</button>''';
  }

  /// Hour-label gutter aligned to the slots container (48px per hour).
  String _gutterHtml() {
    final buf = StringBuffer('<div class="opa-cal-gutter">');
    for (var h = 0; h < 24; h++) {
      buf.write('<div class="opa-cal-hour" style="top:${h * 48}px">'
          '${h.toString().padLeft(2, '0')}:00</div>');
    }
    buf.write('</div>');
    return buf.toString();
  }

  /// All-day (untimed) chips for one day — rendered in a strip above the
  /// time grid so it doesn't offset the slot alignment.
  String _alldayCellHtml(List<Map<String, dynamic>> events) {
    final allDay = _splitDay(events).allDay;
    final buf = StringBuffer('<div class="opa-cal-alldaycell">');
    for (final e in allDay) {
      buf.write(_chip(e));
    }
    buf.write('</div>');
    return buf.toString();
  }

  /// Slots + event blocks column for one day (no gutter).
  String _slotsColumnHtml(List<Map<String, dynamic>> events) {
    final timed = _splitDay(events).timed;
    final buf = StringBuffer('<div class="opa-cal-daycol"><div class="opa-cal-slots">');
    for (var i = 0; i < _slotCount; i++) {
      buf.write('<div class="opa-cal-slot"></div>');
    }
    for (final e in timed) {
      buf.write(_eventBlock(e));
    }
    buf.write('</div></div>');
    return buf.toString();
  }

  String _weekHtml(Map<String, List<Map<String, dynamic>>> byDay) {
    final start = _cursor.subtract(Duration(days: (_cursor.weekday - 1) % 7));
    final today = _dayKey(DateTime.now());
    final buf = StringBuffer(
        '<div class="opa-cal-scroll"><div class="opa-cal-weektime">'
        '<div class="opa-cal-weekhead-row">'
        '<div class="opa-cal-corner"></div>');
    for (var i = 0; i < 7; i++) {
      final d = start.add(Duration(days: i));
      final key = _dayKey(d);
      buf.write('<div class="opa-cal-weekhead'
          '${key == today ? ' opa-cal-today' : ''}">'
          '${_weekdayNames[i]} ${d.day} ${_monthNames[d.month - 1].substring(0, 3)}</div>');
    }
    buf.write('</div><div class="opa-cal-weekbody">'
        '<div class="opa-cal-corner"></div>');
    for (var i = 0; i < 7; i++) {
      final d = start.add(Duration(days: i));
      buf.write(_alldayCellHtml(byDay[_dayKey(d)] ?? const []));
    }
    buf.write(_gutterHtml());
    for (var i = 0; i < 7; i++) {
      final d = start.add(Duration(days: i));
      buf.write(_slotsColumnHtml(byDay[_dayKey(d)] ?? const []));
    }
    buf.write('</div></div></div>');
    return buf.toString();
  }

  String _dayHtml(Map<String, List<Map<String, dynamic>>> byDay) {
    final buf = StringBuffer(
        '<div class="opa-cal-daytime"><div class="opa-cal-dayhead">'
        '${_periodLabel()}</div><div class="opa-cal-daybody">');
    buf.write('<div class="opa-cal-alldayfull">'
        '${_alldayCellHtml(byDay[_dayKey(_day)] ?? const [])}</div>'
        '${_gutterHtml()}${_slotsColumnHtml(byDay[_dayKey(_day)] ?? const [])}'
        '</div></div>');
    return buf.toString();
  }

  String _upcomingHtml(Map<String, List<Map<String, dynamic>>> byDay) {
    final today = _startOfDay(DateTime.now());
    final upcoming = <MapEntry<String, List<Map<String, dynamic>>>>[];
    final keys = byDay.keys.toList()..sort();
    for (final k in keys) {
      final parts = k.split('-').map(int.parse).toList();
      final d = DateTime(parts[0], parts[1], parts[2]);
      if (!d.isBefore(today)) upcoming.add(MapEntry(k, byDay[k]!));
    }
    if (upcoming.isEmpty) {
      return OpaWidgets.emptyState('No upcoming events.');
    }
    final buf = StringBuffer();
    String? lastMonth;
    for (final entry in upcoming) {
      final parts = entry.key.split('-').map(int.parse).toList();
      final d = DateTime(parts[0], parts[1], parts[2]);
      final monthLabel = '${_monthNames[d.month - 1]} ${d.year}';
      if (monthLabel != lastMonth) {
        lastMonth = monthLabel;
        buf.write('<h3 class="opa-cal-monthhead">${OpaDom.esc(monthLabel)}</h3>');
      }
      buf.write('<div class="opa-cal-daygroup">');
      buf.write('<div class="opa-cal-daylabel">'
          '${_weekdayFull[d.weekday - 1]}, ${_monthNames[d.month - 1]} ${d.day}</div>');
      for (final e in entry.value) {
        buf.write(_upcomingRow(e));
      }
      buf.write('</div>');
    }
    return buf.toString();
  }

  String _upcomingRow(Map<String, dynamic> e) {
    final slug = '${e['slug'] ?? ''}';
    final venue = '${OpaContentView.getPath(e, 'venue') ?? ''}';
    final loc = '${OpaContentView.getPath(e, 'location') ?? ''}';
    final place = venue.isNotEmpty ? venue : loc;
    final d = eventDate(e);
    final time = d == null
        ? ''
        : '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')} ';
    return '''<div class="opa-cal-eventrow" data-action="edit-item" data-slug="${OpaDom.esc(slug)}">
      <span class="opa-cal-eventtime">${OpaDom.esc(time.trim())}</span>
      <span class="opa-cal-eventtitle">${OpaDom.esc(titleOf(e))}</span>
      ${place.isEmpty ? '' : '<span class="opa-cal-eventvenue">${OpaDom.esc(place)}</span>'}
      <span class="opa-cal-eventactions">
        <button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="delete-item" data-slug="${OpaDom.esc(slug)}">Delete</button>
      </span>
    </div>''';
  }

  // ------------------------------------------------------------------
  // Wiring — calendar actions plus the inherited CRUD delegation.
  // ------------------------------------------------------------------

  @override
  void mount() {
    wireCrudActions();
    root.addEventListener('click', ((web.Event e) {
      final t = e.target as web.Element?;
      // CRUD chips/buttons inside calendar cells handle themselves via
      // wireCrudActions — don't let the cell's cal-day swallow them.
      if (t?.closest(
              '[data-action="edit-item"], [data-action="delete-item"], [data-action="new-item"]') !=
          null) {
        return;
      }
      final el = t?.closest(
          '[data-action="cal-view"], [data-action="cal-nav"], [data-action="cal-day"], [data-action="cal-today"]');
      if (el == null) return;
      // Let CRUD chips/buttons (edit-item etc.) fall through to
      // wireCrudActions — they don't match the selector above.
      final action = el.getAttribute('data-action');
      e.preventDefault();
      switch (action) {
        case 'cal-view':
          _view = el.getAttribute('data-view') ?? 'month';
          if (_view == 'day') _day = _cursor;
          rerender();
        case 'cal-nav':
          _shift(int.tryParse(el.getAttribute('data-dir') ?? '0') ?? 0);
        case 'cal-day':
          final ds = el.getAttribute('data-date') ?? '';
          final parts = ds.split('-').map(int.tryParse).toList();
          if (parts.length == 3 && parts.every((p) => p != null)) {
            _day = DateTime(parts[0]!, parts[1]!, parts[2]!);
            _cursor = _day;
            _view = 'day';
            rerender();
          }
        case 'cal-today':
          final now = DateTime.now();
          _cursor = now;
          _day = now;
          rerender();
      }
    }).toJS);
  }
}
