import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: timeline entry CRUD. Admin-gated; backed by
/// /admin/timeline-entries.
HTMLDivElement initializeTimelineManagerRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '800px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';

  final service = TimelineManagerService();
  service.refresh();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card timeline-manager-card $styleClassName';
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
    ..textContent = 'Timeline';
  header.appendChild(title);

  final addBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '+ New';
  header.appendChild(addBtn);

  final refreshBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '↻';
  refreshBtn.addEventListener('click', ((Event e) { service.refresh(); }).toJS);
  header.appendChild(refreshBtn);
  card.appendChild(header);

  // --- Create form (hidden until + New) ---
  final form = document.createElement('form') as HTMLFormElement
    ..className = 'timeline-manager-form'
    ..style.display = 'none'
    ..style.padding = '0 12px 8px';

  void field(String name, String label, {bool area = false}) {
    final wrap = document.createElement('div') as HTMLElement
      ..className = 'timeline-manager-field';
    wrap.appendChild(document.createElement('label') as HTMLLabelElement
      ..textContent = label
      ..style.fontSize = '0.75rem'
      ..style.color = 'var(--text-muted,#999)');
    final input = area
        ? (document.createElement('textarea') as HTMLTextAreaElement
          ..name = name
          ..rows = 3)
        : (document.createElement('input') as HTMLInputElement
          ..name = name
          ..type = 'text');
    input.className = 'timeline-manager-input';
    wrap.appendChild(input);
    form.appendChild(wrap);
  }

  field('title', 'Title *');
  field('company_or_project', 'Company / project');
  field('role', 'Role');
  field('era', 'Era');
  field('tagline', 'Tagline');
  field('description', 'Description', area: true);
  field('tech_stack', 'Tech stack (comma-separated)');
  field('start_date', 'Start date (YYYY-MM-DD)');
  field('end_date', 'End date (YYYY-MM-DD)');

  final formStatus = document.createElement('p') as HTMLElement
    ..className = 'timeline-manager-status';
  final saveBtn = document.createElement('button') as HTMLButtonElement
    ..type = 'button'
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Create entry';
  final formRow = document.createElement('div') as HTMLElement
    ..style.display = 'flex'
    ..style.gap = '8px'
    ..style.alignItems = 'center';
  formRow.appendChild(saveBtn);
  formRow.appendChild(formStatus);
  form.appendChild(formRow);
  card.appendChild(form);

  String val(HTMLFormElement f, String name) {
    final el = f.elements.namedItem(name);
    if (el is HTMLInputElement) return el.value.trim();
    if (el is HTMLTextAreaElement) return el.value.trim();
    return '';
  }

  void submitForm() {
    final title = val(form, 'title');
    if (title.isEmpty) {
      formStatus.textContent = 'Title is required.';
      return;
    }
    final tech = val(form, 'tech_stack')
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    service.create({
      'title': title,
      'company_or_project': val(form, 'company_or_project'),
      'role': val(form, 'role'),
      'era': val(form, 'era'),
      'tagline': val(form, 'tagline'),
      'description': val(form, 'description'),
      'tech_stack': tech,
      'start_date': val(form, 'start_date'),
      'end_date': val(form, 'end_date'),
      'status': 'published',
    }).then((ok) {
      formStatus.textContent = ok ? 'Created.' : 'Create failed.';
      if (ok) {
        form.reset();
        form.style.display = 'none';
        service.refresh();
      }
    });
  }

  saveBtn.addEventListener('click', ((Event e) => submitForm()).toJS);

  addBtn.addEventListener('click', ((Event e) {
    form.style.display = form.style.display == 'none' ? 'block' : 'none';
  }).toJS);

  // --- List ---
  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'trellis-widget-content timeline-manager-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '0 12px 12px';
  card.appendChild(body);

  void render() {
    body.textContent = '';
    if (service.error.isNotEmpty) {
      body.appendChild(document.createElement('p') as HTMLElement
        ..className = 'timeline-manager-error'
        ..textContent = service.error);
      return;
    }
    if (service.entries.isEmpty) {
      body.appendChild(document.createElement('p') as HTMLElement
        ..className = 'timeline-manager-empty'
        ..textContent = 'No timeline entries yet.');
      return;
    }
    for (final entry in service.entries) {
      body.appendChild(_entryRow(entry, service));
    }
  }

  service.addListener(render);
  render();

  autoRefreshWidget(card, 'timeline_manager', const Duration(seconds: 30),
      service.refresh,
      livePrefixes: const {
        '/api/admin/timeline-entries',
        '/api/content/timeline',
        'timeline',
      });

  return card;
}

Element _entryRow(Map<String, dynamic> entry, TimelineManagerService service) {
  final row = document.createElement('div') as HTMLElement
    ..className = 'timeline-manager-row';

  final head = document.createElement('div') as HTMLElement
    ..className = 'timeline-manager-row-head';
  head.appendChild(document.createElement('strong') as HTMLElement
    ..textContent = (entry['title'] ?? '').toString());
  head.appendChild(document.createElement('span') as HTMLElement
    ..className = 'timeline-manager-era'
    ..textContent = [
      entry['era'],
      entry['start_date'],
    ].where((e) => e != null && '$e'.isNotEmpty).join(' · '));
  row.appendChild(head);

  final meta = document.createElement('div') as HTMLElement
    ..className = 'timeline-manager-row-meta'
    ..textContent = [
      entry['company_or_project'],
      entry['role'],
      entry['status'],
      entry['featured'] == true ? '★ featured' : null,
    ].where((e) => e != null && '$e'.isNotEmpty).join(' · ');
  row.appendChild(meta);

  final actions = document.createElement('div') as HTMLElement
    ..className = 'timeline-manager-actions';

  void action(String label, Map<String, dynamic> fields) {
    final btn = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = label;
    btn.addEventListener('click', ((Event e) {
      service.update((entry['id'] as num).toInt(), fields).then((ok) {
        if (ok) service.refresh();
      });
    }).toJS);
    actions.appendChild(btn);
  }

  final status = (entry['status'] ?? 'published').toString();
  action(
      status == 'published' ? 'Unpublish' : 'Publish',
      {'status': status == 'published' ? 'draft' : 'published'});
  action(entry['featured'] == true ? 'Unfeature' : 'Feature',
      {'featured': entry['featured'] != true});

  final del = document.createElement('button') as HTMLButtonElement
    ..type = 'button'
    ..className = 'trellis-btn trellis-btn-sm timeline-manager-delete'
    ..textContent = 'Delete';
  del.addEventListener('click', ((Event e) {
    service.remove((entry['id'] as num).toInt()).then((ok) {
      if (ok) service.refresh();
    });
  }).toJS);
  actions.appendChild(del);
  row.appendChild(actions);

  return row;
}
