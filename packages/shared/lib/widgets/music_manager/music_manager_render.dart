import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: song tracks, milestones, and song-project links.
/// Admin-gated; backed by the node's /admin/music endpoints.
HTMLDivElement initializeMusicManagerRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '800px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';

  final service = MusicManagerService();
  service.refresh();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card music-manager-card $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';

  final header = document.createElement('div') as HTMLDivElement;
  header.className = 'trellis-widget-header';
  header.style.display = 'flex';
  header.style.alignItems = 'center';
  header.style.justifyContent = 'space-between';
  header.appendChild(document.createElement('span') as HTMLSpanElement
    ..className = 'trellis-widget-title'
    ..textContent = 'Music');
  final refreshBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '↻';
  refreshBtn.addEventListener('click', ((Event e) { service.refresh(); }).toJS);
  header.appendChild(refreshBtn);
  card.appendChild(header);

  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'trellis-widget-content music-manager-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '0 12px 12px';
  card.appendChild(body);

  String activeTab = 'tracks';

  // --- Tabs ---
  final tabBar = document.createElement('div') as HTMLDivElement;
  tabBar.style.display = 'flex';
  tabBar.style.gap = '6px';
  tabBar.style.padding = '0 12px 8px';
  void paintTabs() {
    for (var i = 0; i < tabBar.children.length; i++) {
      final el = tabBar.children.item(i);
      if (el is HTMLElement) {
        el.style.opacity = el.dataset['tab'] == activeTab ? '1' : '0.55';
        el.style.fontWeight =
            el.dataset['tab'] == activeTab ? '600' : '400';
      }
    }
  }

  void render() {
    body.textContent = '';
    if (service.error.isNotEmpty) {
      body.appendChild(document.createElement('p') as HTMLElement
        ..className = 'music-manager-error'
        ..textContent = service.error);
      return;
    }
    switch (activeTab) {
      case 'milestones':
        _renderMilestones(service, body);
      case 'links':
        _renderLinks(service, body);
      default:
        _renderTracks(service, body);
    }
  }

  for (final entry in {
    'tracks': 'Tracks',
    'milestones': 'Milestones',
    'links': 'Song ↔ Project',
  }.entries) {
    final btn = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'trellis-btn trellis-btn-sm music-manager-tab'
      ..textContent = entry.value
      ..dataset['tab'] = entry.key;
    btn.addEventListener('click', ((Event e) {
      activeTab = entry.key;
      paintTabs();
      render();
    }).toJS);
    tabBar.appendChild(btn);
  }
  card.insertBefore(tabBar, body);

  paintTabs();
  service.addListener(render);
  render();

  autoRefreshWidget(card, 'music_manager', const Duration(seconds: 30),
      service.refresh,
      livePrefixes: const {
        '/api/admin/song-tracks',
        '/api/admin/milestones',
        '/api/admin/song-projects',
        '/api/content/songs',
        'songs',
        'song-tracks',
        'milestones',
        'song-projects',
      });

  return card;
}

// ---------------------------------------------------------------------------
// Shared helpers
// ---------------------------------------------------------------------------

HTMLInputElement _input(String placeholder, {String name = ''}) =>
    document.createElement('input') as HTMLInputElement
      ..placeholder = placeholder
      ..name = name
      ..style.cssText =
          'padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;min-width:0;';

HTMLElement _row() => document.createElement('div') as HTMLElement
  ..className = 'music-manager-row';

HTMLElement _rowHead(String text) => document.createElement('div') as HTMLElement
  ..className = 'music-manager-row-head'
  ..textContent = text;

HTMLElement _rowMeta(String text) => document.createElement('div') as HTMLElement
  ..className = 'music-manager-row-meta'
  ..textContent = text;

HTMLButtonElement _btn(String label) =>
    document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = label;

HTMLElement _empty(String text) => document.createElement('p') as HTMLElement
  ..className = 'music-manager-empty'
  ..textContent = text;

String _val(HTMLInputElement i) => i.value.trim();

void _after(Future<bool> f, MusicManagerService service) {
  f.then((ok) {
    if (ok) service.refresh();
  });
}

// ---------------------------------------------------------------------------
// Tracks tab
// ---------------------------------------------------------------------------

