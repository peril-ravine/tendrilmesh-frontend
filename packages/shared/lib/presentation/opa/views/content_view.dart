library trellis_shared.presentation.opa.views;

import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../infrastructure/logger.dart';
import '../../opa/opa_view.dart';
import '../../opa/image_picker.dart';
import '../../opa/ui_kit.dart';

/// Field descriptor for the generic content CRUD form.
class OpaFieldDef {
  final String name;
  final String label;
  final String type; // text | textarea | rich | image | media | select | checkbox
  final Map<String, String> options;
  final bool required;
  final String assetType; // media fields: image|video|audio|file|'' (all)

  const OpaFieldDef(this.name, this.label,
      {this.type = 'text',
      this.options = const {},
      this.required = false,
      this.assetType = 'image'});
}

/// Configuration for a collection-backed OPA view.
class OpaContentConfig {
  final String id;
  final String title;
  final String icon;
  final String collection;
  final String subtitle;
  final List<OpaFieldDef> fields;
  final String? detailPath; // e.g. '/blog' → tiles link to /blog/{slug}
  final String? extraEndpoint; // optional second data source (e.g. orders)
  final bool autoDate; // stamp `date` ("Nov 9, 2026, 1:49 AM") on create, hide from form

  const OpaContentConfig({
    required this.id,
    required this.title,
    required this.icon,
    required this.collection,
    this.subtitle = '',
    this.fields = const [],
    this.detailPath,
    this.extraEndpoint,
    this.autoDate = false,
  });
}

/// Generic tile-list + CRUD-modal view for contentitems collections
/// (blogs, projects, events, media/gallery, merch products, ...).
/// Port of PerilRavine's list views: tile grid, search filter, create/edit
/// modal with rich editor + image picker fields.
class OpaContentView extends OpaView {
  OpaContentView(this.config);

  final OpaContentConfig config;
  List<Map<String, dynamic>> items = [];
  String _filter = '';
  String? error;

  /// Resolve `a.b.c` paths into nested maps (e.g. metadata.title).
  static dynamic getPath(Map<String, dynamic> item, String path) {
    dynamic cur = item;
    for (final part in path.split('.')) {
      if (cur is! Map) return null;
      cur = cur[part];
    }
    return cur;
  }

