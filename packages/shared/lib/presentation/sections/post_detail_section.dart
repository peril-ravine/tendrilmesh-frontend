library tendrilmesh_shared.presentation.sections.post_detail;

import 'dart:js_interop';

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';

/// Renders a single content item fetched from the node's content API.
///
/// Used on pattern pages (e.g. `/blog/:slug`) whose page config declares
/// `dynamic: {collection, param}`. The frontend injects the fetched item
/// into `content['item']` before rendering. Falls back to the section's own
/// `content` keys so the section also works standalone.
///
/// Field resolution checks the item, then `item.metadata`, then the
/// section content — collections use heterogeneous shapes (`title` vs
/// `name`, `imageUrl` vs `image`, etc.).
Element renderPostDetailSection(
    Section section, DesignTokens? designTokens) {
  final variantOpt = section.config['variant'] ??
      (section.content is Map ? (section.content as Map)['variant'] : null);
  if (variantOpt == 'noir') {
    return _renderNoirPostDetail(section);
  }
  final container = document.createElement('article');
  container.className = 'post-detail tendrilmesh-widget-content';

  final content = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  final item = content['item'] is Map
      ? (content['item'] as Map).cast<String, dynamic>()
      : const <String, dynamic>{};

  Map<String, dynamic> metaOf(Map<String, dynamic> src) =>
      src['metadata'] is Map
          ? (src['metadata'] as Map).cast<String, dynamic>()
          : const <String, dynamic>{};

  final itemMeta = metaOf(item);
  final contentMeta = metaOf(content);

  /// First non-empty value across item keys, item.metadata, section
  /// content keys, and section content.metadata.
  String pick(List<String> keys) {
    for (final key in keys) {
      for (final source in [item, itemMeta, content, contentMeta]) {
        final v = source[key];
        if (v != null && v.toString().isNotEmpty) return v.toString();
      }
    }
    return '';
  }

  final title = pick(['title', 'name']);
  if (title.isNotEmpty) {
    final heading = document.createElement('h1');
    heading.className = 'post-detail-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final metaBits = <String>[
    pick(['date', 'year', 'publishedAt']),
    pick(['author', 'artist']),
    pick(['category', 'album', 'venue']),
  ].where((s) => s.isNotEmpty).toSet().toList();
  if (metaBits.isNotEmpty) {
    final meta = document.createElement('p');
    meta.className = 'post-detail-meta';
    meta.textContent = metaBits.join(' · ');
    container.appendChild(meta);
  }

  final imageUrl = pick(['imageUrl', 'image', 'cover', 'thumbnail']);
  if (imageUrl.isNotEmpty) {
    final img = document.createElement('img') as HTMLImageElement
      ..src = imageUrl
      ..alt = title
      ..className = 'post-detail-image';
    container.appendChild(img);
  }

  // `body` may be HTML (rendered via innerHTML) or plain text; `content`
  // key is an alias. `excerpt`/`description` show when no body exists.
  final rawBody = pick(['body', 'content', 'description', 'excerpt']);
  if (rawBody.isNotEmpty) {
    final isHtml = item['bodyIsHtml'] == true ||
        content['bodyIsHtml'] == true ||
        rawBody.contains('<');
    final body = document.createElement('div') as HTMLDivElement
      ..className = 'post-detail-body';
    if (isHtml) {
      body.innerHTML = rawBody.toJS;
    } else {
      body.textContent = rawBody;
    }
    container.appendChild(body);
  }

  // Collection-specific extras rendered as a small fact list.
  final facts = <String, String>{
    'price': pick(['price']),
    'duration': pick(['duration']),
    'availability': pick(['availability']),
    'condition': pick(['condition']),
    'ticketUrl': pick(['ticketUrl']),
  }..removeWhere((_, v) => v.isEmpty);
  if (facts.isNotEmpty) {
    final list = document.createElement('ul') as HTMLUListElement
      ..className = 'post-detail-facts';
    facts.forEach((key, value) {
      final li = document.createElement('li') as HTMLLIElement;
      li.appendChild(document.createElement('strong') as HTMLElement
        ..textContent = '$key:');
      li.appendChild(document.createTextNode(' $value'));
      list.appendChild(li);
    });
    container.appendChild(list);
  }

  final ticketUrl = pick(['ticketUrl']);
  if (ticketUrl.isNotEmpty && ticketUrl != '#') {
    final link = document.createElement('a') as HTMLAnchorElement
      ..href = ticketUrl
      ..textContent = 'Get tickets'
      ..className = 'post-detail-cta';
    container.appendChild(link);
  }

  return container;
}

