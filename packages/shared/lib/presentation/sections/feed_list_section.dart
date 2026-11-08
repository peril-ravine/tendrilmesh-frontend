library trellis_shared.presentation.sections.feed_list;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';

/// Unified content feed — port of PerilRavine's FeedIndex.vue. Fetches
/// every configured collection and renders type-badged cards linking to
/// each item's detail page.
///
/// Content options:
///   title       — heading (default 'Feed')
///   collections — map of collection → {label, path} overrides; defaults
///                 cover blog/gallery/events/songs/projects/merch.
Element renderFeedListSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'feed-list';

  final content = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  final title = (content['title'] ?? 'Feed').toString();

  final heading = document.createElement('h2') as HTMLElement
    ..className = 'feed-title'
    ..textContent = title;
  container.appendChild(heading);

  final apiUrl =
      document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
  if (apiUrl == null) return container;
  final client = ApiClient(baseUrl: apiUrl.content);

  // collection → (label, detail path prefix)
  final configured = content['collections'] is Map
      ? (content['collections'] as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  final sources = <String, ({String label, String path})>{
    for (final entry in {
      'blog': (label: 'Blog', path: '/blog'),
      'gallery': (label: 'Gallery', path: '/gallery'),
      'events': (label: 'Events', path: '/events'),
      'songs': (label: 'Songs', path: '/songs'),
      'projects': (label: 'Projects', path: '/projects'),
      'merch': (label: 'Merch', path: '/merch'),
    }.entries)
      entry.key: configured[entry.key] is Map
          ? (
              label: '${(configured[entry.key] as Map)['label'] ?? entry.value.label}',
              path: '${(configured[entry.key] as Map)['path'] ?? entry.value.path}',
            )
          : entry.value,
  };

  final grid = document.createElement('div') as HTMLElement
    ..className = 'feed-grid';
  container.appendChild(grid);

  var pending = sources.length;
  final cards = <HTMLElement>[];

  void maybeDone() {
    pending--;
    if (pending <= 0) {
      // Sort newest-first by best-effort date, then append.
      cards.sort((a, b) =>
          b.dataset['sort'].compareTo(a.dataset['sort']));
      for (final c in cards) {
        grid.appendChild(c);
      }
      if (cards.isEmpty) {
        grid.appendChild(document.createElement('p') as HTMLElement
          ..className = 'feed-empty'
          ..textContent = 'Nothing here yet.');
      }
    }
  }

  for (final source in sources.entries) {
    client.getJson('/content/${source.key}').then((data) {
      final list = data['items'] ?? data['data'] ?? data['list'];
      if (list is! List) return;
      for (final raw in list) {
        if (raw is! Map) continue;
        final item = raw.cast<String, dynamic>();
        final card = _card(item, source.key, source.value);
        if (card != null) cards.add(card as HTMLElement);
      }
    }).catchError((Object e) {
      TrellisLogger.error('feed fetch failed: ${source.key}', e);
    }).whenComplete(maybeDone);
  }

  return container;
}

/// Normalize heterogeneous content shapes into a feed card.
Element? _card(Map<String, dynamic> item, String collection,
    ({String label, String path}) source) {
  final meta = item['metadata'] is Map
      ? (item['metadata'] as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  String pick(List<String> keys) {
    for (final k in keys) {
      final v = item[k] ?? meta[k];
      if (v != null && '$v'.isNotEmpty) return '$v';
    }
    return '';
  }

  final title = pick(['title', 'name']);
  if (title.isEmpty) return null;
  final slug = pick(['slug', 'id']);
  final excerpt = pick(['excerpt', 'description', 'tagline']);
  final date = pick(['date', 'start_date', 'year', 'published_at']);
  final image = pick(['imageUrl', 'image_url', 'featured_image'])
      .isNotEmpty
      ? pick(['imageUrl', 'image_url', 'featured_image'])
      : (meta['image']?.toString() ?? '');
  final price = pick(['price']);

  final card = document.createElement('article') as HTMLElement
    ..className = 'feed-card feed-card-$collection'
    ..dataset['sort'] = date;

  if (image.isNotEmpty) {
    final img = document.createElement('img') as HTMLImageElement
      ..className = 'feed-card-image'
      ..src = image
      ..alt = ''
      ..loading = 'lazy';
    card.appendChild(img);
  }

  final badge = document.createElement('span') as HTMLElement
    ..className = 'feed-card-badge feed-badge-$collection'
    ..textContent = source.label;
  card.appendChild(badge);

  final body = document.createElement('div') as HTMLElement
    ..className = 'feed-card-body';

  final link = document.createElement('a') as HTMLAnchorElement
    ..className = 'feed-card-title'
    ..href = slug.isEmpty ? source.path : '${source.path}/$slug'
    ..textContent = title;
  body.appendChild(link);

  if (excerpt.isNotEmpty) {
    body.appendChild(document.createElement('p') as HTMLElement
      ..className = 'feed-card-excerpt'
      ..textContent = excerpt.length > 180
          ? '${excerpt.substring(0, 180)}…'
          : excerpt);
  }

  final foot = document.createElement('div') as HTMLElement
    ..className = 'feed-card-foot';
  if (date.isNotEmpty) {
    foot.appendChild(document.createElement('span') as HTMLElement
      ..className = 'feed-card-date'
      ..textContent = date);
  }
  if (price.isNotEmpty) {
    foot.appendChild(document.createElement('span') as HTMLElement
      ..className = 'feed-card-price'
      ..textContent = price);
  }
  if (foot.children.length > 0) body.appendChild(foot);

  card.appendChild(body);
  return card;
}
