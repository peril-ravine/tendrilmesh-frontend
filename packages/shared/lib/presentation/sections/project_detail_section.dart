library tendrilmesh_shared.presentation.sections.project_detail;

import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import 'masonry_gallery_section.dart' show GalleryLightbox;

/// Project detail — the public face of a creative project. Fetches
/// `/api/projects/{slug}` (slug = last route segment) and renders the
/// project summary followed by its outcomes, with linked Series
/// promoted to "the artifact" — the curated public showcase.
///
/// Content options:
///   backPath / backLabel — override the back link (/projects)
///   artifactTitle        — heading above linked series ('The Artifact')
Element renderProjectDetailSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'project-detail';

  final apiUrl =
      document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
  if (apiUrl == null) return container;
  final client = ApiClient(baseUrl: apiUrl.content);

  final slug = Uri.base.pathSegments.isEmpty
      ? ''
      : Uri.base.pathSegments.last;
  if (slug.isEmpty) return container;

  void status(String text) {
    container.textContent = '';
    final wrap = document.createElement('div') as HTMLElement
      ..className = 'project-status';
    wrap.appendChild(document.createElement('p') as HTMLElement
      ..className = 'project-status-title'
      ..textContent = text);
    wrap.appendChild(document.createElement('a') as HTMLAnchorElement
      ..className = 'project-back'
      ..href = '/projects'
      ..textContent = '← Back to Projects');
    container.appendChild(wrap);
  }

  client.getJson('/projects/$slug').then((data) {
    container.textContent = '';
    final project = data['project'] is Map
        ? (data['project'] as Map).cast<String, dynamic>()
        : const <String, dynamic>{};
    if (project.isEmpty) {
      status('Project not found');
      return;
    }

    final wrap = document.createElement('div') as HTMLElement
      ..className = 'project-wrap';

    final backPath =
        section.config['backPath']?.toString() ?? '/projects';
    final backLabel =
        section.config['backLabel']?.toString() ?? 'Projects';
    wrap.appendChild(document.createElement('a') as HTMLAnchorElement
      ..className = 'project-back'
      ..href = backPath
      ..textContent = '← Back to $backLabel');

    wrap.appendChild(document.createElement('h1') as HTMLElement
      ..className = 'project-title'
      ..textContent = '${project['title'] ?? project['name'] ?? ''}');

    // Meta chips: type / status / date.
    final meta = document.createElement('div') as HTMLElement
      ..className = 'project-meta';
    for (final key in ['project_type', 'status', 'date']) {
      final v = '${project[key] ?? ''}';
      if (v.isEmpty) continue;
      meta.appendChild(document.createElement('span') as HTMLElement
        ..className = 'project-chip'
        ..textContent = v);
    }
    if (meta.hasChildNodes()) wrap.appendChild(meta);

    final image = _pick(project, ['image', 'imageUrl', 'image_url', 'featured_image']);
    if (image.isNotEmpty) {
      wrap.appendChild(document.createElement('img') as HTMLImageElement
        ..className = 'project-hero'
        ..src = image
        ..alt = '${project['title'] ?? ''}'
        ..loading = 'lazy');
    }

    // Body (HTML) or excerpt fallback.
    final rawBody = _pick(project, ['body', 'content']);
    final excerpt = _pick(project, ['excerpt', 'description', 'tagline']);
    if (rawBody.isNotEmpty) {
      final isHtml = project['bodyIsHtml'] == true;
      final body = document.createElement('div') as HTMLDivElement
        ..className = 'project-body';
      if (isHtml) {
        body.innerHTML = rawBody.toJS;
      } else {
        body.textContent = rawBody;
      }
      wrap.appendChild(body);
    } else if (excerpt.isNotEmpty) {
      wrap.appendChild(document.createElement('p') as HTMLElement
        ..className = 'project-excerpt'
        ..textContent = excerpt);
    }

    final settings = data['settings'] is Map
        ? (data['settings'] as Map).cast<String, dynamic>()
        : const <String, dynamic>{};
    final links = data['links'] is List
        ? (data['links'] as List)
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList()
        : <Map<String, dynamic>>[];
    final blog = data['blog'] is List
        ? (data['blog'] as List)
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList()
        : <Map<String, dynamic>>[];
    final gallery = data['gallery'] is List
        ? (data['gallery'] as List)
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList()
        : <Map<String, dynamic>>[];
    final milestones = data['milestones'] is List
        ? (data['milestones'] as List)
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList()
        : <Map<String, dynamic>>[];
    final songs = data['songs'] is List
        ? (data['songs'] as List)
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList()
        : <Map<String, dynamic>>[];

    // ---- The artifact: linked series, promoted ---------------------
    final seriesLinks = links
        .where((l) => '${l['collection']}' == 'series')
        .toList();
    if (seriesLinks.isNotEmpty) {
      final artifactTitle =
          section.config['artifactTitle']?.toString() ?? 'The Artifact';
      final block = document.createElement('section') as HTMLElement
        ..className = 'project-artifact';
      block.appendChild(document.createElement('h2') as HTMLElement
        ..className = 'project-section-title'
        ..textContent = artifactTitle);
      final grid = document.createElement('div') as HTMLElement
        ..className = 'project-series-grid';
      for (final link in seriesLinks) {
        final item = (link['item'] as Map?)?.cast<String, dynamic>() ??
            const <String, dynamic>{};
        final sSlug = '${item['slug'] ?? link['slug'] ?? ''}';
        if (sSlug.isEmpty) continue;
        grid.appendChild(_seriesCard(item, sSlug));
      }
      block.appendChild(grid);
      wrap.appendChild(block);
    }

    // ---- Other outcomes, grouped ------------------------------------
    final groups = <String, List<Map<String, dynamic>>>{};
    for (final link in links) {
      if ('${link['collection']}' == 'series') continue;
      final outcome = '${link['outcome'] ?? link['collection'] ?? 'items'}';
      final item = (link['item'] as Map?)?.cast<String, dynamic>();
      if (item == null) continue;
      groups.putIfAbsent(outcome, () => []).add({
        ...link,
        'item': item,
      });
    }
    // Song-project links fold into the 'songs' outcome group.
    for (final s in songs) {
      final song = (s['song'] as Map?)?.cast<String, dynamic>();
      if (song == null) continue;
      groups.putIfAbsent('songs', () => []).add({
        'collection': 'songs',
        'slug': '${s['song_slug'] ?? song['slug'] ?? ''}',
        'item': song,
      });
    }
    for (final entry in groups.entries) {
      wrap.appendChild(_outcomeGroup(entry.key, entry.value));
    }

    // ---- Blog / journal ---------------------------------------------
    if (_truthy(settings['has_blog']) && blog.isNotEmpty) {
      wrap.appendChild(_postList('Journal', blog, '/blog'));
    }

    // ---- Gallery -----------------------------------------------------
    final media = gallery
        .map((g) => (
              url: _pick(g, ['image', 'imageUrl', 'image_url', 'featured_image']),
              alt: _pick(g, ['title', 'name']),
              slug: '${g['slug'] ?? ''}',
            ))
        .where((m) => m.url.isNotEmpty)
        .toList();
    if (media.isNotEmpty) {
      wrap.appendChild(_galleryBlock(media));
    }

    // ---- Milestones --------------------------------------------------
    if (milestones.isNotEmpty) {
      wrap.appendChild(_milestoneList(milestones));
    }

    container.appendChild(wrap);
  }).catchError((Object e) {
    TendrilMeshLogger.error('project detail fetch failed', e);
    status('Project not found');
  });

  return container;
}