// ---------------------------------------------------------------------------
// Noir variant — faithful port of PerilRavine's public detail components
// (PublicBlogPostDetail / PublicEventDetail / PublicSongDetail /
// PublicProjectDetail share this chrome): back link, aspect-video hero
// image, glowing mono title, meta line, optional info box, prose-noir
// body, configurable text blocks / link chips, and a related-items grid.
// ---------------------------------------------------------------------------

Element _renderNoirPostDetail(Section section) {
  final sectionContent = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};
  // Options resolve from content first, then config overrides — lets the
  // dashboard content editor drive variant/backPath/etc. without touching
  // the raw section config.
  final config = <String, dynamic>{...sectionContent, ...section.config};
  final content = sectionContent;
  final item = content['item'] is Map
      ? (content['item'] as Map).cast<String, dynamic>()
      : const <String, dynamic>{};

  // enrichPath — fetch a richer API payload (e.g. '/songs' →
  // /api/songs/{slug} with tracks/projects/series) and merge it over the
  // injected content item before rendering.
  final enrichPath = config['enrichPath']?.toString() ?? '';
  final slug = '${item['slug'] ?? ''}';
  final apiUrl =
      document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
  if (enrichPath.isNotEmpty && slug.isNotEmpty && apiUrl != null) {
    final host = document.createElement('div') as HTMLElement
      ..className = 'detail-noir-host';
    host.appendChild(document.createElement('p') as HTMLElement
      ..className = 'feed-empty'
      ..textContent = 'Loading…');
    ApiClient(baseUrl: apiUrl.content)
        .getJson('$enrichPath/$slug')
        .then((data) {
      Map<String, dynamic> enriched = const {};
      for (final key in ['song', 'event', 'project', 'series', 'data']) {
        if (data[key] is Map) {
          enriched = (data[key] as Map).cast<String, dynamic>();
          break;
        }
      }
      final merged = <String, dynamic>{...item, ...enriched};
      host.textContent = '';
      host.appendChild(_renderNoirPostDetailInner(section, merged));
    }).catchError((Object e) {
      TendrilMeshLogger.error('detail enrich failed', e);
      host.textContent = '';
      host.appendChild(_renderNoirPostDetailInner(section, item));
    });
    return host;
  }

  return _renderNoirPostDetailInner(section, item);
}

