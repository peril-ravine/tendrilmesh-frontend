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
///
/// Field resolution checks the item, then `item.metadata`, then the
/// section content — collections use heterogeneous shapes (`title` vs
/// `name`, `imageUrl` vs `image`, etc.).
Element renderPostDetailSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('article');
  container.className = 'post-detail trellis-widget-content';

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
      final li = document.createElement('li') as HTMLLIElement
        ..innerHTML = '<strong>${key}:</strong> $value'.toJS;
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
