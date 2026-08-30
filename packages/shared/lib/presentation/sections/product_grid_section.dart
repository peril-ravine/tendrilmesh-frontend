library trellis_shared.presentation.sections.product_grid;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderProductGridSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'product-grid';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  final products = content['products'] as List<dynamic>? ?? [];

  if (title.isNotEmpty) {
    final heading = document.createElement('h2');
    heading.className = 'products-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final grid = document.createElement('div');
  grid.className = 'products-grid';

  for (var product in products) {
    final productData = product as Map<String, dynamic>?;
    if (productData == null) continue;

    final price = productData['price'] as String? ?? '';
    final condition = productData['condition'] as String? ?? 'new';
    final availability = productData['availability'] as String? ?? 'in_stock';

    final card = document.createElement('div');
    card.className = 'product-card';

    final priceEl = document.createElement('div');
    priceEl.className = 'product-price';
    priceEl.textContent = price;
    card.appendChild(priceEl);

    final conditionEl = document.createElement('div');
    conditionEl.className = 'product-condition';
    conditionEl.textContent = condition;
    card.appendChild(conditionEl);

    final availabilityEl = document.createElement('div');
    availabilityEl.className = 'product-availability';
    availabilityEl.textContent = availability;
    card.appendChild(availabilityEl);

    grid.appendChild(card);
  }

  container.appendChild(grid);

  return container;
}
