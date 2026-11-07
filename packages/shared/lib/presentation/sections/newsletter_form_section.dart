library trellis_shared.presentation.sections.newsletter_form;

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';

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

  final form = document.createElement('form') as HTMLFormElement;
  form.className = 'newsletter-form-element';

  final emailInput = document.createElement('input') as HTMLInputElement;
  emailInput.type = 'email';
  emailInput.name = 'email';
  emailInput.placeholder = 'Enter your email';
  emailInput.required = true;
  emailInput.className = 'newsletter-email';

  final status = document.createElement('p') as HTMLElement;
  status.className = 'newsletter-form-status';
  status.style.display = 'none';

  final submitButton = document.createElement('button') as HTMLButtonElement;
  submitButton.type = 'submit';
  submitButton.textContent = submitText;
  submitButton.className = 'newsletter-submit';

  form.appendChild(emailInput);
  form.appendChild(submitButton);
  form.appendChild(status);
  container.appendChild(form);

  form.onSubmit.listen((event) async {
    event.preventDefault();
    submitButton.disabled = true;
    status.style.display = 'none';

    try {
      final apiUrl =
          document.querySelector('meta[name="api-url"]') as HTMLMetaElement;
      final endpoint = content['endpoint'] as String? ?? '/newsletter/subscribe';
      final client = ApiClient(baseUrl: apiUrl.content);
      await client.post(endpoint, body: {'email': emailInput.value});

      status.textContent =
          content['successText'] as String? ?? 'Subscribed — thank you!';
      status.className = 'newsletter-form-status newsletter-form-ok';
      status.style.display = 'block';
      form.reset();
      TrellisLogger.userAction('newsletter_subscribe');
    } catch (e) {
      status.textContent = 'Something went wrong — please try again.';
      status.className = 'newsletter-form-status newsletter-form-error';
      status.style.display = 'block';
      TrellisLogger.error('Newsletter subscribe failed', e);
    } finally {
      submitButton.disabled = false;
    }
  });

  return container;
}