Element _renderNoirPostDetailInner(
    Section section, Map<String, dynamic> item) {
  final article = document.createElement('article') as HTMLElement
    ..className = 'detail-noir';

  final sectionContent = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};
  final config = <String, dynamic>{...sectionContent, ...section.config};
  final content = sectionContent;

  Map<String, dynamic> metaOf(Map<String, dynamic> src) =>
      src['metadata'] is Map
          ? (src['metadata'] as Map).cast<String, dynamic>()
          : const <String, dynamic>{};

  final itemMeta = metaOf(item);
  final contentMeta = metaOf(content);

  String pick(List<String> keys) {
    for (final key in keys) {
      for (final source in [item, itemMeta, content, contentMeta]) {
        final v = source[key];
        if (v != null && v.toString().isNotEmpty) return v.toString();
      }
    }
    return '';
  }

  // Back link ("← Back to blogs")
  final backPath = config['backPath']?.toString() ?? '/';
  final backLabel = config['backLabel']?.toString() ?? 'Back';
  article.appendChild(document.createElement('a') as HTMLAnchorElement
    ..className = 'detail-back'
    ..href = backPath
    ..textContent = '← Back to $backLabel');

  // Hero image
  final imageUrl = pick(['imageUrl', 'image', 'featured_image', 'thumbnail', 'cover']);
  if (imageUrl.isNotEmpty) {
    article.appendChild(document.createElement('img') as HTMLImageElement
      ..className = 'detail-hero'
      ..src = imageUrl
      ..alt = pick(['title', 'name'])
      ..loading = 'eager');
  }

  // Title + meta
  final title = pick(['title', 'name']);
  if (title.isNotEmpty) {
    article.appendChild(document.createElement('h1') as HTMLElement
      ..className = 'detail-title'
      ..textContent = title);
  }
  final metaBits = <String>[
    pick(['date', 'published_at', 'publishedAt', 'year', 'start_date']),
    pick(['author', 'artist']),
    pick(['status']),
  ].where((s) => s.isNotEmpty).toSet().toList();
  if (metaBits.isNotEmpty) {
    article.appendChild(document.createElement('p') as HTMLElement
      ..className = 'detail-meta'
      ..textContent = metaBits.join(' · '));
  }

  // Optional badges row (project_type / status chips like the original)
  final badges = config['badges'];
  if (badges is List) {
    final row = document.createElement('div') as HTMLElement
      ..className = 'detail-badges';
    for (final b in badges) {
      if (b is! Map) continue;
      final value = pick((b['keys'] as List? ?? const [])
          .map((k) => '$k')
          .toList());
      if (value.isEmpty) continue;
      row.appendChild(document.createElement('span') as HTMLElement
        ..className = 'detail-badge'
        ..textContent = '${b['prefix'] != null ? '${b['prefix']} ' : ''}$value');
    }
    if (row.children.length > 0) article.appendChild(row);
  }

  // Info box — bordered surface panel with icon rows (event date/venue/type)
  final infoFields = config['infoFields'];
  if (infoFields is List) {
    final box = document.createElement('div') as HTMLElement
      ..className = 'detail-info-box';
    for (final f in infoFields) {
      if (f is! Map) continue;
      final keys = (f['keys'] as List? ?? const [])
          .map((k) => '$k')
          .toList();
      final value = pick(keys);
      if (value.isEmpty) continue;
      final row = document.createElement('div') as HTMLElement
        ..className = 'detail-info-row';
      final icon = f['icon']?.toString() ?? '';
      if (icon.isNotEmpty) {
        row.appendChild(document.createTextNode('$icon '));
      }
      row.appendChild(document.createTextNode(value));
      box.appendChild(row);
    }
    if (box.children.length > 0) article.appendChild(box);
  }

  // Link lists — e.g. song "Part of" project chips.
  // [{title, list: 'projects', path: '/projects', label: 'title'}]
  final linkLists = config['linkLists'];
  if (linkLists is List) {
    for (final ll in linkLists) {
      if (ll is! Map) continue;
      final listKey = ll['list']?.toString() ?? '';
      final raw = item[listKey];
      if (raw is! List || raw.isEmpty) continue;
      final section = document.createElement('section') as HTMLElement
        ..className = 'detail-linklist';
      section.appendChild(document.createElement('h2') as HTMLElement
        ..className = 'detail-block-title'
        ..textContent = ll['title']?.toString() ?? '');
      final chips = document.createElement('ul') as HTMLElement
        ..className = 'detail-chips';
      for (final entry in raw) {
        if (entry is! Map) continue;
        final e = entry.cast<String, dynamic>();
        final slug = '${e['slug'] ?? e['id'] ?? ''}';
        if (slug.isEmpty) continue;
        final prefix = ll['path']?.toString() ?? '/';
        final li = document.createElement('li');
        final a = document.createElement('a') as HTMLAnchorElement
          ..className = 'detail-chip'
          ..href = '$prefix/$slug'
          ..textContent = '${e['title'] ?? e['name'] ?? slug}';
        li.appendChild(a);
        chips.appendChild(li);
      }
      if (chips.children.length > 0) {
        section.appendChild(chips);
        article.appendChild(section);
      }
    }
  }

  // Body — HTML or plain text inside .prose-noir.
  final rawBody = pick(['body', 'content', 'description', 'excerpt', 'lyrics']);
  if (rawBody.isNotEmpty) {
    final isHtml = item['bodyIsHtml'] == true ||
        content['bodyIsHtml'] == true ||
        rawBody.contains('<');
    final body = document.createElement('div') as HTMLDivElement
      ..className = 'prose-noir detail-body';
    if (isHtml) {
      body.innerHTML = rawBody.toJS;
    } else {
      body.textContent = rawBody;
    }
    article.appendChild(body);
  }

  // Text blocks — [{title, keys:[lyrics,chords,credits]}] rendered as
  // titled <pre> panels like the original song detail.
  final textBlocks = config['textBlocks'];
  if (textBlocks is List) {
    for (final tb in textBlocks) {
      if (tb is! Map) continue;
      final keys = (tb['keys'] as List? ?? const [])
          .map((k) => '$k')
          .toList();
      final value = pick(keys);
      if (value.isEmpty) continue;
      final section = document.createElement('section') as HTMLElement
        ..className = 'detail-textblock';
      section.appendChild(document.createElement('h2') as HTMLElement
        ..className = 'detail-block-title'
        ..textContent = tb['title']?.toString() ?? '');
      section.appendChild(document.createElement('pre') as HTMLElement
        ..className = 'detail-pre'
        ..textContent = value);
      article.appendChild(section);
    }
  }

  // Ticket / external CTA
  final ticketUrl = pick(['ticketUrl', 'checkout_url', 'external_url']);
  if (ticketUrl.isNotEmpty && ticketUrl != '#') {
    article.appendChild(document.createElement('a') as HTMLAnchorElement
      ..className = 'post-detail-cta'
      ..href = ticketUrl
      ..textContent = 'Get tickets');
  }

  // Prev/next pager — steps through the collection like slides.
  // config: {pager: {collection, path, label?}}
  final pager = config['pager'];
  if (pager is Map) {
    final pagerEl = document.createElement('nav') as HTMLElement
      ..className = 'detail-pager';
    article.appendChild(pagerEl);
    _renderPager(pagerEl, pager.cast<String, dynamic>(), item);
  }

  // Related items — same-collection mini grid like "Related Posts/Events".
  final related = config['related'];
  if (related is Map) {
    _renderRelated(article, related, item);
  }

  return article;
}

