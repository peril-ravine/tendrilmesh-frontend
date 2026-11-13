import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: provider availability — weekly default hours plus
/// per-date overrides (extra slots, blocked time, vacations) with
/// per-slot service restriction. Backed by /api/booking/admin/blocks.
HTMLDivElement initializeAvailabilityEditorRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '800px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';

  final service = AvailabilityEditorService();
  service.refresh();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card availability-editor-card $styleClassName';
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
    ..textContent = 'Availability';
  header.appendChild(title);

  final refreshBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '↻';
  refreshBtn.addEventListener('click', ((Event e) { service.refresh(); }).toJS);
  header.appendChild(refreshBtn);
  card.appendChild(header);

  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'availability-editor-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '0 12px 12px';
  card.appendChild(body);

  // UI state surviving re-renders (service.refresh → render).
  var calCursor = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? selectedDate;
  var showWeeklyForm = false;

  // Assigned after all section builders are declared — the builders
  // call back into it for nav/toggle re-renders.
  late void Function() render;

  String iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  int toMin(String v) {
    final parts = v.split(':');
    return (int.parse(parts[0]) * 60) + int.parse(parts[1]);
  }

  HTMLSelectElement serviceSelect(String anyLabel) {
    final sel = document.createElement('select') as HTMLSelectElement
      ..className = 'trellis-input';
    final any = document.createElement('option') as HTMLOptionElement
      ..value = ''
      ..text = anyLabel;
    sel.appendChild(any);
    for (final s in service.services) {
      final o = document.createElement('option') as HTMLOptionElement
        ..value = '${s['id']}'
        ..text = '${s['name'] ?? 'Service'}';
      sel.appendChild(o);
    }
    return sel;
  }

  /// Compact labelled field row used by both add-forms.
  HTMLDivElement fieldRow(String label, HTMLElement input) {
    final row = document.createElement('div') as HTMLDivElement;
    row.style.display = 'flex';
    row.style.alignItems = 'center';
    row.style.gap = '6px';
    row.style.marginBottom = '6px';
    final l = document.createElement('span') as HTMLSpanElement
      ..textContent = label
      ..style.cssText = 'font-size:0.78rem;min-width:52px;opacity:0.75;';
    row.appendChild(l);
    input.style.flex = '1';
    row.appendChild(input);
    return row;
  }

  // --- Weekly default hours ---
  void _weeklySection(HTMLElement parent) {
    final sec = _sectionTitle('Weekly hours');
    parent.appendChild(sec);

    final weekly = service.blocks
        .where((b) => b['weekday'] != null)
        .toList()
      ..sort((a, b) {
        final d = ((a['weekday'] as num).toInt() - (b['weekday'] as num).toInt());
        return d != 0
            ? d
            : ((a['start_min'] as num).toInt() - (b['start_min'] as num).toInt());
      });
    if (weekly.isEmpty) {
      parent.appendChild(_note('No weekly hours set — clients see no open slots.'));
    } else {
      for (final b in weekly) {
        parent.appendChild(_blockRow(b, service));
      }
    }

    final toggle = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = showWeeklyForm ? '− Hide form' : '+ Add weekly hours';
    toggle.style.margin = '6px 0';
    toggle.addEventListener('click', ((Event e) {
      showWeeklyForm = !showWeeklyForm;
      render();
    }).toJS);
    parent.appendChild(toggle);

    if (!showWeeklyForm) return;

    final form = document.createElement('div') as HTMLDivElement;
    form.style.cssText =
        'border:1px solid rgba(128,128,128,0.2);border-radius:8px;'
        'padding:10px;margin-bottom:10px;background:rgba(128,128,128,0.05);';

    final kindSel = document.createElement('select') as HTMLSelectElement
      ..className = 'trellis-input';
    for (final k in const ['open', 'off']) {
      final o = document.createElement('option') as HTMLOptionElement
        ..value = k
        ..text = k == 'open' ? 'Open (bookable)' : 'Off (blocked)';
      kindSel.appendChild(o);
    }

    const dayNames = [
      'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'
    ];
    final daySel = document.createElement('select') as HTMLSelectElement
      ..className = 'trellis-input';
    for (var i = 0; i < 7; i++) {
      final o = document.createElement('option') as HTMLOptionElement
        ..value = '$i'
        ..text = dayNames[i];
      daySel.appendChild(o);
    }
    daySel.value = '${DateTime.now().weekday % 7}';

    final timeRow = document.createElement('div') as HTMLDivElement;
    timeRow.style.display = 'flex';
    timeRow.style.gap = '6px';
    final startIn = document.createElement('input') as HTMLInputElement
      ..type = 'time'
      ..className = 'trellis-input'
      ..value = '09:00';
    final endIn = document.createElement('input') as HTMLInputElement
      ..type = 'time'
      ..className = 'trellis-input'
      ..value = '17:00';
    startIn.style.flex = '1';
    endIn.style.flex = '1';
    timeRow.appendChild(startIn);
    timeRow.appendChild(endIn);

    final svcSel = serviceSelect('All services / skills');

    final save = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = 'Save';
    save.style.marginTop = '4px';
    save.addEventListener('click', ((Event e) {
      final svc = svcSel.value.isEmpty ? null : int.tryParse(svcSel.value);
      unawaited(service
          .createBlock(
            kind: kindSel.value,
            scheduleType: 'weekly',
            weekday: int.parse(daySel.value),
            startMin: toMin(startIn.value),
            endMin: toMin(endIn.value),
            serviceId: svc,
          )
          .then((ok) {
        if (ok) {
          showWeeklyForm = false;
          service.refresh();
        }
      }));
    }).toJS);

    form.appendChild(fieldRow('Kind', kindSel));
    form.appendChild(fieldRow('Day', daySel));
    form.appendChild(fieldRow('Time', timeRow));
    form.appendChild(fieldRow('Skill', svcSel));
    form.appendChild(save);
    parent.appendChild(form);
  }

  // --- Month calendar for date overrides ---
  void _calendarSection(HTMLElement parent) {
    parent.appendChild(_sectionTitle('Date overrides'));

    final nav = document.createElement('div') as HTMLDivElement;
    nav.style.display = 'flex';
    nav.style.alignItems = 'center';
    nav.style.gap = '6px';
    nav.style.marginBottom = '4px';

    final prev = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = '‹';
    prev.addEventListener('click', ((Event e) {
      calCursor = DateTime(calCursor.year, calCursor.month - 1);
      render();
    }).toJS);
    nav.appendChild(prev);

    final today = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = 'Today';
    today.addEventListener('click', ((Event e) {
      final n = DateTime.now();
      calCursor = DateTime(n.year, n.month);
      selectedDate = DateTime(n.year, n.month, n.day);
      render();
    }).toJS);
    nav.appendChild(today);

    final next = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = '›';
    next.addEventListener('click', ((Event e) {
      calCursor = DateTime(calCursor.year, calCursor.month + 1);
      render();
    }).toJS);
    nav.appendChild(next);

    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    final label = document.createElement('span') as HTMLSpanElement
      ..textContent = '${months[calCursor.month - 1]} ${calCursor.year}'
      ..style.cssText = 'font-size:0.85rem;font-weight:600;margin-left:4px;';
    nav.appendChild(label);
    parent.appendChild(nav);

    const weekdays = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];
    final wrow = document.createElement('div') as HTMLDivElement;
    wrow.style.display = 'grid';
    wrow.style.gridTemplateColumns = 'repeat(7, 1fr)';
    wrow.style.gap = '3px';
    wrow.style.marginBottom = '3px';
    for (final wd in weekdays) {
      wrow.appendChild(document.createElement('div') as HTMLDivElement
        ..textContent = wd
        ..style.cssText = 'text-align:center;font-size:0.65rem;opacity:0.6;');
    }
    parent.appendChild(wrow);

    final grid = document.createElement('div') as HTMLDivElement;
    grid.style.display = 'grid';
    grid.style.gridTemplateColumns = 'repeat(7, 1fr)';
    grid.style.gap = '3px';

    final first = DateTime(calCursor.year, calCursor.month, 1);
    final daysInMonth = DateTime(calCursor.year, calCursor.month + 1, 0).day;
    final now = DateTime.now();
    final dateBlocks = service.blocks
        .where((b) => b['date'] != null)
        .map((b) => '${b['date']}')
        .toSet();

    for (var i = 0; i < first.weekday % 7; i++) {
      grid.appendChild(document.createElement('div') as HTMLDivElement);
    }
    for (var d = 1; d <= daysInMonth; d++) {
      final day = DateTime(calCursor.year, calCursor.month, d);
      final dayIso = iso(day);
      final hasBlocks = dateBlocks.contains(dayIso);
      final isToday = day.year == now.year &&
          day.month == now.month &&
          day.day == now.day;
      final isSel = selectedDate != null && iso(selectedDate!) == dayIso;

      final cell = document.createElement('button') as HTMLButtonElement;
      cell.style.cssText =
          'min-height:34px;border-radius:6px;border:1px solid rgba(128,128,128,0.25);'
          'background:${isSel ? 'rgba(90,140,90,0.35)' : isToday ? 'rgba(90,140,90,0.15)' : 'transparent'};'
          'cursor:pointer;display:flex;flex-direction:column;align-items:center;justify-content:center;'
          'padding:1px;font-size:0.75rem;color:inherit;position:relative;';
      cell.appendChild(document.createElement('span') as HTMLSpanElement
        ..textContent = '$d');
      if (hasBlocks) {
        final dot = document.createElement('span') as HTMLSpanElement
          ..style.cssText =
              'position:absolute;bottom:3px;width:5px;height:5px;border-radius:50%;'
              'background:var(--primary,#4a90d9);';
        cell.appendChild(dot);
      }
      cell.addEventListener('click', ((Event e) {
        selectedDate =
            selectedDate != null && iso(selectedDate!) == dayIso ? null : day;
        render();
      }).toJS);
      grid.appendChild(cell);
    }
    parent.appendChild(grid);
  }

  /// Inline add-override form pinned to the selected date. Rebuilt on
  /// each open so it always targets the current selection.
  void _showDateForm(String dayIso, String initialKind) {
    // Remove any existing form first.
    body.querySelector('.availability-date-form')?.remove();

    final form = document.createElement('div') as HTMLDivElement
      ..className = 'availability-date-form'
      ..style.cssText =
          'border:1px solid rgba(128,128,128,0.2);border-radius:8px;'
          'padding:10px;margin-bottom:10px;background:rgba(128,128,128,0.05);';

    final kindSel = document.createElement('select') as HTMLSelectElement
      ..className = 'trellis-input';
    for (final k in const ['open', 'off']) {
      final o = document.createElement('option') as HTMLOptionElement
        ..value = k
        ..text = k == 'open' ? 'Open (bookable)' : 'Off (blocked)';
      kindSel.appendChild(o);
    }
    kindSel.value = initialKind;

    final allDay = document.createElement('input') as HTMLInputElement
      ..type = 'checkbox'
      ..className = 'portal-checkbox';
    final allDayLabel = document.createElement('label') as HTMLLabelElement
      ..textContent = ' All day'
      ..style.cssText = 'font-size:0.8rem;';
    allDayLabel.insertBefore(allDay, allDayLabel.firstChild);

    final timeRow = document.createElement('div') as HTMLDivElement;
    timeRow.style.display = 'flex';
    timeRow.style.gap = '6px';
    final startIn = document.createElement('input') as HTMLInputElement
      ..type = 'time'
      ..className = 'trellis-input'
      ..value = '09:00';
    final endIn = document.createElement('input') as HTMLInputElement
      ..type = 'time'
      ..className = 'trellis-input'
      ..value = '17:00';
    startIn.style.flex = '1';
    endIn.style.flex = '1';
    timeRow.appendChild(startIn);
    timeRow.appendChild(endIn);

    final svcSel = serviceSelect('All services / skills');

    void syncKind() {
      final isOpen = kindSel.value == 'open';
      timeRow.style.display = allDay.checked ? 'none' : 'flex';
      allDayLabel.style.display = isOpen ? 'none' : 'inline';
      (svcSel.parentElement as HTMLElement?)?.style.display =
          isOpen ? 'flex' : 'none';
    }

    kindSel.addEventListener('change', ((Event e) { syncKind(); }).toJS);
    allDay.addEventListener('change', ((Event e) { syncKind(); }).toJS);
    syncKind();

    final save = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = 'Save override';
    save.style.marginTop = '4px';
    save.addEventListener('click', ((Event e) {
      final isOpen = kindSel.value == 'open';
      final svc =
          isOpen && svcSel.value.isNotEmpty ? int.tryParse(svcSel.value) : null;
      unawaited(service
          .createBlock(
            kind: kindSel.value,
            scheduleType: 'date',
            date: dayIso,
            startMin: !isOpen && allDay.checked ? 0 : toMin(startIn.value),
            endMin: !isOpen && allDay.checked ? 1440 : toMin(endIn.value),
            serviceId: svc,
          )
          .then((ok) {
        if (ok) service.refresh();
      }));
    }).toJS);

    final cancel = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = 'Cancel';
    cancel.style.marginTop = '4px';
    cancel.addEventListener('click', ((Event e) {
      form.remove();
    }).toJS);

    form.appendChild(fieldRow('Kind', kindSel));
    form.appendChild(fieldRow('Time', timeRow));
    final dayRow = document.createElement('div') as HTMLDivElement
      ..style.cssText = 'margin:2px 0 6px;font-size:0.8rem;opacity:0.8;'
          'display:flex;gap:6px;align-items:center;';
    dayRow.appendChild(allDayLabel);
    form.appendChild(dayRow);
    form.appendChild(fieldRow('Skill', svcSel));
    final btns = document.createElement('div') as HTMLDivElement
      ..style.cssText = 'display:flex;gap:6px;';
    btns.appendChild(save);
    btns.appendChild(cancel);
    form.appendChild(btns);

    // Insert right after the date-section title block — append to body end
    // keeps it visible since the date section is last.
    body.appendChild(form);
    form.scrollIntoView();
  }

  // --- Selected date's overrides ---
  // --- Selected date's overrides ---
  void _dateSection(HTMLElement parent) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    const dayNames = [
      'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'
    ];

    final sel = selectedDate;
    final title = document.createElement('div') as HTMLDivElement
      ..className = 'portal-subtitle'
      ..textContent = sel == null
          ? 'Select a day above to add or remove date overrides.'
          : '${dayNames[sel.weekday % 7]}, ${months[sel.month - 1]} ${sel.day}';
    title.style.marginTop = '12px';
    parent.appendChild(title);
    if (sel == null) return;

    final dayIso = iso(sel);
    final dayBlocks = service.blocks
        .where((b) => '${b['date']}' == dayIso)
        .toList()
      ..sort((a, b) =>
          (a['start_min'] as num).toInt() - (b['start_min'] as num).toInt());

    if (dayBlocks.isEmpty) {
      parent.appendChild(_note('No overrides — weekly hours apply.'));
    } else {
      for (final b in dayBlocks) {
        parent.appendChild(_blockRow(b, service));
      }
    }

    final btnRow = document.createElement('div') as HTMLDivElement;
    btnRow.style.display = 'flex';
    btnRow.style.gap = '6px';
    btnRow.style.margin = '6px 0';
    for (final spec in const [
      ('+ Add hours', 'open'),
      ('+ Block time', 'off'),
    ]) {
      final btn = document.createElement('button') as HTMLButtonElement
        ..className = 'trellis-btn trellis-btn-sm'
        ..textContent = spec.$1;
      btn.addEventListener('click', ((Event e) {
        _showDateForm(dayIso, spec.$2);
      }).toJS);
      btnRow.appendChild(btn);
    }
    final vac = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = 'Vacation (off all day)';
    vac.addEventListener('click', ((Event e) {
      unawaited(service
          .createBlock(
            kind: 'off',
            scheduleType: 'date',
            date: dayIso,
            startMin: 0,
            endMin: 1440,
          )
          .then((ok) {
        if (ok) service.refresh();
      }));
    }).toJS);
    btnRow.appendChild(vac);
    parent.appendChild(btnRow);
  }

  render = () {
    body.innerHTML = ''.toJS;
    if (service.loading && service.blocks.isEmpty) {
      body.appendChild(_note('Loading availability…'));
      return;
    }
    if (service.error.isNotEmpty) {
      body.appendChild(_note(service.error));
      return;
    }
    if (service.providers.isEmpty) {
      body.appendChild(_note(
          'No booking provider yet — finish setup to manage availability.'));
      return;
    }

    _weeklySection(body);
    _calendarSection(body);
    _dateSection(body);
  };

  service.addListener(render);
  render();

  autoRefreshWidget(card, 'availability-editor', const Duration(seconds: 60),
      service.refresh,
      livePrefixes: const {'/api/booking'});

  return card;
}

