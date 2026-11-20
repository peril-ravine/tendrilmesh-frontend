library trellis_shared.presentation.sections.showcase_galleries;

import 'dart:js_interop';
import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/logger.dart';

/// Showcase galleries section renderer
Element renderShowcaseGalleriesSection(
    Section section, DesignTokens? designTokens) {
  TrellisLogger.info('Initializing showcase galleries section: ${section.id}');

  final container = document.createElement('div');
  container.className = 'showcase-galleries-section';

  final config = section.config;
  final content = section.content as Map<String, dynamic>?;
  final styles = section.styles;

  // Apply styles from section configuration
  if (styles != null) {
    final containerElement = container as HTMLElement;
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

  // Apply theme
  final containerElement = container as HTMLElement;
  if (theme == 'dark') {
    containerElement.style.backgroundColor = 'var(--color-background)';
    containerElement.style.color = 'var(--color-textDark)';
  } else {
    containerElement.style.backgroundColor = 'var(--color-surface)';
    containerElement.style.color = 'var(--color-textDark)';
  }

  // Create title section
  if (content != null && content['title'] != null) {
    final titleElement = document.createElement('h2') as HTMLElement;
    titleElement.textContent = content['title'] as String;
    titleElement.style.textAlign = 'center';
    titleElement.style.marginBottom = '40px';
    titleElement.style.fontSize = '2rem';
    container.appendChild(titleElement);
  }

  // Create gallery grid
  final grid = document.createElement('div') as HTMLElement;
  grid.className = 'showcase-grid';
  grid.style.display = 'grid';
  grid.style.gridTemplateColumns = 'repeat($columns, 1fr)';
  grid.style.gap = '30px';
  grid.style.padding = '40px';
  grid.style.maxWidth = '1200px';
  grid.style.margin = '0 auto';

  // Get showcase items
  final items = content?['items'] as List<dynamic>? ?? [];

  for (final itemData in items) {
    final item = itemData as Map<String, dynamic>;
    final itemCard = _createShowcaseItem(item, animateOnHover);
    grid.appendChild(itemCard);
  }

  container.appendChild(grid);

  TrellisLogger.info('Rendered ${items.length} showcase items');
  return container;
}

/// Create a single showcase item card
Element _createShowcaseItem(Map<String, dynamic> item, bool animateOnHover) {
  final card = document.createElement('div') as HTMLElement;
  card.className = 'showcase-item';
  card.style.position = 'relative';
  card.style.overflow = 'hidden';
  card.style.borderRadius = '8px';
  card.style.boxShadow = '0 4px 6px rgba(0, 0, 0, 0.1)';
  card.style.transition =
      animateOnHover ? 'transform 0.3s ease, box-shadow 0.3s ease' : 'none';

  if (animateOnHover) {
    card.addEventListener(
        'mouseenter',
        ((Event event) {
          card.style.transform = 'translateY(-10px)';
          card.style.boxShadow = '0 8px 12px rgba(0, 0, 0, 0.2)';
        }).toJS);

    card.addEventListener(
        'mouseleave',
        ((Event event) {
          card.style.transform = 'translateY(0)';
          card.style.boxShadow = '0 4px 6px rgba(0, 0, 0, 0.1)';
        }).toJS);
  }

  // Create image container
  final imageContainer = document.createElement('div') as HTMLElement;
  imageContainer.style.position = 'relative';
  imageContainer.style.paddingTop = '56.25%'; // 16:9 aspect ratio
  imageContainer.style.backgroundColor = 'var(--color-border)';

  final imageUrl = item['image'] as String?;
  if (imageUrl != null && imageUrl.isNotEmpty) {
    final image = document.createElement('img') as HTMLImageElement;
    image.src = imageUrl;
    image.alt = item['name'] as String? ?? 'Showcase item';
    image.style.position = 'absolute';
    image.style.top = '0';
    image.style.left = '0';
    image.style.width = '100%';
    image.style.height = '100%';
    image.style.objectFit = 'cover';
    image.loading = 'lazy';
    imageContainer.appendChild(image);
  }

  card.appendChild(imageContainer);

  // Create content overlay
  final contentOverlay = document.createElement('div') as HTMLElement;
  contentOverlay.style.padding = '20px';

  // Add name
  final name = item['name'] as String?;
  if (name != null) {
    final nameElement = document.createElement('h3') as HTMLElement;
    nameElement.textContent = name;
    nameElement.style.margin = '0 0 10px 0';
    nameElement.style.fontSize = '1.25rem';
    nameElement.style.fontWeight = '600';
    contentOverlay.appendChild(nameElement);
  }

  // Add description
  final description = item['description'] as String?;
  if (description != null) {
    final descElement = document.createElement('p') as HTMLElement;
    descElement.textContent = description;
    descElement.style.margin = '0 0 15px 0';
    descElement.style.fontSize = '0.95rem';
    descElement.style.lineHeight = '1.5';
    descElement.style.color = 'var(--color-textLight)';
    contentOverlay.appendChild(descElement);
  }

  // Add CTA button
  final cta = item['cta'] as Map<String, dynamic>?;
  if (cta != null) {
    final ctaLink = cta['link'] as String?;
    final ctaText = cta['text'] as String?;
    if (ctaLink != null && ctaText != null) {
      final button = document.createElement('a') as HTMLAnchorElement;
      button.href = ctaLink;
      button.textContent = ctaText;
      button.style.display = 'inline-block';
      button.style.padding = '10px 20px';
      button.style.backgroundColor = 'var(--color-primary)';
      button.style.color = 'var(--color-background)';
      button.style.textDecoration = 'none';
      button.style.borderRadius = '4px';
      button.style.fontWeight = '500';
      button.style.transition = 'background-color 0.2s ease';
      button.addEventListener(
          'mouseenter',
          ((Event event) {
            button.style.backgroundColor = 'var(--color-accent)';
          }).toJS);
      button.addEventListener(
          'mouseleave',
          ((Event event) {
            button.style.backgroundColor = 'var(--color-primary)';
          }).toJS);
      contentOverlay.appendChild(button);
    }
  }

  card.appendChild(contentOverlay);

  return card;
}