/// Fill [el] with prev/next links through `pager.collection`'s published
/// list, centered on the current item's slug.
void _renderPager(HTMLElement el, Map<String, dynamic> pager,
    Map<String, dynamic> item) {
  final collection = pager['collection']?.toString() ?? '';
  if (collection.isEmpty) return;
  final apiUrl =
      document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
  if (apiUrl == null) return;
  final selfSlug = item['slug']?.toString() ?? '';
  final path = pager['path']?.toString() ?? '/$collection';

  ApiClient(baseUrl: apiUrl.content)
      .getJson('/content/$collection')
      .then((data) {
    final list = data['items'] ?? data['data'] ?? data['list'];
    if (list is! List) return;
    final slugs = <String>[];
    for (final raw in list) {
      if (raw is! Map) continue;
      final m = raw.cast<String, dynamic>();
      final meta = m['metadata'] is Map
          ? (m['metadata'] as Map).cast<String, dynamic>()
          : const <String, dynamic>{};
      final slug = '${m['slug'] ?? m['id'] ?? meta['slug'] ?? ''}';
      if (slug.isNotEmpty) slugs.add(slug);
    }
    final idx = slugs.indexOf(selfSlug);
    if (idx < 0) return;

    void addLink(String dir, int target) {
      if (target < 0 || target >= slugs.length) return;
      final arrow = dir == 'prev' ? '‹' : '›';
      final a = document.createElement('a') as HTMLAnchorElement
        ..className = 'detail-pager-link detail-pager-$dir'
        ..href = '$path/${slugs[target]}'
        ..textContent = dir == 'prev' ? '$arrow Prev' : 'Next $arrow';
      el.appendChild(a);
    }

    // Order: prev, counter, next.
    addLink('prev', idx - 1);
    el.appendChild(document.createElement('span') as HTMLElement
      ..className = 'detail-pager-count'
      ..textContent = '${idx + 1} / ${slugs.length}');
    addLink('next', idx + 1);
  }).catchError((Object e) {
    TendrilMeshLogger.warn('detail pager fetch failed: $e');
  });
}