HTMLElement _sectionTitle(String text) {
  final el = document.createElement('div') as HTMLDivElement
    ..textContent = text
    ..style.cssText =
        'font-size:0.8rem;font-weight:700;letter-spacing:0.04em;'
        'text-transform:uppercase;opacity:0.65;margin:10px 0 6px;';
  return el;
}

HTMLElement _note(String text) {
  final p = document.createElement('p') as HTMLElement;
  p.style.padding = '8px 0';
  p.style.opacity = '0.7';
  p.style.fontSize = '0.85rem';
  p.textContent = text;
  return p;
}

String _hhmm(int min) => min >= 1440
    ? 'All day'
    : '${(min ~/ 60).toString().padLeft(2, '0')}:${(min % 60).toString().padLeft(2, '0')}';

const _dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

Map<String, String> _serviceNames(AvailabilityEditorService service) => {
      for (final s in service.services) '${s['id']}': '${s['name'] ?? 'Service'}',
    };

HTMLElement _blockRow(
    Map<String, dynamic> b, AvailabilityEditorService service) {
  final svcNames = _serviceNames(service);
  final row = document.createElement('div') as HTMLDivElement;
  row.style.display = 'flex';
  row.style.alignItems = 'center';
  row.style.gap = '8px';
  row.style.padding = '6px 0';
  row.style.borderBottom = '1px solid rgba(128,128,128,0.15)';
  if (b['active'] != 1 && b['active'] != true) {
    row.style.opacity = '0.45';
  }

  final when = document.createElement('div') as HTMLDivElement;
  when.style.minWidth = '120px';
  when.style.fontSize = '0.82rem';
  final start = (b['start_min'] as num?)?.toInt() ?? 0;
  final end = (b['end_min'] as num?)?.toInt() ?? 0;
  final isAllDay = start == 0 && end >= 1440;
  final time = isAllDay ? 'All day' : '${_hhmm(start)}–${_hhmm(end)}';
  if (b['weekday'] != null) {
    when.textContent = '${_dayNames[(b['weekday'] as num).toInt()]} · $time';
  } else {
    when.textContent = '${b['date']} · $time';
  }
  row.appendChild(when);

  final kind = document.createElement('span') as HTMLSpanElement
    ..textContent = b['kind'] == 'off' ? 'off' : 'open'
    ..style.cssText = 'font-size:0.72rem;padding:1px 6px;border-radius:8px;'
        'border:1px solid ${b['kind'] == 'off' ? 'rgba(200,80,80,0.5)' : 'rgba(90,160,90,0.5)'};'
        'color:${b['kind'] == 'off' ? '#e08080' : '#90d090'};';
  row.appendChild(kind);

  final svcId = b['service_id'];
  if (svcId != null && '${svcId}' != 'null') {
    final svc = document.createElement('span') as HTMLSpanElement
      ..textContent = svcNames['$svcId'] ?? 'skill'
      ..style.cssText = 'font-size:0.72rem;opacity:0.7;';
    row.appendChild(svc);
  }

  final spacer = document.createElement('span') as HTMLSpanElement
    ..style.cssText = 'flex:1;';
  row.appendChild(spacer);

  final toggle = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = (b['active'] == 1 || b['active'] == true) ? 'On' : 'Off';
  toggle.addEventListener('click', ((Event e) {
    unawaited(service.toggleActive(b).then((ok) {
      if (ok) service.refresh();
    }));
  }).toJS);
  row.appendChild(toggle);

  final del = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Delete';
  del.addEventListener('click', ((Event e) {
    unawaited(service.deleteBlock((b['id'] as num).toInt()).then((ok) {
      if (ok) service.refresh();
    }));
  }).toJS);
  row.appendChild(del);

  return row;
}