void _renderTracks(MusicManagerService service, HTMLDivElement body) {
  // Create form
  final songSlug = _input('song slug *');
  final name = _input('track name');
  final type = _input('type (master/stem/mixdown/alternate)');
  final url = _input('file URL / path *');
  final meta = _input('duration,bpm,key (e.g. 3:45,120,Amin)');
  final create = _btn('Add track');
  final form = document.createElement('div') as HTMLElement
    ..style.display = 'flex'
    ..style.gap = '6px'
    ..style.padding = '4px 0 8px'
    ..style.flexWrap = 'wrap';
  for (final el in [songSlug, name, type, url, meta, create]) {
    form.appendChild(el);
  }
  body.appendChild(form);

  create.addEventListener('click', ((Event e) {
    if (_val(songSlug).isEmpty || _val(url).isEmpty) return;
    final parts = _val(meta).split(',').map((s) => s.trim()).toList();
    _after(
        service.createTrack({
          'song_slug': _val(songSlug),
          'name': _val(name),
          'track_type': _val(type).isEmpty ? 'master' : _val(type),
          'file_path': _val(url),
          'url': _val(url),
          'duration': parts.isNotEmpty ? parts[0] : null,
          'bpm': parts.length > 1 ? num.tryParse(parts[1]) : null,
          'key': parts.length > 2 ? parts[2] : null,
        }),
        service);
  }).toJS);

  if (service.tracks.isEmpty) {
    body.appendChild(_empty('No tracks yet.'));
    return;
  }
  for (final t in service.tracks) {
    final row = _row();
    row.appendChild(_rowHead(
        '${t['song_slug'] ?? '?'} — ${t['name'] ?? t['track_type'] ?? 'track'}'));
    row.appendChild(_rowMeta([
      t['track_type'],
      t['duration'],
      t['bpm'] != null ? '${t['bpm']} bpm' : null,
      t['key'],
      t['status'],
    ].where((e) => e != null && '$e'.isNotEmpty).join(' · ')));
    final del = _btn('Delete')
      ..style.color = '#e07a7a';
    del.addEventListener('click', ((Event e) {
      _after(service.deleteTrack((t['id'] as num).toInt()), service);
    }).toJS);
    row.appendChild(del);
    body.appendChild(row);
  }
}

// ---------------------------------------------------------------------------
// Milestones tab
// ---------------------------------------------------------------------------

void _renderMilestones(MusicManagerService service, HTMLDivElement body) {
  final project = _input('project slug *');
  final title = _input('title *');
  final due = _input('due date (YYYY-MM-DD)');
  final create = _btn('Add milestone');
  final form = document.createElement('div') as HTMLElement
    ..style.display = 'flex'
    ..style.gap = '6px'
    ..style.padding = '4px 0 8px'
    ..style.flexWrap = 'wrap';
  for (final el in [project, title, due, create]) {
    form.appendChild(el);
  }
  body.appendChild(form);

  create.addEventListener('click', ((Event e) {
    if (_val(project).isEmpty || _val(title).isEmpty) return;
    _after(
        service.createMilestone({
          'project_slug': _val(project),
          'title': _val(title),
          'due_date': _val(due).isEmpty ? null : _val(due),
          'status': 'pending',
        }),
        service);
  }).toJS);

  if (service.milestones.isEmpty) {
    body.appendChild(_empty('No milestones yet.'));
    return;
  }
  for (final m in service.milestones) {
    final row = _row();
    row.appendChild(_rowHead('${m['project_slug'] ?? '?'} — ${m['title'] ?? ''}'));
    row.appendChild(_rowMeta([
      m['due_date'],
      m['status'],
    ].where((e) => e != null && '$e'.isNotEmpty).join(' · ')));

    final actions = document.createElement('div') as HTMLElement
      ..style.display = 'flex'
      ..style.gap = '6px'
      ..style.marginTop = '4px';
    final status = (m['status'] ?? 'pending').toString();
    final next = status == 'pending'
        ? 'in_progress'
        : status == 'in_progress'
            ? 'complete'
            : 'pending';
    final adv = _btn('→ $next');
    adv.addEventListener('click', ((Event e) {
      _after(service.updateMilestone((m['id'] as num).toInt(),
          {'status': next}), service);
    }).toJS);
    actions.appendChild(adv);
    final del = _btn('Delete')..style.color = '#e07a7a';
    del.addEventListener('click', ((Event e) {
      _after(service.deleteMilestone((m['id'] as num).toInt()), service);
    }).toJS);
    actions.appendChild(del);
    row.appendChild(actions);
    body.appendChild(row);
  }
}

// ---------------------------------------------------------------------------
// Song ↔ Project links tab
// ---------------------------------------------------------------------------

void _renderLinks(MusicManagerService service, HTMLDivElement body) {
  final song = _input('song slug *');
  final project = _input('project slug *');
  final role = _input('role (single/b-side/demo)');
  final create = _btn('Link');
  final form = document.createElement('div') as HTMLElement
    ..style.display = 'flex'
    ..style.gap = '6px'
    ..style.padding = '4px 0 8px'
    ..style.flexWrap = 'wrap';
  for (final el in [song, project, role, create]) {
    form.appendChild(el);
  }
  body.appendChild(form);

  create.addEventListener('click', ((Event e) {
    if (_val(song).isEmpty || _val(project).isEmpty) return;
    _after(
        service.linkProject({
          'song_slug': _val(song),
          'project_slug': _val(project),
          'role': _val(role).isEmpty ? null : _val(role),
        }),
        service);
  }).toJS);

  if (service.links.isEmpty) {
    body.appendChild(_empty('No song-project links yet.'));
    return;
  }
  for (final l in service.links) {
    final row = _row();
    row.appendChild(_rowHead(
        '${l['song_slug'] ?? '?'} ↔ ${l['project_slug'] ?? '?'}'));
    row.appendChild(_rowMeta([
      l['role'],
    ].where((e) => e != null && '$e'.isNotEmpty).join(' · ')));
    final del = _btn('Unlink')..style.color = '#e07a7a';
    del.addEventListener('click', ((Event e) {
      _after(
          service.unlinkProject(
              '${l['song_slug']}', '${l['project_slug']}'),
          service);
    }).toJS);
    row.appendChild(del);
    body.appendChild(row);
  }
}
