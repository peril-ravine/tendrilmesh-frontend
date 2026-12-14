library tendrilmesh_shared.presentation.sections.showcase_galleries;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/logger.dart';

/// Showcase galleries section renderer
Element renderShowcaseGalleriesSection(
    Section section, DesignTokens? designTokens) {
  TendrilMeshLogger.info('Initializing showcase galleries section: ${section.id}');

  final container = document.createElement('div');
  container.className = 'showcase-galleries-section';

  final config = section.config;
  final content = section.content as Map<String, dynamic>?;
  final styles = section.styles;

  // Apply styles from section configuration — config-driven values
  // only; all static chrome lives in tendrilmesh.css under .showcase-*.
  final containerElement = container as HTMLElement;
  if (styles != null) {
    if (styles['backgroundColor'] != null) {
      containerElement.style.backgroundColor =
          styles['backgroundColor'] as String;
    }
    if (styles['paddingY'] != null) {
      final paddingY = styles['paddingY'] as String;
      containerElement.style.paddingTop = paddingY;
      containerElement.style.paddingBottom = paddingY;
    }
    if (styles['gap'] != null) {
      containerElement.style.gap = styles['gap'] as String;
    }
  }

  // Get configuration values
  final columns = config['columns'] as int? ?? 3;
  final animateOnHover = config['animateOnHover'] as bool? ?? true;
  final theme = config['theme'] as String? ?? 'light';

  // Apply theme via modifier class (static chrome in tendrilmesh.css).
  containerElement.classList.add(
      theme == 'dark' ? 'showcase-galleries-dark' : 'showcase-galleries-light');

  // Create title section
  if (content != null && content['title'] != null) {
    final titleElement = document.createElement('h2') as HTMLElement
      ..textContent = content['title'] as String
      ..className = 'showcase-title';
    container.appendChild(titleElement);
  }

  // Create gallery grid — column count is the only inline style left
  // (it comes from section config).
  final grid = document.createElement('div') as HTMLElement
    ..className = 'showcase-grid'
    ..style.gridTemplateColumns = 'repeat($columns, 1fr)';

  // Get showcase items
  final items = content?['items'] as List<dynamic>? ?? [];

  for (final itemData in items) {
    final item = itemData as Map<String, dynamic>;
    final itemCard = _createShowcaseItem(item, animateOnHover);
    grid.appendChild(itemCard);
  }

  container.appendChild(grid);

  TendrilMeshLogger.info('Rendered ${items.length} showcase items');
  return container;
}

/// Create a single showcase item card
Element _createShowcaseItem(Map<String, dynamic> item, bool animateOnHover) {
  final card = document.createElement('div') as HTMLElement
    ..className = 'showcase-item${animateOnHover ? ' showcase-item--hoverable' : ''}';

  // Create image container
  final imageContainer = document.createElement('div') as HTMLElement
    ..className = 'showcase-item-media';

  final imageUrl = item['image'] as String?;
  if (imageUrl != null && imageUrl.isNotEmpty) {
    final image = document.createElement('img') as HTMLImageElement
      ..src = imageUrl
      ..alt = item['name'] as String? ?? 'Showcase item'
      ..className = 'showcase-item-img'
      ..loading = 'lazy';
    imageContainer.appendChild(image);
  }

  card.appendChild(imageContainer);

  // Create content overlay
  final contentOverlay = document.createElement('div') as HTMLElement
    ..className = 'showcase-item-content';

  // Add name
  final name = item['name'] as String?;
  if (name != null) {
    contentOverlay.appendChild(document.createElement('h3') as HTMLElement
      ..textContent = name
      ..className = 'showcase-item-name');
  }

  // Add description
  final description = item['description'] as String?;
  if (description != null) {
    contentOverlay.appendChild(document.createElement('p') as HTMLElement
      ..textContent = description
      ..className = 'showcase-item-desc');
  }

  // Add CTA button
  final cta = item['cta'] as Map<String, dynamic>?;
  if (cta != null) {
    final ctaLink = cta['link'] as String?;
    final ctaText = cta['text'] as String?;
    if (ctaLink != null && ctaText != null) {
      contentOverlay.appendChild(document.createElement('a') as HTMLAnchorElement
        ..href = ctaLink
        ..textContent = ctaText
        ..className = 'showcase-item-cta');
    }
  }

  card.appendChild(contentOverlay);

  return card;
}
