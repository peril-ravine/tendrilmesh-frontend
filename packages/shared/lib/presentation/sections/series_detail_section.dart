library tendrilmesh_shared.presentation.sections.series_detail;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import '../../widgets/widget_lifecycle.dart';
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

    // Items grouped by section_id (null → unsectioned), each group
    // ordered by position.
    final bySection = <int?, List<Map<String, dynamic>>>{};
    for (final it in items) {
      final sid = it['section_id'] is num
          ? (it['section_id'] as num).toInt()
          : null;
      bySection.putIfAbsent(sid, () => []).add(it);
    }
    for (final list in bySection.values) {
      list.sort((a, b) =>
          (a['position'] as num? ?? 0).compareTo(b['position'] as num? ?? 0));
    }

    // Slideshow presentation replaces the sectioned page entirely.
    if ('${series['presentation'] ?? 'page'}' == 'slideshow') {
      if (items.isEmpty) {
        wrap.appendChild(document.createElement('p') as HTMLElement
          ..className = 'feed-empty'
          ..textContent = 'This series is empty.');
      } else {
        wrap.appendChild(_slideshow(sections, bySection));
      }
      container.appendChild(wrap);
      return;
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
      final blockClasses = <String>['series-section'];
      final secTheme = _cssName('${sec['theme'] ?? ''}');
      final secLayout = _cssName('${sec['layout'] ?? ''}');
      if (secTheme.isNotEmpty) {
        blockClasses.add('series-section-theme-$secTheme');
      }
      if (secLayout.isNotEmpty) {
        blockClasses.add('series-section-layout-$secLayout');
      }
      final block = document.createElement('section') as HTMLElement
        ..className = blockClasses.join(' ');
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
      final pubAt = '${sec['publish_at'] ?? ''}';
      if (pubAt.isNotEmpty) {
        block.appendChild(document.createElement('p') as HTMLElement
          ..className = 'series-section-date'
          ..textContent = 'Published: ${_fmtDate(pubAt)}');
      }
      block.appendChild(_itemGrid(secItems));
      wrap.appendChild(block);
    }

    // Series-level theme → CSS hook (`.series-theme-{name}`).
    final seriesTheme = _cssName('${series['theme'] ?? ''}');
    if (seriesTheme.isNotEmpty) {
      wrap.classList.add('series-theme-$seriesTheme');
    }

    // Unsectioned items (already position-sorted above).
    final rest = bySection.values.expand((v) => v).toList();
    if (rest.isNotEmpty) {
      wrap.appendChild(_itemGrid(rest));
    }

    container.appendChild(wrap);
  }).catchError((Object e) {
    TendrilMeshLogger.error('series detail fetch failed', e);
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

/// Sanitize a user-supplied theme/layout name into a CSS class suffix.
String _cssName(String raw) => raw
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9-]'), '-')
    .replaceAll(RegExp(r'-+'), '-')
    .replaceAll(RegExp(r'^-|-$'), '');

/// '2026-09-07 13:45:00' → '2026-09-07 13:45' for display.
String _fmtDate(String stored) {
  final v = stored.trim();
  if (v.isEmpty) return '';
  return v.length > 16 ? v.substring(0, 16) : v;
}

/// Slideshow presentation — every visible item becomes a slide, ordered
/// by section sequence then item position; unsectioned items trail.
/// Image-bearing items render full-bleed with a caption overlay.
Element _slideshow(
    List<Map<String, dynamic>> sections,
    Map<int?, List<Map<String, dynamic>>> bySection) {
  // Flatten to an ordered slide list.
  final rows = <Map<String, dynamic>>[];
  for (final sec in sections) {
    final sid = sec['id'] is num ? (sec['id'] as num).toInt() : -1;
    for (final it in bySection[sid] ?? const <Map<String, dynamic>>[]) {
      rows.add({...it, '_section': '${sec['title'] ?? ''}'});
    }
  }
  for (final it in bySection[null] ?? const <Map<String, dynamic>>[]) {
    rows.add({...it, '_section': ''});
  }
  if (rows.isEmpty) {
    return document.createElement('div');
  }

  final root = document.createElement('div') as HTMLElement
    ..className = 'series-slideshow';
  final slides = <HTMLElement>[];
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
    final href = (path != null && slug.isNotEmpty) ? '$path/$slug' : '';
    final sectionTitle = '${row['_section'] ?? ''}';

    final slide = document.createElement('div') as HTMLElement
      ..className = 'series-slide';

    if (image.isNotEmpty) {
      slide.appendChild(document.createElement('img') as HTMLImageElement
        ..className = 'series-slide-bg'
        ..src = image
        ..alt = title
        ..loading = 'lazy');
      media.add((url: image, alt: title));
    }

    final caption = document.createElement('div') as HTMLElement
      ..className = 'series-slide-caption';
    if (sectionTitle.isNotEmpty) {
      caption.appendChild(document.createElement('div') as HTMLElement
        ..className = 'series-slide-section'
        ..textContent = sectionTitle);
    }
    caption.appendChild(document.createElement('div') as HTMLElement
      ..className = 'series-slide-type'
      ..textContent = type);
    caption.appendChild(document.createElement('div') as HTMLElement
      ..className = 'series-slide-title'
      ..textContent = title);
    if (description.isNotEmpty) {
      caption.appendChild(document.createElement('div') as HTMLElement
        ..className = 'series-slide-desc'
        ..textContent = description);
    }
    if (href.isNotEmpty) {
      caption.appendChild(document.createElement('a') as HTMLAnchorElement
        ..className = 'series-slide-link'
        ..href = href
        ..textContent = 'View →');
    }
    slide.appendChild(caption);

    if (href.isNotEmpty) {
      // Whole slide clickable when it has a target — keep caption links too.
      slide.setAttribute('data-href', href);
      slide.classList.add('series-slide--linked');
    }
    slides.add(slide);
    root.appendChild(slide);
  }

  if (slides.isEmpty) {
    return root;
  }

  var index = 0;
  final counter = document.createElement('div') as HTMLElement
    ..className = 'series-slide-counter';
  final dots = document.createElement('div') as HTMLElement
    ..className = 'series-slide-dots';
  final dotEls = <HTMLElement>[];

  void show(int i) {
    index = i % slides.length;
    if (index < 0) index += slides.length;
    for (var k = 0; k < slides.length; k++) {
      slides[k].classList.toggle('is-active', k == index);
      dotEls[k].classList.toggle('is-active', k == index);
    }
    counter.textContent = '${index + 1} / ${slides.length}';
  }

  for (var k = 0; k < slides.length; k++) {
    final dot = document.createElement('button') as HTMLButtonElement
      ..className = 'series-slide-dot'
      ..type = 'button';
    dot.addEventListener('click', ((Event _) => show(k)).toJS);
    dots.appendChild(dot);
    dotEls.add(dot);
  }

  final prev = document.createElement('button') as HTMLButtonElement
    ..className = 'series-slide-nav series-slide-prev'
    ..type = 'button'
    ..textContent = '‹';
  final next = document.createElement('button') as HTMLButtonElement
    ..className = 'series-slide-nav series-slide-next'
    ..type = 'button'
    ..textContent = '›';
  prev.addEventListener('click', ((Event _) => show(index - 1)).toJS);
  next.addEventListener('click', ((Event _) => show(index + 1)).toJS);

  // Slide click → follow data-href (captions keep their own link).
  for (final slide in slides) {
    slide.addEventListener('click', ((MouseEvent e) {
      final href = slide.getAttribute('data-href');
      if (href != null &&
          href.isNotEmpty &&
          (e.target as Element?)?.closest('a') == null) {
        window.location.href = href;
      }
    }).toJS);
  }

  // Keyboard navigation while the slideshow is on screen.
  final onKey = ((KeyboardEvent e) {
    if (e.key == 'ArrowLeft') show(index - 1);
    if (e.key == 'ArrowRight') show(index + 1);
  }).toJS;
  window.addEventListener('keydown', onKey);

  // Autoplay with hover-pause and a manual toggle.
  var playing = true;
  Timer? timer;
  late final HTMLButtonElement playBtn;
  void setPlaying(bool v) {
    playing = v;
    playBtn.textContent = playing ? '⏸' : '▶';
    playBtn.setAttribute('aria-label', playing ? 'Pause slideshow' : 'Play slideshow');
    if (playing) {
      timer ??= Timer.periodic(const Duration(seconds: 7), (_) => show(index + 1));
    } else {
      timer?.cancel();
      timer = null;
    }
  }

  playBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'series-slide-nav series-slide-play'
    ..type = 'button';
  playBtn.addEventListener('click', ((Event _) => setPlaying(!playing)).toJS);
  root.addEventListener('mouseenter', ((Event _) {
    if (playing) { timer?.cancel(); }
  }).toJS);
  root.addEventListener('mouseleave', ((Event _) {
    if (playing && timer == null) {
      timer = Timer.periodic(const Duration(seconds: 7), (_) => show(index + 1));
    }
  }).toJS);

  final hud = document.createElement('div') as HTMLElement
    ..className = 'series-slide-hud';
  hud.appendChild(prev);
  hud.appendChild(counter);
  hud.appendChild(dots);
  hud.appendChild(playBtn);
  hud.appendChild(next);
  root.appendChild(hud);

  onWidgetRemoved(root, () {
    window.removeEventListener('keydown', onKey);
    timer?.cancel();
  });

  slides.first.classList.add('is-active');
  setPlaying(true);
  show(0);
  return root;
}
