import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import '../../presentation/opa/ui_kit.dart';
import '../../presentation/opa/views/content_view.dart' show OpaFieldDef;

/// Per-collection form field presets — mirrors the OPA content views so
/// widgets and tabs edit the same shapes.
final Map<String, List<OpaFieldDef>> contentAdminFieldPresets = {
  'blog': [
    OpaFieldDef('title', 'Title', required: true),
    OpaFieldDef('slug', 'Slug'),
    OpaFieldDef('date', 'Date'),
    OpaFieldDef('image', 'Image', type: 'image'),
    OpaFieldDef('excerpt', 'Excerpt', type: 'textarea'),
    OpaFieldDef('body', 'Body', type: 'rich'),
    OpaFieldDef('status', 'Status', type: 'select', options: {
      'published': 'Published',
      'draft': 'Draft',
    }),
  ],
  'projects': [
    OpaFieldDef('title', 'Title', required: true),
    OpaFieldDef('slug', 'Slug'),
    OpaFieldDef('date', 'Date'),
    OpaFieldDef('image', 'Image', type: 'image'),
    OpaFieldDef('excerpt', 'Excerpt', type: 'textarea'),
    OpaFieldDef('body', 'Body', type: 'rich'),
    OpaFieldDef('project_type', 'Type'),
    OpaFieldDef('status', 'Status', type: 'select', options: {
      'published': 'Published',
      'draft': 'Draft',
    }),
  ],
  'events': [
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
  'gallery': [
    OpaFieldDef('title', 'Title', required: true),
    OpaFieldDef('slug', 'Slug'),
    OpaFieldDef('image', 'Image', type: 'image'),
    OpaFieldDef('body', 'Description', type: 'rich'),
    OpaFieldDef('status', 'Status', type: 'select', options: {
      'published': 'Published',
      'draft': 'Draft',
    }),
  ],
  'merch': [
    OpaFieldDef('name', 'Name', required: true),
    OpaFieldDef('slug', 'Slug'),
    OpaFieldDef('price', 'Price'),
    OpaFieldDef('image', 'Image', type: 'image'),
    OpaFieldDef('description', 'Description', type: 'textarea'),
    OpaFieldDef('stock', 'Stock'),
    OpaFieldDef('status', 'Status', type: 'select', options: {
      'published': 'Published',
      'draft': 'Draft',
    }),
  ],
  'statuses': [
    OpaFieldDef('content', 'Content', type: 'textarea', required: true),
    OpaFieldDef('image', 'Image', type: 'image'),
    OpaFieldDef('link', 'Link'),
    OpaFieldDef('status', 'Status', type: 'select', options: {
      'published': 'Published',
      'draft': 'Draft',
    }),
  ],
};

/// Generic content-collection admin widget. `config.collection` selects
/// the `/content/{collection}` backing store; `config.title`/`config.icon`
/// label the card; `config.fields` may override the preset.
HTMLDivElement initializeContentAdminRenderer(Map<String, dynamic> config) {
  final collection = '${config['collection'] ?? ''}';
  final title = '${config['title'] ?? collection}';
  final icon = '${config['icon'] ?? '📄'}';
  final fields = _fieldsFor(config, collection);

  final String w = config['width'] != null ? '${config['width']}px' : '800px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';

  final service = ContentAdminService(collection);
  service.refresh();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card content-admin-card $styleClassName';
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
  header.appendChild(document.createElement('span') as HTMLSpanElement
    ..className = 'trellis-widget-title'
    ..textContent = '$icon $title');

  final controls = document.createElement('div') as HTMLElement
    ..style.display = 'flex'
    ..style.gap = '6px';
  final addBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '+ New';
  controls.appendChild(addBtn);
  final refreshBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '↻';
  refreshBtn.addEventListener('click', ((web.Event e) { service.refresh(); }).toJS);
  controls.appendChild(refreshBtn);
  header.appendChild(controls);
  card.appendChild(header);

  // --- Search ---
  final search = document.createElement('input') as HTMLInputElement
    ..className = 'content-admin-search'
    ..placeholder = 'Filter $title…'
    ..style.margin = '8px 12px'
    ..style.padding = '5px 8px'
    ..style.background = 'var(--bg-secondary,#1a1a1a)'
    ..style.border = '1px solid var(--border)'
    ..style.borderRadius = '4px'
    ..style.color = 'inherit'
    ..style.fontSize = '0.8rem';
  search.addEventListener('input', ((web.Event e) {
    service.updateFilter(search.value);
  }).toJS);
  card.appendChild(search);

  // --- List body ---
  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'trellis-widget-content content-admin-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '0 12px 12px';
  card.appendChild(body);

  final titleField = fields
      .firstWhere((f) => f.type == 'text' || f.type == 'textarea',
          orElse: () => OpaFieldDef('title', 'Title'))
      .name;
  String titleOf(Map<String, dynamic> item) {
    dynamic cur = item;
    for (final part in titleField.split('.')) {
      if (cur is! Map) return '';
      cur = cur[part];
    }
    return '${cur ?? item['title'] ?? item['name'] ?? item['slug'] ?? 'Untitled'}';
  }

  void openEditor(Map<String, dynamic>? item) {
    final slug = item?['slug']?.toString();
    final host = OpaModal.show(
      title: item == null ? 'New $title' : 'Edit — ${titleOf(item)}',
      contentHtml: _formHtml(item, fields, titleOf),
      size: 'large',
      onReady: (h) {
        OpaModal.wire(h);
        OpaRichEditor.mount(h);
      },
    );
    final form = host.querySelector('form[data-opa-form]');
    form?.addEventListener('submit', ((web.Event e) {
      e.preventDefault();
      final fieldsRead = OpaDom.readForm(form);
      final payload = <String, dynamic>{
        if (item != null) ...item,
      };
      fieldsRead.forEach((k, v) => _setPath(payload, k, v));
      service.save(payload, slug).then((ok) {
        if (ok) {
          OpaModal.close();
          service.refresh();
        } else {
          web.window.alert('Save failed.');
        }
      });
    }).toJS);
  }

  void render() {
    body.textContent = '';
    if (service.error.isNotEmpty) {
      body.appendChild(document.createElement('p') as HTMLElement
        ..className = 'content-admin-error'
        ..textContent = service.error);
      return;
    }
    final items = service.visible;
    if (items.isEmpty) {
      body.appendChild(document.createElement('p') as HTMLElement
        ..className = 'content-admin-empty'
        ..textContent = service.items.isEmpty
            ? 'No $collection items yet — create the first one.'
            : 'No matches.');
      return;
    }
    for (final item in items) {
      body.appendChild(_row(item, service, titleOf, openEditor));
    }
  }

  addBtn.addEventListener('click', ((web.Event e) => openEditor(null)).toJS);
  service.addListener(render);
  render();

  return card;
}

List<OpaFieldDef> _fieldsFor(Map<String, dynamic> config, String collection) {
  final raw = config['fields'];
  if (raw is List) {
    return [
      for (final f in raw)
        if (f is Map)
          OpaFieldDef(
            '${f['name']}',
            '${f['label'] ?? f['name']}',
            type: '${f['type'] ?? 'text'}',
            options: (f['options'] as Map?)
                    ?.map((k, v) => MapEntry('$k', '$v')) ??
                const {},
            required: f['required'] == true,
          ),
    ];
  }
  return contentAdminFieldPresets[collection] ??
      contentAdminFieldPresets['blog']!;
}

String _formHtml(Map<String, dynamic>? item, List<OpaFieldDef> fields,
    String Function(Map<String, dynamic>) titleOf) {
  final buf = StringBuffer('<form class="opa-form" data-opa-form>');
  for (final f in fields) {
    final value = item == null ? '' : '${_getPath(item, f.name) ?? ''}';
    switch (f.type) {
      case 'textarea':
        buf.write(OpaFields.textarea(f.name, f.label, value: value));
      case 'rich':
        buf.write(OpaRichEditor.field(f.label, f.name, html: value));
      case 'image':
        buf.write(OpaFields.imagePicker(f.name, f.label, value: value));
      case 'select':
        buf.write(OpaFields.select(f.name, f.label, f.options, value: value));
      case 'checkbox':
        buf.write(OpaFields.checkbox(f.name, f.label,
            checked: value == 'true' || value == '1'));
      default:
        buf.write(OpaFields.text(f.name, f.label,
            value: value, required: f.required));
    }
  }
  buf.write('''
    <div class="opa-form-actions">
      <button type="submit" class="opa-btn opa-btn-primary">Save</button>
      <button type="button" class="opa-btn opa-btn-ghost" data-action="close-modal">Cancel</button>
    </div>
  </form>''');
  return buf.toString();
}

Element _row(
    Map<String, dynamic> item,
    ContentAdminService service,
    String Function(Map<String, dynamic>) titleOf,
    void Function(Map<String, dynamic>?) onEdit) {
  final slug = '${item['slug'] ?? ''}';
  final row = document.createElement('div') as HTMLElement
    ..className = 'content-admin-row';

  final head = document.createElement('div') as HTMLElement
    ..className = 'content-admin-row-head';
  head.appendChild(document.createElement('strong') as HTMLElement
    ..textContent = titleOf(item));
  final status = '${item['status'] ?? 'published'}';
  head.appendChild(document.createElement('span') as HTMLElement
    ..className = 'content-admin-status content-admin-status-$status'
    ..textContent = status);
  row.appendChild(head);

  final meta = [
    item['date'],
    item['start_date'],
    item['venue'],
    item['location'],
    item['price'],
  ].where((e) => e != null && '$e'.isNotEmpty).join(' · ');
  if (meta.isNotEmpty) {
    row.appendChild(document.createElement('div') as HTMLElement
      ..className = 'content-admin-row-meta'
      ..textContent = meta);
  }

  final excerpt = '${item['excerpt'] ?? item['description'] ?? ''}';
  if (excerpt.isNotEmpty) {
    row.appendChild(document.createElement('div') as HTMLElement
      ..className = 'content-admin-row-excerpt'
      ..textContent = excerpt.length > 140
          ? '${excerpt.substring(0, 140)}…'
          : excerpt);
  }

  final actions = document.createElement('div') as HTMLElement
    ..className = 'content-admin-actions';

  void btn(String label, void Function() fn,
      {String cls = 'trellis-btn trellis-btn-sm'}) {
    final b = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = cls
      ..textContent = label;
    b.addEventListener('click', ((web.Event e) => fn()).toJS);
    actions.appendChild(b);
  }

  btn('Edit', () => onEdit(item));
  btn(status == 'published' ? 'Unpublish' : 'Publish', () {
    final payload = Map<String, dynamic>.from(item);
    payload['status'] = status == 'published' ? 'draft' : 'published';
    service.save(payload, slug).then((ok) {
      if (ok) service.refresh();
    });
  });
  btn('Delete', () {
    if (web.window.confirm('Delete "${titleOf(item)}"?')) {
      service.remove(slug).then((ok) {
        if (ok) service.refresh();
      });
    }
  }, cls: 'trellis-btn trellis-btn-sm content-admin-delete');
  row.appendChild(actions);

  return row;
}

dynamic _getPath(Map<String, dynamic> item, String path) {
  dynamic cur = item;
  for (final part in path.split('.')) {
    if (cur is! Map) return null;
    cur = cur[part];
  }
  return cur;
}

void _setPath(Map<String, dynamic> item, String path, dynamic value) {
  final parts = path.split('.');
  dynamic cur = item;
  for (var i = 0; i < parts.length - 1; i++) {
    final next = cur[parts[i]];
    if (next is! Map) {
      cur[parts[i]] = <String, dynamic>{};
    }
    cur = cur[parts[i]] as Map<String, dynamic>;
  }
  cur[parts.last] = value;
}