  static void setPath(Map<String, dynamic> item, String path, dynamic value) {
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

  String? get _imageField => config.fields
      .where((f) => f.type == 'image')
      .map((f) => f.name)
      .firstOrNull;

  String? get _titleField => config.fields
      .where((f) => const {'text', 'textarea'}.contains(f.type))
      .map((f) => f.name)
      .firstOrNull ??
      'title';

  @override
  Future<void> load() async {
    try {
      final data = await api.getJson('/content/${config.collection}?all=1');
      final raw = data['items'];
      items = raw is List
          ? raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
          : [];
      error = null;
    } catch (e) {
      error = 'Failed to load ${config.collection}: $e';
      TrellisLogger.warn(error!);
    }
  }

  String titleOf(Map<String, dynamic> item) {
    final v = _titleField != null ? getPath(item, _titleField!) : null;
    return '${v ?? item['title'] ?? item['name'] ?? 'Untitled'}';
  }

  List<Map<String, dynamic>> get visibleItems {
    if (_filter.isEmpty) return items;
    final q = _filter.toLowerCase();
    return items.where((item) {
      final title = titleOf(item);
      return title.toLowerCase().contains(q);
    }).toList();
  }

  @override
  String render() {
    final buf = StringBuffer();
    buf.write(OpaWidgets.pageHeader('${config.icon} ${config.title}',
        subtitle: config.subtitle,
        actions: OpaWidgets.button('New ${config.title.replaceAll(RegExp(r's$'), '')}',
            action: 'new-item')));

    buf.write('''
      <div class="opa-toolbar">
        <input type="search" class="opa-input opa-search" placeholder="Filter ${OpaDom.esc(config.title.toLowerCase())}…"
               data-action-input="filter" value="${OpaDom.esc(_filter)}">
        <span class="opa-count">${visibleItems.length} item${visibleItems.length == 1 ? '' : 's'}</span>
      </div>''');

    if (error != null) {
      buf.write(OpaWidgets.card('<p class="opa-error">${OpaDom.esc(error!)}</p>'));
    } else if (visibleItems.isEmpty) {
      buf.write(OpaWidgets.emptyState(
          items.isEmpty ? 'No ${config.collection} yet — create the first one.' : 'No matches.'));
    } else {
      buf.write('<div class="opa-tile-grid">');
      for (final item in visibleItems) {
        buf.write(_tile(item));
      }
      buf.write('</div>');
    }
    return buf.toString();
  }

  String _tile(Map<String, dynamic> item) {
    final slug = '${item['slug'] ?? ''}';
    final title = titleOf(item);
    final image = _imageField != null ? '${getPath(item, _imageField!) ?? ''}' : '';
    final status = '${item['status'] ?? 'published'}';
    final date = '${item['date'] ?? item['start_date'] ?? item['created_at'] ?? ''}';
    final meta = [if (status != 'published') status, if (date.isNotEmpty) date]
        .join(' · ');

    final img = image.isEmpty
        ? '<div class="opa-tile-thumb opa-tile-thumb--empty">${config.icon}</div>'
        : '<img class="opa-tile-thumb" src="${OpaDom.esc(image)}" alt="" loading="lazy">';

    final link = config.detailPath != null && slug.isNotEmpty
        ? ' <a class="opa-tile-link" href="${config.detailPath}/$slug" target="_blank" rel="noopener">view ↗</a>'
        : '';

    return '''<div class="opa-tile" data-action="edit-item" data-slug="${OpaDom.esc(slug)}">
      $img
      <div class="opa-tile-body">
        <div class="opa-tile-title">${OpaDom.esc(title)}</div>
        ${meta.isEmpty ? '' : '<div class="opa-tile-meta">${OpaDom.esc(meta)}</div>'}
        <div class="opa-tile-actions">
          <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="edit-item" data-slug="${OpaDom.esc(slug)}">Edit</button>
          <button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="delete-item" data-slug="${OpaDom.esc(slug)}">Delete</button>
          $link
        </div>
      </div>
    </div>''';
  }

  // ---------------- modal form ----------------

  String _formHtml(Map<String, dynamic>? item, [Map<String, String>? prefill]) {
    final buf = StringBuffer('<form class="opa-form" data-opa-form>');
    for (final f in config.fields) {
      final value = item != null
          ? '${getPath(item, f.name) ?? ''}'
          : '${prefill?[f.name] ?? ''}';
      switch (f.type) {
        case 'textarea':
          buf.write(OpaFields.textarea(f.name, f.label, value: value));
        case 'rich':
          buf.write(OpaRichEditor.field(f.label, f.name, html: value));
        case 'image':
          buf.write(OpaFields.imagePicker(f.name, f.label, value: value));
        case 'media':
          buf.write(OpaFields.mediaPicker(f.name, f.label,
              value: value, assetType: f.assetType));
        case 'select':
          buf.write(OpaFields.select(f.name, f.label, f.options, value: value));
        case 'checkbox':
          buf.write(OpaFields.checkbox(f.name, f.label, checked: value == 'true' || value == '1'));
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

  /// Naive English singularization for modal titles — "Statuses" →
  /// "Status", "Categories" → "Category", "Blogs" → "Blog".
  static String singularTitle(String word) {
    // Already-singular/uncountable titles that naive rules would mangle.
    const exceptions = {'series': 'Series'};
    final lower = word.toLowerCase();
    if (exceptions.containsKey(lower)) return exceptions[lower]!;
    if (word.endsWith('ies') && word.length > 3) {
      return '${word.substring(0, word.length - 3)}y';
    }
    if (word.endsWith('ses') ||
        word.endsWith('xes') ||
        word.endsWith('ches') ||
        word.endsWith('shes')) {
      return word.substring(0, word.length - 2);
    }
    if (word.endsWith('s') && !word.endsWith('ss') && word.length > 1) {
      return word.substring(0, word.length - 1);
    }
    return word;
  }

  void openEditor([Map<String, dynamic>? item, Map<String, String>? prefill]) {
    final slug = item?['slug']?.toString();
    final title = item == null
        ? 'New ${singularTitle(config.title)}'
        : 'Edit — ${titleOf(item)}';
    final host = OpaModal.show(
      title: title,
      contentHtml: _formHtml(item, prefill),
      size: 'large',
      onReady: (h) {
        try {
          OpaModal.wire(h);
        } catch (e) {
          TrellisLogger.warn('modal wire failed: $e');
        }
        try {
          OpaRichEditor.mount(h);
        } catch (e) {
          TrellisLogger.warn('rich editor mount failed: $e');
        }
        try {
          OpaImagePicker.wire(h);
        } catch (e) {
          TrellisLogger.warn('image picker wire failed: $e');
        }
        // Live image preview
        h.addEventListener('input', ((web.Event e) {
          final t = e.target as web.Element?;
          // tagName check — `is web.HTMLInputElement` is unreliable under
          // dart2wasm (matches every DOM object).
          if (t != null && t.tagName == 'INPUT') {
            final input = t as web.HTMLInputElement;
            if (input.name.isNotEmpty) {
              final preview = h.querySelector('.opa-image-preview');
              final v = input.value;
              if (preview != null && (v.startsWith('/') || v.startsWith('http'))) {
                (preview as web.HTMLImageElement).src = input.value;
                preview.style.display = '';
              }
            }
          }
        }).toJS);
      },
    );
    final form = host.querySelector('form[data-opa-form]');
    form?.addEventListener('submit', ((web.Event e) {
      e.preventDefault();
      final fields = OpaDom.readForm(form);
      saveItem(fields, slug);
    }).toJS);
  }

  Future<void> saveItem(Map<String, String> fields, String? slug) async {
    try {
      // Preserve unknown payload keys when editing.
      final existing = items.firstWhere(
          (i) => i['slug'] == slug,
          orElse: () => <String, dynamic>{});
      final payload = <String, dynamic>{...existing};
      fields.forEach((k, v) => setPath(payload, k, v));
      if (slug == null) {
        payload.remove('slug');
        if (config.autoDate) {
          payload['date'] ??= opaDateTimeLabel(DateTime.now());
        }
        await api.post('/content/${config.collection}', body: payload);
      } else {
        await api.put('/content/${config.collection}/${Uri.encodeComponent(slug)}',
            body: payload);
      }
      OpaModal.close();
      await load();
      rerender();
    } catch (e) {
      TrellisLogger.warn('Content save failed: $e');
      web.window.alert('Save failed: $e');
    }
  }

  Future<void> deleteItem(String slug) async {
    if (!web.window.confirm('Delete "$slug"? This cannot be undone.')) return;
    try {
      await api.delete('/content/${config.collection}/${Uri.encodeComponent(slug)}');
      await load();
      rerender();
    } catch (e) {
      TrellisLogger.warn('Content delete failed: $e');
      web.window.alert('Delete failed: $e');
    }
  }

  /// Delegated click handling for the CRUD actions — shared with
  /// subclasses (e.g. the events calendar) that render their own body.
  void wireCrudActions() {
    void findAndAct(web.Event e, void Function(String slug) fn) {
      final t = e.target as web.Element?;
      // Let real links (e.g. the tile's "view ↗") navigate — the tile
      // itself carries data-action, so closest() would otherwise
      // swallow anchor clicks into the edit modal.
      if (t?.closest('a') != null) return;
      final el = t?.closest('[data-action="edit-item"], [data-action="delete-item"], [data-action="new-item"]');
      if (el == null) return;
      e.preventDefault();
      final action = el.getAttribute('data-action');
      if (action == 'new-item') {
        final date = el.getAttribute('data-date');
        openEditor(null, date == null || date.isEmpty
            ? null
            : {'date': date, 'start_date': date});
      } else {
        final slug = el.getAttribute('data-slug') ?? '';
        if (action == 'edit-item') {
          final item = items.firstWhere((i) => i['slug'] == slug,
              orElse: () => <String, dynamic>{'slug': slug});
          openEditor(item);
        } else if (action == 'delete-item') {
          deleteItem(slug);
        }
      }
    }

    root.addEventListener('click', ((web.Event e) => findAndAct(e, (_) {})).toJS);
  }

  @override
  void mount() {
    wireCrudActions();
    root.addEventListener('input', ((web.Event e) {
      final t = e.target as web.Element?;
      if (t != null && t.getAttribute('data-action-input') == 'filter') {
        _filter = (t as web.HTMLInputElement).value;
        // Re-render only the grid, not the whole view (keeps focus).
        if (visibleItems.isEmpty) {
          // simplest: full repaint, then restore focus
          final pos = t.selectionStart ?? 0;
          rerender();
          final input =
              root.querySelector('input[data-action-input="filter"]')
                  as web.HTMLInputElement?;
          if (input != null) {
            input.focus();
            input.setSelectionRange(pos, pos);
          }
        } else {
          // repaint grid region only
          final container = root.querySelector('.opa-tile-grid');
          if (container != null) {
            container.innerHTML = ''.toJS;
            for (final item in visibleItems) {
              container.append(OpaDom.html(_tile(item)));
            }
            OpaModal.wire(root);
          }
          final count = root.querySelector('.opa-count');
          if (count != null) {
            count.textContent = '${visibleItems.length} item${visibleItems.length == 1 ? '' : 's'}';
          }
        }
      }
    }).toJS);
  }
}