// ----------------------------------------------------------------------
// Blocks
// ----------------------------------------------------------------------

/// Large card for a linked series — the project's artifact.
Element _seriesCard(Map<String, dynamic> item, String slug) {
  final card = document.createElement('a') as HTMLAnchorElement
    ..className = 'project-series-card'
    ..href = '/series/$slug';
  final image = _pick(item, ['featured_image', 'image', 'imageUrl', 'image_url']);
  if (image.isNotEmpty) {
    card.appendChild(document.createElement('img') as HTMLImageElement
      ..className = 'project-series-img'
      ..src = image
      ..alt = '${item['title'] ?? ''}'
      ..loading = 'lazy');
  }
  card.appendChild(document.createElement('h3') as HTMLElement
    ..className = 'project-series-title'
    ..textContent = '${item['title'] ?? item['name'] ?? slug}');
  final desc = _pick(item, ['description', 'excerpt', 'tagline']);
  if (desc.isNotEmpty) {
    card.appendChild(document.createElement('p') as HTMLElement
      ..className = 'project-series-desc'
      ..textContent = desc);
  }
  if ('${item['presentation'] ?? 'page'}' == 'slideshow') {
    card.appendChild(document.createElement('span') as HTMLElement
      ..className = 'project-series-badge'
      ..textContent = 'Slideshow');
  }
  return card;
}