void _renderRelated(
    HTMLElement article, Map related, Map<String, dynamic> item) {
  final collection = related['collection']?.toString() ?? '';
  if (collection.isEmpty) return;
  final apiUrl =
      document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
  if (apiUrl == null) return;
  final client = ApiClient(baseUrl: apiUrl.content);
  final selfSlug = item['slug']?.toString() ?? '';
  final limit = (related['limit'] as num?)?.toInt() ?? 3;
  final label = related['label']?.toString() ?? 'Related';
  final path = related['path']?.toString() ?? '/';
  final typeLabel = related['typeLabel']?.toString() ?? label;

  client.getJson('/content/$collection').then((data) {
    final list = data['items'] ?? data['data'] ?? data['list'];
    if (list is! List) return;
    final cards = <Map<String, dynamic>>[];
    for (final raw in list) {
      if (raw is! Map) continue;
      final m = raw.cast<String, dynamic>();
      final meta = m['metadata'] is Map
          ? (m['metadata'] as Map).cast<String, dynamic>()
          : const <String, dynamic>{};
      String pick2(List<String> keys) {
        for (final k in keys) {
          final v = m[k] ?? meta[k];
          if (v != null && '$v'.isNotEmpty) return '$v';
        }
        return '';
      }

      final slug = pick2(['slug', 'id']);
      if (slug.isEmpty || slug == selfSlug) continue;
      cards.add({
        'slug': slug,
        'title': pick2(['title', 'name']),
        'subtitle': pick2(['excerpt', 'description', 'tagline']),
        'image': pick2(['imageUrl', 'image_url', 'featured_image', 'thumbnail']),
      });
      if (cards.length >= limit) break;
    }
    if (cards.isEmpty) return;

    final wrap = document.createElement('div') as HTMLElement
      ..className = 'detail-related';
    wrap.appendChild(document.createElement('h3') as HTMLElement
      ..className = 'detail-block-title'
      ..textContent = label);
    final grid = document.createElement('div') as HTMLElement
      ..className = 'detail-related-grid';
    for (final c in cards) {
      final a = document.createElement('a') as HTMLAnchorElement
        ..className = 'detail-related-card'
        ..href = '$path/${c['slug']}';
      final image = c['image']?.toString() ?? '';
      if (image.isNotEmpty) {
        a.appendChild(document.createElement('div') as HTMLElement
          ..className = 'detail-related-media'
          ..appendChild(document.createElement('img') as HTMLImageElement
            ..src = image
            ..alt = '${c['title']}'
            ..loading = 'lazy'));
      }
      a.appendChild(document.createElement('span') as HTMLElement
        ..className = 'detail-related-type'
        ..textContent = typeLabel);
      a.appendChild(document.createElement('h4') as HTMLElement
        ..className = 'detail-related-title'
        ..textContent = '${c['title']}');
      final subtitle = c['subtitle']?.toString() ?? '';
      if (subtitle.isNotEmpty) {
        a.appendChild(document.createElement('p') as HTMLElement
          ..className = 'detail-related-sub'
          ..textContent = subtitle);
      }
      grid.appendChild(a);
    }
    wrap.appendChild(grid);
    article.appendChild(wrap);
  }).catchError((Object e) {
    TendrilMeshLogger.error('related items fetch failed', e);
  });
}
