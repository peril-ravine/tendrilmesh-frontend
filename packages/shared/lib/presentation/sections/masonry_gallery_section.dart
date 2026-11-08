library trellis_shared.presentation.sections.masonry_gallery;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderMasonryGallerySection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'masonry-gallery';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  final items = content['items'] as List<dynamic>? ?? [];

  if (title.isNotEmpty) {
    final heading = document.createElement('h2');
    heading.className = 'gallery-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final grid = document.createElement('div');
  grid.className = 'masonry-grid';

  for (var item in items) {
    final itemData = item as Map<String, dynamic>?;
    if (itemData == null) continue;

    final imageUrl = itemData['imageUrl'] as String? ?? '';
    final aspectRatio = itemData['aspectRatio'] as String? ?? '16:9';
    final metadata = itemData['metadata'] as Map<String, dynamic>? ?? {};

    final card = document.createElement('div') as HTMLElement;
    card.className = 'gallery-item';
    card.setAttribute('data-aspect-ratio', aspectRatio);

    final slug = itemData['slug'] as String? ?? '';

    if (imageUrl.isNotEmpty) {
      final img = document.createElement('img') as HTMLImageElement;
      img.src = imageUrl;
      img.alt = metadata['title'] as String? ?? '';
      if (slug.isNotEmpty) {
        final link = document.createElement('a') as HTMLAnchorElement
          ..href = '/gallery/$slug'
          ..className = 'gallery-item-link';
        link.appendChild(img);
        card.appendChild(link);
      } else {
        card.appendChild(img);
      }
    }

    grid.appendChild(card);
  }

  container.appendChild(grid);

  return container;
}
