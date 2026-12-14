library tendrilmesh_shared.presentation.sections.feature_matrix;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderFeatureMatrixSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'feature-matrix';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  final features = content['features'] as List<dynamic>? ?? [];
  final plans =
      content['plans'] as List<dynamic>? ?? ['basic', 'pro', 'enterprise'];

  if (title.isNotEmpty) {
    final heading = document.createElement('h2');
    heading.className = 'matrix-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final table = document.createElement('table');
  table.className = 'feature-table';

  final thead = document.createElement('thead');
  final headerRow = document.createElement('tr');

  final featureHeader = document.createElement('th');
  featureHeader.textContent = 'Feature';
  headerRow.appendChild(featureHeader);

  for (var plan in plans) {
    final planHeader = document.createElement('th');
    planHeader.className = 'plan-header';
    planHeader.textContent = plan.toString();
    headerRow.appendChild(planHeader);
  }

  thead.appendChild(headerRow);
  table.appendChild(thead);

  final tbody = document.createElement('tbody');

  for (var feature in features) {
    final featureData = feature as Map<String, dynamic>?;
    if (featureData == null) continue;

    final featureName = featureData['name'] as String? ?? '';
    final row = document.createElement('tr');

    final nameCell = document.createElement('td');
    nameCell.className = 'feature-name';
    nameCell.textContent = featureName;
    row.appendChild(nameCell);

    for (var plan in plans) {
      final planStr = plan.toString();
      final value = featureData[planStr] as String? ?? '';
      final cell = document.createElement('td');
      cell.className = 'feature-value';
      cell.textContent = value;
      row.appendChild(cell);
    }

    tbody.appendChild(row);
  }

  table.appendChild(tbody);
  container.appendChild(table);

  return container;
}
