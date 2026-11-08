library trellis_shared.presentation.sections.series_detail;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import 'masonry_gallery_section.dart' show GalleryLightbox;

/// Series detail — port of PerilRavine's PublicGalleryDetail.vue (the
/// "gallery" detail is really a series: titled sections containing
/// content items plus media). Fetches `/api/series/{slug}` where the slug
/// comes from the current route, so it needs no injected item.
///
/// Content options:
///   backPath / backLabel — override the back link (default /series)
Element renderSeriesDetailSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'series-detail';

  final apiUrl =
      document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
  if (apiUrl == null) return container;
  final client = ApiClient(baseUrl: apiUrl.content);

  // Slug = last path segment of the current route.
  final slug = Uri.base.pathSegments.isEmpty
      ? ''
      : Uri.base.pathSegments.last;
  if (slug.isEmpty) return container;

  void status(String cls, String text, {String? link, String? linkText}) {
    container.textContent = '';
    final wrap = document.createElement('div') as HTMLElement
      ..className = 'detail-noir series-status $cls';
    wrap.appendChild(document.createElement('p') as HTMLElement
      ..className = 'series-status-title'
      ..textContent = text);
    if (link != null) {
      wrap.appendChild(document.createElement('a') as HTMLAnchorElement
        ..className = 'detail-back'
        ..href = link
        ..textContent = linkText ?? '← Back');
    }
    container.appendChild(wrap);
  }

  client.getJson('/series/$slug').then((data) {
    container.textContent = '';
    final series = data['series'] is Map
        ? (data['series'] as Map).cast<String, dynamic>()
        : const <String, dynamic>{};
    if (series.isEmpty) {
      status('series-missing', 'Series not found',
          link: '/series', linkText: '← Back to Series');
      return;
    }

    final wrap = document.createElement('div') as HTMLElement
      ..className = 'detail-noir';

    final backPath =
        section.config['backPath']?.toString() ?? '/series';
    final backLabel =
        section.config['backLabel']?.toString() ?? 'Series';
    wrap.appendChild(document.createElement('a') as HTMLAnchorElement
      ..className = 'detail-back'
      ..href = backPath
      ..textContent = '← Back to $backLabel');

    wrap.appendChild(document.createElement('h1') as HTMLElement
      ..className = 'detail-title'
      ..textContent = '${series['title'] ?? series['name'] ?? ''}');

    final description = '${series['description'] ?? ''}';
    if (description.isNotEmpty) {
      wrap.appendChild(document.createElement('p') as HTMLElement
        ..className = 'series-desc'
        ..textContent = description);
    }

    final featured = '${series['featured_image'] ?? ''}';
    if (featured.isNotEmpty) {
      wrap.appendChild(document.createElement('img') as HTMLImageElement
        ..className = 'detail-hero series-hero'
        ..src = featured
        ..alt = '${series['title'] ?? ''}'
        ..loading = 'lazy');
    }

    final sections = data['sections'] is List
        ? (data['sections'] as List).cast<Map<String, dynamic>>()
        : <Map<String, dynamic>>[];
    final items = data['items'] is List
        ? (data['items'] as List).cast<Map<String, dynamic>>()
        : <Map<String, dynamic>>[];

    // Items grouped by section_id (null → unsectioned).
    final bySection = <int?, List<Map<String, dynamic>>>{};
    for (final it in items) {
      final sid = it['section_id'] is num
          ? (it['section_id'] as num).toInt()
          : null;
      bySection.putIfAbsent(sid, () => []).add(it);
    }

    if (sections.isEmpty && items.isEmpty) {
      wrap.appendChild(document.createElement('p') as HTMLElement
        ..className = 'feed-empty'
        ..textContent = 'This series is empty.');
    }

    // Sectioned groups — §n marker + themed heading like the original.
    var idx = 0;
    for (final sec in sections) {
      idx++;
      final sid = sec['id'] is num ? (sec['id'] as num).toInt() : -1;
      final secItems = bySection.remove(sid) ?? const [];
      final block = document.createElement('section') as HTMLElement
        ..className = 'series-section';
      final head = document.createElement('div') as HTMLElement
        ..className = 'series-section-head';
      head.appendChild(document.createElement('span') as HTMLElement
        ..className = 'series-section-num'
        ..textContent = '§$idx');
      head.appendChild(document.createElement('h2') as HTMLElement
        ..className = 'series-section-title'
        ..textContent = '${sec['title'] ?? ''}');
      block.appendChild(head);
      final secDesc = '${sec['description'] ?? ''}';
      if (secDesc.isNotEmpty) {
        block.appendChild(document.createElement('p') as HTMLElement
          ..className = 'series-section-desc'
          ..textContent = secDesc);
      }
      final pubDate = '${sec['publish_date'] ?? ''}';
      if (pubDate.isNotEmpty) {
        block.appendChild(document.createElement('p') as HTMLElement
          ..className = 'series-section-date'
          ..textContent = 'Published: $pubDate');
      }
      block.appendChild(_itemGrid(secItems));
      wrap.appendChild(block);
    }

    // Unsectioned items
    final rest = bySection.values.expand((v) => v).toList()
      ..sort((a, b) =>
          (a['position'] as num? ?? 0).compareTo(b['position'] as num? ?? 0));
    if (rest.isNotEmpty) {
      wrap.appendChild(_itemGrid(rest));
    }

    container.appendChild(wrap);
  }).catchError((Object e) {
    TrellisLogger.error('series detail fetch failed', e);
    status('series-missing', 'Series not found',
        link: '/series', linkText: '← Back to Series');
  });

  return container;
}