/// One outcome group: heading + card row linking to detail pages.
Element _outcomeGroup(String outcome, List<Map<String, dynamic>> rows) {
  final section = document.createElement('section') as HTMLElement
    ..className = 'project-outcome';
  section.appendChild(document.createElement('h2') as HTMLElement
    ..className = 'project-section-title'
    ..textContent = _outcomeLabel(outcome));
  final grid = document.createElement('div') as HTMLElement
    ..className = 'project-item-grid';
  for (final row in rows) {
    final item = (row['item'] as Map).cast<String, dynamic>();
    final collection = '${row['collection'] ?? ''}';
    final slug = '${row['slug'] ?? item['slug'] ?? ''}';
    final title = _pick(item, ['title', 'name']);
    if (title.isEmpty) continue;
    final path = _paths[collection] ?? '';
    final card = document.createElement('a') as HTMLAnchorElement
      ..className = 'project-item-card'
      ..href = path.isEmpty ? '#' : '$path/$slug';
    card.appendChild(document.createElement('span') as HTMLElement
      ..className = 'project-item-type'
      ..textContent = collection.isEmpty ? outcome : collection);
    card.appendChild(document.createElement('h3') as HTMLElement
      ..className = 'project-item-title'
      ..textContent = title);
    final desc = _pick(item, ['excerpt', 'description', 'tagline']);
    if (desc.isNotEmpty) {
      card.appendChild(document.createElement('p') as HTMLElement
        ..className = 'project-item-desc'
        ..textContent = desc);
    }
    grid.appendChild(card);
  }
  if (! grid.hasChildNodes()) return document.createElement('div');
  section.appendChild(grid);
  return section;
}

Element _postList(String heading, List<Map<String, dynamic>> posts, String base) {
  final section = document.createElement('section') as HTMLElement
    ..className = 'project-outcome';
  section.appendChild(document.createElement('h2') as HTMLElement
    ..className = 'project-section-title'
    ..textContent = heading);
  final list = document.createElement('div') as HTMLElement
    ..className = 'project-post-list';
  for (final p in posts) {
    final slug = '${p['slug'] ?? ''}';
    final title = _pick(p, ['title', 'name']);
    if (title.isEmpty) continue;
    final a = document.createElement('a') as HTMLAnchorElement
      ..className = 'project-post'
      ..href = '$base/$slug';
    a.appendChild(document.createElement('span') as HTMLElement
      ..className = 'project-post-title'
      ..textContent = title);
    final date = '${p['date'] ?? p['published_at'] ?? ''}';
    if (date.isNotEmpty) {
      a.appendChild(document.createElement('span') as HTMLElement
        ..className = 'project-post-date'
        ..textContent = _fmtDate(date));
    }
    list.appendChild(a);
  }
  section.appendChild(list);
  return section;
}

