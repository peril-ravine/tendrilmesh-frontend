library trellis_shared.presentation.sections.footer;

import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

/// Footer section renderer
Element renderFooterSection(Section section, DesignTokens? designTokens) {
  final footer = document.createElement('footer');
  footer.className = 'footer-section';

  final config = section.config;
  final content = section.content as Map<String, dynamic>?;
  final styles = section.styles;

  // Apply styles from section configuration
  if (styles != null) {
    final footerElement = footer as HTMLElement;
    if (styles['backgroundColor'] != null) {
      footerElement.style.backgroundColor = styles['backgroundColor'] as String;
    }
    if (styles['textColor'] != null) {
      footerElement.style.color = styles['textColor'] as String;
    }
    if (styles['paddingY'] != null) {
      final paddingY = styles['paddingY'] as String;
      footerElement.style.paddingTop = paddingY;
      footerElement.style.paddingBottom = paddingY;
    }
  }

  // Create container
  final container = document.createElement('div');
  container.className = 'footer-container';

  // Add columns if specified
  final columns = config['columns'] as int? ?? 1;
  (container as HTMLElement).style.display = 'grid';
  (container as HTMLElement).style.gridTemplateColumns =
      'repeat($columns, 1fr)';
  (container as HTMLElement).style.gap = '20px';

  // Add content
  if (content != null) {
    if (content['text'] != null) {
      final text = document.createElement('p');
      text.innerHTML = (content['text'] as String).toJS;
      container.append(text);
    }

    // Add links if present
    if (content['links'] != null) {
      final linksList = document.createElement('ul');
      final links = content['links'] as List<dynamic>;
      for (final link in links) {
        final linkItem = document.createElement('li');
        final anchor = document.createElement('a') as HTMLAnchorElement;
        anchor.href = link['url'] as String? ?? '#';
        anchor.textContent = link['text'] as String? ?? 'Link';
        linkItem.append(anchor);
        linksList.append(linkItem);
      }
      container.append(linksList);
    }
  }

  footer.append(container);
  return footer;
}
