library tendrilmesh_shared.presentation.sections.fan_join;

import 'dart:js_interop';
import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';

// package:web types erase to JSObject on dart2wasm — `as` after isA()
// is a required retype, not a redundant cast.
// ignore_for_file: unnecessary_cast

/// Fan-club registration form — posts to `POST /api/fans` on the node.
///
/// Content keys: `title`, `description`, `submitText`, `successText`,
/// `showPhone`, `showCity` (default true).
Element renderFanJoinSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'fan-join tendrilmesh-widget-content';

  final content = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  final title = content['title'] as String? ?? '';
  if (title.isNotEmpty) {
    final heading = document.createElement('h3');
    heading.className = 'fan-join-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final description = content['description'] as String? ?? '';
  if (description.isNotEmpty) {
    final desc = document.createElement('p');
    desc.className = 'fan-join-description';
    desc.textContent = description;
    container.appendChild(desc);
  }

  final form = document.createElement('form') as HTMLFormElement;
  form.className = 'fan-join-form';

  void addInput(String name, String label, String type,
      {bool required = false, String placeholder = ''}) {
    final wrap = document.createElement('div');
    wrap.className = 'contact-field';
    final input = document.createElement('input') as HTMLInputElement
      ..name = name
      ..type = type
      ..required = required
      ..placeholder = placeholder
      ..className = 'contact-input';
    final labelEl = document.createElement('label') as HTMLLabelElement
      ..className = 'contact-label'
      ..textContent = label
      ..htmlFor = 'fan-$name';
    input.id = 'fan-$name';
    wrap.append(labelEl);
    wrap.append(input);
    form.appendChild(wrap);
  }

  addInput('name', 'Name', 'text', required: true, placeholder: 'Your name');
  addInput('email', 'Email', 'email',
      required: true, placeholder: 'you@example.com');
  if (content['showCity'] != false) {
    addInput('city', 'City', 'text', placeholder: 'Where are you?');
  }
  if (content['showPhone'] == true) {
    addInput('phone', 'Phone', 'tel', placeholder: 'Optional');
  }

  // Subscribe checkbox (defaults on)
  final subWrap = document.createElement('label') as HTMLLabelElement
    ..className = 'fan-join-subscribe';
  final subCheck = document.createElement('input') as HTMLInputElement
    ..type = 'checkbox'
    ..name = 'is_subscribed'
    ..checked = true;
  subCheck.value = '1';
  subWrap.append(subCheck);
  subWrap.append(document.createTextNode(
      ' Keep me updated (news, shows, releases)'));
  form.appendChild(subWrap);

  final status = document.createElement('p') as HTMLElement
    ..className = 'fan-join-status'
    ..style.display = 'none';

  final submit = document.createElement('button') as HTMLButtonElement
    ..type = 'submit'
    ..className = 'contact-submit newsletter-submit'
    ..textContent = content['submitText'] as String? ?? 'Join the fan club';

  form.append(submit);
  form.append(status);
  container.appendChild(form);

  form.onSubmit.listen((event) async {
    event.preventDefault();
    submit.disabled = true;
    status.style.display = 'none';

    final data = <String, dynamic>{'is_subscribed': subCheck.checked};
    final elements = form.elements;
    for (var i = 0; i < elements.length; i++) {
      final el = elements.item(i);
      if (el.isA<HTMLInputElement>() &&
          (el as HTMLInputElement).name.isNotEmpty) {
        final inp = el as HTMLInputElement;
        if (inp.type == 'checkbox') continue;
        data[inp.name] = inp.value;
      }
    }

    try {
      final apiUrl =
          document.querySelector('meta[name="api-url"]') as HTMLMetaElement;
      final client = ApiClient(baseUrl: apiUrl.content);
      await client.post('/fans', body: data);

      status.textContent = content['successText'] as String? ??
          "You're on the list — welcome to the fan club!";
      status.className = 'fan-join-status fan-join-ok';
      status.style.display = 'block';
      form.reset();
      subCheck.checked = true;
      TendrilMeshLogger.userAction('fan_join');
    } catch (e) {
      status.textContent = apiErrorMessage(e);
      status.className = 'fan-join-status fan-join-error';
      status.style.display = 'block';
      TendrilMeshLogger.error('Fan join failed', e);
    } finally {
      submit.disabled = false;
    }
  });

  return container;
}
