library trellis_shared.presentation.sections.service_menu;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderServiceMenuSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'service-menu';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  final treatments = content['treatments'] as List<dynamic>? ?? [];

  if (title.isNotEmpty) {
    final heading = document.createElement('h2');
    heading.className = 'services-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final treatmentsList = document.createElement('div');
  treatmentsList.className = 'treatments-list';

  for (var treatment in treatments) {
    final treatmentData = treatment as Map<String, dynamic>?;
    if (treatmentData == null) continue;

    final name = treatmentData['name'] as String? ??
        treatmentData['title'] as String? ??
        '';
    final duration = treatmentData['duration'] as String? ?? '';
    final pricing = treatmentData['pricing'] as String? ?? '';
    final description = treatmentData['description'] as String? ?? '';

    final treatmentEl = document.createElement('div');
    treatmentEl.className = 'treatment-item';

    if (name.isNotEmpty) {
      final nameEl = document.createElement('h3');
      nameEl.className = 'treatment-name';
      nameEl.textContent = name;
      treatmentEl.appendChild(nameEl);
    }

    final header = document.createElement('div');
    header.className = 'treatment-header';

    if (duration.isNotEmpty) {
      final durationEl = document.createElement('span');
      durationEl.className = 'treatment-duration';
      durationEl.textContent = duration;
      header.appendChild(durationEl);
    }

    if (pricing.isNotEmpty) {
      final pricingEl = document.createElement('span');
      pricingEl.className = 'treatment-pricing';
      pricingEl.textContent = pricing;
      header.appendChild(pricingEl);
    }

    treatmentEl.appendChild(header);

    if (description.isNotEmpty) {
      final descEl = document.createElement('p');
      descEl.className = 'treatment-description';
      descEl.textContent = description;
      treatmentEl.appendChild(descEl);
    }

    treatmentsList.appendChild(treatmentEl);
  }

  container.appendChild(treatmentsList);

  return container;
}
