import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import '../../presentation/opa/ui_kit.dart';

/// Dashboard widget: provider availability — weekly default hours plus
/// a week-grid date editor. Arm a palette tool (add hours / block time /
/// vacation) and drag across the grid to create date overrides; click a
/// block to edit its skill restrictions. Backed by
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

  // UI state surviving re-renders.
  var weekCursor = DateTime.now();
  String? armedTool; // 'open' | 'off' | 'vacation' | null
  int? selectedBlockId;

  // Drag state for palette creation.
  var dragging = false;
  int? dragDayIdx;
  int? dragStartMin;
  int? dragCurMin;

  // Assigned after all section builders are declared — the builders
  // call back into it for nav/toggle re-renders.
  late void Function() render;

  // Grid metrics: 06:00–22:00 provider-local display, 30-minute slots.
  const dayStartMin = 360;
  const dayEndMin = 1320;
  const slotSize = 30;
  const pxPerHour = 26.0;

  String iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  int toMin(String v) {
    final parts = v.split(':');
    return (int.parse(parts[0]) * 60) + int.parse(parts[1]);
  }

  /// The 7 days (Sunday-first) of the displayed week.
  List<DateTime> weekDays() {
    final start = weekCursor.subtract(Duration(days: weekCursor.weekday % 7));
    return [for (var i = 0; i < 7; i++) start.add(Duration(days: i))];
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

  /// Service ids a block is restricted to (empty = all services).
  List<int> blockSkillIds(Map<String, dynamic> b) {
    final raw = b['service_ids'];
    if (raw is List) {
      return [for (final v in raw) (v as num).toInt()];
    }
    final legacy = b['service_id'];
    if (legacy is num) return [legacy.toInt()];
    return const [];
  }

  void _weeklyModalBody(HTMLElement parent) {
    var showAdd = false;

    void paint() {
      parent.innerHTML = ''.toJS;

      final weekly = service.blocks
          .where((b) => b['weekday'] != null)
          .toList()
        ..sort((a, b) {
          final d =
              ((a['weekday'] as num).toInt() - (b['weekday'] as num).toInt());
          return d != 0
              ? d
              : ((a['start_min'] as num).toInt() -
                  (b['start_min'] as num).toInt());
        });
      if (weekly.isEmpty) {
        parent.appendChild(_note(
            'No weekly rules yet — add your default hours below.'));
      } else {
        for (final b in weekly) {
          parent.appendChild(_blockRow(b, service, onSelect: () {
            OpaModal.close();
            selectedBlockId = (b['id'] as num).toInt();
            render();
          }));
        }
      }

      final toggle = document.createElement('button') as HTMLButtonElement
        ..className = 'trellis-btn trellis-btn-sm'
        ..textContent = showAdd ? '− Hide form' : '+ Add weekly hours';
      toggle.style.margin = '8px 0 6px';
      toggle.addEventListener('click', ((Event e) {
        showAdd = !showAdd;
        paint();
      }).toJS);
      parent.appendChild(toggle);

      if (!showAdd) return;

      final form = document.createElement('div') as HTMLDivElement;
      form.style.cssText =
          'border:1px solid rgba(128,128,128,0.2);border-radius:8px;'
          'padding:10px;background:rgba(128,128,128,0.05);';

      final kindSel = document.createElement('select') as HTMLSelectElement
        ..className = 'trellis-input';
      for (final k in const ['open', 'off']) {
        final o = document.createElement('option') as HTMLOptionElement
          ..value = k
          ..text = k == 'open' ? 'Open (bookable)' : 'Off (blocked)';
        kindSel.appendChild(o);
      }

      const dayNames = [
        'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday',
        'Saturday'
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
              serviceIds: svc != null ? [svc] : const [],
            )
            .then((ok) async {
          if (ok) {
            showAdd = false;
            await service.refresh();
            if (parent.isConnected) paint();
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

    paint();
  }

  void _openWeeklyModal() {
    OpaModal.show(
      title: 'Weekly hours',
      size: 'large',
      contentHtml: '<div data-weekly-body></div>',
      onReady: (host) {
        OpaModal.wire(host);
        final el = host.querySelector('[data-weekly-body]');
        if (el is HTMLElement) _weeklyModalBody(el);
      },
    );
  }

  // --- Weekly default hours (managed in a modal) ---
  void _weeklySection(HTMLElement parent) {
    parent.appendChild(_sectionTitle('Weekly hours'));

    final weekly = service.blocks.where((b) => b['weekday'] != null).toList();
    final summary = document.createElement('p') as HTMLParagraphElement
      ..textContent = weekly.isEmpty
          ? 'No recurring hours set — clients see no open slots.'
          : '${weekly.length} recurring ${weekly.length == 1 ? 'rule' : 'rules'} — your default bookable hours each week.'
      ..style.cssText = 'font-size:0.82rem;opacity:0.75;margin:0 0 8px;';
    parent.appendChild(summary);

    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = 'Manage weekly hours…';
    btn.style.margin = '0 0 10px';
    btn.addEventListener('click', ((Event e) => _openWeeklyModal()).toJS);
    parent.appendChild(btn);
  }

  /// Highlight slots inside the active drag range.
  void _paintDrag() {
    final slots = body.querySelectorAll('.avail-slot');
    final lo = dragStartMin != null && dragCurMin != null
        ? (dragStartMin! < dragCurMin! ? dragStartMin! : dragCurMin!)
        : null;
    final hi = dragStartMin != null && dragCurMin != null
        ? ((dragStartMin! < dragCurMin! ? dragCurMin! : dragStartMin!) +
            slotSize)
        : null;
    for (var i = 0; i < slots.length; i++) {
      final el = slots.item(i) as HTMLElement?;
      if (el == null) continue;
      final inRange = dragging &&
          dragDayIdx != null &&
          el.dataset['day'] == '$dragDayIdx' &&
          lo != null &&
          hi != null &&
          (int.parse(el.dataset['min']) >= lo &&
              int.parse(el.dataset['min']) < hi);
      el.style.background = inRange ? 'rgba(90,160,90,0.25)' : '';
    }
  }

  bool _mouseUpWired = false;
  void _ensureMouseUp() {
    if (_mouseUpWired) return;
    _mouseUpWired = true;
    window.addEventListener('mouseup', ((Event e) {
      if (!dragging) return;
      dragging = false;
      final tool = armedTool;
      final dayIdx = dragDayIdx;
      final start = dragStartMin;
      final cur = dragCurMin;
      _paintDrag();
      dragDayIdx = null;
      dragStartMin = null;
      dragCurMin = null;
      if (tool == null || tool == 'vacation' || dayIdx == null || start == null || cur == null) {
        return;
      }
      // The hovered slot counts fully — drag covers every touched slot.
      var lo = start < cur ? start : cur;
      var hi = (start < cur ? cur : start) + slotSize;
      lo = lo.clamp(dayStartMin, dayEndMin - slotSize);
      hi = hi.clamp(dayStartMin + slotSize, dayEndMin);
      final day = weekDays()[dayIdx];
      unawaited(service
          .createBlock(
            kind: tool,
            scheduleType: 'date',
            date: iso(day),
            startMin: lo,
            endMin: hi,
          )
          .then((ok) {
        if (ok) service.refresh();
      }));
    }).toJS);
  }

  void _wireSlot(HTMLDivElement slot, int dayIdx, int min, String dayIso,
      HTMLDivElement col) {
    slot.addEventListener('mousedown', ((Event e) {
      if (armedTool == 'open' || armedTool == 'off') {
        dragging = true;
        dragDayIdx = dayIdx;
        dragStartMin = min;
        dragCurMin = min;
        _paintDrag();
      } else if (armedTool == 'vacation') {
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
      }
    }).toJS);

    slot.addEventListener('mouseenter', ((Event e) {
      if (dragging && armedTool != 'vacation' && dragDayIdx == dayIdx) {
        dragCurMin = min;
        _paintDrag();
      }
    }).toJS);

    // Commit on mouseup anywhere — registered once on window.
    _ensureMouseUp();
  }

  // --- Week-grid date editor with tool palette ---
  void _weekEditorSection(HTMLElement parent) {
    parent.appendChild(_sectionTitle('Date overrides — pick a tool, then drag'));

    // Palette
    final palette = document.createElement('div') as HTMLDivElement;
    palette.style.cssText =
        'display:flex;gap:6px;align-items:center;flex-wrap:wrap;margin-bottom:6px;';
    for (final tool in const [
      ('open', '+ Hours', 'rgba(90,160,90,0.25)'),
      ('off', 'Block', 'rgba(200,80,80,0.25)'),
      ('vacation', 'Vacation', 'rgba(120,120,200,0.25)'),
    ]) {
      final active = armedTool == tool.$1;
      final btn = document.createElement('button') as HTMLButtonElement
        ..className = 'trellis-btn trellis-btn-sm'
        ..textContent = tool.$2
        ..style.cssText =
            'border-color:${active ? tool.$3 : 'rgba(128,128,128,0.3)'};'
            'background:${active ? tool.$3 : 'transparent'};';
      btn.addEventListener('click', ((Event e) {
        armedTool = armedTool == tool.$1 ? null : tool.$1;
        dragging = false;
        render();
      }).toJS);
      palette.appendChild(btn);
    }
    final hint = document.createElement('span') as HTMLSpanElement
      ..textContent = armedTool == null
          ? '— select a tool to edit dates'
          : armedTool == 'vacation'
              ? '— click a day to mark it off'
              : '— drag across a day to set hours'
      ..style.cssText = 'font-size:0.75rem;opacity:0.65;margin-left:4px;';
    palette.appendChild(hint);
    parent.appendChild(palette);

    // Week nav
    final nav = document.createElement('div') as HTMLDivElement;
    nav.style.display = 'flex';
    nav.style.alignItems = 'center';
    nav.style.gap = '6px';
    nav.style.marginBottom = '4px';

    final prev = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = '‹ Week';
    prev.addEventListener('click', ((Event e) {
      weekCursor = weekCursor.subtract(const Duration(days: 7));
      render();
    }).toJS);
    nav.appendChild(prev);

    final today = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = 'Today';
    today.addEventListener('click', ((Event e) {
      weekCursor = DateTime.now();
      render();
    }).toJS);
    nav.appendChild(today);

    final next = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = 'Week ›';
    next.addEventListener('click', ((Event e) {
      weekCursor = weekCursor.add(const Duration(days: 7));
      render();
    }).toJS);
    nav.appendChild(next);

    const monthShort = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final days = weekDays();
    final label = document.createElement('span') as HTMLSpanElement
      ..textContent =
          '${monthShort[days.first.month - 1]} ${days.first.day} – ${monthShort[days.last.month - 1]} ${days.last.day}, ${days.last.year}'
      ..style.cssText = 'font-size:0.85rem;font-weight:600;margin-left:4px;';
    nav.appendChild(label);
    parent.appendChild(nav);

    // Grid: shared week scaffold — slots + block bars per day cell
    final grid = buildWeekGrid(
      days: days,
      rangeStartMin: dayStartMin,
      rangeEndMin: dayEndMin,
      pxPerHour: pxPerHour,
      showHourLines: false,
      hourLabel: (h) => _hhmm(h * 60),
      headerFor: (di, day) {
        final head = document.createElement('div') as HTMLDivElement
          ..textContent = '${_dayNames[day.weekday % 7]} ${day.day}'
          ..style.cssText =
              'font-size:0.65rem;font-weight:600;opacity:0.8;'
              'padding:2px 4px;pointer-events:none;'
              'background:${armedTool != null ? 'rgba(128,128,128,0.06)' : 'transparent'};';
        return head;
      },
    );

    for (var di = 0; di < 7; di++) {
      final day = days[di];
      final dayIso = iso(day);
      final cell = grid.cells[di];
      cell.style.background =
          armedTool != null ? 'rgba(128,128,128,0.04)' : 'transparent';

      // Weekly recurring rules — faint background bars (visual only;
      // edit them via Manage weekly hours). pointer-events:none keeps
      // drag-to-create working through them.
      final weekday = day.weekday % 7;
      final weeklyBlocks = service.blocks
          .where((b) =>
              b['weekday'] != null &&
              (b['weekday'] as num).toInt() == weekday)
          .toList()
        ..sort((a, b) => (a['start_min'] as num).toInt() -
            (b['start_min'] as num).toInt());
      for (final b in weeklyBlocks) {
        final bs = (b['start_min'] as num).toInt();
        final be = (b['end_min'] as num).toInt();
        final isOff = b['kind'] == 'off';
        final bar = document.createElement('div') as HTMLDivElement;
        bar.style.cssText =
            'position:absolute;left:2px;right:2px;'
            'top:${grid.yForMin(bs.clamp(dayStartMin, dayEndMin))}px;'
            'height:${(grid.yForMin(be.clamp(dayStartMin, dayEndMin)) - grid.yForMin(bs.clamp(dayStartMin, dayEndMin))).clamp(10.0, 400.0)}px;'
            'border-radius:4px;font-size:0.58rem;padding:1px 4px;'
            'overflow:hidden;white-space:nowrap;text-overflow:ellipsis;'
            'pointer-events:none;opacity:0.5;'
            'background:repeating-linear-gradient(45deg,'
            '${isOff ? 'rgba(200,80,80,0.16)' : 'rgba(90,160,90,0.16)'}'
            ' 0 4px,transparent 4px 8px);'
            'border:1px dashed ${isOff ? 'rgba(200,80,80,0.4)' : 'rgba(90,160,90,0.4)'};';
        bar.textContent =
            '${isOff ? '✕ ' : ''}${_hhmm(bs)}–${_hhmm(be)} weekly';
        cell.appendChild(bar);
      }

      // Slots
      for (var m = dayStartMin; m < dayEndMin; m += slotSize) {
        final slot = document.createElement('div') as HTMLDivElement
          ..className = 'avail-slot'
          ..dataset['day'] = '$di'
          ..dataset['min'] = '$m';
        slot.style.cssText =
            'position:absolute;left:0;right:0;top:${grid.yForMin(m)}px;height:${grid.yForMin(m + slotSize) - grid.yForMin(m)}px;'
            'border-bottom:1px solid rgba(128,128,128,0.08);'
            'cursor:${armedTool == 'vacation' ? 'pointer' : armedTool != null ? 'crosshair' : 'default'};';
        _wireSlot(slot, di, m, dayIso, cell);
        cell.appendChild(slot);
      }

      // Existing date blocks as bars
      final dayBlocks = service.blocks
          .where((b) => b['weekday'] == null && '${b['date']}' == dayIso)
          .toList()
        ..sort((a, b) => (a['start_min'] as num).toInt() -
            (b['start_min'] as num).toInt());
      for (final b in dayBlocks) {
        final bs = (b['start_min'] as num).toInt();
        final be = (b['end_min'] as num).toInt();
        final isOff = b['kind'] == 'off';
        final isActive = b['active'] == 1 || b['active'] == true;
        final bar = document.createElement('button') as HTMLButtonElement;
        bar.style.cssText =
            'position:absolute;left:2px;right:2px;top:${grid.yForMin(bs.clamp(dayStartMin, dayEndMin))}px;'
            'height:${(grid.yForMin(be.clamp(dayStartMin, dayEndMin)) - grid.yForMin(bs.clamp(dayStartMin, dayEndMin))).clamp(10.0, 400.0)}px;'
            'border:none;border-radius:4px;font-size:0.6rem;text-align:left;padding:1px 4px;'
            'overflow:hidden;white-space:nowrap;text-overflow:ellipsis;cursor:pointer;'
            'background:${isOff ? 'rgba(200,80,80,0.3)' : 'rgba(90,160,90,0.3)'};'
            'color:inherit;${isActive ? '' : 'opacity:0.4;'}';
        bar.textContent =
            '${isOff ? '✕ ' : ''}${_hhmm(bs)}–${_hhmm(be)}';
        bar.title = isOff ? 'Blocked' : 'Open';
        bar.addEventListener('click', ((Event e) {
          e.stopPropagation();
          selectedBlockId = (b['id'] as num).toInt();
          render();
        }).toJS);
        cell.appendChild(bar);
      }
    }
    parent.appendChild(grid.element);
  }

  // --- Selected block editor (skill toggles + actions) ---
  void _blockEditorSection(HTMLElement parent) {
    final id = selectedBlockId;
    if (id == null) return;
    Map<String, dynamic>? block;
    for (final b in service.blocks) {
      if ((b['id'] as num?)?.toInt() == id) {
        block = b;
        break;
      }
    }
    if (block == null) {
      selectedBlockId = null;
      return;
    }

    final isOff = block['kind'] == 'off';
    final bs = (block['start_min'] as num?)?.toInt() ?? 0;
    final be = (block['end_min'] as num?)?.toInt() ?? 0;
    final when = block['weekday'] != null
        ? '${_dayNames[(block['weekday'] as num).toInt()]} weekly'
        : '${block['date']}';

    final panel = document.createElement('div') as HTMLDivElement;
    panel.style.cssText =
        'border:1px solid rgba(128,128,128,0.25);border-radius:8px;'
        'padding:10px;margin-top:10px;background:rgba(128,128,128,0.05);';

    final head = document.createElement('div') as HTMLDivElement
      ..textContent =
          '$when · ${isOff ? 'Blocked' : 'Open'} · ${_hhmm(bs)}–${_hhmm(be)}'
      ..style.cssText = 'font-size:0.82rem;font-weight:600;margin-bottom:8px;';
    panel.appendChild(head);

    if (!isOff) {
      final skillLabel = document.createElement('div') as HTMLDivElement
        ..textContent = 'Available skills (none checked = all services):'
        ..style.cssText = 'font-size:0.75rem;opacity:0.7;margin-bottom:4px;';
      panel.appendChild(skillLabel);

      final checked = blockSkillIds(block).toSet();
      final checks = <int, HTMLInputElement>{};
      for (final s in service.services) {
        final sid = (s['id'] as num).toInt();
        final cb = document.createElement('input') as HTMLInputElement
          ..type = 'checkbox'
          ..className = 'portal-checkbox'
          ..checked = checked.contains(sid);
        checks[sid] = cb;
        final lab = document.createElement('label') as HTMLLabelElement
          ..style.cssText = 'display:flex;align-items:center;gap:6px;'
              'font-size:0.8rem;margin:2px 0;cursor:pointer;';
        lab.appendChild(cb);
        lab.appendChild(document.createElement('span') as HTMLSpanElement
          ..textContent = '${s['name'] ?? 'Service'}');
        panel.appendChild(lab);
      }

      final save = document.createElement('button') as HTMLButtonElement
        ..className = 'trellis-btn trellis-btn-sm'
        ..textContent = 'Save skills'
        ..style.marginTop = '6px';
      save.addEventListener('click', ((Event e) {
        final ids = [
          for (final e in checks.entries)
            if (e.value.checked) e.key,
        ];
        unawaited(service.updateBlockSkills(id, ids).then((ok) {
          if (ok) {
            selectedBlockId = null;
            service.refresh();
          }
        }));
      }).toJS);
      panel.appendChild(save);
    }

    final btnRow = document.createElement('div') as HTMLDivElement
      ..style.cssText = 'display:flex;gap:6px;margin-top:8px;';
    final active = block['active'] == 1 || block['active'] == true;
    final toggle = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = active ? 'Turn off' : 'Turn on';
    toggle.addEventListener('click', ((Event e) {
      unawaited(service.toggleActive(block!).then((ok) {
        if (ok) service.refresh();
      }));
    }).toJS);
    btnRow.appendChild(toggle);

    final del = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = 'Delete';
    del.addEventListener('click', ((Event e) {
      unawaited(service.deleteBlock(id).then((ok) {
        if (ok) {
          selectedBlockId = null;
          service.refresh();
        }
      }));
    }).toJS);
    btnRow.appendChild(del);

    final close = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = 'Close';
    close.addEventListener('click', ((Event e) {
      selectedBlockId = null;
      render();
    }).toJS);
    btnRow.appendChild(close);
    panel.appendChild(btnRow);
    parent.appendChild(panel);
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
    if (service.actionError.isNotEmpty) {
      final err = document.createElement('p') as HTMLParagraphElement
        ..textContent = service.actionError
        ..style.cssText = 'color:#b3261e;font-size:0.82rem;margin:4px 0 8px;';
      body.appendChild(err);
    }
    if (service.providers.isEmpty) {
      body.appendChild(_note(
          'No booking provider yet — finish setup to manage availability.'));
      return;
    }

    _weeklySection(body);
    _weekEditorSection(body);
    _blockEditorSection(body);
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
    Map<String, dynamic> b, AvailabilityEditorService service,
    {void Function()? onSelect}) {
  final svcNames = _serviceNames(service);
  final row = document.createElement('div') as HTMLDivElement;
  row.style.display = 'flex';
  row.style.alignItems = 'center';
  row.style.gap = '8px';
  row.style.padding = '6px 0';
  row.style.borderBottom = '1px solid rgba(128,128,128,0.15)';
  row.style.cursor = onSelect != null ? 'pointer' : 'default';
  if (b['active'] != 1 && b['active'] != true) {
    row.style.opacity = '0.45';
  }
  if (onSelect != null) {
    row.addEventListener('click', ((Event e) {
      if (e.target is! HTMLButtonElement) onSelect();
    }).toJS);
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

  final rawIds = b['service_ids'];
  final ids = rawIds is List
      ? [for (final v in rawIds) (v as num).toInt()]
      : (b['service_id'] is num ? [(b['service_id'] as num).toInt()] : <int>[]);
  if (ids.isNotEmpty) {
    final svc = document.createElement('span') as HTMLSpanElement
      ..textContent = ids.map((i) => svcNames['$i'] ?? 'skill').join(', ')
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
    e.stopPropagation();
    unawaited(service.toggleActive(b).then((ok) {
      if (ok) service.refresh();
    }));
  }).toJS);
  row.appendChild(toggle);

  final del = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Delete';
  del.addEventListener('click', ((Event e) {
    e.stopPropagation();
    unawaited(service.deleteBlock((b['id'] as num).toInt()).then((ok) {
      if (ok) service.refresh();
    }));
  }).toJS);
  row.appendChild(del);

  return row;
}
