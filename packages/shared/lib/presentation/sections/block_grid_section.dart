library tendrilmesh_shared.presentation.sections.block_grid;

import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

/// Polymorphic uniform card grid — Are.na-style "blocks".
///
/// Every item renders inside an identical rigid box regardless of media
/// type: `text`, `image`, `link`, `channel` (breadcrumb-style), `audio`,
/// `pdf`, `video`. Optional instant-filter input narrows the grid
/// client-side without a reload.
///
/// Content shape:
/// ```json
/// {
///   "title": "Blocks",
///   "filter": true,
///   "filterPlaceholder": "Filter…",
///   "columns": 4,
///   "aspect": "1:1",
///   "items": [
///     {"type":"text","title":"Note","body":"…","meta":"tag"},
///     {"type":"image","title":"…","src":"…","href":"…"},
///     {"type":"channel","title":"Author / Channel","body":"…","href":"…"},
///     {"type":"audio","title":"…","src":"…"},
///     {"type":"pdf","title":"…","src":"…","href":"…"}
///   ]
/// }
/// ```
Element renderBlockGridSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'block-grid-section';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) return container;

  final title = content['title'] as String? ?? '';
  final items = content['items'] as List<dynamic>? ?? [];
  final showFilter = content['filter'] == true;
  final columns = (content['columns'] as num?)?.toInt() ?? 4;
  final aspect = content['aspect'] as String? ?? '1:1';

  if (title.isNotEmpty) {
    final h = document.createElement('h2');
    h.className = 'block-grid-title';
    h.textContent = title;
    container.appendChild(h);
  }

  HTMLInputElement? filterInput;
  if (showFilter) {
    filterInput = document.createElement('input') as HTMLInputElement;
    filterInput.className = 'block-grid-filter';
    filterInput.type = 'text';
    filterInput.placeholder =
        content['filterPlaceholder'] as String? ?? 'Filter…';
    container.appendChild(filterInput);
  }

  final grid = document.createElement('div') as HTMLElement;
  grid.className = 'block-grid';
  grid.style.setProperty('--block-cols', '$columns');
  grid.style.setProperty('--block-aspect', aspect);
  container.appendChild(grid);

  final cards = <({HTMLElement el, String hay})>[];
  for (final raw in items) {
    final item = raw as Map<String, dynamic>?;
    if (item == null) continue;
    final card = _blockCard(item);
    grid.appendChild(card.el);
    cards.add((el: card.el, hay: card.hay));
  }

  filterInput?.addEventListener('input', ((Event e) {
    final q = filterInput!.value.toLowerCase();
    for (final c in cards) {
      c.el.style.display =
          q.isEmpty || c.hay.contains(q) ? '' : 'none';
    }
  }).toJS);

  return container;
}

({HTMLElement el, String hay}) _blockCard(Map<String, dynamic> item) {
  final type = item['type'] as String? ?? 'text';
  final title = item['title'] as String? ?? '';
  final body = item['body'] as String? ?? '';
  final meta = item['meta'] as String? ?? '';
  final href = item['href'] as String? ?? '';
  final src = item['src'] as String? ?? '';

  final card = document.createElement('div') as HTMLElement;
  card.className = 'block-card block-card--$type';

  void wrapLink(HTMLElement inner) {
    if (href.isNotEmpty) {
      final a = document.createElement('a') as HTMLAnchorElement;
      a.className = 'block-card-link';
      a.href = href;
      a.appendChild(inner);
      card.appendChild(a);
    } else {
      card.appendChild(inner);
    }
  }

  final inner = document.createElement('div') as HTMLElement;
  inner.className = 'block-card-inner';

  switch (type) {
    case 'image':
      if (src.isNotEmpty) {
        final img = document.createElement('img') as HTMLImageElement;
        img.className = 'block-card-media';
        img.src = src;
        img.alt = title;
        img.loading = 'lazy';
        inner.appendChild(img);
      }
      break;
    case 'audio':
      if (src.isNotEmpty) {
        final audio = document.createElement('audio') as HTMLAudioElement;
        audio.className = 'block-card-audio';
        audio.controls = true;
        audio.preload = 'none';
        final source = document.createElement('source') as HTMLSourceElement;
        source.src = src;
        audio.appendChild(source);
        inner.appendChild(audio);
      }
      break;
    case 'pdf':
      if (src.isNotEmpty) {
        final frame = document.createElement('iframe') as HTMLIFrameElement;
        frame.className = 'block-card-pdf';
        frame.src = src;
        inner.appendChild(frame);
      }
      break;
    case 'video':
      if (src.isNotEmpty) {
        final video = document.createElement('video') as HTMLVideoElement;
        video.className = 'block-card-media';
        video.controls = true;
        video.preload = 'none';
        video.muted = true;
        final source = document.createElement('source') as HTMLSourceElement;
        source.src = src;
        video.appendChild(source);
        inner.appendChild(video);
      }
      break;
    case 'channel':
      final crumb = document.createElement('div') as HTMLElement;
      crumb.className = 'block-card-crumb';
      crumb.textContent = title.isNotEmpty ? title : body;
      inner.appendChild(crumb);
      if (body.isNotEmpty && body != title) {
        final b = document.createElement('div') as HTMLElement;
        b.className = 'block-card-body';
        b.textContent = body;
        inner.appendChild(b);
      }
      break;
    default: // text, link, unknown
      if (title.isNotEmpty) {
        final t = document.createElement('div') as HTMLElement;
        t.className = 'block-card-title';
        t.textContent = title;
        inner.appendChild(t);
      }
      if (body.isNotEmpty) {
        final b = document.createElement('div') as HTMLElement;
        b.className = 'block-card-body';
        b.textContent = body;
        inner.appendChild(b);
      }
  }

  if (meta.isNotEmpty && type != 'channel') {
    final m = document.createElement('div') as HTMLElement;
    m.className = 'block-card-meta';
    m.textContent = meta;
    inner.appendChild(m);
  }

  wrapLink(inner);

  final hay = '$title $body $meta ${item['tags'] ?? ''}'.toLowerCase();
  return (el: card, hay: hay);
}
