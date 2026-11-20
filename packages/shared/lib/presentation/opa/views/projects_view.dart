library trellis_shared.presentation.opa.views;

import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../infrastructure/logger.dart';
import '../../opa/opa_view.dart';
import '../../opa/ui_kit.dart';

/// Projects tab — portfolio project tiles opening a workspace detail
/// screen with tabs:
///
///   Settings   — summary, edit modal, has_blog + is_public toggles
///                (private overrides everything in the project)
///   Blog       — project blog posts (only when has_blog is on)
///   Gallery    — media items tagged to the project
///   Milestones — project milestones (shared milestones table)
///   Outcomes   — pick outcome types; each enabled outcome adds its own
///                tab for linking content items (songs, photos, ...)
class OpaProjectsView extends OpaView {
  /// Outcome type → label + default content collection for links.
  static const _outcomeTypes = {
    'songs': {'label': 'Songs', 'collection': 'songs'},
    'photos': {'label': 'Photos', 'collection': 'gallery'},
    'videos': {'label': 'Videos', 'collection': 'gallery'},
    'stories': {'label': 'Stories', 'collection': 'blog'},
    'events': {'label': 'Events', 'collection': 'events'},
    'series': {'label': 'Series', 'collection': 'series'},
    'merch': {'label': 'Products', 'collection': 'merch'},
  };

  static const _milestoneStatuses = {
    'pending': 'Pending',
    'in-progress': 'In progress',
    'done': 'Done',
    'cancelled': 'Cancelled',
  };

  List<Map<String, dynamic>> _items = [];
  String? _error;
  String _filter = '';

  // Workspace state — non-null while a project detail is open.
  String? _slug;
  Map<String, dynamic>? _ws;
  bool _wsLoading = false;
  String _tab = 'settings';

  /// Cached collection items powering the slug-picker datalists.
  final Map<String, List<Map<String, dynamic>>> _collectionItems = {};

  Map<String, dynamic> get _project =>
      (_ws?['project'] as Map?)?.cast<String, dynamic>() ??
      const <String, dynamic>{};
  Map<String, dynamic> get _settings =>
      (_ws?['settings'] as Map?)?.cast<String, dynamic>() ??
      const <String, dynamic>{};
  List<String> get _outcomes =>
      (_settings['outcomes'] as List? ?? const [])
          .map((e) => '$e')
          .toList();

  @override
  Future<void> load() async {
    try {
      final data = await api.getJson('/content/projects?all=1');
      final raw = data['items'];
      _items = raw is List
          ? raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
          : [];
      _error = null;
    } catch (e) {
      _error = 'Failed to load projects: $e';
      TrellisLogger.warn(_error!);
    }
  }

  // ------------------------------------------------------------------
  // Render — list vs workspace
  // ------------------------------------------------------------------

  @override
  String render() {
    if (_slug != null) return _renderWorkspace();
    return _renderList();
  }

  String _renderList() {
    final buf = StringBuffer();
    buf.write(OpaWidgets.pageHeader('🚀 Projects',
        subtitle: 'Creative projects — blogs, galleries, milestones and outcomes',
        actions: OpaWidgets.button('New Project', action: 'new-project')));

    buf.write('''
      <div class="opa-toolbar">
        <input type="search" class="opa-input opa-search" placeholder="Filter projects…"
               data-action-input="filter" value="${OpaDom.esc(_filter)}">
        <span class="opa-count">${_visible.length} project${_visible.length == 1 ? '' : 's'}</span>
      </div>''');

    if (_error != null) {
      buf.write(OpaWidgets.card('<p class="opa-error">${OpaDom.esc(_error!)}</p>'));
    } else if (_visible.isEmpty) {
      buf.write(OpaWidgets.emptyState(
          _items.isEmpty ? 'No projects yet — create the first one.' : 'No matches.'));
    } else {
      buf.write('<div class="opa-tile-grid">');
      for (final item in _visible) {
        buf.write(_tile(item));
      }
      buf.write('</div>');
    }
    return buf.toString();
  }

  List<Map<String, dynamic>> get _visible {
    if (_filter.isEmpty) return _items;
    final q = _filter.toLowerCase();
    return _items.where((i) {
      return _titleOf(i).toLowerCase().contains(q) ||
          '${i['slug'] ?? ''}'.toLowerCase().contains(q);
    }).toList();
  }

  String _titleOf(Map<String, dynamic> item) =>
      '${item['title'] ?? item['name'] ?? 'Untitled'}';

