library tendrilmesh_shared.presentation.opa.views;

import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../infrastructure/logger.dart';
import '../../opa/opa_view.dart';
import '../../opa/ui_kit.dart';

/// Series tab — full administration: series CRUD plus section and item
/// management (staged publish dates, per-section theme/layout, item
/// assignment and ordering).
class OpaSeriesView extends OpaView {
  static const _collections = [
    'blog', 'gallery', 'events', 'songs', 'projects', 'merch', 'statuses',
  ];
  static const _layouts = {
    '': 'Default',
    'grid': 'Grid',
    'strip': 'Strip',
    'list': 'List',
  };

  List<Map<String, dynamic>> _series = [];
  String? _error;

  /// When non-null the view shows the manage panel for this series id.
  int? _detailId;
  Map<String, dynamic>? _detail;
  bool _detailLoading = false;

  /// Cached collection items powering the add-item slug picker.
  final Map<String, List<Map<String, dynamic>>> _collectionItems = {};
  String _itemCollection = 'blog';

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
      TendrilMeshLogger.warn(_error!);
    }
  }

  // ------------------------------------------------------------------
  // Render
  // ------------------------------------------------------------------

  @override
  String render() {
    if (_detail != null || _detailLoading) return _renderDetail();
    return _renderList();
  }

  String _renderList() {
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
        final id = s['id'] is num ? (s['id'] as num).toInt() : 0;
        final slug = '${s['slug'] ?? ''}';
        final title = '${s['title'] ?? slug}';
        final meta = <String>[
          '${s['kind'] ?? 'collection'}',
          '${s['status'] ?? 'published'}',
          '${s['presentation'] ?? 'page'}',
          if (_fmtDate('${s['publish_at'] ?? ''}') case final d when d.isNotEmpty)
            'publishes $d',
        ].join(' · ');
        buf.write('''<div class="opa-tile">
          <div class="opa-tile-body">
            <div class="opa-tile-title">${OpaDom.esc(title)}</div>
            <div class="opa-tile-meta">${OpaDom.esc(meta)}</div>
            <div class="opa-tile-actions">
              <button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-action="edit-series" data-id="$id">Edit</button>
              <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="manage-series" data-id="$id">Manage</button>
              ${slug.isEmpty ? '' : '<a class="opa-btn opa-btn-ghost opa-btn-sm" href="/series/$slug" target="_blank" rel="noopener">Open ↗</a>'}
              <button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="delete-series" data-id="$id">Delete</button>
            </div>
          </div>
        </div>''');
      }
      buf.write('</div>');
    }
    return buf.toString();
  }

  String _renderDetail() {
    final buf = StringBuffer();
    final series = (_detail?['series'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final sid = series['id'] is num ? (series['id'] as num).toInt() : _detailId ?? 0;
    final title = '${series['title'] ?? series['slug'] ?? 'Series'}';

    buf.write(OpaWidgets.pageHeader('🗂️ $title',
        subtitle: 'Sections, items and release schedule',
        actions: '<div class="opa-header-actions">'
            '<button type="button" class="opa-btn opa-btn-ghost" data-action="series-back">← All series</button>'
            '<button type="button" class="opa-btn opa-btn-primary" data-action="edit-series" data-id="$sid">Edit series</button>'
            '</div>'));

    if (_detailLoading) {
      buf.write(OpaWidgets.card('<p class="opa-muted">Loading…</p>'));
      return buf.toString();
    }

    final sections = (_detail?['sections'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    final items = (_detail?['items'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();

    // ---- Sections -------------------------------------------------
    buf.write(OpaWidgets.card('''
      <div class="opa-card-head">
        <h3 class="opa-card-title">Sections</h3>
        <button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-action="new-section" data-id="$sid">+ Section</button>
      </div>
      ${sections.isEmpty ? '<p class="opa-muted">No sections — all items are unsectioned.</p>' : ''}
      <div class="opa-section-list">
        ${sections.asMap().entries.map((e) => _sectionRow(e.key, e.value, sections.length, sid)).join()}
      </div>'''));

    // ---- Items ----------------------------------------------------
    final sectionOptions = StringBuffer('<option value="">— unsectioned —</option>');
    for (final sec in sections) {
      final secId = sec['id'] is num ? (sec['id'] as num).toInt() : 0;
      sectionOptions.write('<option value="$secId">${OpaDom.esc('${sec['title'] ?? 'Section $secId'}')}</option>');
    }

    _ensureCollectionItems(_itemCollection);
    final collectionOptions = _collections
        .map((c) => '<option value="$c" ${c == _itemCollection ? 'selected' : ''}>$c</option>')
        .join();

    buf.write(OpaWidgets.card('''
      <div class="opa-card-head">
        <h3 class="opa-card-title">Items (${items.length})</h3>
      </div>
      <div class="opa-item-add">
        <select id="opa-item-collection" class="opa-input opa-input-sm">$collectionOptions</select>
        <input id="opa-item-slug" class="opa-input opa-input-sm" list="opa-dl-series-item" placeholder="pick or type a $_itemCollection item" type="text">
        ${_datalist(_itemCollection)}
        <select id="opa-item-section" class="opa-input opa-input-sm">$sectionOptions</select>
        <button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-action="add-item" data-id="$sid">+ Add</button>
      </div>
      <p class="opa-muted">Pick an existing item to add it to this series.</p>
      <div class="opa-item-list">
        ${items.isEmpty ? '<p class="opa-muted">No items yet.</p>' : items.asMap().entries.map((e) => _itemRow(e.key, e.value, sections, items.length)).join()}
      </div>'''));

    return buf.toString();
  }

  String _sectionRow(int index, Map<String, dynamic> sec, int total, int sid) {
    final id = sec['id'] is num ? (sec['id'] as num).toInt() : 0;
    final meta = <String>[
      '§${index + 1}',
      if (_fmtDate('${sec['publish_at'] ?? ''}') case final d when d.isNotEmpty)
        'publishes $d',
      if ('${sec['theme'] ?? ''}'.isNotEmpty) 'theme: ${sec['theme']}',
      'layout: ${sec['layout'] ?? 'default'}',
    ].join(' · ');
    return '''<div class="opa-record">
      <div class="opa-record-body">
        <div class="opa-record-title">${OpaDom.esc('${sec['title'] ?? 'Section'}')}</div>
        <div class="opa-record-meta">${OpaDom.esc(meta)}</div>
        ${'${sec['description'] ?? ''}'.isEmpty ? '' : '<div class="opa-record-desc">${OpaDom.esc('${sec['description']}')}</div>'}
      </div>
      <div class="opa-record-actions">
        <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="move-section" data-id="$sid" data-index="$index" data-dir="-1" ${index == 0 ? 'disabled' : ''}>↑</button>
        <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="move-section" data-id="$sid" data-index="$index" data-dir="1" ${index == total - 1 ? 'disabled' : ''}>↓</button>
        <button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-action="edit-section" data-id="$id">Edit</button>
        <button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="delete-section" data-id="$id">Delete</button>
      </div>
    </div>''';
  }

  String _itemRow(int index, Map<String, dynamic> item,
      List<Map<String, dynamic>> sections, int total) {
    final id = item['id'] is num ? (item['id'] as num).toInt() : 0;
    final payload = item['item'] is Map
        ? (item['item'] as Map).cast<String, dynamic>()
        : const <String, dynamic>{};
    final title = _pickTitle(payload);
    final collection = '${item['collection'] ?? ''}';
    final slug = '${item['slug'] ?? ''}';
    final sid = item['section_id'] is num ? (item['section_id'] as num).toInt() : 0;
    final opts = StringBuffer('<option value="">— unsectioned —</option>');
    for (final sec in sections) {
      final secId = sec['id'] is num ? (sec['id'] as num).toInt() : 0;
      opts.write('<option value="$secId" ${secId == sid ? 'selected' : ''}>${OpaDom.esc('${sec['title'] ?? 'Section $secId'}')}</option>');
    }
    return '''<div class="opa-record opa-record--compact">
      <div class="opa-record-body">
        <div class="opa-record-title"><span class="opa-badge">$collection</span> ${OpaDom.esc(title.isEmpty ? slug : title)}</div>
        <div class="opa-record-meta">${OpaDom.esc(slug)}</div>
      </div>
      <div class="opa-record-actions">
        <select class="opa-input opa-input-sm opa-item-section" data-item-id="$id">$opts</select>
        <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="move-item" data-index="$index" data-dir="-1" ${index == 0 ? 'disabled' : ''}>↑</button>
        <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="move-item" data-index="$index" data-dir="1" ${index == total - 1 ? 'disabled' : ''}>↓</button>
        <button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="delete-item" data-id="$id">✕</button>
      </div>
    </div>''';
  }

  // ------------------------------------------------------------------
  // Series editor modal
  // ------------------------------------------------------------------

  void _openSeriesEditor([Map<String, dynamic>? item]) {
    final isNew = item == null;
    final id = item?['id'] is num ? (item!['id'] as num).toInt() : 0;
    OpaModal.show(
      title: isNew ? 'New Series' : 'Edit — ${item['title'] ?? item['slug'] ?? ''}',
      contentHtml: '''<form class="opa-form" data-opa-series-form>
        ${OpaFields.text('title', 'Title', value: '${item?['title'] ?? ''}', required: true)}
        ${OpaFields.text('slug', 'Slug', value: '${item?['slug'] ?? ''}', placeholder: 'auto-generated if empty')}
        ${OpaFields.text('kind', 'Kind', value: '${item?['kind'] ?? 'collection'}')}
        ${OpaFields.textarea('description', 'Description', value: '${item?['description'] ?? ''}')}
        ${OpaFields.select('status', 'Status', {'published': 'Published', 'draft': 'Draft'}, value: '${item?['status'] ?? 'published'}')}
        ${_dateField('publish_at', 'Publish at (UTC, blank = now)', _toLocalInput('${item?['publish_at'] ?? ''}'))}
        ${OpaFields.select('presentation', 'Presentation', {'page': 'Page', 'slideshow': 'Slideshow'}, value: '${item?['presentation'] ?? 'page'}')}
        ${OpaFields.text('theme', 'Theme', value: '${item?['theme'] ?? ''}', placeholder: 'optional css theme name')}
        ${OpaFields.text('featured_image', 'Featured image URL', value: '${item?['featured_image'] ?? ''}')}
        ${OpaFields.text('position', 'Position', value: '${item?['position'] ?? '0'}')}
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
          _save(OpaDom.readForm(form), isNew ? null : id);
        }).toJS);
      },
    );
  }

  // ------------------------------------------------------------------
  // Section editor modal
  // ------------------------------------------------------------------

  void _openSectionEditor(Map<String, dynamic>? sec, int seriesId) {
    final isNew = sec == null;
    final id = sec?['id'] is num ? (sec!['id'] as num).toInt() : 0;
    final layout = '${sec?['layout'] ?? ''}';
    OpaModal.show(
      title: isNew ? 'New Section' : 'Edit — ${sec['title'] ?? ''}',
      contentHtml: '''<form class="opa-form" data-opa-section-form>
        ${OpaFields.text('title', 'Title', value: '${sec?['title'] ?? ''}', required: true)}
        ${OpaFields.textarea('description', 'Description', value: '${sec?['description'] ?? ''}')}
        ${_dateField('publish_at', 'Publish at (UTC, blank = with series)', _toLocalInput('${sec?['publish_at'] ?? ''}'))}
        ${OpaFields.text('theme', 'Theme', value: '${sec?['theme'] ?? ''}', placeholder: 'optional css theme name')}
        ${OpaFields.select('layout', 'Layout', _layouts, value: _layouts.containsKey(layout) ? layout : '')}
        ${OpaFields.text('position', 'Position', value: '${sec?['position'] ?? '0'}')}
        <div class="opa-form-actions">
          <button type="submit" class="opa-btn opa-btn-primary">Save</button>
          <button type="button" class="opa-btn opa-btn-ghost" data-action="close-modal">Cancel</button>
        </div>
      </form>''',
      onReady: (h) {
        OpaModal.wire(h);
        final form = h.querySelector('form[data-opa-section-form]');
        form?.addEventListener('submit', ((web.Event e) {
          e.preventDefault();
          _saveSection(OpaDom.readForm(form), isNew ? null : id, seriesId);
        }).toJS);
      },
    );
  }

  // ------------------------------------------------------------------
  // Mutations
  // ------------------------------------------------------------------

  void _ensureCollectionItems(String collection) {
    if (_collectionItems.containsKey(collection)) return;
    _collectionItems[collection] = [];
    api.getJsonList('/content/$collection?all=1').then((raw) {
      _collectionItems[collection] = raw
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
      if (_detail != null) rerender();
    }).catchError((Object e) {
      TendrilMeshLogger.warn('collection fetch failed: $e');
    });
  }

  /// Title→slug autocomplete for the add-item input.
  String _datalist(String collection) {
    final items = _collectionItems[collection] ?? const [];
    if (items.isEmpty) return '';
    final opts = items.map((i) {
      final slug = '${i['slug'] ?? ''}';
      final title = _pickTitle(i);
      return '<option value="${OpaDom.esc(slug)}">${OpaDom.esc(title.isEmpty ? slug : title)}</option>';
    }).join();
    return '<datalist id="opa-dl-series-item">$opts</datalist>';
  }

  Future<void> _save(Map<String, String> fields, int? id) async {
    try {
      final payload = <String, dynamic>{...fields};
      payload.removeWhere((k, v) => k == 'position' && v == '');
      if (id == null) {
        await api.post('/admin/series', body: payload);
      } else {
        await api.put('/admin/series/$id', body: payload);
      }
      OpaModal.close();
      _detail = null;
      _detailId = null;
      await load();
      rerender();
    } catch (e) {
      TendrilMeshLogger.warn('Series save failed: $e');
      web.window.alert('Save failed: $e');
    }
  }

  Future<void> _saveSection(
      Map<String, String> fields, int? id, int seriesId) async {
    try {
      final payload = <String, dynamic>{...fields};
      if (id == null) {
        await api.post('/admin/series/$seriesId/sections', body: payload);
      } else {
        await api.put('/admin/series-sections/$id', body: payload);
      }
      OpaModal.close();
      await _openDetail(seriesId, refresh: true);
    } catch (e) {
      TendrilMeshLogger.warn('Section save failed: $e');
      web.window.alert('Save failed: $e');
    }
  }

  Future<void> _openDetail(int id, {bool refresh = false}) async {
    _detailId = id;
    _detailLoading = true;
    rerender();
    try {
      _detail = await api.getJson('/admin/series/$id/detail');
      _detailLoading = false;
      await load();
      rerender();
    } catch (e) {
      _detailLoading = false;
      _detail = null;
      _detailId = null;
      TendrilMeshLogger.warn('Series detail failed: $e');
      web.window.alert('Failed to load series: $e');
      rerender();
    }
  }

  Future<void> _deleteSeries(int id) async {
    if (!web.window.confirm('Delete this series and all its sections/items?')) {
      return;
    }
    try {
      await api.delete('/admin/series/$id');
      _detail = null;
      _detailId = null;
      await load();
      rerender();
    } catch (e) {
      TendrilMeshLogger.warn('Series delete failed: $e');
      web.window.alert('Delete failed: $e');
    }
  }

  Future<void> _deleteSection(int id) async {
    final sid = _detailId;
    if (sid == null ||
        !web.window.confirm('Delete this section? Its items become unsectioned.')) {
      return;
    }
    try {
      await api.delete('/admin/series-sections/$id');
      await _openDetail(sid, refresh: true);
    } catch (e) {
      web.window.alert('Delete failed: $e');
    }
  }

  Future<void> _deleteItem(int id) async {
    final sid = _detailId;
    if (sid == null || !web.window.confirm('Remove this item from the series?')) {
      return;
    }
    try {
      await api.delete('/admin/series-items/$id');
      await _openDetail(sid, refresh: true);
    } catch (e) {
      web.window.alert('Delete failed: $e');
    }
  }

  Future<void> _addItem(int seriesId) async {
    final collection = (root.querySelector('#opa-item-collection') as web.HTMLSelectElement?)
        ?.value ??
        '';
    final slug = (root.querySelector('#opa-item-slug') as web.HTMLInputElement?)
            ?.value
            .trim() ??
        '';
    final sectionSel = root.querySelector('#opa-item-section')
        as web.HTMLSelectElement?;
    final sectionId = int.tryParse(sectionSel?.value ?? '');
    if (slug.isEmpty) {
      web.window.alert('Item slug is required');
      return;
    }
    try {
      await api.post('/admin/series/$seriesId/items', body: {
        'collection': collection,
        'slug': slug,
        if (sectionId != null) 'section_id': sectionId,
      });
      await _openDetail(seriesId, refresh: true);
    } catch (e) {
      web.window.alert('Add failed: $e');
    }
  }

  Future<void> _reassignItem(int itemId, String sectionValue) async {
    try {
      await api.put('/admin/series-items/$itemId',
          body: {'section_id': int.tryParse(sectionValue)});
      final sid = _detailId;
      if (sid != null) await _openDetail(sid, refresh: true);
    } catch (e) {
      web.window.alert('Update failed: $e');
    }
  }

  /// Swap positions of adjacent entries and persist both.
  Future<void> _moveEntry(
      List<Map<String, dynamic>> entries, int index, int dir,
      {required String kind, int? seriesId}) async {
    final j = index + dir;
    if (j < 0 || j >= entries.length) return;
    final a = entries[index];
    final b = entries[j];
    final posA = a['position'] is num ? (a['position'] as num).toInt() : index;
    final posB = b['position'] is num ? (b['position'] as num).toInt() : j;
    try {
      if (kind == 'section') {
        await api.put('/admin/series-sections/${a['id']}', body: {'position': posB});
        await api.put('/admin/series-sections/${b['id']}', body: {'position': posA});
      } else {
        await api.put('/admin/series-items/${a['id']}', body: {'position': posB});
        await api.put('/admin/series-items/${b['id']}', body: {'position': posA});
      }
      if (seriesId != null) await _openDetail(seriesId, refresh: true);
    } catch (e) {
      web.window.alert('Reorder failed: $e');
    }
  }

  // ------------------------------------------------------------------
  // Mount
  // ------------------------------------------------------------------

  @override
  void mount() {
    root.addEventListener('click', ((web.Event e) {
      final t = e.target as web.Element?;
      final el = t?.closest(
          '[data-action="new-series"], [data-action="edit-series"], [data-action="manage-series"], [data-action="delete-series"], [data-action="series-back"], [data-action="new-section"], [data-action="edit-section"], [data-action="delete-section"], [data-action="add-item"], [data-action="delete-item"], [data-action="move-section"], [data-action="move-item"]');
      if (el == null) return;
      e.preventDefault();
      final action = el.getAttribute('data-action') ?? '';
      final id = int.tryParse(el.getAttribute('data-id') ?? '') ?? 0;
      switch (action) {
        case 'new-series':
          _openSeriesEditor();
        case 'edit-series':
          final match = _series.where((s) => s['id'] == id).firstOrNull;
          _openSeriesEditor(match ?? _detail?['series'] as Map<String, dynamic>?);
        case 'manage-series':
          _openDetail(id);
        case 'delete-series':
          _deleteSeries(id);
        case 'series-back':
          _detail = null;
          _detailId = null;
          rerender();
        case 'new-section':
          _openSectionEditor(null, id);
        case 'edit-section':
          final sections = (_detail?['sections'] as List? ?? const [])
              .whereType<Map>()
              .map((m) => m.cast<String, dynamic>())
              .toList();
          final sec = sections.where((s) => s['id'] == id).firstOrNull;
          if (sec != null) _openSectionEditor(sec, _detailId ?? 0);
        case 'delete-section':
          _deleteSection(id);
        case 'add-item':
          _addItem(id);
        case 'delete-item':
          _deleteItem(id);
        case 'move-section':
          final sections = (_detail?['sections'] as List? ?? const [])
              .whereType<Map>()
              .map((m) => m.cast<String, dynamic>())
              .toList();
          _moveEntry(sections, int.parse(el.getAttribute('data-index') ?? '0'),
              int.parse(el.getAttribute('data-dir') ?? '0'),
              kind: 'section', seriesId: _detailId);
        case 'move-item':
          final items = (_detail?['items'] as List? ?? const [])
              .whereType<Map>()
              .map((m) => m.cast<String, dynamic>())
              .toList();
          _moveEntry(items, int.parse(el.getAttribute('data-index') ?? '0'),
              int.parse(el.getAttribute('data-dir') ?? '0'),
              kind: 'item', seriesId: _detailId);
      }
    }).toJS);

    // Collection picker swaps the slug datalist; section selects reassign.
    root.addEventListener('change', ((web.Event e) {
      final t = e.target as web.Element?;
      final colSel = t?.closest('#opa-item-collection');
      if (colSel is web.HTMLSelectElement) {
        _itemCollection = colSel.value;
        _ensureCollectionItems(_itemCollection);
        rerender();
        return;
      }
      final sel = t?.closest('.opa-item-section');
      if (sel == null) return;
      final itemId = int.tryParse(sel.getAttribute('data-item-id') ?? '');
      if (itemId != null) {
        _reassignItem(itemId, sel is web.HTMLSelectElement ? sel.value : '');
      }
    }).toJS);
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------

  static String _dateField(String name, String label, String value) =>
      '''<div class="opa-field">
        <label class="opa-field-label">${OpaDom.esc(label)}</label>
        <input type="datetime-local" name="$name" class="opa-input" value="${OpaDom.esc(value)}">
      </div>''';

  /// '2026-09-07 13:45:00' → '2026-09-07T13:45' for datetime-local inputs.
  static String _toLocalInput(String stored) {
    final v = stored.trim();
    if (v.isEmpty) return '';
    final normalized = v.replaceFirst(' ', 'T');
    return normalized.length > 16 ? normalized.substring(0, 16) : normalized;
  }

  /// '2026-09-07 13:45:00' → '2026-09-07 13:45' for display.
  static String _fmtDate(String stored) {
    final v = stored.trim();
    if (v.isEmpty) return '';
    return v.length > 16 ? v.substring(0, 16) : v;
  }

  static String _pickTitle(Map<String, dynamic> payload) {
    for (final k in ['title', 'name']) {
      final v = payload[k];
      if (v != null && '$v'.isNotEmpty) return '$v';
    }
    final meta = payload['metadata'];
    if (meta is Map) {
      for (final k in ['title', 'name']) {
        final v = meta[k];
        if (v != null && '$v'.isNotEmpty) return '$v';
      }
    }
    return '';
  }
}
