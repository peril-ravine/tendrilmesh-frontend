library trellis_shared.presentation.sections.newsletter_form;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderNewsletterFormSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'newsletter-form';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  final description = content['description'] as String? ?? '';
  final submitText = content['submitText'] as String? ?? 'Subscribe';

  if (title.isNotEmpty) {
    final heading = document.createElement('h3');
    heading.className = 'newsletter-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  if (description.isNotEmpty) {
    final descEl = document.createElement('p');
    descEl.className = 'newsletter-description';
    descEl.textContent = description;
    container.appendChild(descEl);
  }

  final form = document.createElement('form');
  form.className = 'newsletter-form-element';

  final emailInput = document.createElement('input') as HTMLInputElement;
  emailInput.type = 'email';
  emailInput.placeholder = 'Enter your email';
  emailInput.required = true;
  emailInput.className = 'newsletter-email';

  final submitButton = document.createElement('button') as HTMLButtonElement;
  submitButton.type = 'submit';
  submitButton.textContent = submitText;
  submitButton.className = 'newsletter-submit';

  form.appendChild(emailInput);
  form.appendChild(submitButton);
  container.appendChild(form);

  return container;
}
