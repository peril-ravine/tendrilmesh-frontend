library trellis_shared.presentation.sections.search_bar;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderSearchBarSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'search-bar';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final placeholder = content['placeholder'] as String? ?? 'Search...';

  final form = document.createElement('form');
  form.className = 'search-form';

  final input = document.createElement('input') as HTMLInputElement;
  input.type = 'text';
  input.placeholder = placeholder;
  input.className = 'search-input';

  final button = document.createElement('button') as HTMLButtonElement;
  button.type = 'submit';
  button.className = 'search-button';
  button.textContent = 'Search';

  form.appendChild(input);
  form.appendChild(button);
  container.appendChild(form);

  return container;
}