/// collection → public detail path prefix (mirrors feedList).
const _paths = {
  'blog': '/blog',
  'gallery': '/gallery',
  'events': '/events',
  'songs': '/songs',
  'projects': '/projects',
  'merch': '/merch',
};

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

/// Grid of series item cards + a lightbox-able media strip for items that
/// carry images (gallery payloads).
Element _itemGrid(List<Map<String, dynamic>> rows) {
  final grid = document.createElement('div') as HTMLElement
    ..className = 'series-items-grid';
  final media = <({String url, String alt})>[];

  for (final row in rows) {
    final collection = '${row['collection'] ?? ''}';
    final slug = '${row['slug'] ?? ''}';
    final payload = row['item'] is Map
        ? (row['item'] as Map).cast<String, dynamic>()
        : const <String, dynamic>{};

    final title = _pick(payload, ['title', 'name']);
    if (title.isEmpty) continue;
    final description = _pick(payload, ['excerpt', 'description', 'tagline']);
    final image = _pick(payload, ['imageUrl', 'image_url', 'featured_image']);
    final type = collection.isEmpty ? 'item' : collection;

    final path = _paths[collection];
    final href = (path != null && slug.isNotEmpty) ? '$path/$slug' : '#';

    final card = document.createElement('a') as HTMLAnchorElement
      ..className = 'series-item-card'
      ..href = href;
    card.appendChild(document.createElement('div') as HTMLElement
      ..className = 'series-item-type'
      ..textContent = type);
    card.appendChild(document.createElement('h3') as HTMLElement
      ..className = 'series-item-title'
      ..textContent = title);
    if (description.isNotEmpty) {
      card.appendChild(document.createElement('p') as HTMLElement
        ..className = 'series-item-desc'
        ..textContent = description);
    }
    grid.appendChild(card);

    if (image.isNotEmpty) {
      media.add((url: image, alt: title));
    }
  }

  // Media strip — square thumbs opening the shared lightbox.
  if (media.isNotEmpty) {
    final strip = document.createElement('div') as HTMLElement
      ..className = 'series-media-grid';
    for (final m in media) {
      final btn = document.createElement('button') as HTMLButtonElement
        ..className = 'series-media-thumb'
        ..type = 'button';
      btn.appendChild(document.createElement('img') as HTMLImageElement
        ..src = m.url
        ..alt = m.alt
        ..loading = 'lazy');
      final url = m.url;
      btn.onClick.listen((_) => GalleryLightbox.open(media, url));
      strip.appendChild(btn);
    }
    grid.appendChild(strip);
  }

  return grid;
}