  String _tile(Map<String, dynamic> item) {
    final slug = '${item['slug'] ?? ''}';
    final title = _titleOf(item);
    final image = '${item['image'] ?? item['featured_image'] ?? ''}';
    final status = '${item['status'] ?? 'published'}';
    final isPublic = _boolish(item['is_public'] ?? true);
    final meta = <String>[
      '${item['project_type'] ?? 'project'}',
      if (status != 'published') status,
      if (!isPublic) 'private',
      if (_boolish(item['has_blog'])) 'blog',
    ].join(' · ');

    final img = image.isEmpty
        ? '<div class="opa-tile-thumb opa-tile-thumb--empty">🚀</div>'
        : '<img class="opa-tile-thumb" src="${OpaDom.esc(image)}" alt="" loading="lazy">';

    return '''<div class="opa-tile" data-action="open-project" data-slug="${OpaDom.esc(slug)}" style="cursor:pointer">
      $img
      <div class="opa-tile-body">
        <div class="opa-tile-title">${OpaDom.esc(title)}</div>
        <div class="opa-tile-meta">${OpaDom.esc(meta)}</div>
      </div>
    </div>''';
  }

  // ------------------------------------------------------------------
  // Workspace render
  // ------------------------------------------------------------------

  String _renderWorkspace() {
    final buf = StringBuffer();
    final title = _titleOf(_project).isEmpty
        ? 'Project'
        : _titleOf(_project);
    buf.write(OpaWidgets.pageHeader('🚀 $title',
        subtitle: 'Project workspace',
        actions: '<div class="opa-header-actions">'
            '<button type="button" class="opa-btn opa-btn-ghost" data-action="close-project">← All projects</button>'
            '<a class="opa-btn opa-btn-ghost" href="/projects/${OpaDom.esc(_slug ?? '')}" target="_blank" rel="noopener">Open ↗</a>'
            '</div>'));

    if (_wsLoading || _ws == null) {
      buf.write(OpaWidgets.card('<p class="opa-muted">Loading workspace…</p>'));
      return buf.toString();
    }

    // Tab bar — settings/blog/gallery/milestones + one per outcome.
    final tabs = <({String id, String label})>[
      (id: 'settings', label: '⚙️ Settings'),
      if (_boolish(_settings['has_blog'])) (id: 'blog', label: '📝 Blog'),
      (id: 'gallery', label: '🖼️ Gallery'),
      (id: 'milestones', label: '🎯 Milestones'),
      (id: 'outcomes', label: '✨ Outcomes'),
      for (final o in _outcomes)
        (id: 'outcome-$o', label: '${_outcomeTypes[o]?['label'] ?? o}'),
    ];
    final active = tabs.any((t) => t.id == _tab) ? _tab : 'settings';
    buf.write('<div class="opa-tabs">');
    for (final t in tabs) {
      buf.write('<button type="button" class="opa-tab ${t.id == active ? 'opa-tab--active' : ''}" '
          'data-action="proj-tab" data-tab="${t.id}">${OpaDom.esc(t.label)}</button>');
    }
    buf.write('</div>');

    switch (active) {
      case 'settings':
        buf.write(_settingsTab());
      case 'blog':
        buf.write(_blogTab());
      case 'gallery':
        buf.write(_galleryTab());
      case 'milestones':
        buf.write(_milestonesTab());
      case 'outcomes':
        buf.write(_outcomesTab());
      default:
        if (active.startsWith('outcome-')) {
          buf.write(_outcomeTab(active.substring(8)));
        }
    }
    return buf.toString();
  }

  // ------------------------------------------------------------------
  // Settings tab
  // ------------------------------------------------------------------

