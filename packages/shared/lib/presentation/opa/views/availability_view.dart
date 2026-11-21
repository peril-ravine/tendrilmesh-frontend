library trellis_shared.presentation.opa.views.availability;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../infrastructure/logger.dart';
import '../../opa/opa_view.dart';
import '../../opa/ui_kit.dart';

/// Availability tab — Jane.app-style schedule editor.
///
/// The week grid shows bookable "blocks": each block is sized to a
/// treatment's slot length (treatment + room reset + notes time) and may
/// be restricted to treatments that share that same slot length. A single
/// click on the grid pops the block editor at that timeslot; clicking an
/// existing block edits it. Blocks either repeat weekly (weekday rule)
/// or apply to one date only.
///
/// Backed by /booking/admin/{providers,services,blocks,week-grid}.
class OpaAvailabilityView extends OpaView {
  static const int _dayStartMin = 360; // 06:00
  static const int _dayEndMin = 1320; // 22:00
  static const double _pxPerHour = 48;
  static const List<String> _dowNames =
      ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  List<Map<String, dynamic>> _providers = [];
  int? _providerId;
  List<Map<String, dynamic>> _services = [];
  List<Map<String, dynamic>> _blocks = [];
  List<Map<String, dynamic>> _days = [];
  String _weekLabel = '';
  int _weekOffset = 0;
  bool _busy = false;
  String _msg = '';
  String _err = '';

  @override
  Future<void> load() async {
    _err = '';
    try {
      final raw = await api.getJsonList('/booking/admin/providers');
      _providers = raw
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
    } catch (e) {
      _err = 'Could not load providers: $e';
      TrellisLogger.warn('Availability providers failed: $e');
      return;
    }
    if (_providers.isEmpty) {
      _err = 'No booking provider yet — finish practice setup first.';
      return;
    }
    final ids = _providers.map((p) => (p['id'] as num).toInt()).toSet();
    if (_providerId == null || !ids.contains(_providerId)) {
      _providerId = ( _providers.first['id'] as num).toInt();
    }
    await Future.wait([_loadServices(), _loadBlocks(), _loadGrid()]);
  }

  Future<void> _loadServices() async {
    try {
      final raw = await api.getJsonList(
          '/booking/admin/services?provider_id=$_providerId');
      _services = raw
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
    } catch (e) {
      TrellisLogger.warn('Availability services failed: $e');
      _services = [];
    }
  }

  Future<void> _loadBlocks() async {
    try {
      final raw = await api.getJsonList(
          '/booking/admin/blocks?provider_id=$_providerId');
      _blocks = raw
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
    } catch (e) {
      TrellisLogger.warn('Availability blocks failed: $e');
      _blocks = [];
    }
  }

  Future<void> _loadGrid() async {
    try {
      final d = await api.getJson(
          '/booking/admin/week-grid?provider_id=$_providerId&week_offset=$_weekOffset');
      final days = d['days'];
      _days = days is List
          ? days.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
          : [];
      _weekLabel = '${d['week_label'] ?? ''}';
    } catch (e) {
      TrellisLogger.warn('Availability grid failed: $e');
      _days = [];
    }
  }

  Future<void> _refresh({bool gridOnly = false}) async {
    if (_busy) return;
    _busy = true;
    rerender();
    try {
      if (gridOnly) {
        await _loadGrid();
      } else {
        await Future.wait([_loadServices(), _loadBlocks(), _loadGrid()]);
      }
    } finally {
      _busy = false;
      rerender();
    }
  }

  // ------------------------------------------------------------------
  // Render
  // ------------------------------------------------------------------

  @override
  String render() {
    final buf = StringBuffer();
    buf.write(OpaWidgets.pageHeader('Availability',
        subtitle: 'Bookable time, laid out in appointment blocks',
        actions: OpaWidgets.button('↻ Refresh', action: 'refresh')));

    if (_err.isNotEmpty) {
      buf.write('<div class="opa-error">${OpaDom.esc(_err)}</div>');
      return buf.toString();
    }
    if (_providers.isEmpty) {
      buf.write(OpaWidgets.emptyState('No booking provider configured.'));
      return buf.toString();
    }

    if (_msg.isNotEmpty) {
      buf.write('<div class="opa-notice">${OpaDom.esc(_msg)}</div>');
    }

    // Toolbar: provider + week navigation.
    buf.write('''<div class="opa-avail-toolbar">
      <select id="av-provider" class="opa-input">
        ${_providers.map((p) => '<option value="${(p['id'] as num).toInt()}" ${p['id'] == _providerId ? 'selected' : ''}>${OpaDom.esc('${p['name']}')}</option>').join('')}
      </select>
      <div class="opa-avail-weeknav">
        <button type="button" class="opa-icon-btn" id="av-prev" title="Previous week">‹</button>
        <span class="opa-avail-weeklabel">${OpaDom.esc(_weekLabel)}</span>
        <button type="button" class="opa-icon-btn" id="av-next" title="Next week">›</button>
        <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" id="av-today">This week</button>
      </div>
    </div>''');

    buf.write(_servicesHtml());
    buf.write(_gridHtml());
    buf.write(_legendHtml());
    buf.write(_blocksListHtml());
    return buf.toString();
  }

