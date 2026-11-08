library trellis_shared.presentation.opa.views;

import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../infrastructure/logger.dart';
import '../../opa/opa_view.dart';
import '../../opa/ui_kit.dart';

/// Series tab — list/create/delete series via /api/admin/series.
/// Item/section editing is handled on the public series pages for now.
class OpaSeriesView extends OpaView {
  List<Map<String, dynamic>> _series = [];
  String? _error;

  @override
  Future<void> load() async {
    try {
      final data = await api.getJson('/admin/series?per_page=100');
      final raw = data['data'] ?? data['items'] ?? data['series'];
      _series = raw is List
          ? raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
          : [];
      _error = null;
    } catch (e) {
      _error = 'Failed to load series: $e';
      TrellisLogger.warn(_error!);
    }
  }

  @override
  String render() {
    final buf = StringBuffer();
    buf.write(OpaWidgets.pageHeader('🗂️ Series',
        subtitle: 'Ordered collections of content',
        actions: OpaWidgets.button('New Series', action: 'new-series')));

    if (_error != null) {
      buf.write(OpaWidgets.card('<p class="opa-error">${OpaDom.esc(_error!)}</p>'));
    } else if (_series.isEmpty) {
      buf.write(OpaWidgets.emptyState('No series yet.'));
    } else {
      buf.write('<div class="opa-tile-grid">');
      for (final s in _series) {
        final slug = '${s['slug'] ?? ''}';
        final title = '${s['title'] ?? slug}';
        buf.write('''<div class="opa-tile">
          <div class="opa-tile-body">
            <div class="opa-tile-title">${OpaDom.esc(title)}</div>
            <div class="opa-tile-meta">${OpaDom.esc('${s['kind'] ?? 'collection'} · ${s['status'] ?? 'published'}')}</div>
            <div class="opa-tile-actions">
              ${slug.isEmpty ? '' : '<a class="opa-btn opa-btn-ghost opa-btn-sm" href="/series/$slug" target="_blank" rel="noopener">Open ↗</a>'}
              <button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="delete-series" data-slug="${OpaDom.esc(slug)}">Delete</button>
            </div>
          </div>
        </div>''');
      }
      buf.write('</div>');
    }
    return buf.toString();
  }

  void _openEditor([Map<String, dynamic>? item]) {
    final isNew = item == null;
    final slug = item?['slug']?.toString();
    final modalTitle = item == null
        ? 'New Series'
        : 'Edit — ${item['title'] ?? item['slug'] ?? ''}';
    OpaModal.show(
      title: modalTitle,
      contentHtml: '''<form class="opa-form" data-opa-series-form>
        ${OpaFields.text('title', 'Title', value: '${item?['title'] ?? ''}', required: true)}
        ${OpaFields.text('slug', 'Slug', value: slug ?? '', placeholder: 'auto-generated if empty')}
        ${OpaFields.text('kind', 'Kind', value: '${item?['kind'] ?? 'collection'}')}
        ${OpaFields.textarea('description', 'Description', value: '${item?['description'] ?? ''}')}
        ${OpaFields.select('status', 'Status', {'published': 'Published', 'draft': 'Draft'}, value: '${item?['status'] ?? 'published'}')}
        <div class="opa-form-actions">
          <button type="submit" class="opa-btn opa-btn-primary">Save</button>
          <button type="button" class="opa-btn opa-btn-ghost" data-action="close-modal">Cancel</button>
        </div>
      </form>''',
      onReady: (h) {
        OpaModal.wire(h);
        final form = h.querySelector('form[data-opa-series-form]');
        form?.addEventListener('submit', ((web.Event e) {
          e.preventDefault();
          final fields = OpaDom.readForm(form);
          _save(fields, isNew ? null : slug);
        }).toJS);
      },
    );
  }

  Future<void> _save(Map<String, String> fields, String? slug) async {
    try {
      final payload = <String, dynamic>{...fields};
      if (slug == null) {
        await api.post('/admin/series', body: payload);
      } else {
        await api.put('/admin/series/$slug', body: payload);
      }
      OpaModal.close();
      await load();
      rerender();
    } catch (e) {
      TrellisLogger.warn('Series save failed: $e');
      web.window.alert('Save failed: $e');
    }
  }

  Future<void> _delete(String slug) async {
    if (slug.isEmpty || !web.window.confirm('Delete series "$slug"?')) return;
    try {
      await api.delete('/admin/series/$slug');
      await load();
      rerender();
    } catch (e) {
      TrellisLogger.warn('Series delete failed: $e');
      web.window.alert('Delete failed: $e');
    }
  }

  @override
  void mount() {
    root.addEventListener('click', ((web.Event e) {
      final t = e.target as web.Element?;
      final el = t?.closest('[data-action="new-series"], [data-action="delete-series"]');
      if (el == null) return;
      e.preventDefault();
      if (el.getAttribute('data-action') == 'new-series') {
        _openEditor();
      } else {
        _delete(el.getAttribute('data-slug') ?? '');
      }
    }).toJS);
  }
}
