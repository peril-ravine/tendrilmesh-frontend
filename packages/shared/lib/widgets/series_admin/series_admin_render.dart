import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import '../../presentation/opa/ui_kit.dart';

/// Dashboard widget: series CRUD. Admin-gated; backed by /admin/series.
HTMLDivElement initializeSeriesAdminRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '800px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';

  final service = SeriesAdminService();
  service.refresh();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card series-admin-card $styleClassName';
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
    ..textContent = '🗂️ Series');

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
    ..className = 'series-admin-search'
    ..placeholder = 'Filter series…'
    ..style.margin = '8px 12px'
    ..style.padding = '5px 8px'
    ..style.background = 'var(--bg-secondary,#1a1a1a)'
    ..style.border = '1px solid var(--border)'
    ..style.borderRadius = '4px'
    ..style.color = 'inherit'
    ..style.fontSize = '0.8rem';
  search.addEventListener('input', ((web.Event e) {
    service.search = search.value;
    service.refresh();
  }).toJS);
  card.appendChild(search);

  // --- List body ---
  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'trellis-widget-content series-admin-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '0 12px 12px';
  card.appendChild(body);

  void openEditor(Map<String, dynamic>? item) {
    final id = item?['id'] is num ? (item!['id'] as num).toInt() : null;
    final host = OpaModal.show(
      title: item == null ? 'New Series' : 'Edit — ${item['title']}',
      contentHtml: _formHtml(item),
      size: 'large',
      onReady: (h) {
        OpaModal.wire(h);
        OpaRichEditor.mount(h);
      },
    );
    final form = host.querySelector('form[data-opa-form]');
    form?.addEventListener('submit', ((web.Event e) {
      e.preventDefault();
      final read = OpaDom.readForm(form);
      final payload = <String, dynamic>{
        'title': read['title'] ?? '',
        'slug': read['slug'] ?? '',
        'kind': read['kind'] ?? 'general',
        'description': read['description'] ?? '',
        'featured_image': read['featured_image'] ?? '',
        'status': read['status'] ?? 'published',
      };
      service.save(payload, id).then((ok) {
        if (ok) {
          OpaModal.close();
          service.refresh();
        } else {
          web.window.alert('Save failed.');
        }
      });
    }).toJS);
  }

  Element _row(Map<String, dynamic> s) {
    final id = (s['id'] as num?)?.toInt() ?? 0;
    final row = document.createElement('div') as HTMLElement
      ..className = 'series-admin-row';

    final head = document.createElement('div') as HTMLElement
      ..className = 'series-admin-row-head';
    head.appendChild(document.createElement('strong') as HTMLElement
      ..textContent = '${s['title'] ?? 'Untitled'}');
    final status = '${s['status'] ?? 'published'}';
    head.appendChild(document.createElement('span') as HTMLElement
      ..className = 'series-admin-status series-admin-status-$status'
      ..textContent = status);
    row.appendChild(head);

    final meta = [
      s['kind'],
      s['slug'],
    ].where((e) => e != null && '$e'.isNotEmpty).join(' · ');
    if (meta.isNotEmpty) {
      row.appendChild(document.createElement('div') as HTMLElement
        ..className = 'series-admin-row-meta'
        ..textContent = meta);
    }
    final desc = '${s['description'] ?? ''}';
    if (desc.isNotEmpty) {
      row.appendChild(document.createElement('div') as HTMLElement
        ..className = 'series-admin-row-excerpt'
        ..textContent =
            desc.length > 140 ? '${desc.substring(0, 140)}…' : desc);
    }

    final actions = document.createElement('div') as HTMLElement
      ..className = 'series-admin-actions';

    void btn(String label, void Function() fn,
        {String cls = 'trellis-btn trellis-btn-sm'}) {
      final b = document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className = cls
        ..textContent = label;
      b.addEventListener('click', ((web.Event e) => fn()).toJS);
      actions.appendChild(b);
    }

    btn('Edit', () => openEditor(s));
    btn(status == 'published' ? 'Unpublish' : 'Publish', () {
      service
          .save({'status': status == 'published' ? 'draft' : 'published'}, id)
          .then((ok) {
        if (ok) service.refresh();
      });
    });
    btn('Delete', () {
      if (web.window.confirm('Delete series "${s['title']}"?')) {
        service.remove(id).then((ok) {
          if (ok) service.refresh();
        });
      }
    }, cls: 'trellis-btn trellis-btn-sm series-admin-delete');
    row.appendChild(actions);

    return row;
  }

  void render() {
    body.textContent = '';
    if (service.error.isNotEmpty) {
      body.appendChild(document.createElement('p') as HTMLElement
        ..className = 'series-admin-error'
        ..textContent = service.error);
      return;
    }
    if (service.series.isEmpty) {
      body.appendChild(document.createElement('p') as HTMLElement
        ..className = 'series-admin-empty'
        ..textContent = 'No series yet — create the first one.');
      return;
    }
    for (final s in service.series) {
      body.appendChild(_row(s));
    }
  }

  addBtn.addEventListener('click', ((web.Event e) => openEditor(null)).toJS);
  service.addListener(render);
  render();

  return card;
}

String _formHtml(Map<String, dynamic>? item) {
  String val(String key) => '${item?[key] ?? ''}';
  return '''<form class="opa-form" data-opa-form>
    ${OpaFields.text('title', 'Title', value: val('title'), required: true)}
    ${OpaFields.text('slug', 'Slug', value: val('slug'))}
    ${OpaFields.select('kind', 'Kind', const {
      'general': 'General',
      'gallery': 'Gallery',
      'events': 'Events',
      'music': 'Music',
      'blog': 'Blog',
    }, value: val('kind').isEmpty ? 'general' : val('kind'))}
    ${OpaFields.textarea('description', 'Description', value: val('description'))}
    ${OpaFields.imagePicker('featured_image', 'Featured image', value: val('featured_image'))}
    ${OpaFields.select('status', 'Status', const {
      'published': 'Published',
      'draft': 'Draft',
    }, value: val('status').isEmpty ? 'published' : val('status'))}
    <div class="opa-form-actions">
      <button type="submit" class="opa-btn opa-btn-primary">Save</button>
      <button type="button" class="opa-btn opa-btn-ghost" data-action="close-modal">Cancel</button>
    </div>
  </form>''';
}
