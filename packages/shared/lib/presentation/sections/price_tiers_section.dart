library trellis_shared.presentation.sections.price_tiers;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/logger.dart';

/// Price tiers section renderer that preserves full styling and layouts cards 3-across
Element renderPriceTiersSection(Section section, DesignTokens? designTokens) {
  TrellisLogger.info('Initializing styled price tiers section: $section.id}');

  final container = document.createElement('div') as HTMLElement;
  container.className = 'price-tiers-section';
  container.style.padding = '80px 20px';
  container.style.maxWidth = '1200px';
  container.style.margin = '0 auto';
  container.style.fontFamily = 'Inter, system-ui, -apple-system, sans-serif';

  final config = section.config;
  final content = section.content as Map<String, dynamic>?;
  final styles = section.styles;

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
      final mainTitle = document.createElement('h2') as HTMLElement;
      mainTitle.textContent = content['title'].toString();
      mainTitle.style.textAlign = 'center';
      mainTitle.style.fontSize = '2.5rem';
      mainTitle.style.fontWeight = '800';
      mainTitle.style.color = 'var(--color-textDark)';
      mainTitle.style.margin = '0 0 12px 0';
      mainTitle.style.letterSpacing = '-0.5px';
      container.appendChild(mainTitle);
    }
    if (content['subtitle'] != null) {
      final mainSubtitle = document.createElement('p') as HTMLElement;
      mainSubtitle.textContent = content['subtitle'].toString();
      mainSubtitle.style.textAlign = 'center';
      mainSubtitle.style.fontSize = '1.15rem';
      mainSubtitle.style.color = 'var(--color-textLight)';
      mainSubtitle.style.margin = '0 auto 40px auto';
      mainSubtitle.style.maxWidth = '600px';
      mainSubtitle.style.lineHeight = '1.5';
      container.appendChild(mainSubtitle);
    }
  }

  final highlightedTier = config['highlightedTier'] as String? ?? '';

  // 2. FLEX ROW LAYOUT
  final rowContainer = document.createElement('div') as HTMLElement;
  rowContainer.className = 'price-tiers-row';
  rowContainer.style.display = 'flex';
  rowContainer.style.flexDirection = 'row';
  rowContainer.style.flexWrap = 'wrap';
  rowContainer.style.justifyContent = 'center';
  rowContainer.style.gap = '32px';
  rowContainer.style.width = '100%';
  rowContainer.style.boxSizing = 'border-box';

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
      final card = document.createElement('div') as HTMLElement;
      card.className = 'price-tier-card${isHighlighted ? ' highlighted' : ''}';

      card.style.flex = '1 1 calc(33.333% - 32px)';
      card.style.minWidth = '300px';
      card.style.maxWidth = '360px';
      card.style.padding = '40px 32px';
      card.style.backgroundColor = 'var(--color-surface)';
      card.style.border =
          isHighlighted ? '2px solid var(--color-primary)' : '1px solid var(--color-border)';
      card.style.borderRadius = '16px';
      card.style.boxShadow = isHighlighted
          ? '0 20px 40px rgba(0, 0, 0, 0.25)'
          : '0 10px 30px rgba(0, 0, 0, 0.2)';
      card.style.display = 'flex';
      card.style.flexDirection = 'column';
      card.style.boxSizing = 'border-box';
      card.style.position = 'relative';
      card.style.transition = 'transform 0.2s ease, box-shadow 0.2s ease';

      // MOST POPULAR BADGE
      if (isHighlighted) {
        final badge = document.createElement('span') as HTMLElement;
        badge.textContent = 'MOST POPULAR';
        badge.style.position = 'absolute';
        badge.style.top = '-14px';
        badge.style.left = '50%';
        badge.style.transform = 'translateX(-50%)';
        badge.style.backgroundColor = 'var(--color-primary)';
        badge.style.color = 'var(--color-background)';
        badge.style.padding = '6px 16px';
        badge.style.borderRadius = '30px';
        badge.style.fontSize = '0.7rem';
        badge.style.fontWeight = '800';
        badge.style.letterSpacing = '1px';
        badge.style.boxShadow = '0 4px 10px rgba(0, 0, 0, 0.3)';
        card.appendChild(badge);
      }

      // PLAN HEADER SIZING
      final title = document.createElement('h3') as HTMLElement;
      title.textContent = name;
      title.style.margin = '0 0 8px 0';
      title.style.fontSize = '1.5rem';
      title.style.fontWeight = '700';
      title.style.color = 'var(--color-textDark)';
      card.appendChild(title);

      // CARD SUBSCRIPTIONS PARAGRAPH
      final desc = document.createElement('p') as HTMLElement;
      desc.textContent = description;
      desc.style.margin = '0 0 28px 0';
      desc.style.color = 'var(--color-textLight)';
      desc.style.fontSize = '0.95rem';
      desc.style.lineHeight = '1.4';
      desc.style.minHeight = '42px';
      card.appendChild(desc);

      // PRICE AREA GROUPING
      final priceContainer = document.createElement('div') as HTMLElement;
      priceContainer.style.margin = '0 0 32px 0';
      priceContainer.style.display = 'flex';
      priceContainer.style.alignItems = 'baseline';

      final priceVal = document.createElement('span') as HTMLElement;
      priceVal.textContent = price;
      priceVal.style.fontSize = '2.6rem';
      priceVal.style.fontWeight = '800';
      priceVal.style.color = 'var(--color-textDark)';
      priceVal.style.letterSpacing = '-1px';
      priceContainer.appendChild(priceVal);

      if (period.isNotEmpty) {
        final pricePeriod = document.createElement('span') as HTMLElement;
        pricePeriod.textContent = ' /$period';
        pricePeriod.style.color = 'var(--color-textLight)';
        pricePeriod.style.marginLeft = '6px';
        pricePeriod.style.fontSize = '1rem';
        pricePeriod.style.fontWeight = '500';
        priceContainer.appendChild(pricePeriod);
      }
      card.appendChild(priceContainer);

      // FEATURES SECTION SPACING
      final features = tier['features'] as List?;
      if (features != null) {
        final featuresList = document.createElement('ul') as HTMLElement;
        featuresList.style.listStyle = 'none';
        featuresList.style.padding = '0';
        featuresList.style.margin = '0 0 40px 0';
        featuresList.style.flexGrow = '1';

        for (final feature in features) {
          final featureItem = document.createElement('li') as HTMLElement;
          featureItem.style.padding = '12px 0';
          featureItem.style.borderBottom = '1px solid var(--color-border)';
          featureItem.style.color = 'var(--color-textDark)';
          featureItem.style.fontSize = '0.95rem';
          featureItem.style.display = 'flex';
          featureItem.style.alignItems = 'center';

          final check = document.createElement('span') as HTMLElement
            ..textContent = '✓'
            ..style.cssText =
                'color: var(--color-primary); margin-right: 12px; font-weight: 700; font-size: 1.1rem;';
          featureItem.appendChild(check);
          featureItem.appendChild(document.createElement('span') as HTMLElement
            ..textContent = feature.toString()
            ..style.lineHeight = '1.2');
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
          final button = document.createElement('a') as HTMLAnchorElement;
          button.href = ctaLink;
          button.textContent = ctaText;
          button.style.display = 'block';
          button.style.width = '100%';
          button.style.padding = '15px 0';
          button.style.textAlign = 'center';
          button.style.backgroundColor = isHighlighted ? 'var(--color-primary)' : 'var(--color-secondary)';
          button.style.color = 'var(--color-textDark)';
          button.style.textDecoration = 'none';
          button.style.borderRadius = '10px';
          button.style.fontWeight = '600';
          button.style.fontSize = '1rem';
          button.style.boxSizing = 'border-box';
          button.style.boxShadow =
              isHighlighted ? '0 8px 20px rgba(0, 0, 0, 0.3)' : 'none';
          button.style.transition = 'all 0.2s ease';

          card.appendChild(button);
        }
      }

      rowContainer.appendChild(card);
    }
  }

  container.appendChild(rowContainer);
  return container;
}
