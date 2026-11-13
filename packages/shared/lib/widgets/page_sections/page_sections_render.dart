import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: edit a page's content sections (default: the
/// /policies page body blocks). Requires admin/superAdmin — the
/// underlying site-admin API rejects other roles.
HTMLDivElement initializePageSectionsRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '800px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';
  final page = config['page']?.toString() ?? 'policies';
  final editableTypes = (config['editableTypes'] as List?)
          ?.map((e) => e.toString())
          .toList() ??
      const ['body'];

  final service = PageSectionsService(page: page, editableTypes: editableTypes);

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card page-sections-card $styleClassName';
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
    ..textContent = '/$page sections';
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
    ..textContent = '+ Section';
  actions.appendChild(addBtn);
  header.appendChild(actions);
  card.appendChild(header);

  // --- Add-section form (hidden) ---
  final addForm = document.createElement('div') as HTMLDivElement;
  addForm.style.display = 'none';
  addForm.style.padding = '10px 12px';
  addForm.style.borderBottom = '1px solid rgba(128,128,128,0.2)';
  addForm.style.background = 'rgba(128,128,128,0.06)';

  final addId = document.createElement('input') as HTMLInputElement
    ..type = 'text'
    ..className = 'trellis-input'
    ..placeholder = 'section-id (slug)';
  addId.style.width = '100%';
  addId.style.marginBottom = '6px';
  addId.style.boxSizing = 'border-box';

  final addHtml = document.createElement('textarea') as HTMLTextAreaElement
    ..className = 'trellis-input'
    ..placeholder = 'HTML content…';
  addHtml.rows = 4;
  addHtml.style.width = '100%';
  addHtml.style.boxSizing = 'border-box';
  addHtml.style.marginBottom = '6px';

  final addBtns = document.createElement('div') as HTMLDivElement;
  addBtns.style.display = 'flex';
  addBtns.style.gap = '6px';
  final addSave = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Add';
  final addCancel = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Cancel';
  addBtns.appendChild(addSave);
  addBtns.appendChild(addCancel);
  addForm.appendChild(addId);
  addForm.appendChild(addHtml);
  addForm.appendChild(addBtns);
  card.appendChild(addForm);

  addBtn.addEventListener('click', ((Event e) {
    addForm.style.display =
        addForm.style.display == 'none' ? 'block' : 'none';
  }).toJS);
  addCancel.addEventListener('click', ((Event e) {
    addForm.style.display = 'none';
  }).toJS);
  addSave.addEventListener('click', ((Event e) {
    final id = addId.value.trim();
    if (id.isEmpty || addHtml.value.trim().isEmpty) return;
    unawaited(service.createSection(id, addHtml.value).then((ok) {
      if (ok) {
        addForm.style.display = 'none';
        addId.value = '';
        addHtml.value = '';
        service.refresh();
      }
    }));
  }).toJS);

  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'page-sections-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '0 12px 12px';
  card.appendChild(body);

  void render() {
    body.innerHTML = ''.toJS;
    if (service.loading && service.sections.isEmpty) {
      body.appendChild(_note('Loading sections…'));
      return;
    }
    if (service.error.isNotEmpty) {
      body.appendChild(_note(service.error));
      return;
    }
    if (service.sections.isEmpty) {
      body.appendChild(_note('No editable sections on this page.'));
      return;
    }
    for (final s in service.sections) {
      body.appendChild(_sectionRow(s, service));
    }
  }

  service.addListener(render);
  render();

  autoRefreshWidget(card, 'page-sections', const Duration(seconds: 60),
      service.refresh,
      livePrefixes: const {'/api/admin/pages'});

  return card;
}

HTMLElement _note(String text) {
  final p = document.createElement('p') as HTMLElement;
  p.className = 'page-sections-note';
  p.style.padding = '12px 0';
  p.style.opacity = '0.7';
  p.style.fontSize = '0.85rem';
  p.textContent = text;
  return p;
}

String _preview(String? html) {
  final stripped = (html ?? '').replaceAll(RegExp(r'<[^>]+>'), ' ').trim();
  final flat = stripped.replaceAll(RegExp(r'\s+'), ' ');
  return flat.length > 90 ? '${flat.substring(0, 90)}…' : flat;
}

HTMLElement _sectionRow(
    Map<String, dynamic> s, PageSectionsService service) {
  final row = document.createElement('div') as HTMLDivElement;
  row.className = 'page-sections-row';
  row.style.padding = '8px 0';
  row.style.borderBottom = '1px solid rgba(128,128,128,0.15)';

  final content = s['content'] is Map
      ? (s['content'] as Map).cast<String, dynamic>()
      : <String, dynamic>{};
  final html = content['html']?.toString() ?? '';

  final head = document.createElement('div') as HTMLDivElement;
  head.style.display = 'flex';
  head.style.alignItems = 'center';
  head.style.gap = '8px';
  head.style.marginBottom = '4px';

  final id = document.createElement('span') as HTMLSpanElement
    ..textContent = '${s['id']}'
    ..style.cssText = 'font-weight:600;font-size:0.8rem;opacity:0.8;';
  head.appendChild(id);

  final spacer = document.createElement('span') as HTMLSpanElement
    ..style.cssText = 'flex:1;';
  head.appendChild(spacer);

  final editBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Edit';
  head.appendChild(editBtn);

  final delBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Delete';
  head.appendChild(delBtn);
  row.appendChild(head);

  final preview = document.createElement('div') as HTMLDivElement
    ..textContent = _preview(html)
    ..style.cssText = 'font-size:0.78rem;opacity:0.6;';
  row.appendChild(preview);

  // Inline editor (hidden until Edit)
  final editor = document.createElement('div') as HTMLDivElement;
  editor.style.display = 'none';
  editor.style.marginTop = '6px';

  final area = document.createElement('textarea') as HTMLTextAreaElement
    ..className = 'trellis-input'
    ..value = html;
  area.rows = 8;
  area.style.width = '100%';
  area.style.boxSizing = 'border-box';
  area.style.fontFamily = 'monospace';
  area.style.fontSize = '0.78rem';

  final btns = document.createElement('div') as HTMLDivElement;
  btns.style.display = 'flex';
  btns.style.gap = '6px';
  btns.style.marginTop = '6px';
  final saveBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Save';
  final cancelBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Cancel';
  btns.appendChild(saveBtn);
  btns.appendChild(cancelBtn);

  editor.appendChild(area);
  editor.appendChild(btns);
  row.appendChild(editor);

  editBtn.addEventListener('click', ((Event e) {
    editor.style.display =
        editor.style.display == 'none' ? 'block' : 'none';
  }).toJS);
  cancelBtn.addEventListener('click', ((Event e) {
    editor.style.display = 'none';
    area.value = html;
  }).toJS);
  saveBtn.addEventListener('click', ((Event e) {
    unawaited(service.updateSection(s, html: area.value).then((ok) {
      if (ok) {
        editor.style.display = 'none';
        service.refresh();
      }
    }));
  }).toJS);
  delBtn.addEventListener('click', ((Event e) {
    unawaited(service.deleteSection('${s['id']}').then((ok) {
      if (ok) service.refresh();
    }));
  }).toJS);

  return row;
}