Element _galleryBlock(
    List<({String url, String alt, String slug})> media) {
  final section = document.createElement('section') as HTMLElement
    ..className = 'project-outcome';
  section.appendChild(document.createElement('h2') as HTMLElement
    ..className = 'project-section-title'
    ..textContent = 'Gallery');
  final grid = document.createElement('div') as HTMLElement
    ..className = 'project-media-grid';
  final lightbox = media
      .map((m) => (url: m.url, alt: m.alt))
      .toList();
  for (final m in media) {
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'project-media-thumb'
      ..type = 'button';
    btn.appendChild(document.createElement('img') as HTMLImageElement
      ..src = m.url
      ..alt = m.alt
      ..loading = 'lazy');
    final url = m.url;
    btn.addEventListener('click', ((Event _) {
      GalleryLightbox.open(lightbox, url);
    }).toJS);
    grid.appendChild(btn);
  }
  section.appendChild(grid);
  return section;
}

Element _milestoneList(List<Map<String, dynamic>> rows) {
  final section = document.createElement('section') as HTMLElement
    ..className = 'project-outcome';
  section.appendChild(document.createElement('h2') as HTMLElement
    ..className = 'project-section-title'
    ..textContent = 'Milestones');
  final list = document.createElement('div') as HTMLElement
    ..className = 'project-milestone-list';
  for (final m in rows) {
    final item = document.createElement('div') as HTMLElement
      ..className = 'project-milestone';
    final status = '${m['status'] ?? ''}';
    if (status.isNotEmpty) {
      item.classList.add('project-milestone--$status');
    }
    item.appendChild(document.createElement('span') as HTMLElement
      ..className = 'project-milestone-title'
      ..textContent = '${m['title'] ?? 'Milestone'}');
    final meta = <String>[
      if ('${m['due_date'] ?? ''}'.isNotEmpty) 'due ${_fmtDate('${m['due_date']}')}',
      if (status.isNotEmpty) status,
    ].join(' · ');
    if (meta.isNotEmpty) {
      item.appendChild(document.createElement('span') as HTMLElement
        ..className = 'project-milestone-meta'
        ..textContent = meta);
    }
    final desc = '${m['description'] ?? ''}';
    if (desc.isNotEmpty) {
      item.appendChild(document.createElement('p') as HTMLElement
        ..className = 'project-milestone-desc'
        ..textContent = desc);
    }
    list.appendChild(item);
  }
  section.appendChild(list);
  return section;
}

// ----------------------------------------------------------------------
// Helpers
// ----------------------------------------------------------------------

const _paths = {
  'blog': '/blog',
  'gallery': '/gallery',
  'events': '/events',
  'songs': '/songs',
  'projects': '/projects',
  'merch': '/merch',
  'series': '/series',
};

const _outcomeLabels = {
  'songs': 'Songs',
  'photos': 'Photos',
  'videos': 'Videos',
  'stories': 'Stories',
  'events': 'Events',
  'merch': 'Products',
  'series': 'Series',
};

String _outcomeLabel(String outcome) =>
    _outcomeLabels[outcome] ??
    outcome[0].toUpperCase() + outcome.substring(1);

String _pick(Map<String, dynamic> m, List<String> keys) {
  final meta = m['metadata'] is Map
      ? (m['metadata'] as Map).cast<String, dynamic>()
      : const <String, dynamic>{};
  for (final k in keys) {
    final v = m[k] ?? meta[k];
    if (v != null && '$v'.isNotEmpty) return '$v';
  }
  return '';
}

bool _truthy(dynamic v) =>
    v == true || v == 1 || v == '1' || v == 'true';

String _fmtDate(String stored) {
  final v = stored.trim();
  if (v.isEmpty) return '';
  return v.length > 10 ? v.substring(0, 10) : v;
}
