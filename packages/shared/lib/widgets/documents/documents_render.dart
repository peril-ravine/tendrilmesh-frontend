import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: practitioner document upload and management.
/// Backed by /api/booking/admin/documents.
HTMLDivElement initializeDocumentsRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '800px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';

  final service = DocumentsService();
  service.refresh();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card documents-card $styleClassName';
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
    ..textContent = 'Documents';
  header.appendChild(title);

  final actions = document.createElement('div') as HTMLDivElement;
  actions.style.display = 'flex';
  actions.style.gap = '6px';
  actions.style.alignItems = 'center';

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

  final uploadBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '+ Upload';
  actions.appendChild(uploadBtn);
  header.appendChild(actions);
  card.appendChild(header);

  // --- Upload form (hidden until "+ Upload") ---
  final form = document.createElement('div') as HTMLDivElement;
  form.style.display = 'none';
  form.style.padding = '10px 12px';
  form.style.borderBottom = '1px solid rgba(128,128,128,0.2)';
  form.style.background = 'rgba(128,128,128,0.06)';

  final fileInput = document.createElement('input') as HTMLInputElement
    ..type = 'file'
    ..className = 'trellis-input';
  fileInput.style.width = '100%';
  fileInput.style.marginBottom = '6px';

  final titleInput = document.createElement('input') as HTMLInputElement
    ..type = 'text'
    ..className = 'trellis-input'
    ..placeholder = 'Title (defaults to filename)';
  titleInput.style.width = '100%';
  titleInput.style.marginBottom = '6px';
  titleInput.style.boxSizing = 'border-box';

  final clientSel = document.createElement('select') as HTMLSelectElement
    ..className = 'trellis-input';
  clientSel.style.width = '100%';
  clientSel.style.marginBottom = '6px';

  final sharedChk = document.createElement('input') as HTMLInputElement
    ..type = 'checkbox';
  final sharedLbl = document.createElement('label') as HTMLLabelElement
    ..textContent = ' Share with client';
  sharedLbl.style.cssText = 'font-size:0.8rem;display:flex;gap:6px;align-items:center;margin-bottom:8px;';
  sharedLbl.prepend(sharedChk);

  final formBtns = document.createElement('div') as HTMLDivElement;
  formBtns.style.display = 'flex';
  formBtns.style.gap = '6px';

  final saveBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Upload';
  final cancelBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Cancel';
  formBtns.appendChild(saveBtn);
  formBtns.appendChild(cancelBtn);

  form.appendChild(fileInput);
  form.appendChild(titleInput);
  form.appendChild(clientSel);
  form.appendChild(sharedLbl);
  form.appendChild(formBtns);
  card.appendChild(form);

  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'documents-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '0 12px 12px';
  card.appendChild(body);

  void populateClients() {
    clientSel.innerHTML = ''.toJS;
    final all = document.createElement('option') as HTMLOptionElement
      ..value = ''
      ..text = 'Practice-wide (all clients)';
    clientSel.appendChild(all);
    for (final c in service.clients) {
      final o = document.createElement('option') as HTMLOptionElement
        ..value = '${c['client_user_id']}'
        ..text = '${c['name'] ?? 'Client'}';
      clientSel.appendChild(o);
    }
  }

  uploadBtn.addEventListener('click', ((Event e) {
    populateClients();
    form.style.display = form.style.display == 'none' ? 'block' : 'none';
  }).toJS);
  cancelBtn.addEventListener('click', ((Event e) {
    form.style.display = 'none';
    fileInput.value = '';
    titleInput.value = '';
  }).toJS);

  saveBtn.addEventListener('click', ((Event e) {
    final files = fileInput.files;
    if (files == null || files.length == 0) return;
    final cid = clientSel.value.isEmpty ? null : int.tryParse(clientSel.value);
    unawaited(service
        .upload(
          file: files.item(0)!,
          title: titleInput.value.trim(),
          clientUserId: cid,
          sharedWithClient: sharedChk.checked,
        )
        .then((ok) {
      if (ok) {
        form.style.display = 'none';
        fileInput.value = '';
        titleInput.value = '';
        service.refresh();
      }
    }));
  }).toJS);

  void render() {
    body.innerHTML = ''.toJS;
    // Keep filter options in sync with loaded clients.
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
    filter.value = service.clientFilterId != null ? '${service.clientFilterId}' : '';

    if (service.loading && service.documents.isEmpty) {
      body.appendChild(_note('Loading documents…'));
      return;
    }
    if (service.error.isNotEmpty) {
      body.appendChild(_note(service.error));
      return;
    }
    if (service.providers.isEmpty) {
      body.appendChild(_note(
          'No booking provider yet — finish setup to manage documents.'));
      return;
    }
    if (service.documents.isEmpty) {
      body.appendChild(_note('No documents yet.'));
      return;
    }
    for (final d in service.documents) {
      body.appendChild(_docRow(d, service));
    }
  }

  service.addListener(render);
  render();

  autoRefreshWidget(card, 'documents', const Duration(seconds: 60),
      service.refresh,
      livePrefixes: const {'/api/booking'});

  return card;
}

HTMLElement _note(String text) {
  final p = document.createElement('p') as HTMLElement;
  p.className = 'documents-note';
  p.style.padding = '12px 0';
  p.style.opacity = '0.7';
  p.style.fontSize = '0.85rem';
  p.textContent = text;
  return p;
}

String _fmtSize(int bytes) {
  if (bytes >= 1048576) return '${(bytes / 1048576).toStringAsFixed(1)} MB';
  if (bytes >= 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '$bytes B';
}

HTMLElement _docRow(Map<String, dynamic> d, DocumentsService service) {
  final row = document.createElement('div') as HTMLDivElement;
  row.className = 'documents-row';
  row.style.display = 'flex';
  row.style.alignItems = 'center';
  row.style.gap = '8px';
  row.style.padding = '8px 0';
  row.style.borderBottom = '1px solid rgba(128,128,128,0.15)';

  final info = document.createElement('div') as HTMLDivElement;
  info.style.flex = '1';
  info.style.minWidth = '0';
  final name = document.createElement('div') as HTMLDivElement
    ..textContent = '${d['title'] ?? d['filename'] ?? 'Document'}'
    ..style.cssText = 'font-size:0.85rem;font-weight:600;';
  final sub = document.createElement('div') as HTMLDivElement
    ..textContent =
        '${d['filename'] ?? ''} · ${_fmtSize((d['size_bytes'] as num?)?.toInt() ?? 0)}'
        '${d['client_user_id'] != null ? ' · client #${d['client_user_id']}' : ' · practice-wide'}';
  sub.style.cssText = 'font-size:0.72rem;opacity:0.65;';
  info.appendChild(name);
  info.appendChild(sub);
  row.appendChild(info);

  final shared = document.createElement('input') as HTMLInputElement
    ..type = 'checkbox'
    ..checked = d['shared_with_client'] == true;
  shared.title = 'Share with client';
  shared.addEventListener('change', ((Event e) {
    unawaited(service.setShared((d['id'] as num).toInt(), shared.checked)
        .then((ok) {
      if (!ok) service.refresh();
    }));
  }).toJS);
  row.appendChild(shared);

  final dlBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Download';
  dlBtn.addEventListener('click', ((Event e) {
    unawaited(service.download(d));
  }).toJS);
  row.appendChild(dlBtn);

  final delBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Delete';
  delBtn.addEventListener('click', ((Event e) {
    unawaited(service.delete((d['id'] as num).toInt()).then((ok) {
      if (ok) service.refresh();
    }));
  }).toJS);
  row.appendChild(delBtn);

  return row;
}
