library tendrilmesh_shared.presentation.sections.stats_counter;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderStatsCounterSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'stats-counter';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  final stats = content['stats'] as List<dynamic>? ?? [];

  if (title.isNotEmpty) {
    final heading = document.createElement('h2');
    heading.className = 'stats-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final statsGrid = document.createElement('div');
  statsGrid.className = 'stats-grid';

  for (var stat in stats) {
    final statData = stat as Map<String, dynamic>?;
    if (statData == null) continue;

    final label = statData['label'] as String? ?? '';
    final value = statData['value'] as String? ?? '0';

    final statEl = document.createElement('div');
    statEl.className = 'stat-item';

    final valueEl = document.createElement('div');
    valueEl.className = 'stat-value';
    valueEl.textContent = value;
    statEl.appendChild(valueEl);

    if (label.isNotEmpty) {
      final labelEl = document.createElement('div');
      labelEl.className = 'stat-label';
      labelEl.textContent = label;
      statEl.appendChild(labelEl);
    }

    statsGrid.appendChild(statEl);
  }

  container.appendChild(statsGrid);

  return container;
}
