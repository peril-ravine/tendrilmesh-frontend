library trellis_shared.presentation.sections.hero;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

/// Hero section renderer
Element renderHeroSection(Section section, DesignTokens? designTokens) {
  final hero = document.createElement('div');
  hero.className = 'hero-section';

  final config = section.config;
  final content = section.content as Map<String, dynamic>?;
  final styles = section.styles;

  final opts = <String, dynamic>{...?content, ...config};

  // Split variant — text block beside a media panel, the most common
  // marketing-site hero shape. Config: imagePosition 'left'|'right'
  // (default 'right'); content.image is the media URL.
  if (opts['variant'] == 'split') {
    final split = document.createElement('div');
    split.className = 'hero-split';

    final text = document.createElement('div') as HTMLElement;
    text.className = 'hero-split-text';
    if (content?['eyebrow'] != null) {
      text.appendChild(document.createElement('p') as HTMLElement
        ..className = 'hero-eyebrow'
        ..textContent = content!['eyebrow'] as String);
    }
    if (content?['heading'] != null) {
      text.appendChild(document.createElement('h1') as HTMLElement
        ..className = 'hero-split-title'
        ..textContent = content!['heading'] as String);
    }
    if (content?['subheading'] != null) {
      text.appendChild(document.createElement('p') as HTMLElement
        ..className = 'hero-split-tagline'
        ..textContent = content!['subheading'] as String);
    }
    final cta = content?['cta'] as Map<String, dynamic>?;
    if (cta != null) {
      final button = document.createElement('a') as HTMLAnchorElement;
      button.href = cta['link'] as String? ?? '/';
      button.className = 'cta-button';
      button.textContent = cta['text'] as String? ?? 'Learn More';
      text.appendChild(button);
    }

    final media = document.createElement('div') as HTMLElement;
    media.className = 'hero-split-media';
    final imageUrl = content?['image'] as String? ?? '';
    if (imageUrl.isNotEmpty) {
      final img = document.createElement('img') as HTMLImageElement;
      img.src = imageUrl;
      img.alt = content?['imageAlt'] as String? ?? '';
      img.className = 'hero-split-img';
      media.appendChild(img);
    }

    final imageLeft = (opts['imagePosition'] as String? ?? 'right') == 'left';
    split.appendChild(imageLeft ? media : text);
    split.appendChild(imageLeft ? text : media);
    return split;
  }

  // Banner variant — the bordered mono title block used on perilravine.com's
  // feed homepage (feed.blade.php). No overlay, image, or CTA.
  if (opts['variant'] == 'banner') {
    final banner = document.createElement('div');
    banner.className = 'hero-banner';
    final inner = document.createElement('div') as HTMLElement
      ..className = 'hero-banner-inner';

    if (content?['eyebrow'] != null) {
      inner.appendChild(document.createElement('p') as HTMLElement
        ..className = 'hero-eyebrow'
        ..textContent = content!['eyebrow'] as String);
    }
    if (content?['heading'] != null) {
      inner.appendChild(document.createElement('h1') as HTMLElement
        ..className = 'hero-banner-title'
        ..textContent = content!['heading'] as String);
    }
    if (content?['subheading'] != null) {
      inner.appendChild(document.createElement('p') as HTMLElement
        ..className = 'hero-banner-tagline'
        ..textContent = content!['subheading'] as String);
    }
    banner.appendChild(inner);
    return banner;
  }

  // Apply styles from section configuration
  if (styles != null) {
    final heroElement = hero as HTMLElement;
    if (styles['paddingY'] != null) {
      final paddingY = styles['paddingY'] as String;
      heroElement.style.paddingTop = paddingY;
      heroElement.style.paddingBottom = paddingY;
    }
    if (styles['overlayColor'] != null) {
      // Will be used for overlay
    }
    if (styles['textAlign'] != null) {
      heroElement.style.textAlign = styles['textAlign'] as String;
    }
  }

  // Apply background image
  final backgroundImage = config['backgroundImage'];
  if (backgroundImage is String && backgroundImage.isNotEmpty) {
    (hero as HTMLElement).style.backgroundImage =
        'url($backgroundImage)';
    (hero).style.backgroundSize = 'cover';
    (hero).style.backgroundPosition = 'center';
  }

  // Apply height — an explicit height must also clear the class's
  // min-height:100vh or the hero can't be shorter than the viewport.
  final height = config['height'] as String? ?? 'unset';
  (hero as HTMLElement).style.height = height;
  if (height != 'unset') {
    hero.style.minHeight = '0';
  }

  // Apply overlay opacity
  final overlayOpacity = (config['overlayOpacity'] as num?)?.toDouble() ?? 0.3;
  (hero).style.position = 'relative';

  // Create overlay
  final overlay = document.createElement('div');
  overlay.className = 'hero-overlay';
  (overlay as HTMLElement).style.position = 'absolute';
  (overlay).style.top = '0';
  (overlay).style.left = '0';
  (overlay).style.right = '0';
  (overlay).style.bottom = '0';
  (overlay).style.backgroundColor =
      'rgba(0, 0, 0, $overlayOpacity)';
  hero.append(overlay);

  // Vertical placement of the text/CTA block — 'center' (default) or
  // 'bottom' to sit the CTA near the baseline of a background image.
  if ((opts['contentPosition'] as String? ?? 'center') == 'bottom') {
    hero.classList.add('hero-content-bottom');
  }

  // Create text container
  final textDiv = document.createElement('div');
  textDiv.className = 'hero-text';
  (textDiv as HTMLElement).style.position = 'relative';
  (textDiv).style.zIndex = '1';
  (textDiv).style.textAlign = 'center';
  (textDiv).style.color =
      config['textColor'] as String? ?? 'var(--color-textDark)';

  // Add image
  final heroImage = content?['image'];
  if (heroImage is String && heroImage.isNotEmpty) {
    final image = document.createElement('img') as HTMLImageElement;
    image.src = heroImage;
    textDiv.append(image);
  }
  // Add heading
  if (content != null && content['heading'] != null) {
    final heading = document.createElement('h1');
    heading.textContent = content['heading'] as String;
    textDiv.append(heading);
  }

  // Add subheading
  if (content != null && content['subheading'] != null) {
    final subheading = document.createElement('p');
    subheading.textContent = content['subheading'] as String;
    textDiv.append(subheading);
  }

  // Add CTA button
  if (content != null && content['cta'] != null) {
    final cta = content['cta'] as Map<String, dynamic>;
    final button = document.createElement('a') as HTMLAnchorElement;
    button.href = cta['link'] as String? ?? '/';
    button.className = 'cta-button';
    button.textContent = cta['text'] as String? ?? 'Learn More';
    button.style.display = 'inline-block';
    button.style.padding = '12px 24px';
    button.style.marginTop = '16px';
    button.style.textDecoration = 'none';
    button.style.borderRadius = '4px';
    textDiv.append(button);
  }

  hero.append(textDiv);
  return hero;
}
