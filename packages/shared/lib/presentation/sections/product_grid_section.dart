library tendrilmesh_shared.presentation.sections.product_grid;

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

    final name = productData['name'] as String? ??
        productData['title'] as String? ??
        '';
    final description = productData['description'] as String? ?? '';
    final imageUrl = productData['imageUrl'] as String? ?? '';
    final price = productData['price'] as String? ?? '';
    final condition = productData['condition'] as String? ?? 'new';
    final availability = productData['availability'] as String? ?? 'in_stock';
    final slug = productData['slug'] as String? ?? '';
    final link = productData['link'] as String? ??
        (slug.isNotEmpty ? '/merch/$slug' : '');

    final card = document.createElement('div');
    card.className = 'product-card';

    if (imageUrl.isNotEmpty) {
      final img = document.createElement('img') as HTMLImageElement;
      img.src = imageUrl;
      img.alt = name;
      img.className = 'product-image';
      img.loading = 'lazy';
      card.appendChild(img);
    }

    if (name.isNotEmpty) {
      final nameEl = document.createElement('div');
      nameEl.className = 'product-name';
      nameEl.textContent = name;
      card.appendChild(nameEl);
    }

    if (description.isNotEmpty) {
      final descEl = document.createElement('p');
      descEl.className = 'product-description';
      descEl.textContent = description;
      card.appendChild(descEl);
    }

    if (price.isNotEmpty) {
      final priceEl = document.createElement('div');
      priceEl.className = 'product-price';
      priceEl.textContent = price;
      card.appendChild(priceEl);
    }

    final metaEl = document.createElement('div');
    metaEl.className = 'product-meta';

    final conditionEl = document.createElement('span');
    conditionEl.className = 'product-condition';
    conditionEl.textContent = condition;
    metaEl.appendChild(conditionEl);

    final availabilityEl = document.createElement('span');
    availabilityEl.className = 'product-availability';
    availabilityEl.textContent = availability;
    metaEl.appendChild(availabilityEl);

    card.appendChild(metaEl);

    if (link.isNotEmpty) {
      final linkEl = document.createElement('a') as HTMLAnchorElement;
      linkEl.href = link;
      linkEl.textContent = 'View';
      linkEl.className = 'product-link';
      card.appendChild(linkEl);
    }

    grid.appendChild(card);
  }

  container.appendChild(grid);

  return container;
}
