library trellis_shared.presentation.sections.post_detail;

import 'dart:js_interop';

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

/// Renders a single content item fetched from the node's content API.
///
/// Used on pattern pages (e.g. `/blog/:slug`) whose page config declares
/// `dynamic: {collection, param}`. The frontend injects the fetched item
/// into `content['item']` before rendering. Falls back to the section's own
/// `content` keys so the section also works standalone.
Element renderPostDetailSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('article');
  container.className = 'post-detail trellis-widget-content';

  final content = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  final item = content['item'] is Map
      ? (content['item'] as Map).cast<String, dynamic>()
      : content;

  String pick(String key) =>
      (item[key] ?? content[key])?.toString() ?? '';

  final title = pick('title');
  if (title.isNotEmpty) {
    final heading = document.createElement('h1');
    heading.className = 'post-detail-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final metaBits = <String>[
    pick('date'),
    pick('author'),
    pick('category'),
  ].where((s) => s.isNotEmpty).toList();
  if (metaBits.isNotEmpty) {
    final meta = document.createElement('p');
    meta.className = 'post-detail-meta';
    meta.textContent = metaBits.join(' · ');
    container.appendChild(meta);
  }

  final imageUrl = pick('imageUrl').isNotEmpty
      ? pick('imageUrl')
      : pick('image');
  if (imageUrl.isNotEmpty) {
    final img = document.createElement('img') as HTMLImageElement
      ..src = imageUrl
      ..alt = title
      ..className = 'post-detail-image';
    container.appendChild(img);
  }

  // `body` may be HTML (rendered via innerHTML) or plain text; `content`
  // key is an alias. `excerpt` shows when no body exists.
  final rawBody = pick('body').isNotEmpty ? pick('body') : pick('content');
  if (rawBody.isNotEmpty) {
    if (content['bodyIsHtml'] == true ||
        content['item'] is Map &&
            ((content['item'] as Map)['bodyIsHtml'] == true)) {
      final html = document.createElement('div') as HTMLDivElement
        ..className = 'post-detail-body'
        ..innerHTML = rawBody.toJS;
      container.appendChild(html);
    } else {
      final body = document.createElement('div') as HTMLDivElement
        ..className = 'post-detail-body'
        ..textContent = rawBody;
      container.appendChild(body);
    }
  } else {
    final excerpt = pick('excerpt');
    if (excerpt.isNotEmpty) {
      final body = document.createElement('div') as HTMLDivElement
        ..className = 'post-detail-body post-detail-excerpt'
        ..textContent = excerpt;
      container.appendChild(body);
    }
  }

  return container;
}
