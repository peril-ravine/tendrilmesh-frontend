library tendrilmesh_shared.presentation.sections.testimonials_grid;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderTestimonialsGridSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'testimonials-grid';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  final testimonials = content['testimonials'] as List<dynamic>? ?? [];

  if (title.isNotEmpty) {
    final heading = document.createElement('h2');
    heading.className = 'testimonials-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final grid = document.createElement('div');
  grid.className = 'testimonials-grid-container';

  for (var testimonial in testimonials) {
    final testimonialData = testimonial as Map<String, dynamic>?;
    if (testimonialData == null) continue;

    final text = testimonialData['text'] as String? ?? '';
    final author = testimonialData['author'] as String? ?? '';
    final rating = testimonialData['rating'] as int? ?? 5;

    final card = document.createElement('div');
    card.className = 'testimonial-card';

    final ratingEl = document.createElement('div');
    ratingEl.className = 'testimonial-rating';
    ratingEl.textContent = '★' * rating;
    card.appendChild(ratingEl);

    if (text.isNotEmpty) {
      final textEl = document.createElement('p');
      textEl.className = 'testimonial-text';
      textEl.textContent = text;
      card.appendChild(textEl);
    }

    if (author.isNotEmpty) {
      final authorEl = document.createElement('div');
      authorEl.className = 'testimonial-author';
      authorEl.textContent = "- $author";
      card.appendChild(authorEl);
    }

    grid.appendChild(card);
  }

  container.appendChild(grid);

  return container;
}
