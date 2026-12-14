library tendrilmesh_shared.presentation.sections.price_tiers;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/logger.dart';

/// Price tiers section renderer that preserves full styling and layouts cards 3-across
Element renderPriceTiersSection(Section section, DesignTokens? designTokens) {
  TendrilMeshLogger.info('Initializing styled price tiers section: $section.id}');

  final container = document.createElement('div') as HTMLElement;
  container.className = 'price-tiers-section';

  final config = section.config;
  final content = section.content as Map<String, dynamic>?;
  final styles = section.styles;

  // Config-driven overrides only — all static chrome lives in
  // tendrilmesh.css under .price-tiers-*.
  if (styles != null) {
    if (styles['backgroundColor'] != null) {
      container.style.backgroundColor = styles['backgroundColor'] as String;
    }
    if (styles['paddingY'] != null) {
      container.style.paddingTop = styles['paddingY'] as String;
      container.style.paddingBottom = styles['paddingY'] as String;
    }
  }

  // 1. RESTORE MAIN MODULE HEADERS (Title & Subtitle above the row)
  if (content != null) {
    if (content['title'] != null) {
      final mainTitle = document.createElement('h2') as HTMLElement
        ..textContent = content['title'].toString()
        ..className = 'price-tiers-title';
      container.appendChild(mainTitle);
    }
    if (content['subtitle'] != null) {
      final mainSubtitle = document.createElement('p') as HTMLElement
        ..textContent = content['subtitle'].toString()
        ..className = 'price-tiers-subtitle';
      container.appendChild(mainSubtitle);
    }
  }

  final highlightedTier = config['highlightedTier'] as String? ?? '';

  // 2. FLEX ROW LAYOUT
  final rowContainer = document.createElement('div') as HTMLElement
    ..className = 'price-tiers-row';

  if (content != null && content['tiers'] is List) {
    final tiers = content['tiers'] as List;

    for (final tierData in tiers) {
      if (tierData is! Map) continue;
      final tier = tierData as Map<String, dynamic>;

      final id = tier['id'] as String? ?? '';
      final name = tier['name'] as String? ?? 'Plan';
      final price = tier['price'] as String? ?? '';
      final period = tier['period'] as String? ?? '';
      final description = tier['description'] as String? ?? '';
      final isHighlighted = id == highlightedTier;

      // CARD INFRASTRUCTURE CONTEXT
      final card = document.createElement('div') as HTMLElement
        ..className = 'price-tier-card${isHighlighted ? ' highlighted' : ''}';

      // MOST POPULAR BADGE
      if (isHighlighted) {
        card.appendChild(document.createElement('span') as HTMLElement
          ..textContent = 'MOST POPULAR'
          ..className = 'price-tier-badge');
      }

      // PLAN HEADER SIZING
      card.appendChild(document.createElement('h3') as HTMLElement
        ..textContent = name
        ..className = 'price-tier-name');

      // CARD SUBSCRIPTIONS PARAGRAPH
      card.appendChild(document.createElement('p') as HTMLElement
        ..textContent = description
        ..className = 'price-tier-desc');

      // PRICE AREA GROUPING
      final priceContainer = document.createElement('div') as HTMLElement
        ..className = 'price-tier-price';

      final priceVal = document.createElement('span') as HTMLElement
        ..textContent = price
        ..className = 'price-tier-price-val';
      priceContainer.appendChild(priceVal);

      if (period.isNotEmpty) {
        priceContainer.appendChild(document.createElement('span') as HTMLElement
          ..textContent = ' /$period'
          ..className = 'price-tier-price-period');
      }
      card.appendChild(priceContainer);

      // FEATURES SECTION SPACING
      final features = tier['features'] as List?;
      if (features != null) {
        final featuresList = document.createElement('ul') as HTMLElement
          ..className = 'price-tier-features';

        for (final feature in features) {
          final featureItem = document.createElement('li') as HTMLElement
            ..className = 'price-tier-feature';
          featureItem.appendChild(document.createElement('span') as HTMLElement
            ..textContent = '✓'
            ..className = 'price-tier-check');
          featureItem.appendChild(document.createElement('span') as HTMLElement
            ..textContent = feature.toString()
            ..className = 'price-tier-feature-text');
          featuresList.appendChild(featureItem);
        }
        card.appendChild(featuresList);
      }

      // ACTIONS INTERFACE SYSTEM BUTTONS
      final cta = tier['cta'] as Map?;
      if (cta != null) {
        final ctaLink = cta['link'] as String?;
        final ctaText = cta['text'] as String?;
        if (ctaLink != null && ctaText != null) {
          final button = document.createElement('a') as HTMLAnchorElement
            ..href = ctaLink
            ..textContent = ctaText
            ..className = 'price-tier-cta';
          card.appendChild(button);
        }
      }

      rowContainer.appendChild(card);
    }
  }

  container.appendChild(rowContainer);
  return container;
}
