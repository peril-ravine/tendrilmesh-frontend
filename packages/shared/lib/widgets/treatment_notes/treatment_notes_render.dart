import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: treatment notes for a provider's clients.
/// Backed by /api/booking/admin/notes.
HTMLDivElement initializeTreatmentNotesRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '800px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';

  final service = TreatmentNotesService();
  service.refresh();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card treatment-notes-card $styleClassName';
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
  header.style.gap = '8px';

  final title = document.createElement('span') as HTMLSpanElement
    ..className = 'trellis-widget-title'
    ..textContent = 'Treatment Notes';
  header.appendChild(title);

  final actions = document.createElement('div') as HTMLDivElement;
  actions.style.display = 'flex';
  actions.style.gap = '6px';
  actions.style.alignItems = 'center';

  // Client filter select
  final filter = document.createElement('select') as HTMLSelectElement;
  filter.className = 'trellis-input';
  filter.style.padding = '2px 6px';
  filter.style.fontSize = '0.8rem';
  filter.addEventListener('change', ((Event e) {
    final v = filter.value;
    service.setClientFilter(v.isEmpty ? null : int.tryParse(v));
  }).toJS);
  actions.appendChild(filter);

  final refreshBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '↻';
  refreshBtn.addEventListener('click', ((Event e) { service.refresh(); }).toJS);
  actions.appendChild(refreshBtn);

  final newBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '+ Note';
  actions.appendChild(newBtn);
  header.appendChild(actions);
  card.appendChild(header);

  // --- Compose form (hidden until "+ Note" or Edit) ---
  final form = document.createElement('div') as HTMLDivElement;
  form.style.display = 'none';
  form.style.padding = '10px 12px';
  form.style.borderBottom = '1px solid rgba(128,128,128,0.2)';
  form.style.background = 'rgba(128,128,128,0.06)';

  int? editingId;

  final clientSel = document.createElement('select') as HTMLSelectElement
    ..className = 'trellis-input';
  clientSel.style.width = '100%';
  clientSel.style.marginBottom = '6px';

  final apptSel = document.createElement('select') as HTMLSelectElement
    ..className = 'trellis-input';
  apptSel.style.width = '100%';
  apptSel.style.marginBottom = '6px';

  final bodyArea = document.createElement('textarea') as HTMLTextAreaElement
    ..className = 'trellis-input';
  bodyArea.rows = 4;
  bodyArea.style.width = '100%';
  bodyArea.style.boxSizing = 'border-box';
  bodyArea.style.marginBottom = '6px';
  bodyArea.placeholder = 'Session notes…';

  final visSel = document.createElement('select') as HTMLSelectElement
    ..className = 'trellis-input';
  for (final v in const ['practitioner', 'client_summary']) {
    final o = document.createElement('option') as HTMLOptionElement
      ..value = v
      ..text = v == 'practitioner' ? 'Practitioner only' : 'Share summary with client';
    visSel.appendChild(o);
  }
  visSel.style.marginBottom = '6px';

  final formBtns = document.createElement('div') as HTMLDivElement;
  formBtns.style.display = 'flex';
  formBtns.style.gap = '6px';

  final saveBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Save note';
  final cancelBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Cancel';
  formBtns.appendChild(saveBtn);
  formBtns.appendChild(cancelBtn);

  form.appendChild(clientSel);
  form.appendChild(apptSel);
  form.appendChild(bodyArea);
  form.appendChild(visSel);
  form.appendChild(formBtns);
  card.appendChild(form);

  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'treatment-notes-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '0 12px 12px';
  card.appendChild(body);

  void populateClients() {
    clientSel.innerHTML = ''.toJS;
    final all = document.createElement('option') as HTMLOptionElement
      ..value = ''
      ..text = 'Select client…';
    clientSel.appendChild(all);
    for (final c in service.clients) {
      final o = document.createElement('option') as HTMLOptionElement
        ..value = '${c['client_user_id']}'
        ..text = '${c['name'] ?? 'Client'}';
      clientSel.appendChild(o);
    }
  }

  void populateAppointments() {
    apptSel.innerHTML = ''.toJS;
    final none = document.createElement('option') as HTMLOptionElement
      ..value = ''
      ..text = 'No linked appointment';
    apptSel.appendChild(none);
    final cid = int.tryParse(clientSel.value);
    for (final a in service.appointments) {
      if (cid != null && (a['client_user_id'] as num?)?.toInt() != cid) continue;
      final start = DateTime.tryParse(a['starts_at'] as String? ?? '');
      final label = start == null
          ? (a['starts_at'] as String? ?? '')
          : '${_day(start)} ${_time(start)} · ${a['client_name'] ?? ''}';
      final o = document.createElement('option') as HTMLOptionElement
        ..value = '${a['id']}'
        ..text = label;
      apptSel.appendChild(o);
    }
  }

  clientSel.addEventListener('change', ((Event e) { populateAppointments(); }).toJS);

  void openForm({Map<String, dynamic>? note}) {
    editingId = note == null ? null : (note['id'] as num).toInt();
    populateClients();
    populateAppointments();
    if (note != null) {
      clientSel.value = '${note['client_user_id']}';
      populateAppointments();
      apptSel.value = note['appointment_id'] != null ? '${note['appointment_id']}' : '';
      bodyArea.value = note['body'] as String? ?? '';
      visSel.value = note['visibility'] as String? ?? 'practitioner';
      saveBtn.textContent = 'Update note';
    } else {
      clientSel.value = '';
      apptSel.value = '';
      bodyArea.value = '';
      visSel.value = 'practitioner';
      saveBtn.textContent = 'Save note';
    }
    form.style.display = 'block';
  }

  void closeForm() {
    form.style.display = 'none';
    editingId = null;
  }

  newBtn.addEventListener('click', ((Event e) { openForm(); }).toJS);
  cancelBtn.addEventListener('click', ((Event e) { closeForm(); }).toJS);

  saveBtn.addEventListener('click', ((Event e) {
    final cid = int.tryParse(clientSel.value);
    if (cid == null || bodyArea.value.trim().isEmpty) return;
    final aid = apptSel.value.isEmpty ? null : int.tryParse(apptSel.value);
    final future = editingId == null
        ? service.createNote(
            clientUserId: cid,
            appointmentId: aid,
            body: bodyArea.value.trim(),
            visibility: visSel.value,
          )
        : service.updateNote(
            editingId!,
            body: bodyArea.value.trim(),
            visibility: visSel.value,
            appointmentId: aid,
          );
    unawaited(future.then((ok) {
      if (ok) {
        closeForm();
        service.refresh();
      }
    }));
  }).toJS);

  void render() {
    body.innerHTML = ''.toJS;
    // Keep filter options in sync with loaded clients.
    final current = filter.value;
    filter.innerHTML = ''.toJS;
    final allOpt = document.createElement('option') as HTMLOptionElement
      ..value = ''
      ..text = 'All clients';
    filter.appendChild(allOpt);
    for (final c in service.clients) {
      final o = document.createElement('option') as HTMLOptionElement
        ..value = '${c['client_user_id']}'
        ..text = '${c['name'] ?? 'Client'}';
      filter.appendChild(o);
    }
    filter.value = service.clientFilterId != null ? '${service.clientFilterId}' : current;

    if (service.loading && service.notes.isEmpty) {
      body.appendChild(_note('Loading notes…'));
      return;
    }
    if (service.error.isNotEmpty) {
      body.appendChild(_note(service.error));
      return;
    }
    if (service.providers.isEmpty) {
      body.appendChild(_note(
          'No booking provider yet — finish setup to start taking notes.'));
      return;
    }
    if (service.notes.isEmpty) {
      body.appendChild(_note('No treatment notes yet.'));
      return;
    }
    for (final n in service.notes) {
      body.appendChild(_noteRow(n, service, openForm));
    }
  }

  service.addListener(render);
  render();

  autoRefreshWidget(card, 'treatment-notes', const Duration(seconds: 60),
      service.refresh,
      livePrefixes: const {'/api/booking'});

  return card;
}

