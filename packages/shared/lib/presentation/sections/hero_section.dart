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
  if (config['backgroundImage'] != null) {
    (hero as HTMLElement).style.backgroundImage =
        'url(${config['backgroundImage']})';
    (hero as HTMLElement).style.backgroundSize = 'cover';
    (hero as HTMLElement).style.backgroundPosition = 'center';
  }

  // Apply height
  final height = config['height'] as String? ?? 'unset';
  (hero as HTMLElement).style.height = height;

  // Apply overlay opacity
  final overlayOpacity = (config['overlayOpacity'] as num?)?.toDouble() ?? 0.3;
  (hero as HTMLElement).style.position = 'relative';

  // Create overlay
  final overlay = document.createElement('div');
  overlay.className = 'hero-overlay';
  (overlay as HTMLElement).style.position = 'absolute';
  (overlay as HTMLElement).style.top = '0';
  (overlay as HTMLElement).style.left = '0';
  (overlay as HTMLElement).style.right = '0';
  (overlay as HTMLElement).style.bottom = '0';
  (overlay as HTMLElement).style.backgroundColor =
      'rgba(0, 0, 0, $overlayOpacity)';
  hero.append(overlay);

  // Create text container
  final textDiv = document.createElement('div');
  textDiv.className = 'hero-text';
  (textDiv as HTMLElement).style.position = 'relative';
  (textDiv as HTMLElement).style.zIndex = '1';
  (textDiv as HTMLElement).style.textAlign = 'center';
  (textDiv as HTMLElement).style.color = 'white';

  // Add image
  if (content != null && content['image'] != null) {
    final image = document.createElement('img') as HTMLImageElement;
    image.src = content['image'] as String;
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
