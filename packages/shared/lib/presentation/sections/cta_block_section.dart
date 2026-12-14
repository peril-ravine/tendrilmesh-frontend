library tendrilmesh_shared.presentation.sections.cta_block;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderCtaBlockSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'cta-block';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  final description = content['description'] as String? ?? '';
  final buttonText = content['buttonText'] as String? ?? 'Learn More';
  final buttonLink = content['buttonLink'] as String? ?? '#';

  if (title.isNotEmpty) {
    final heading = document.createElement('h2');
    heading.className = 'cta-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  if (description.isNotEmpty) {
    final descEl = document.createElement('p');
    descEl.className = 'cta-description';
    descEl.textContent = description;
    container.appendChild(descEl);
  }

  final button = document.createElement('a') as HTMLAnchorElement;
  button.href = buttonLink;
  button.className = 'cta-button';
  button.textContent = buttonText;
  container.appendChild(button);

  return container;
}