  String _gridHtml() {
    if (_days.isEmpty) {
      return OpaWidgets.emptyState('No schedule data for this week.');
    }
    final colHeight =
        (_dayEndMin - _dayStartMin) / 60 * _pxPerHour;
    final buf = StringBuffer('''
      <div class="opa-avail-grid" style="--av-pph:${_pxPerHour}px;--av-colh:${colHeight}px">
        <div class="opa-avail-gutter">
          <div class="opa-avail-dayhead-spacer"></div>
          ${_hourLabels()}
        </div>
        <div class="opa-avail-days">''');

    for (final day in _days) {
      final date = '${day['date']}';
      final dow = _weekdayOf(date);
      final isToday = day['is_today'] == true;
      buf.write('''<div class="opa-avail-day ${isToday ? 'is-today' : ''}">
        <div class="opa-avail-dayhead" title="Click to add a block this day">${OpaDom.esc('${day['dow_label']}')}</div>
        <div class="opa-avail-col" data-date="$date" data-dow="$dow">''');
      // Click-catch cells at 30-minute granularity — each absolutely
      // positioned at its timeslot (without top they'd all stack).
      for (var m = _dayStartMin; m < _dayEndMin; m += 30) {
        final top = (m - _dayStartMin) / 60 * _pxPerHour;
        buf.write('<div class="opa-avail-cell" data-min="$m" '
            'style="top:${top}px"></div>');
      }
      // Existing blocks as positioned bars.
      for (final b in _blocksForDay(date, dow)) {
        buf.write(_barHtml(b));
      }
      buf.write('</div></div>');
    }
    buf.write('</div></div>');
    return buf.toString();
  }

  String _hourLabels() {
    final buf = StringBuffer();
    for (var h = _dayStartMin ~/ 60; h < _dayEndMin ~/ 60; h++) {
      buf.write('<div class="opa-avail-hour">${_hhmm(h * 60)}</div>');
    }
    return buf.toString();
  }

  /// Sunday-first weekday (0=Sun) for a YYYY-MM-DD string.
  int _weekdayOf(String date) {
    final d = DateTime.tryParse(date);
    return d == null ? 0 : d.weekday % 7;
  }

  List<Map<String, dynamic>> _blocksForDay(String date, int dow) {
    return _blocks.where((b) {
      final wd = b['weekday'];
      if (wd != null && '${wd}'.isNotEmpty) {
        return (int.tryParse('${wd}') ?? -1) % 7 == dow;
      }
      return '${b['date'] ?? ''}' == date;
    }).toList();
  }

  String _barHtml(Map<String, dynamic> b) {
    final start = ((b['start_min'] as num?) ?? 0).toInt();
    final end = ((b['end_min'] as num?) ?? 0).toInt();
    final bs = start < _dayStartMin ? _dayStartMin : start;
    final be = end > _dayEndMin ? _dayEndMin : end;
    if (be <= bs) return '';
    final top = (bs - _dayStartMin) / 60 * _pxPerHour;
    final height = (be - bs) / 60 * _pxPerHour;
    final isOff = '${b['kind']}' == 'off';
    final active = b['active'] == true || b['active'] == 1;
    final time = '${b['time_label'] ?? ''}';
    final skills = '${b['skills_label'] ?? ''}';
    final label = isOff
        ? 'Blocked · $time'
        : (skills == 'All services' ? 'Open · $time' : '$skills · $time');
    // Restricted blocks take the colour(s) of their treatments — multiple
    // treatments become vertical colour bands across the bar.
    var extraStyle = '';
    if (!isOff) {
      final colors = _blockColors(b);
      if (colors.length == 1) {
        extraStyle = 'background:${colors.first}40;border-color:${colors.first}99;';
      } else if (colors.length > 1) {
        final stops = <String>[];
        for (var i = 0; i < colors.length; i++) {
          final from = (i / colors.length * 100).toStringAsFixed(1);
          final to = ((i + 1) / colors.length * 100).toStringAsFixed(1);
          stops.add('${colors[i]}59 $from%,${colors[i]}59 $to%');
        }
        extraStyle =
            'background:linear-gradient(90deg,${stops.join(',')});border-color:${colors.first}99;';
      }
    }
    return '''<div class="opa-avail-bar ${isOff ? 'is-off' : ''} ${active ? '' : 'is-inactive'}"
      style="top:${top}px;height:${height}px;$extraStyle" data-block="${(b['id'] as num).toInt()}"
      title="${OpaDom.esc(label)}${active ? '' : ' (inactive)'}">
      <span class="opa-avail-bar-label">${OpaDom.esc(label)}</span>
    </div>''';
  }

  /// Ordered, de-duplicated treatment colours for a block's service_ids.
  List<String> _blockColors(Map<String, dynamic> b) {
    final raw = b['service_ids'];
    if (raw is! List) return const [];
    final colors = <String>[];
    for (final id in raw) {
      final s = _serviceById((id as num).toInt());
      final c = _safeColor('${s?['color'] ?? ''}');
      if (c != null && !colors.contains(c)) colors.add(c);
    }
    return colors;
  }