  String _settingsTab() {
    final p = _project;
    final buf = StringBuffer();

    String row(String label, String value) =>
        '<div class="opa-kv"><span class="opa-kv-k">${OpaDom.esc(label)}</span>'
        '<span class="opa-kv-v">${OpaDom.esc(value.isEmpty ? '—' : value)}</span></div>';

    buf.write(OpaWidgets.card('''
      <div class="opa-card-head">
        <h3 class="opa-card-title">Project summary</h3>
        <div>
          <button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-action="edit-project">Edit details</button>
          <button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="delete-project">Delete</button>
        </div>
      </div>
      <div class="opa-kv-grid">
        ${row('Title', _titleOf(p))}
        ${row('Slug', '${p['slug'] ?? ''}')}
        ${row('Type', '${p['project_type'] ?? '—'}')}
        ${row('Status', '${p['status'] ?? 'published'}')}
        ${row('Date', '${p['date'] ?? p['created_at'] ?? ''}')}
        ${row('Excerpt', '${p['excerpt'] ?? ''}')}
      </div>
      ${'${p['image'] ?? ''}'.isEmpty ? '' : '<img class="opa-proj-image" src="${OpaDom.esc('${p['image']}')}" alt="" loading="lazy">'}
    '''));

    final hasBlog = _boolish(_settings['has_blog']);
    final isPublic = _boolish(_settings['is_public']);
    buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Visibility &amp; tools</h3>
      <div class="opa-field">
        <label class="opa-field-label">Associated blog</label>
        <label class="opa-field opa-field--inline">
          <input type="checkbox" data-proj-toggle="has_blog" ${hasBlog ? 'checked' : ''}>
          <span>This project has a blog (enables the Blog tab)</span>
        </label>
      </div>
      <div class="opa-field">
        <label class="opa-field-label">Public</label>
        <select class="opa-input" data-proj-toggle="is_public">
          <option value="true" ${isPublic ? 'selected' : ''}>Public — items use their own privacy</option>
          <option value="false" ${!isPublic ? 'selected' : ''}>Private — hides everything in this project</option>
        </select>
      </div>
      <p class="opa-muted">Private overrides everything: blog posts, gallery media, milestones visibility and outcome links are all hidden from public APIs while the project is private.</p>
    '''));
    return buf.toString();
  }

  // ------------------------------------------------------------------
  // Blog tab
  // ------------------------------------------------------------------

  String _blogTab() {
    final buf = StringBuffer();
    if (!_boolish(_settings['has_blog'])) {
      buf.write(OpaWidgets.card(
          '<p class="opa-muted">This project has no blog — enable “Associated blog” in Settings.</p>'));
      return buf.toString();
    }
    final posts = (_ws?['blog'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    buf.write(OpaWidgets.card('''
      <div class="opa-card-head">
        <h3 class="opa-card-title">Blog posts (${posts.length})</h3>
        <button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-action="new-post">+ New post</button>
      </div>
      ${posts.isEmpty ? '<p class="opa-muted">No posts yet — write the first one.</p>' : ''}
      <div class="opa-record-list">
        ${posts.map(_postRow).join()}
      </div>'''));
    return buf.toString();
  }

  String _postRow(Map<String, dynamic> post) {
    final slug = '${post['slug'] ?? ''}';
    final status = '${post['status'] ?? 'published'}';
    final pub = _boolish(post['is_public'] ?? true);
    return '''<div class="opa-record">
      <div class="opa-record-body">
        <div class="opa-record-title">${OpaDom.esc(_titleOf(post))}</div>
        <div class="opa-record-meta">${OpaDom.esc(slug)} · $status${pub ? '' : ' · private'}</div>
      </div>
      <div class="opa-record-actions">
        <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="edit-post" data-slug="${OpaDom.esc(slug)}">Edit</button>
        <button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="delete-post" data-slug="${OpaDom.esc(slug)}">Delete</button>
      </div>
    </div>''';
  }

  // ------------------------------------------------------------------
  // Gallery tab
  // ------------------------------------------------------------------

  String _galleryTab() {
    _ensureCollectionItems('gallery');
    final buf = StringBuffer();
    final items = (_ws?['gallery'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    buf.write(OpaWidgets.card('''
      <div class="opa-card-head">
        <h3 class="opa-card-title">Project media (${items.length})</h3>
      </div>
      <div class="opa-item-add">
        <input id="opa-gal-slug" class="opa-input opa-input-sm" list="opa-dl-gallery" placeholder="pick or type a gallery item" type="text">
        ${_datalist('gallery')}
        <button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-action="link-gallery">+ Link media</button>
      </div>
      <p class="opa-muted">Pick a gallery item to link it to this project — it appears here and on the public project page. Media created elsewhere shows up once tagged.</p>
      <div class="opa-gallery-grid">
        ${items.isEmpty ? '<p class="opa-muted">No media linked yet.</p>' : items.map(_galleryTile).join()}
      </div>'''));
    return buf.toString();
  }

  String _galleryTile(Map<String, dynamic> item) {
    final slug = '${item['slug'] ?? ''}';
    final image = '${item['image'] ?? item['imageUrl'] ?? item['image_url'] ?? item['featured_image'] ?? ''}';
    final title = _titleOf(item);
    final img = image.isEmpty
        ? '<div class="opa-gallery-thumb opa-gallery-thumb--empty">🖼️</div>'
        : '<img class="opa-gallery-thumb" src="${OpaDom.esc(image)}" alt="" loading="lazy">';
    return '''<div class="opa-gallery-item">
      $img
      <div class="opa-gallery-caption">${OpaDom.esc(title.isEmpty ? slug : title)}</div>
      <button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="unlink-gallery" data-slug="${OpaDom.esc(slug)}">Unlink</button>
    </div>''';
  }

  // ------------------------------------------------------------------
  // Milestones tab
  // ------------------------------------------------------------------

  String _milestonesTab() {
    final buf = StringBuffer();
    final rows = (_ws?['milestones'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    buf.write(OpaWidgets.card('''
      <div class="opa-card-head">
        <h3 class="opa-card-title">Milestones (${rows.length})</h3>
        <button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-action="new-milestone">+ Milestone</button>
      </div>
      ${rows.isEmpty ? '<p class="opa-muted">No milestones yet.</p>' : ''}
      <div class="opa-record-list">
        ${rows.map(_milestoneRow).join()}
      </div>'''));
    return buf.toString();
  }

  String _milestoneRow(Map<String, dynamic> m) {
    final id = m['id'] is num ? (m['id'] as num).toInt() : 0;
    final status = '${m['status'] ?? 'pending'}';
    final opts = _milestoneStatuses.entries
        .map((e) => '<option value="${e.key}" ${e.key == status ? 'selected' : ''}>${e.value}</option>')
        .join();
    final meta = <String>[
      if ('${m['due_date'] ?? ''}'.isNotEmpty) 'due ${m['due_date']}',
      if ('${m['description'] ?? ''}'.isNotEmpty) '${m['description']}',
    ].join(' · ');
    return '''<div class="opa-record">
      <div class="opa-record-body">
        <div class="opa-record-title">${OpaDom.esc('${m['title'] ?? 'Milestone'}')}</div>
        <div class="opa-record-meta">${OpaDom.esc(meta)}</div>
      </div>
      <div class="opa-record-actions">
        <select class="opa-input opa-input-sm" data-milestone-status="$id">$opts</select>
        <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="edit-milestone" data-id="$id">Edit</button>
        <button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="delete-milestone" data-id="$id">✕</button>
      </div>
    </div>''';
  }

  // ------------------------------------------------------------------
  // Outcomes tab + per-outcome tabs
  // ------------------------------------------------------------------

  String _outcomesTab() {
    final buf = StringBuffer();
    final selected = _outcomes.toSet();
    buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Project outcomes</h3>
      <p class="opa-muted">An outcome is a kind of result this project produces. Enabling one adds a tab for managing its content — e.g. Songs links songs, Photos links gallery media.</p>
      <div class="opa-outcome-grid">
        ${_outcomeTypes.entries.map((e) {
          final key = e.key;
          final label = '${e.value['label']}';
          return '''<label class="opa-outcome-card ${selected.contains(key) ? 'opa-outcome-card--on' : ''}">
            <input type="checkbox" data-outcome="${OpaDom.esc(key)}" ${selected.contains(key) ? 'checked' : ''}>
            <span class="opa-outcome-label">${OpaDom.esc(label)}</span>
          </label>''';
        }).join()}
      </div>'''));
    return buf.toString();
  }

  String _outcomeTab(String outcome) {
    final buf = StringBuffer();
    final type = _outcomeTypes[outcome];
    final label = '${type?['label'] ?? outcome}';
    final collection = '${type?['collection'] ?? 'gallery'}';
    final links = (_ws?['links'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .where((l) => '${l['outcome'] ?? ''}' == outcome)
        .toList();
    _ensureCollectionItems(collection);

    buf.write(OpaWidgets.card('''
      <div class="opa-card-head">
        <h3 class="opa-card-title">$label (${links.length})</h3>
      </div>
      <div class="opa-item-add">
        <input class="opa-input opa-input-sm opa-link-slug" list="opa-dl-$collection" placeholder="pick or type a $collection item" type="text">
        ${_datalist(collection)}
        <button type="button" class="opa-btn opa-btn-primary opa-btn-sm" data-action="add-link" data-outcome="${OpaDom.esc(outcome)}" data-collection="${OpaDom.esc(collection)}">+ Link</button>
      </div>
      <p class="opa-muted">Pick a $collection item to link it as a $label outcome — it appears here and feeds the project's public outcome surfaces.</p>
      <div class="opa-record-list">
        ${links.isEmpty ? '<p class="opa-muted">Nothing linked yet.</p>' : links.asMap().entries.map((e) => _linkRow(e.key, e.value, links.length)).join()}
      </div>'''));
    return buf.toString();
  }

  String _linkRow(int index, Map<String, dynamic> link, int total) {
    final id = link['id'] is num ? (link['id'] as num).toInt() : 0;
    final item = (link['item'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final title = _titleOf(item).isEmpty ? '${link['slug']}' : _titleOf(item);
    return '''<div class="opa-record opa-record--compact">
      <div class="opa-record-body">
        <div class="opa-record-title"><span class="opa-badge">${OpaDom.esc('${link['collection'] ?? ''}')}</span> ${OpaDom.esc(title)}</div>
        <div class="opa-record-meta">${OpaDom.esc('${link['slug'] ?? ''}')} · pos ${link['position'] ?? index}</div>
      </div>
      <div class="opa-record-actions">
        <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="move-link" data-id="$id" data-dir="-1" ${index == 0 ? 'disabled' : ''}>↑</button>
        <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="move-link" data-id="$id" data-dir="1" ${index == total - 1 ? 'disabled' : ''}>↓</button>
        <button type="button" class="opa-btn opa-btn-danger opa-btn-sm" data-action="delete-link" data-id="$id">✕</button>
      </div>
    </div>''';
  }

  // ------------------------------------------------------------------
  // Modals
  // ------------------------------------------------------------------

  void _openProjectEditor([Map<String, dynamic>? item]) {
    final isNew = item == null;
    final slug = '${item?['slug'] ?? ''}';
    OpaModal.show(
      title: isNew ? 'New Project' : 'Edit — ${_titleOf(item)}',
      size: 'large',
      contentHtml: '''<form class="opa-form" data-opa-proj-form>
        ${OpaFields.text('title', 'Title', value: '${item?['title'] ?? ''}', required: true)}
        ${OpaFields.text('slug', 'Slug', value: slug, placeholder: 'auto-generated if empty')}
        ${OpaFields.text('project_type', 'Type', value: '${item?['project_type'] ?? ''}', placeholder: 'e.g. photography, music, landscaping')}
        ${OpaFields.text('date', 'Date', value: '${item?['date'] ?? ''}')}
        ${OpaFields.text('image', 'Image URL', value: '${item?['image'] ?? item?['featured_image'] ?? ''}')}
        ${OpaFields.textarea('excerpt', 'Excerpt', value: '${item?['excerpt'] ?? ''}')}
        ${OpaRichEditor.field('Body', 'body', html: '${item?['body'] ?? ''}')}
        ${OpaFields.select('status', 'Status', {'published': 'Published', 'draft': 'Draft'}, value: '${item?['status'] ?? 'published'}')}
        <div class="opa-form-actions">
          <button type="submit" class="opa-btn opa-btn-primary">Save</button>
          <button type="button" class="opa-btn opa-btn-ghost" data-action="close-modal">Cancel</button>
        </div>
      </form>''',
      onReady: (h) {
        OpaModal.wire(h);
        OpaRichEditor.mount(h);
        final form = h.querySelector('form[data-opa-proj-form]');
        form?.addEventListener('submit', ((web.Event e) {
          e.preventDefault();
          _saveProject(OpaDom.readForm(form), isNew ? null : slug);
        }).toJS);
      },
    );
  }

  void _openPostEditor([Map<String, dynamic>? post]) {
    final isNew = post == null;
    final slug = '${post?['slug'] ?? ''}';
    OpaModal.show(
      title: isNew ? 'New Blog Post' : 'Edit — ${_titleOf(post)}',
      size: 'large',
      contentHtml: '''<form class="opa-form" data-opa-post-form>
        ${OpaFields.text('title', 'Title', value: '${post?['title'] ?? ''}', required: true)}
        ${OpaFields.text('slug', 'Slug', value: slug, placeholder: 'auto-generated if empty')}
        ${OpaFields.textarea('excerpt', 'Excerpt', value: '${post?['excerpt'] ?? ''}')}
        ${OpaRichEditor.field('Body', 'body', html: '${post?['body'] ?? ''}')}
        ${OpaFields.select('status', 'Status', {'published': 'Published', 'draft': 'Draft'}, value: '${post?['status'] ?? 'published'}')}
        ${OpaFields.select('is_public', 'Visibility', {'true': 'Public', 'false': 'Private'}, value: _boolish(post?['is_public'] ?? true) ? 'true' : 'false')}
        <div class="opa-form-actions">
          <button type="submit" class="opa-btn opa-btn-primary">Save</button>
          <button type="button" class="opa-btn opa-btn-ghost" data-action="close-modal">Cancel</button>
        </div>
      </form>''',
      onReady: (h) {
        OpaModal.wire(h);
        OpaRichEditor.mount(h);
        final form = h.querySelector('form[data-opa-post-form]');
        form?.addEventListener('submit', ((web.Event e) {
          e.preventDefault();
          _savePost(OpaDom.readForm(form), isNew ? null : slug);
        }).toJS);
      },
    );
  }

  void _openMilestoneEditor([Map<String, dynamic>? m]) {
    final isNew = m == null;
    final id = m?['id'] is num ? (m!['id'] as num).toInt() : 0;
    OpaModal.show(
      title: isNew ? 'New Milestone' : 'Edit Milestone',
      contentHtml: '''<form class="opa-form" data-opa-ms-form>
        ${OpaFields.text('title', 'Title', value: '${m?['title'] ?? ''}', required: true)}
        ${OpaFields.text('due_date', 'Due date', value: '${m?['due_date'] ?? ''}', placeholder: 'YYYY-MM-DD')}
        ${OpaFields.textarea('description', 'Description', value: '${m?['description'] ?? ''}')}
        ${OpaFields.select('status', 'Status', _milestoneStatuses, value: '${m?['status'] ?? 'pending'}')}
        <div class="opa-form-actions">
          <button type="submit" class="opa-btn opa-btn-primary">Save</button>
          <button type="button" class="opa-btn opa-btn-ghost" data-action="close-modal">Cancel</button>
        </div>
      </form>''',
      onReady: (h) {
        OpaModal.wire(h);
        final form = h.querySelector('form[data-opa-ms-form]');
        form?.addEventListener('submit', ((web.Event e) {
          e.preventDefault();
          _saveMilestone(OpaDom.readForm(form), isNew ? null : id);
        }).toJS);
      },
    );
  }

  // ------------------------------------------------------------------
  // Slug pickers — fetch collection items once, offer title→slug
  // autocomplete via <datalist> so admins never type slugs.
  // ------------------------------------------------------------------

  void _ensureCollectionItems(String collection) {
    if (_collectionItems.containsKey(collection)) return;
    _collectionItems[collection] = [];
    // 'series' is a pseudo-collection backed by the series table.
    final future = collection == 'series'
        ? api.getJson('/admin/series?per_page=100').then((data) {
            final raw = data['data'] ?? data['items'] ?? data['series'];
            return raw is List ? raw : const [];
          })
        : api.getJsonList('/content/$collection?all=1');
    future.then((raw) {
      _collectionItems[collection] = raw
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
      if (_slug != null) rerender();
    }).catchError((Object e) {
      TrellisLogger.warn('collection fetch failed: $e');
    });
  }

  String _datalist(String collection) {
    final items = _collectionItems[collection] ?? const [];
    if (items.isEmpty) return '';
    final opts = items.map((i) {
      final slug = '${i['slug'] ?? ''}';
      final title = _titleOf(i);
      return '<option value="${OpaDom.esc(slug)}">${OpaDom.esc(title.isEmpty ? slug : title)}</option>';
    }).join();
    return '<datalist id="opa-dl-$collection">$opts</datalist>';
  }

  // ------------------------------------------------------------------
  // Mutations
  // ------------------------------------------------------------------

  Future<void> _openProject(String slug) async {
    _slug = slug;
    _ws = null;
    _wsLoading = true;
    _tab = 'settings';
    rerender();
    try {
      _ws = await api.getJson('/admin/projects/$slug/workspace');
      _wsLoading = false;
      rerender();
    } catch (e) {
      _wsLoading = false;
      _slug = null;
      TrellisLogger.warn('Project workspace failed: $e');
      web.window.alert('Failed to load project: $e');
      rerender();
    }
  }

  /// Project payload for the editor — workspace data plus the
  /// authoritative status from the list row.
  Map<String, dynamic> _editorItem() {
    final merged = Map<String, dynamic>.from(_project);
    final row = _items.where((i) => '${i['slug']}' == _slug).firstOrNull;
    merged['status'] = '${row?['status'] ?? merged['status'] ?? 'published'}';
    return merged;
  }

  /// PUT the whole project payload (content store upserts by slug).
  Future<void> _putProject(Map<String, dynamic> changes) async {
    final slug = _slug;
    if (slug == null) return;
    final payload = Map<String, dynamic>.from(_project);
    payload.addAll(changes);
    // Keep the authoritative status from the list row if present.
    final row = _items.where((i) => '${i['slug']}' == slug).firstOrNull;
    payload['status'] = '${row?['status'] ?? payload['status'] ?? 'published'}';
    await api.put('/content/projects/$slug', body: payload);
    await _refreshWorkspace();
  }

  Future<void> _refreshWorkspace() async {
    final slug = _slug;
    if (slug == null) return;
    try {
      _ws = await api.getJson('/admin/projects/$slug/workspace');
      await load();
      rerender();
    } catch (e) {
      TrellisLogger.warn('Workspace refresh failed: $e');
    }
  }

  Future<void> _saveProject(Map<String, String> fields, String? slug) async {
    try {
      final payload = <String, dynamic>{...fields};
      payload['is_public'] = _boolish(_settings['is_public']);
      payload['has_blog'] = _boolish(_settings['has_blog']);
      payload['outcomes'] = _outcomes;
      if (slug == null) {
        await api.post('/content/projects', body: payload);
        OpaModal.close();
        await load();
        rerender();
      } else {
        final merged = Map<String, dynamic>.from(_project);
        merged.addAll(payload);
        final row = _items.where((i) => '${i['slug']}' == slug).firstOrNull;
        merged['status'] = '${row?['status'] ?? merged['status'] ?? 'published'}';
        await api.put('/content/projects/$slug', body: merged);
        OpaModal.close();
        await _refreshWorkspace();
      }
    } catch (e) {
      TrellisLogger.warn('Project save failed: $e');
      web.window.alert('Save failed: $e');
    }
  }

  Future<void> _savePost(Map<String, String> fields, String? slug) async {
    final projectSlug = _slug;
    if (projectSlug == null) return;
    try {
      if (slug == null) {
        await api.post('/admin/projects/$projectSlug/items', body: {
          'collection': 'blog',
          'data': {...fields},
        });
        OpaModal.close();
      } else {
        // Edit: PUT the full item back, preserving project_slug + extras.
        final existing = ((_ws?['blog'] as List? ?? const [])
                .whereType<Map>()
                .map((e) => e.cast<String, dynamic>())
                .where((p) => '${p['slug']}' == slug))
            .firstOrNull ??
            <String, dynamic>{};
        final payload = Map<String, dynamic>.from(existing);
        payload.addAll(fields);
        payload['project_slug'] = projectSlug;
        payload['slug'] = slug;
        await api.put('/content/blog/$slug', body: payload);
        OpaModal.close();
      }
      await _refreshWorkspace();
    } catch (e) {
      TrellisLogger.warn('Post save failed: $e');
      web.window.alert('Save failed: $e');
    }
  }

  Future<void> _deletePost(String slug) async {
    if (!web.window.confirm('Delete this post?')) return;
    try {
      await api.delete('/content/blog/$slug');
      await _refreshWorkspace();
    } catch (e) {
      web.window.alert('Delete failed: $e');
    }
  }

  Future<void> _linkGallery() async {
    final slug = _slug;
    if (slug == null) return;
    final input = root.querySelector('#opa-gal-slug') as web.HTMLInputElement?;
    final itemSlug = input?.value.trim() ?? '';
    if (itemSlug.isEmpty) {
      web.window.alert('Item slug is required');
      return;
    }
    try {
      await api.post('/admin/projects/$slug/items',
          body: {'collection': 'gallery', 'slug': itemSlug});
      await _refreshWorkspace();
    } catch (e) {
      web.window.alert('Link failed: $e');
    }
  }

  Future<void> _unlinkGallery(String itemSlug) async {
    final slug = _slug;
    if (slug == null) return;
    try {
      await api.delete('/admin/projects/$slug/items'
          '?collection=gallery&slug=${Uri.encodeComponent(itemSlug)}');
      await _refreshWorkspace();
    } catch (e) {
      web.window.alert('Unlink failed: $e');
    }
  }

  Future<void> _saveMilestone(Map<String, String> fields, int? id) async {
    final projectSlug = _slug;
    if (projectSlug == null) return;
    try {
      if (id == null) {
        await api.post('/admin/milestones',
            body: {'project_slug': projectSlug, ...fields});
        OpaModal.close();
      } else {
        await api.put('/admin/milestones/$id', body: {...fields});
        OpaModal.close();
      }
      await _refreshWorkspace();
    } catch (e) {
      TrellisLogger.warn('Milestone save failed: $e');
      web.window.alert('Save failed: $e');
    }
  }

  Future<void> _deleteMilestone(int id) async {
    if (!web.window.confirm('Delete this milestone?')) return;
    try {
      await api.delete('/admin/milestones/$id');
      await _refreshWorkspace();
    } catch (e) {
      web.window.alert('Delete failed: $e');
    }
  }

  Future<void> _setOutcome(String key, bool enabled) async {
    final current = _outcomes.toSet();
    if (enabled) {
      current.add(key);
    } else {
      current.remove(key);
    }
    try {
      await _putProject({'outcomes': current.toList()});
    } catch (e) {
      web.window.alert('Update failed: $e');
    }
  }

  Future<void> _addLink(String outcome, String collection) async {
    final projectSlug = _slug;
    if (projectSlug == null) return;
    final input = root.querySelector('.opa-link-slug') as web.HTMLInputElement?;
    final itemSlug = input?.value.trim() ?? '';
    if (itemSlug.isEmpty) {
      web.window.alert('Item slug is required');
      return;
    }
    try {
      await api.post('/admin/projects/$projectSlug/links', body: {
        'outcome': outcome,
        'collection': collection,
        'slug': itemSlug,
      });
      await _refreshWorkspace();
    } catch (e) {
      web.window.alert('Link failed: $e');
    }
  }

  Future<void> _deleteLink(int id) async {
    if (!web.window.confirm('Remove this link?')) return;
    try {
      await api.delete('/admin/project-links/$id');
      await _refreshWorkspace();
    } catch (e) {
      web.window.alert('Delete failed: $e');
    }
  }

  Future<void> _moveLink(int id, int dir) async {
    final outcome = _tab.startsWith('outcome-')
        ? _tab.substring(8)
        : '';
    final links = ((_ws?['links'] as List? ?? const [])
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .where((l) => '${l['outcome'] ?? ''}' == outcome)
            .toList());
    final index = links.indexWhere((l) => l['id'] == id);
    final j = index + dir;
    if (index < 0 || j < 0 || j >= links.length) return;
    final a = links[index];
    final b = links[j];
    final posA = a['position'] is num ? (a['position'] as num).toInt() : index;
    final posB = b['position'] is num ? (b['position'] as num).toInt() : j;
    try {
      await api.put('/admin/project-links/$id', body: {'position': posB});
      await api.put('/admin/project-links/${b['id']}', body: {'position': posA});
      await _refreshWorkspace();
    } catch (e) {
      web.window.alert('Reorder failed: $e');
    }
  }

  Future<void> _deleteProject() async {
    final slug = _slug;
    if (slug == null ||
        !web.window.confirm('Delete project "$slug"? Linked content items are kept but unlinked.')) {
      return;
    }
    try {
      await api.delete('/content/projects/$slug');
      _slug = null;
      _ws = null;
      await load();
      rerender();
    } catch (e) {
      web.window.alert('Delete failed: $e');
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
          '[data-action="new-project"], [data-action="open-project"], [data-action="close-project"], [data-action="proj-tab"], [data-action="edit-project"], [data-action="delete-project"], [data-action="new-post"], [data-action="edit-post"], [data-action="delete-post"], [data-action="link-gallery"], [data-action="unlink-gallery"], [data-action="new-milestone"], [data-action="edit-milestone"], [data-action="delete-milestone"], [data-action="add-link"], [data-action="delete-link"], [data-action="move-link"]');
      if (el == null) return;
      e.preventDefault();
      final action = el.getAttribute('data-action') ?? '';
      final slug = el.getAttribute('data-slug') ?? '';
      final id = int.tryParse(el.getAttribute('data-id') ?? '') ?? 0;
      switch (action) {
        case 'new-project':
          _openProjectEditor();
        case 'open-project':
          _openProject(slug);
        case 'close-project':
          _slug = null;
          _ws = null;
          rerender();
        case 'proj-tab':
          _tab = el.getAttribute('data-tab') ?? 'settings';
          rerender();
        case 'edit-project':
          _openProjectEditor(_editorItem());
        case 'delete-project':
          _deleteProject();
        case 'new-post':
          _openPostEditor();
        case 'edit-post':
          final posts = (_ws?['blog'] as List? ?? const [])
              .whereType<Map>()
              .map((m) => m.cast<String, dynamic>())
              .toList();
          final post = posts.where((p) => '${p['slug']}' == slug).firstOrNull;
          if (post != null) _openPostEditor(post);
        case 'delete-post':
          _deletePost(slug);
        case 'link-gallery':
          _linkGallery();
        case 'unlink-gallery':
          _unlinkGallery(slug);
        case 'new-milestone':
          _openMilestoneEditor();
        case 'edit-milestone':
          final rows = (_ws?['milestones'] as List? ?? const [])
              .whereType<Map>()
              .map((m) => m.cast<String, dynamic>())
              .toList();
          final m = rows.where((r) => r['id'] == id).firstOrNull;
          if (m != null) _openMilestoneEditor(m);
        case 'delete-milestone':
          _deleteMilestone(id);
        case 'add-link':
          _addLink(el.getAttribute('data-outcome') ?? '',
              el.getAttribute('data-collection') ?? '');
        case 'delete-link':
          _deleteLink(id);
        case 'move-link':
          _moveLink(id, int.parse(el.getAttribute('data-dir') ?? '0'));
      }
    }).toJS);

    // Filter input + inline toggles + milestone status + outcome checks.
    root.addEventListener('input', ((web.Event e) {
      final t = e.target as web.Element?;
      if (t != null && t.getAttribute('data-action-input') == 'filter') {
        _filter = (t as web.HTMLInputElement).value;
        rerender();
      }
    }).toJS);

    root.addEventListener('change', ((web.Event e) {
      final t = e.target as web.Element?;
      if (t == null) return;

      final toggle = t.getAttribute('data-proj-toggle');
      if (toggle == 'has_blog') {
        _putProject({'has_blog': (t as web.HTMLInputElement).checked});
        return;
      }
      if (toggle == 'is_public') {
        _putProject({'is_public': (t as web.HTMLSelectElement).value == 'true'});
        return;
      }

      final msStatus = t.getAttribute('data-milestone-status');
      if (msStatus != null) {
        api.put('/admin/milestones/$msStatus',
            body: {'status': (t as web.HTMLSelectElement).value});
        _refreshWorkspace();
        return;
      }

      final outcome = t.getAttribute('data-outcome');
      if (outcome != null) {
        _setOutcome(outcome, (t as web.HTMLInputElement).checked);
      }
    }).toJS);
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------

  static bool _boolish(dynamic v) =>
      v == true || v == 1 || v == '1' || v == 'true';
}