HTMLElement _note(String text) {
  final p = document.createElement('p') as HTMLElement;
  p.className = 'treatment-notes-note';
  p.style.padding = '12px 0';
  p.style.opacity = '0.7';
  p.style.fontSize = '0.85rem';
  p.textContent = text;
  return p;
}

HTMLElement _noteRow(Map<String, dynamic> n, TreatmentNotesService service,
    void Function({Map<String, dynamic>? note}) openForm) {
  final row = document.createElement('div') as HTMLDivElement;
  row.className = 'treatment-notes-row';
  row.style.padding = '8px 0';
  row.style.borderBottom = '1px solid rgba(128,128,128,0.15)';

  final meta = document.createElement('div') as HTMLDivElement;
  meta.style.display = 'flex';
  meta.style.alignItems = 'center';
  meta.style.gap = '8px';
  meta.style.marginBottom = '4px';

  final who = document.createElement('span') as HTMLSpanElement
    ..textContent = '${n['client_name'] ?? 'Client'}'
    ..style.cssText = 'font-weight:600;font-size:0.85rem;';
  meta.appendChild(who);

  final when = DateTime.tryParse(n['created_at'] as String? ?? '');
  final date = document.createElement('span') as HTMLSpanElement
    ..textContent = when == null ? '' : _day(when)
    ..style.cssText = 'font-size:0.75rem;opacity:0.6;';
  meta.appendChild(date);

  final vis = document.createElement('span') as HTMLSpanElement
    ..textContent = n['visibility'] == 'client_summary' ? 'shared' : 'private'
    ..style.cssText =
        'font-size:0.7rem;padding:1px 6px;border-radius:8px;border:1px solid rgba(128,128,128,0.4);opacity:0.8;';
  meta.appendChild(vis);

  final spacer = document.createElement('span') as HTMLSpanElement
    ..style.cssText = 'flex:1;';
  meta.appendChild(spacer);

  final editBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Edit';
  editBtn.addEventListener('click', ((Event e) { openForm(note: n); }).toJS);
  meta.appendChild(editBtn);

  final delBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Delete';
  delBtn.addEventListener('click', ((Event e) {
    unawaited(service.deleteNote((n['id'] as num).toInt()).then((ok) {
      if (ok) service.refresh();
    }));
  }).toJS);
  meta.appendChild(delBtn);

  row.appendChild(meta);

  final text = document.createElement('div') as HTMLDivElement
    ..textContent = n['body'] as String? ?? ''
    ..style.cssText = 'font-size:0.85rem;white-space:pre-wrap;';
  row.appendChild(text);

  return row;
}

String _day(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  return '${months[d.month - 1]} ${d.day}, ${d.year}';
}

String _time(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m${d.hour < 12 ? 'am' : 'pm'}';
}
