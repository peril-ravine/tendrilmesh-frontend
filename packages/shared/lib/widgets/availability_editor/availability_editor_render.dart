import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: manage provider availability blocks (weekly
/// recurring + one-off open/off windows). Backed by
/// /api/booking/admin/blocks.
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

  final actions = document.createElement('div') as HTMLDivElement;
  actions.style.display = 'flex';
  actions.style.gap = '6px';

  final refreshBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '↻';
  refreshBtn.addEventListener('click', ((Event e) { service.refresh(); }).toJS);
  actions.appendChild(refreshBtn);

  final addBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '+ Block';
  actions.appendChild(addBtn);
  header.appendChild(actions);
  card.appendChild(header);

  // --- Add-block form (hidden) ---
  final form = document.createElement('div') as HTMLDivElement;
  form.style.display = 'none';
  form.style.padding = '10px 12px';
  form.style.borderBottom = '1px solid rgba(128,128,128,0.2)';
  form.style.background = 'rgba(128,128,128,0.06)';

  final kindSel = document.createElement('select') as HTMLSelectElement
    ..className = 'trellis-input';
  for (final k in const ['open', 'off']) {
    final o = document.createElement('option') as HTMLOptionElement
      ..value = k
      ..text = k == 'open' ? 'Open (bookable)' : 'Off (blocked)';
    kindSel.appendChild(o);
  }
  kindSel.style.marginBottom = '6px';

  final schedSel = document.createElement('select') as HTMLSelectElement
    ..className = 'trellis-input';
  final weeklyOpt = document.createElement('option') as HTMLOptionElement
    ..value = 'weekly'
    ..text = 'Every week';
  final dateOpt = document.createElement('option') as HTMLOptionElement
    ..value = 'date'
    ..text = 'One-off date';
  schedSel.appendChild(weeklyOpt);
  schedSel.appendChild(dateOpt);
  schedSel.style.marginBottom = '6px';

  const dayNames = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
  final weekdaySel = document.createElement('select') as HTMLSelectElement
    ..className = 'trellis-input';
  for (var i = 0; i < 7; i++) {
    final o = document.createElement('option') as HTMLOptionElement
      ..value = '$i'
      ..text = dayNames[i];
    weekdaySel.appendChild(o);
  }
  weekdaySel.style.marginBottom = '6px';

  final dateInput = document.createElement('input') as HTMLInputElement
    ..type = 'date'
    ..className = 'trellis-input';
  dateInput.style.marginBottom = '6px';
  dateInput.style.display = 'none';

  final timeRow = document.createElement('div') as HTMLDivElement;
  timeRow.style.display = 'flex';
  timeRow.style.gap = '6px';
  timeRow.style.marginBottom = '6px';

  final startInput = document.createElement('input') as HTMLInputElement
    ..type = 'time'
    ..className = 'trellis-input'
    ..value = '09:00';
  startInput.style.flex = '1';
  final endInput = document.createElement('input') as HTMLInputElement
    ..type = 'time'
    ..className = 'trellis-input'
    ..value = '17:00';
  endInput.style.flex = '1';
  timeRow.appendChild(startInput);
  timeRow.appendChild(endInput);

  final serviceSel = document.createElement('select') as HTMLSelectElement
    ..className = 'trellis-input';
  final anySvc = document.createElement('option') as HTMLOptionElement
    ..value = ''
    ..text = 'All services';
  serviceSel.appendChild(anySvc);
  serviceSel.style.marginBottom = '6px';

  void syncScheduleFields() {
    final isWeekly = schedSel.value == 'weekly';
    weekdaySel.style.display = isWeekly ? 'block' : 'none';
    dateInput.style.display = isWeekly ? 'none' : 'block';
  }

  schedSel.addEventListener('change', ((Event e) { syncScheduleFields(); }).toJS);

  final formBtns = document.createElement('div') as HTMLDivElement;
  formBtns.style.display = 'flex';
  formBtns.style.gap = '6px';
  final saveBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Save block';
  final cancelBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Cancel';
  formBtns.appendChild(saveBtn);
  formBtns.appendChild(cancelBtn);

  form.appendChild(kindSel);
  form.appendChild(schedSel);
  form.appendChild(weekdaySel);
  form.appendChild(dateInput);
  form.appendChild(timeRow);
  form.appendChild(serviceSel);
  form.appendChild(formBtns);
  card.appendChild(form);

  void populateForm() {
    serviceSel.innerHTML = ''.toJS;
    serviceSel.appendChild(anySvc);
    for (final s in service.services) {
      final o = document.createElement('option') as HTMLOptionElement
        ..value = '${s['id']}'
        ..text = '${s['name'] ?? 'Service'}';
      serviceSel.appendChild(o);
    }
    syncScheduleFields();
  }

  addBtn.addEventListener('click', ((Event e) {
    populateForm();
    form.style.display = form.style.display == 'none' ? 'block' : 'none';
  }).toJS);
  cancelBtn.addEventListener('click', ((Event e) {
    form.style.display = 'none';
  }).toJS);

  saveBtn.addEventListener('click', ((Event e) {
    int toMin(String v) {
      final parts = v.split(':');
      return (int.parse(parts[0]) * 60) + int.parse(parts[1]);
    }

    final isWeekly = schedSel.value == 'weekly';
    if (!isWeekly && dateInput.value.isEmpty) return;
    final svc = serviceSel.value.isEmpty ? null : int.tryParse(serviceSel.value);
    unawaited(service
        .createBlock(
          kind: kindSel.value,
          scheduleType: schedSel.value,
          weekday: isWeekly ? int.parse(weekdaySel.value) : null,
          date: isWeekly ? null : dateInput.value,
          startMin: toMin(startInput.value),
          endMin: toMin(endInput.value),
          serviceId: svc,
        )
        .then((ok) {
      if (ok) {
        form.style.display = 'none';
        service.refresh();
      }
    }));
  }).toJS);

  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'availability-editor-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '0 12px 12px';
  card.appendChild(body);

  void render() {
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
    if (service.blocks.isEmpty) {
      body.appendChild(_note('No availability blocks yet.'));
      return;
    }
    // Weekly blocks first (weekday != null), then one-off dates.
    final weekly = service.blocks.where((b) => b['weekday'] != null).toList();
    final once = service.blocks.where((b) => b['date'] != null).toList();
    for (final b in [...weekly, ...once]) {
      body.appendChild(_blockRow(b, service));
    }
  }

  service.addListener(render);
  render();

  autoRefreshWidget(card, 'availability-editor', const Duration(seconds: 60),
      service.refresh,
      livePrefixes: const {'/api/booking'});

  return card;
}

