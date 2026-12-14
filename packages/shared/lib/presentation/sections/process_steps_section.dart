library tendrilmesh_shared.presentation.sections.process_steps;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

/// Numbered process / "how it works" steps — the generic counterpart to
/// featureMatrix's comparison table. Content: {title, steps:[{title,
/// description, icon?}]}; steps render in order with auto numbering.
Element renderProcessStepsSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'process-steps';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  final steps = content['steps'] as List<dynamic>? ?? [];

  if (title.isNotEmpty) {
    final heading = document.createElement('h2');
    heading.className = 'steps-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final list = document.createElement('div');
  list.className = 'steps-list';

  var index = 0;
  for (var step in steps) {
    final s = step as Map<String, dynamic>?;
    if (s == null) continue;
    index++;

    final el = document.createElement('div');
    el.className = 'process-step';

    final number = document.createElement('span');
    number.className = 'process-step-number';
    number.textContent = (s['number'] ?? index).toString();
    el.appendChild(number);

    final body = document.createElement('div');
    body.className = 'process-step-body';

    final stepTitle = s['title'] as String? ?? '';
    if (stepTitle.isNotEmpty) {
      final t = document.createElement('h3');
      t.className = 'process-step-title';
      t.textContent = stepTitle;
      body.appendChild(t);
    }
    final desc = s['description'] as String? ?? '';
    if (desc.isNotEmpty) {
      final d = document.createElement('p');
      d.className = 'process-step-desc';
      d.textContent = desc;
      body.appendChild(d);
    }
    el.appendChild(body);
    list.appendChild(el);
  }

  container.appendChild(list);
  return container;
}