  /// Only #rgb/#rrggbb values are allowed through to inline styles.
  String? _safeColor(String raw) {
    final c = raw.trim();
    if (RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(c)) return c;
    if (RegExp(r'^#[0-9a-fA-F]{3}$').hasMatch(c)) {
      return '#${c[1]}${c[1]}${c[2]}${c[2]}${c[3]}${c[3]}';
    }
    return null;
  }

  String _legendHtml() {
    final buf = StringBuffer('''<div class="opa-avail-legend">
      <span><i class="opa-avail-swatch is-open"></i>Bookable</span>
      <span><i class="opa-avail-swatch is-off"></i>Blocked</span>''');
    for (final s in _services) {
      final color = _safeColor('${s['color'] ?? ''}');
      if (color == null) continue;
      buf.write('<span title="${OpaDom.esc('${s['name']}')}">'
          '<i class="opa-avail-swatch" style="background:$color"></i>'
          '${OpaDom.esc('${s['name']}')}</span>');
    }
    buf.write('<span class="opa-avail-hint">Click the grid or a day name to lay a block · click a block to edit</span></div>');
    return buf.toString();
  }

  /// Every block on file — reachable even when its weekday/date isn't in
  /// the visible week.
  String _blocksListHtml() {
    if (_blocks.isEmpty) {
      return '<details class="opa-card opa-avail-details"><summary>All scheduled blocks</summary>'
          '<p class="opa-hint">No blocks yet — click the grid above to lay your first one.</p></details>';
    }
    final sorted = [..._blocks]..sort((a, b) {
        final wa = a['weekday'];
        final wb = b['weekday'];
        if ((wa == null) != (wb == null)) return wa == null ? 1 : -1;
        return ('${a['when_label']}${a['start_min']}'.compareTo('${b['when_label']}${b['start_min']}'));
      });
    final buf = StringBuffer(
        '<details class="opa-card opa-avail-details"><summary>All scheduled blocks (${sorted.length})</summary>');
    for (final b in sorted) {
      final isOff = '${b['kind']}' == 'off';
      final active = b['active'] == true || b['active'] == 1;
      buf.write('''<div class="opa-avail-row ${active ? '' : 'is-inactive'}">
        <span class="opa-avail-row-when">${OpaDom.esc('${b['when_label']}')}</span>
        <span class="opa-avail-row-time">${OpaDom.esc('${b['time_label']}')}</span>
        <span class="opa-avail-row-kind ${isOff ? 'is-off' : ''}">${isOff ? 'Blocked' : 'Bookable'}</span>
        <span class="opa-avail-row-skills">${OpaDom.esc('${b['skills_label']}')}</span>
        <button type="button" class="opa-icon-btn" data-av-edit="${(b['id'] as num).toInt()}" title="Edit block">✎</button>
        <button type="button" class="opa-icon-btn opa-avail-del" data-av-del="${(b['id'] as num).toInt()}" title="Delete block">🗑</button>
      </div>''');
    }
    buf.write('</details>');
    return buf.toString();
  }

  String _servicesHtml() {
    final buf = StringBuffer(
        '<details class="opa-card opa-avail-details" open><summary>Treatments &amp; slot times (${_services.length})</summary>');
    buf.write('<p class="opa-hint">A treatment\'s slot = treatment time + room reset + notes time. Blocks can only group treatments with the same slot length.</p>');
    if (_services.isEmpty) {
      buf.write(OpaWidgets.emptyState('No treatments yet.'));
    } else {
      for (final s in _services) {
        final active = s['active'] == true || s['active'] == 1 || s['active'] == null;
        final dur = ((s['duration_min'] as num?) ?? 60).toInt();
        final reset = ((s['reset_min'] as num?) ?? 0).toInt();
        final notes = ((s['notes_min'] as num?) ?? 0).toInt();
        final slot = ((s['slot_min'] as num?) ?? (dur + reset + notes)).toInt();
        final price = s['price_cents'] != null
            ? '\$${(((s['price_cents'] as num) / 100)).toStringAsFixed(0)}'
            : '';
        final color = _safeColor('${s['color'] ?? ''}');
        final swatch = color == null
            ? ''
            : '<i class="opa-avail-swatch" style="background:$color" title="Slot colour"></i>';
        buf.write('''<div class="opa-avail-row ${active ? '' : 'is-inactive'}">
          $swatch<span class="opa-avail-row-name">${OpaDom.esc('${s['name']}')}${price.isEmpty ? '' : ' · $price'}</span>
          <span class="opa-avail-row-skills">${dur}m${reset > 0 ? ' + ${reset}m reset' : ''}${notes > 0 ? ' + ${notes}m notes' : ''} = ${slot}m slot</span>
          <button type="button" class="opa-icon-btn" data-av-svc-edit="${(s['id'] as num).toInt()}" title="Edit treatment">✎</button>
        </div>''');
      }
    }
    buf.write('''<div class="opa-form-actions">
      <button type="button" class="opa-btn opa-btn-primary opa-btn-sm" id="av-svc-new">+ Add treatment</button>
    </div></details>''');
    return buf.toString();
  }

  // ------------------------------------------------------------------
  // Mount
  // ------------------------------------------------------------------