HTMLElement _note(String text) {
  final p = document.createElement('p') as HTMLElement;
  p.style.padding = '12px 0';
  p.style.opacity = '0.7';
  p.style.fontSize = '0.85rem';
  p.textContent = text;
  return p;
}

String _hhmm(int min) =>
    '${(min ~/ 60).toString().padLeft(2, '0')}:${(min % 60).toString().padLeft(2, '0')}';

const _dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

HTMLElement _blockRow(
    Map<String, dynamic> b, AvailabilityEditorService service) {
  final row = document.createElement('div') as HTMLDivElement;
  row.style.display = 'flex';
  row.style.alignItems = 'center';
  row.style.gap = '8px';
  row.style.padding = '8px 0';
  row.style.borderBottom = '1px solid rgba(128,128,128,0.15)';
  if (b['active'] != 1 && b['active'] != true) {
    row.style.opacity = '0.45';
  }

  final when = document.createElement('div') as HTMLDivElement;
  when.style.minWidth = '110px';
  when.style.fontSize = '0.82rem';
  final start = (b['start_min'] as num?)?.toInt() ?? 0;
  final end = (b['end_min'] as num?)?.toInt() ?? 0;
  final time = '${_hhmm(start)}–${_hhmm(end)}';
  if (b['weekday'] != null) {
    when.textContent = '${_dayNames[(b['weekday'] as num).toInt()]} · $time';
  } else {
    when.textContent = '${b['date']} · $time';
  }
  row.appendChild(when);

  final kind = document.createElement('span') as HTMLSpanElement
    ..textContent = b['kind'] == 'off' ? 'off' : 'open'
    ..style.cssText = 'font-size:0.72rem;padding:1px 6px;border-radius:8px;'
        'border:1px solid rgba(128,128,128,0.4);';
  row.appendChild(kind);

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
