library tendrilmesh_shared.presentation.sections.contact_form;

import 'dart:js_interop';
import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';

// package:web types erase to JSObject on dart2wasm — `as` after isA()
// is a required retype, not a redundant cast.
// ignore_for_file: unnecessary_cast

/// Contact form section — posts to `POST /api/contact` on the node.
///
/// Config/content keys:
/// - `title`, `description` — optional heading text
/// - `submitText` — button label (default "Send Message")
/// - `endpoint` — override the submit path (default `/contact`)
/// - `fields` — optional list of extra field names rendered as text inputs
Element renderContactFormSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'contact-form tendrilmesh-widget-content';

  final content = section.content as Map<String, dynamic>? ?? const {};
  final config = section.config as Map<String, dynamic>? ?? const {};

  final title = (content['title'] ?? config['title']) as String? ?? '';
  if (title.isNotEmpty) {
    final heading = document.createElement('h3');
    heading.className = 'contact-form-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final description = content['description'] as String? ?? '';
  if (description.isNotEmpty) {
    final desc = document.createElement('p');
    desc.className = 'contact-form-description';
    desc.textContent = description;
    container.appendChild(desc);
  }

  final form = document.createElement('form') as HTMLFormElement;
  form.className = 'contact-form-element';

  void addField(String name, String label, String type,
      {bool required = false, String placeholder = ''}) {
    final wrap = document.createElement('div');
    wrap.className = 'contact-field';

    final labelEl = document.createElement('label') as HTMLLabelElement;
    labelEl.className = 'contact-label';
    labelEl.textContent = label;
    labelEl.htmlFor = 'contact-$name';

    wrap.appendChild(labelEl);

    if (type == 'textarea') {
      final area = document.createElement('textarea') as HTMLTextAreaElement
        ..name = name
        ..required = required
        ..placeholder = placeholder
        ..className = 'contact-input'
        ..id = 'contact-$name';
      wrap.appendChild(area);
    } else {
      final input = document.createElement('input') as HTMLInputElement
        ..name = name
        ..type = type
        ..required = required
        ..placeholder = placeholder
        ..className = 'contact-input'
        ..id = 'contact-$name';
      wrap.appendChild(input);
    }

    form.appendChild(wrap);
  }

  addField('name', 'Name', 'text', required: true, placeholder: 'Your name');
  addField('email', 'Email', 'email', required: true, placeholder: 'you@example.com');
  addField('subject', 'Subject', 'text', placeholder: 'What is this about?');
  addField('message', 'Message', 'textarea',
      required: true, placeholder: 'Your message');

  final status = document.createElement('p') as HTMLElement;
  status.className = 'contact-form-status';
  status.style.display = 'none';

  final submit = document.createElement('button') as HTMLButtonElement;
  submit.type = 'submit';
  submit.className = 'contact-submit newsletter-submit';
  submit.textContent = content['submitText'] as String? ?? 'Send Message';

  form.appendChild(submit);
  form.appendChild(status);
  container.appendChild(form);

  form.onSubmit.listen((event) async {
    event.preventDefault();
    submit.disabled = true;
    status.style.display = 'none';

    final data = <String, dynamic>{};
    final elements = form.elements;
    for (var i = 0; i < elements.length; i++) {
      final el = elements.item(i);
      if (el.isA<HTMLInputElement>() &&
          (el as HTMLInputElement).name.isNotEmpty) {
        data[(el as HTMLInputElement).name] =
            (el as HTMLInputElement).value;
      } else if (el.isA<HTMLTextAreaElement>() &&
          (el as HTMLTextAreaElement).name.isNotEmpty) {
        data[(el as HTMLTextAreaElement).name] =
            (el as HTMLTextAreaElement).value;
      }
    }

    try {
      final apiUrl =
          document.querySelector('meta[name="api-url"]') as HTMLMetaElement;
      final endpoint = content['endpoint'] as String? ?? '/contact';
      final client = ApiClient(baseUrl: apiUrl.content);
      await client.post(endpoint, body: data);

      status.textContent =
          content['successText'] as String? ?? 'Message sent — thank you!';
      status.className = 'contact-form-status contact-form-ok';
      status.style.display = 'block';
      form.reset();
      TendrilMeshLogger.userAction('contact_form_submit');
    } catch (e) {
      status.textContent = apiErrorMessage(e);
      status.className = 'contact-form-status contact-form-error';
      status.style.display = 'block';
      TendrilMeshLogger.error('Contact form submit failed', e);
    } finally {
      submit.disabled = false;
    }
  });

  return container;
}