  @override
  void mount() {
    // Provider switch
    web.document.getElementById('av-provider')?.addEventListener(
        'change', ((web.Event e) {
      final el = e.target;
      final v = el is web.Element ? el.getAttribute('value') : null;
      _providerId = int.tryParse(v ?? '');
      unawaited(load().then((_) => rerender()));
    }).toJS);

    // Week navigation
    void shift(int n) {
      _weekOffset += n;
      unawaited(_refresh(gridOnly: true));
    }

    web.document.getElementById('av-prev')
        ?.addEventListener('click', ((web.MouseEvent _) => shift(-1)).toJS);
    web.document.getElementById('av-next')
        ?.addEventListener('click', ((web.MouseEvent _) => shift(1)).toJS);
    web.document.getElementById('av-today')?.addEventListener(
        'click', ((web.MouseEvent _) {
      _weekOffset = 0;
      unawaited(_refresh(gridOnly: true));
    }).toJS);

    // Refresh
    final refreshBtns = root.querySelectorAll('[data-action="refresh"]');
    for (var i = 0; i < refreshBtns.length; i++) {
      (refreshBtns.item(i) as web.Element?)?.addEventListener(
          'click', ((web.MouseEvent _) {
        unawaited(_refresh());
      }).toJS);
    }

    // Grid: click a cell → new block popover; click a bar → edit;
    // click a day name → new block at the day's default start.
    final dayHeads = root.querySelectorAll('.opa-avail-dayhead');
    for (var di = 0; di < dayHeads.length; di++) {
      final head = dayHeads.item(di) as web.Element?;
      if (head == null) continue;
      head.addEventListener('click', ((web.MouseEvent _) {
        final day = head.closest('.opa-avail-day');
        final col = day?.querySelector('.opa-avail-col');
        if (col == null) return;
        _openBlockModal(null,
            date: col.getAttribute('data-date') ?? '',
            dow: int.tryParse(col.getAttribute('data-dow') ?? '') ?? 0,
            startMin: 540);
      }).toJS);
    }
    final cols = root.querySelectorAll('.opa-avail-col');
    for (var ci = 0; ci < cols.length; ci++) {
      final col = cols.item(ci) as web.Element?;
      if (col == null) continue;
      col.addEventListener('click', ((web.MouseEvent e) {
        final target = e.target;
        if (target is! web.Element) return;
        final bar = target.closest('.opa-avail-bar');
        final cell = target.closest('.opa-avail-cell');
        if (bar == null && cell == null) return;
        final date = col.getAttribute('data-date') ?? '';
        final dow = int.tryParse(col.getAttribute('data-dow') ?? '') ?? 0;
        if (bar != null) {
          final id = int.tryParse(bar.getAttribute('data-block') ?? '');
          if (id != null) _openBlockModal(id, date: date, dow: dow);
          return;
        }
        final min = int.tryParse(cell!.getAttribute('data-min') ?? '') ?? 0;
        _openBlockModal(null, date: date, dow: dow, startMin: min);
      }).toJS);
    }

    // All-blocks list: edit / delete.
    final editBtns = root.querySelectorAll('[data-av-edit]');
    for (var i = 0; i < editBtns.length; i++) {
      final el = editBtns.item(i) as web.Element?;
      if (el == null) continue;
      el.addEventListener('click', ((web.MouseEvent e) {
        e.stopPropagation();
        final id = int.tryParse(el.getAttribute('data-av-edit') ?? '');
        if (id != null) _openBlockModal(id);
      }).toJS);
    }
    final delBtns = root.querySelectorAll('[data-av-del]');
    for (var i = 0; i < delBtns.length; i++) {
      final el = delBtns.item(i) as web.Element?;
      if (el == null) continue;
      el.addEventListener('click', ((web.MouseEvent e) {
        e.stopPropagation();
        final id = int.tryParse(el.getAttribute('data-av-del') ?? '');
        if (id != null) _deleteBlock(id);
      }).toJS);
    }

    // Treatments: edit / add.
    final svcBtns = root.querySelectorAll('[data-av-svc-edit]');
    for (var i = 0; i < svcBtns.length; i++) {
      final el = svcBtns.item(i) as web.Element?;
      if (el == null) continue;
      el.addEventListener('click', ((web.MouseEvent e) {
        e.stopPropagation();
        final id = int.tryParse(el.getAttribute('data-av-svc-edit') ?? '');
        if (id != null) _openServiceModal(id);
      }).toJS);
    }
    web.document.getElementById('av-svc-new')?.addEventListener(
        'click', ((web.MouseEvent _) => _openServiceModal(null)).toJS);
  }

  // ------------------------------------------------------------------
  // Block editor modal
  // ------------------------------------------------------------------

  Map<String, dynamic>? _blockById(int id) {
    for (final b in _blocks) {
      if (((b['id'] as num?) ?? -1).toInt() == id) return b;
    }
    return null;
  }

  Map<String, dynamic>? _serviceById(int id) {
    for (final s in _services) {
      if (((s['id'] as num?) ?? -1).toInt() == id) return s;
    }
    return null;
  }

  int _slotOf(Map<String, dynamic> s) =>
      ((s['slot_min'] as num?)?.toInt() ??
          (((s['duration_min'] as num?) ?? 60).toInt() +
              ((s['reset_min'] as num?) ?? 0).toInt() +
              ((s['notes_min'] as num?) ?? 0).toInt()));

