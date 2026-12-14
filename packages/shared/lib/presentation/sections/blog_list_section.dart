library tendrilmesh_shared.presentation.sections.blog_list;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderBlogListSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'blog-list';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  final posts = content['posts'] as List<dynamic>? ?? [];
  // Detail route prefix for cards, e.g. '/blog' or '/projects'.
  final linkPrefix = content['linkPrefix'] as String? ?? '/blog';

  if (title.isNotEmpty) {
    final heading = document.createElement('h2');
    heading.className = 'blog-list-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  if (posts.isEmpty) {
    final empty = document.createElement('p');
    empty.className = 'blog-list-empty';
    empty.textContent = content['emptyText'] as String? ?? 'No posts yet.';
    container.appendChild(empty);
    return container;
  }

  final list = document.createElement('div');
  list.className = 'blog-list-grid';

  for (var post in posts) {
    final postData = post as Map<String, dynamic>?;
    if (postData == null) continue;

    final postTitle = postData['title'] as String? ?? '';
    final excerpt = postData['excerpt'] as String? ?? '';
    final date = postData['date'] as String? ?? '';
    final imageUrl = postData['imageUrl'] as String? ?? '';
    final slug = postData['slug'] as String? ?? '';
    final link = postData['link'] as String? ??
        (slug.isNotEmpty ? '$linkPrefix/$slug' : '');

    final card = document.createElement('article');
    card.className = 'blog-card';

    if (imageUrl.isNotEmpty) {
      final img = document.createElement('img') as HTMLImageElement;
      img.src = imageUrl;
      img.alt = postTitle;
      img.className = 'blog-card-image';
      img.loading = 'lazy';
      card.appendChild(img);
    }

    final body = document.createElement('div');
    body.className = 'blog-card-body';

    if (date.isNotEmpty) {
      final dateEl = document.createElement('time');
      dateEl.className = 'blog-card-date';
      dateEl.textContent = date;
      body.appendChild(dateEl);
    }

    if (postTitle.isNotEmpty) {
      final titleEl = document.createElement('h3');
      titleEl.className = 'blog-card-title';
      titleEl.textContent = postTitle;
      body.appendChild(titleEl);
    }

    if (excerpt.isNotEmpty) {
      final excerptEl = document.createElement('p');
      excerptEl.className = 'blog-card-excerpt';
      excerptEl.textContent = excerpt;
      body.appendChild(excerptEl);
    }

    card.appendChild(body);

    final target = link.isNotEmpty ? link : null;
    if (target != null) {
      final linkEl = document.createElement('a') as HTMLAnchorElement;
      linkEl.href = target;
      linkEl.textContent = 'Read more';
      linkEl.className = 'blog-card-link';
      card.appendChild(linkEl);
    }

    list.appendChild(card);
  }

  container.appendChild(list);

  return container;
}