  String _hhmm(int mins) {
    final h = (mins ~/ 60) % 24;
    final m = mins % 60;
    final ampm = h < 12 ? 'AM' : 'PM';
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12:${m.toString().padLeft(2, '0')} $ampm';
  }

  String _timeInput(int mins) {
    final h = (mins ~/ 60) % 24;
    final m = mins % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  int _minsFromTimeInput(String v) {
    final parts = v.split(':');
    if (parts.length < 2) return 0;
    return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
  }

  /// Jane-style block editor. [blockId] null → create at [startMin] on
  /// [date]/[dow].
  void _openBlockModal(int? blockId,
      {String date = '', int dow = 0, int startMin = 540}) {
    final block = blockId != null ? _blockById(blockId) : null;
    final isEdit = block != null;
    final kind = '${block?['kind'] ?? 'open'}';
    final bStart = ((block?['start_min'] as num?) ?? startMin).toInt();
    final bEnd = ((block?['end_min'] as num?) ?? (bStart + 60)).toInt();
    final bLen = (bEnd - bStart).clamp(5, 480);
    // Editing: prefer the block's own weekday/date for the repeat toggle.
    final bWeekly = block != null &&
        block['weekday'] != null &&
        '${block['weekday']}'.isNotEmpty;
    final effDow = isEdit
        ? ((block['weekday'] as num?)?.toInt() ?? dow) % 7
        : dow;
    var effDate = isEdit ? '${block['date'] ?? date}' : date;
    if (effDate.isEmpty && _days.isNotEmpty) {
      // Editing from the blocks list — fall back to a visible date so
      // switching a weekly block to one-off still has a target day.
      effDate = '${_days.first['date']}';
    }
    final dayName = _dowNames[effDow % 7];

    final activeServices =
        _services.where((s) => s['active'] != 0 && s['active'] != false).toList();
    final existingIds = <int>{};
    final rawIds = block?['service_ids'];
    if (rawIds is List) {
      existingIds.addAll(rawIds.map((e) => (e as num).toInt()));
    }
    // Legacy single-service blocks carry service_id instead of the JSON list.
    final legacyId = block?['service_id'];
    if (legacyId != null) {
      existingIds.add((legacyId as num).toInt());
    }
    final unrestricted = isEdit && rawIds is! List && legacyId == null;

    final buf = StringBuffer('''
      <div class="opa-avail-form" data-avail-form>
        <div class="opa-avail-kind-row">
          <label class="opa-avail-kind ${kind == 'open' ? 'is-active' : ''}">
            <input type="radio" name="av-kind" value="open" ${kind == 'open' ? 'checked' : ''}> Bookable
          </label>
          <label class="opa-avail-kind ${kind == 'off' ? 'is-active' : ''}">
            <input type="radio" name="av-kind" value="off" ${kind == 'off' ? 'checked' : ''}> Blocked
          </label>
        </div>
        <div class="opa-avail-scope" ${kind == 'off' ? 'style="display:none"' : ''}>
          <label class="opa-field opa-field--inline">
            <input type="radio" name="av-scope" value="some" ${!unrestricted ? 'checked' : ''}>
            <span>Specific treatments</span>
          </label>
          <label class="opa-field opa-field--inline">
            <input type="radio" name="av-scope" value="all" ${unrestricted ? 'checked' : ''}>
            <span>All treatments (any length)</span>
          </label>
          <div class="opa-avail-svclist" ${unrestricted ? 'style="display:none"' : ''}>''');

    for (final s in activeServices) {
      final id = (s['id'] as num).toInt();
      final dur = ((s['duration_min'] as num?) ?? 60).toInt();
      final reset = ((s['reset_min'] as num?) ?? 0).toInt();
      final notes = ((s['notes_min'] as num?) ?? 0).toInt();
      final slot = _slotOf(s);
      final parts = ['$dur' + 'm'];
      if (reset > 0) parts.add('${reset}m reset');
      if (notes > 0) parts.add('${notes}m notes');
      final meta = parts.join(' + ') + ' = ${slot}m';
      final svcColor = _safeColor('${s['color'] ?? ''}');
      final dot = svcColor == null
          ? ''
          : '<i class="opa-avail-swatch" style="background:$svcColor"></i>';
      buf.write('''<label class="opa-avail-svc">
        <input type="checkbox" class="av-svc" value="$id" data-slot="$slot" ${existingIds.contains(id) ? 'checked' : ''}>
        $dot<span class="opa-avail-svc-name">${OpaDom.esc('${s['name']}')}</span>
        <span class="opa-avail-svc-meta">$meta</span>
      </label>''');
    }
    if (activeServices.isEmpty) {
      buf.write('<p class="opa-hint">No active treatments — add one below.</p>');
    }
    buf.write('''</div>
          <p class="opa-avail-svc-hint" id="av-svc-hint"></p>
        </div>
        <div class="opa-avail-times">
          <label class="opa-field"><span class="opa-field-label">Starts</span>
            <input type="time" class="opa-input" name="av-start" value="${_timeInput(bStart)}">
          </label>
          <label class="opa-field"><span class="opa-field-label">Length (min)</span>
            <input type="number" class="opa-input" name="av-len" min="5" max="480" value="$bLen">
          </label>
          <label class="opa-field"><span class="opa-field-label">Ends</span>
            <input type="text" class="opa-input" id="av-end" value="${_hhmm(bEnd)}" readonly>
          </label>
        </div>
        ${isEdit && bLen > 90 ? '<p class="opa-hint">This block covers a long span. To fit more blocks inside it, shorten the length or move the start — the time it gives up becomes clickable on the grid.</p>' : ''}
        <label class="opa-field opa-field--inline">
          <input type="checkbox" name="av-repeat" ${isEdit ? (bWeekly ? 'checked' : '') : 'checked'}>
          <span>Repeats weekly on $dayName</span>
        </label>
        ${isEdit ? OpaFields.checkbox('av-active', 'Active', checked: block['active'] == true || block['active'] == 1) : ''}
        <p class="opa-avail-form-err" id="av-form-err"></p>
        <div class="opa-form-actions">
          ${isEdit ? '<button type="button" class="opa-btn opa-btn-danger opa-btn-sm" id="av-del">Delete</button>' : ''}
          <button type="button" class="opa-btn opa-btn-primary" id="av-save">${isEdit ? 'Save changes' : 'Lay block'}</button>
        </div>
      </div>''');

    final host = OpaModal.show(
      title: isEdit ? 'Edit block' : 'New block — $dayName',
      contentHtml: buf.toString(),
      size: 'medium',
      onReady: (h) => _wireBlockForm(h, blockId, date: effDate, dow: effDow),
    );
    OpaModal.wire(host);
  }

  void _wireBlockForm(web.Element host, int? blockId,
      {required String date, required int dow}) {
    final errEl = host.querySelector('#av-form-err');
    final hintEl = host.querySelector('#av-svc-hint');
    final lenEl = host.querySelector('input[name="av-len"]');
    final startEl = host.querySelector('input[name="av-start"]');
    final endEl = host.querySelector('#av-end');

    void showErr(String m) {
      if (errEl != null) errEl.textContent = m;
    }

    void syncEnd() {
      final sv = startEl is web.HTMLInputElement ? startEl.value : '';
      final lv = lenEl is web.HTMLInputElement ? lenEl.value : '60';
      final sm = _minsFromTimeInput(sv);
      final ln = int.tryParse(lv) ?? 60;
      if (endEl != null) endEl.textContent = _hhmm(sm + ln);
    }

    /// Auto-length from the checked treatments' common slot; enforces the
    /// equal-slot-length rule by unchecking mismatches with a hint.
    void syncLength({bool fromServices = true}) {
      if (lenEl is! web.HTMLInputElement) return;
      final scopeEl = host.querySelector('input[name="av-scope"]:checked');
      final scope = scopeEl?.getAttribute('value') ?? 'some';
      final kindEl = host.querySelector('input[name="av-kind"]:checked');
      final kind = kindEl?.getAttribute('value') ?? 'open';
      if (kind == 'off' || scope == 'all') {
        if (hintEl != null) hintEl.textContent = '';
        syncEnd();
        return;
      }
      final checked = host.querySelectorAll('.av-svc:checked');
      if (checked.length == 0) {
        if (hintEl != null) {
          hintEl.textContent =
              'Pick at least one treatment, or switch to “All treatments”.';
        }
        syncEnd();
        return;
      }
      // Enforce equal slot lengths: keep the first checked service's
      // slot as canonical and uncheck the rest with an explanation.
      int? canonical;
      var mismatched = false;
      for (var i = 0; i < checked.length; i++) {
        final c = checked.item(i);
        if (c is! web.Element) continue;
        final slot = int.tryParse(c.getAttribute('data-slot') ?? '') ?? 60;
        if (canonical == null) {
          canonical = slot;
        } else if (slot != canonical) {
          mismatched = true;
          // Uncheck directly — a synthetic .click() would fire 'change'
          // and re-enter syncLength recursively.
          (c as web.HTMLInputElement).checked = false;
        }
      }
      if (mismatched && hintEl != null) {
        hintEl.textContent =
            'One block = one slot length (${canonical}m). Treatments with a different total were unchecked.';
      } else if (hintEl != null) {
        hintEl.textContent = '';
      }
      if (canonical != null && fromServices) {
        lenEl.value = '$canonical';
      }
      syncEnd();
    }

    void syncVisibility() {
      final kindEl = host.querySelector('input[name="av-kind"]:checked');
      final kind = kindEl?.getAttribute('value') ?? 'open';
      final scopeWrap = host.querySelector('.opa-avail-scope');
      if (scopeWrap != null) {
        (scopeWrap as web.HTMLElement).style.display =
            kind == 'off' ? 'none' : '';
      }
      final scopeEl = host.querySelector('input[name="av-scope"]:checked');
      final scope = scopeEl?.getAttribute('value') ?? 'some';
      final list = host.querySelector('.opa-avail-svclist');
      if (list != null) {
        (list as web.HTMLElement).style.display =
            scope == 'all' ? 'none' : '';
      }
      // Kind radio active styling: mark the label containing the
      // checked radio.
      final labels = host.querySelectorAll('.opa-avail-kind');
      for (var i = 0; i < labels.length; i++) {
        final lbl = labels.item(i);
        if (lbl is! web.Element) continue;
        final checked = lbl.querySelector('input[name="av-kind"]:checked') != null;
        lbl.classList.toggle('is-active', checked);
      }
    }

    host.addEventListener('change', ((web.Event e) {
      final t = e.target;
      if (t is! web.Element) return;
      final name = t.getAttribute('name') ?? '';
      if (name == 'av-kind' || name == 'av-scope') {
        syncVisibility();
        syncLength();
      } else if (name == 'av-start' || name == 'av-len') {
        syncEnd();
      } else if (t.classList.contains('av-svc')) {
        syncLength();
      }
    }).toJS);

    // Length input is user-editable; only auto-fill from services on
    // selection changes (handled above), not on every keystroke.
    syncVisibility();
    syncLength(fromServices: false);

    // Save
    host.querySelector('#av-save')?.addEventListener(
        'click', ((web.MouseEvent _) {
      final kind = host
              .querySelector('input[name="av-kind"]:checked')
              ?.getAttribute('value') ??
          'open';
      final scope = host
              .querySelector('input[name="av-scope"]:checked')
              ?.getAttribute('value') ??
          'some';
      final sv = (startEl is web.HTMLInputElement ? startEl.value : '') ;
      final lv = (lenEl is web.HTMLInputElement ? lenEl.value : '60');
      final start = _minsFromTimeInput(sv);
      final len = int.tryParse(lv) ?? 0;
      if (len < 5 || len > 480) {
        showErr('Length must be 5–480 minutes.');
        return;
      }
      if (start < _dayStartMin) {
        showErr('Blocks can\'t start before ${_hhmm(_dayStartMin)}.');
        return;
      }
      if (start + len > _dayEndMin) {
        showErr('Block runs past ${_hhmm(_dayEndMin)} — shorten it or move it earlier.');
        return;
      }
      final repeat =
          host.querySelector('input[name="av-repeat"]:checked') != null;

      final body = <String, dynamic>{
        'provider_id': _providerId,
        'kind': kind,
        'start_min': start,
        'end_min': start + len,
        'service_ids': <int>[],
      };
      if (kind == 'open' && scope == 'some') {
        final ids = <int>[];
        final svcChecked = host.querySelectorAll('.av-svc:checked');
        for (var i = 0; i < svcChecked.length; i++) {
          final el = svcChecked.item(i) as web.Element?;
        final id = int.tryParse(el?.getAttribute('value') ?? '');
          if (id != null) ids.add(id);
        }
        if (ids.isEmpty) {
          showErr('Pick at least one treatment, or choose “All treatments”.');
          return;
        }
        body['service_ids'] = ids;
      }
      if (repeat) {
        body['weekday'] = dow;
      } else {
        body['date'] = date;
      }
      if (blockId != null) {
        body['active'] =
            host.querySelector('input[name="av-active"]:checked') != null
                ? 1
                : 0;
      }

      unawaited(() async {
        try {
          if (blockId == null) {
            await api.postJson('/booking/admin/blocks', body: body);
            _msg = 'Block laid.';
          } else {
            await api.putJson('/booking/admin/blocks/$blockId', body: body);
            _msg = 'Block updated.';
          }
          OpaModal.close();
          await _refresh();
        } catch (e) {
          showErr('Save failed: $e');
          TrellisLogger.warn('Availability block save failed: $e');
        }
      }());
    }).toJS);

    // Delete
    host.querySelector('#av-del')?.addEventListener(
        'click', ((web.MouseEvent _) {
      final id = blockId;
      if (id == null) return;
      if (!web.window.confirm('Delete this block?')) return;
      unawaited(() async {
        try {
          await api.delete('/booking/admin/blocks/$id');
          OpaModal.close();
          _msg = 'Block deleted.';
          await _refresh();
        } catch (e) {
          showErr('Delete failed: $e');
        }
      }());
    }).toJS);
  }

  // ------------------------------------------------------------------
  // Treatment (service) editor modal
  // ------------------------------------------------------------------

  void _openServiceModal(int? serviceId) {
    final s = serviceId != null ? _serviceById(serviceId) : null;
    final isEdit = s != null;
    final dur = ((s?['duration_min'] as num?) ?? 60).toInt();
    final reset = ((s?['reset_min'] as num?) ?? 0).toInt();
    final notes = ((s?['notes_min'] as num?) ?? 0).toInt();
    final price = s?['price_cents'] != null
        ? ((s!['price_cents'] as num) / 100).toStringAsFixed(0)
        : '';
    final active = s == null || s['active'] == true || s['active'] == 1;
    final svcColor = _safeColor('${s?['color'] ?? ''}');
    final colorValue = (svcColor ?? '#7d8a96').toUpperCase();
    const presets = [
      '#8B7CF6', '#5BA8D9', '#5BB98B', '#D9C05B',
      '#D97A5B', '#D95B8B', '#9B5BD9', '#5BC8D9',
    ];
    final presetBtns = presets
        .map((c) => '<button type="button" class="opa-avail-swatch-btn" '
            'data-color="$c" style="background:$c" title="$c"></button>')
        .join('');

    final host = OpaModal.show(
      title: isEdit ? 'Edit treatment' : 'Add treatment',
      contentHtml: '''
        <div class="opa-avail-form">
          ${OpaFields.text('sv-name', 'Name', value: '${OpaDom.esc('${s?['name'] ?? ''}')}')}
          ${OpaFields.textarea('sv-desc', 'Description', value: '${OpaDom.esc('${s?['description'] ?? ''}')}')}
          <div class="opa-avail-times">
            <label class="opa-field"><span class="opa-field-label">Treatment (min)</span>
              <input type="number" class="opa-input" name="sv-dur" min="5" max="480" value="$dur"></label>
            <label class="opa-field"><span class="opa-field-label">Room reset (min)</span>
              <input type="number" class="opa-input" name="sv-reset" min="0" max="240" value="$reset"></label>
            <label class="opa-field"><span class="opa-field-label">Notes time (min)</span>
              <input type="number" class="opa-input" name="sv-notes" min="0" max="240" value="$notes"></label>
          </div>
          <div class="opa-avail-times">
            <label class="opa-field"><span class="opa-field-label">Price (\$, optional)</span>
              <input type="number" class="opa-input" name="sv-price" min="0" step="0.01" value="$price"></label>
            <div class="opa-field"><span class="opa-field-label">Slot colour</span>
              <div class="opa-avail-colorrow">
                <input type="color" class="opa-color-input" id="sv-color" name="sv-color" value="$colorValue">
                $presetBtns
                <label class="opa-field--inline opa-avail-nocolor">
                  <input type="checkbox" id="sv-nocolor" ${svcColor == null ? 'checked' : ''}> None
                </label>
              </div>
              <span class="opa-hint">Colours the treatment's blocks on the availability grid.</span>
            </div>
          </div>
          ${OpaFields.checkbox('sv-active', 'Active (bookable)', checked: active)}
          <p class="opa-avail-form-err" id="sv-err"></p>
          <div class="opa-form-actions">
            <button type="button" class="opa-btn opa-btn-primary" id="sv-save">${isEdit ? 'Save' : 'Add'}</button>
          </div>
        </div>''',
      onReady: (h) => _wireServiceForm(h, serviceId),
    );
    OpaModal.wire(host);
  }

  void _wireServiceForm(web.Element host, int? serviceId) {
    final colorInput = host.querySelector('#sv-color') as web.HTMLInputElement?;
    final noColorBox =
        host.querySelector('#sv-nocolor') as web.HTMLInputElement?;
    void syncColorEnabled() {
      colorInput?.disabled = noColorBox?.checked ?? false;
    }
    noColorBox?.addEventListener(
        'change', ((web.Event _) => syncColorEnabled()).toJS);
    syncColorEnabled();
    final presets = host.querySelectorAll('.opa-avail-swatch-btn');
    for (var i = 0; i < presets.length; i++) {
      final btn = presets.item(i);
      final c = btn is web.Element ? btn.getAttribute('data-color') : null;
      if (c == null) continue;
      btn?.addEventListener('click', ((web.MouseEvent _) {
        if (colorInput != null) colorInput.value = c;
        if (noColorBox != null) {
          noColorBox.checked = false;
          syncColorEnabled();
        }
      }).toJS);
    }

    host.querySelector('#sv-save')?.addEventListener(
        'click', ((web.MouseEvent _) {
      final errEl = host.querySelector('#sv-err');
      void showErr(String m) {
        if (errEl != null) errEl.textContent = m;
      }

      final fields = OpaDom.readForm(host);
      String field(String name) => fields[name] ?? '';

      final name = field('sv-name');
      if (name.isEmpty) {
        showErr('Name is required.');
        return;
      }
      final priceRaw = field('sv-price');
      final noColor = host.querySelector('#sv-nocolor:checked') != null;
      final body = <String, dynamic>{
        'provider_id': _providerId,
        'name': name,
        'description': field('sv-desc'),
        'duration_min': int.tryParse(field('sv-dur')) ?? 60,
        'reset_min': int.tryParse(field('sv-reset')) ?? 0,
        'notes_min': int.tryParse(field('sv-notes')) ?? 0,
        'color': noColor ? '' : field('sv-color'),
        'active': host.querySelector('input[name="sv-active"]:checked') != null
            ? 1
            : 0,
      };
      if (priceRaw.isNotEmpty) {
        body['price_cents'] =
            ((double.tryParse(priceRaw) ?? 0) * 100).round();
      }

      unawaited(() async {
        try {
          if (serviceId == null) {
            await api.postJson('/booking/admin/services', body: body);
            _msg = 'Treatment added.';
          } else {
            await api.putJson('/booking/admin/services/$serviceId',
                body: body);
            _msg = 'Treatment updated.';
          }
          OpaModal.close();
          await _refresh();
        } catch (e) {
          showErr('Save failed: $e');
          TrellisLogger.warn('Availability service save failed: $e');
        }
      }());
    }).toJS);
  }

  Future<void> _deleteBlock(int id) async {
    if (!web.window.confirm('Delete this block?')) return;
    try {
      await api.delete('/booking/admin/blocks/$id');
      _msg = 'Block deleted.';
      await _refresh();
    } catch (e) {
      _err = 'Delete failed: $e';
      rerender();
    }
  }
}
