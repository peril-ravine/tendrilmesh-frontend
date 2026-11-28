library trellis_shared.presentation.sections.client_intake;

import 'dart:js_interop';
import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import 'client_portal_common.dart';

// package:web types erase to JSObject on dart2wasm — `as` after isA()
// is a required retype, not a redundant cast.
// ignore_for_file: unnecessary_cast

/// Client portal: intake form (draft + submit).
/// Backed by /api/booking/intake/mine (GET/PUT/submit).
///
/// Fields are configured in content.fields:
///   [{name, label, type: text|textarea|select|checkbox|date,
///     required, options: [..], placeholder}]
/// Values are stored as a flat JSON payload on the server.
Element renderClientIntakeSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div') as HTMLElement;
  container.className = 'client-intake';
  final content = portalContent(section);

  final client = portalApiClient();
  if (client == null) {
    container.appendChild(portalEl('p', 'portal-note', 'Booking is unavailable.'));
    return container;
  }
  if (client.token == null) {
    final prompt = portalSignInPrompt(content);
    if (prompt != null) container.appendChild(prompt);
    return container;
  }

  container.appendChild(portalEl('h2', 'portal-section-title',
      content['title'] as String? ?? 'Health intake form'));

  final fields = (content['fields'] as List?) ?? const [];
  if (fields.isEmpty) {
    container.appendChild(portalEl('p', 'portal-note',
        'No intake form is configured yet.'));
    return container;
  }

  final statusLine = portalEl('p', 'portal-note', '');
  final form = document.createElement('form') as HTMLFormElement;
  form.className = 'portal-form';
  final inputs = <String, Object>{}; // name -> input element

  for (final raw in fields) {
    if (raw is! Map) continue;
    final f = raw.cast<String, dynamic>();
    final name = f['name'] as String? ?? '';
    if (name.isEmpty) continue;
    final label = f['label'] as String? ?? name;
    final type = f['type'] as String? ?? 'text';
    final required = f['required'] == true;

    final wrap = document.createElement('div') as HTMLElement;
    wrap.className = 'portal-field';
    final lab = document.createElement('label') as HTMLLabelElement;
    lab.className = 'portal-field-label';
    lab.textContent = required ? '$label *' : label;
    wrap.appendChild(lab);

    late HTMLElement input;
    if (type == 'textarea') {
      input = document.createElement('textarea') as HTMLTextAreaElement
        ..className = 'portal-input'
        ..rows = 4;
    } else if (type == 'select') {
      final sel = document.createElement('select') as HTMLSelectElement
        ..className = 'portal-input';
      sel.appendChild(document.createElement('option') as HTMLOptionElement
        ..value = ''
        ..textContent = '—');
      for (final opt in (f['options'] as List?) ?? const []) {
        sel.appendChild(document.createElement('option') as HTMLOptionElement
          ..value = opt.toString()
          ..textContent = opt.toString());
      }
      input = sel;
    } else if (type == 'checkbox') {
      final cb = document.createElement('input') as HTMLInputElement
        ..type = 'checkbox'
        ..className = 'portal-checkbox';
      input = cb;
    } else {
      input = document.createElement('input') as HTMLInputElement
        ..type = (type == 'date') ? 'date' : 'text'
        ..className = 'portal-input';
    }
    final ph = f['placeholder'] as String?;
    if (ph != null && input.isA<HTMLInputElement>()) {
      (input as HTMLInputElement).placeholder = ph;
    } else if (ph != null && input.isA<HTMLTextAreaElement>()) {
      (input as HTMLTextAreaElement).placeholder = ph;
    }
    inputs[name] = input;
    wrap.appendChild(input);
    form.appendChild(wrap);
  }

  final error = portalEl('p', 'portal-error', '');
  error.style.display = 'none';

  final btnRow = document.createElement('div') as HTMLElement;
  btnRow.className = 'portal-actions';

  final saveBtn = document.createElement('button') as HTMLButtonElement;
  saveBtn.className = 'portal-btn';
  saveBtn.textContent = 'Save draft';
  final submitBtn = document.createElement('button') as HTMLButtonElement;
  submitBtn.className = 'cta-button';
  submitBtn.textContent = content['submitText'] as String? ?? 'Submit intake form';

  Map<String, dynamic> collect() {
    final payload = <String, dynamic>{};
    inputs.forEach((name, input) {
      if (input.isA<HTMLInputElement>()) {
        final i = input as HTMLInputElement;
        payload[name] = i.type == 'checkbox' ? i.checked : i.value;
      } else if (input.isA<HTMLTextAreaElement>()) {
        payload[name] = (input as HTMLTextAreaElement).value;
      } else if (input.isA<HTMLSelectElement>()) {
        payload[name] = (input as HTMLSelectElement).value;
      }
    });
    return payload;
  }

  // Read-only rendering of a submitted intake — clients must be able to
  // review what they filed (and print it) after submission.
  final readonly = document.createElement('div') as HTMLElement;
  readonly.className = 'portal-intake-readonly';
  readonly.style.display = 'none';

  void showReadonly(Map<String, dynamic> payload) {
    clearChildren(readonly);
    for (final raw in fields) {
      if (raw is! Map) continue;
      final f = raw.cast<String, dynamic>();
      final name = f['name'] as String? ?? '';
      if (name.isEmpty || !payload.containsKey(name)) continue;
      final v = payload[name];
      final label = f['label'] as String? ?? name;
      String text;
      if (v is bool) {
        text = v ? 'Yes' : 'No';
      } else {
        text = v?.toString() ?? '';
        if (text.isEmpty) continue;
      }
      final row = document.createElement('div') as HTMLElement;
      row.className = 'portal-field';
      row.appendChild(portalEl('div', 'portal-field-label', label));
      row.appendChild(portalEl('div', 'portal-intake-value', text));
      readonly.appendChild(row);
    }
    readonly.style.display = '';
  }

  saveBtn.onClick.listen((event) async {
    saveBtn.disabled = true;
    final ok = await _save(client, collect(), submit: false);
    saveBtn.disabled = false;
    statusLine.textContent = ok ? 'Draft saved.' : 'Could not save — try again.';
  });

  submitBtn.onClick.listen((event) async {
    // Enforce required fields client-side — the * marker alone let
    // clients submit empty consent/concern fields.
    final missing = <String>[];
    for (final raw in fields) {
      if (raw is! Map) continue;
      final f = raw.cast<String, dynamic>();
      if (f['required'] != true) continue;
      final name = f['name'] as String? ?? '';
      final input = inputs[name];
      if (input == null) continue;
      final empty = input.isA<HTMLInputElement>() &&
              (input as HTMLInputElement).type == 'checkbox'
          ? !(input as HTMLInputElement).checked
          : _inputValue(input).trim().isEmpty;
      if (empty) missing.add(f['label'] as String? ?? name);
    }
    if (missing.isNotEmpty) {
      error.textContent =
          'Please complete: ${missing.join(', ')}.';
      error.style.display = '';
      statusLine.textContent = '';
      return;
    }
    error.style.display = 'none';
    submitBtn.disabled = true;
    final payload = collect();
    final ok = await _save(client, payload, submit: true);
    submitBtn.disabled = false;
    if (ok) {
      statusLine.textContent = 'Thank you — your intake form has been submitted.';
      showReadonly(payload);
      form.style.display = 'none';
      submitBtn.style.display = 'none';
      saveBtn.style.display = 'none';
    } else {
      error.textContent = 'Could not submit — please check required fields and try again.';
      error.style.display = '';
    }
  });

  final printBtn = document.createElement('button') as HTMLButtonElement;
  printBtn.className = 'portal-btn portal-btn-quiet';
  printBtn.textContent = content['printText'] as String? ?? 'Print / save as PDF';
  printBtn.onClick.listen((event) {
    window.print();
  });

  btnRow.appendChild(saveBtn);
  btnRow.appendChild(submitBtn);
  btnRow.appendChild(printBtn);

  // Load existing intake (draft or submitted).
  Future<void> load() async {
    try {
      final data = await client.getJson('/booking/intake/mine');
      final intake = data['intake'];
      if (intake is Map && intake['status'] == 'submitted') {
        statusLine.textContent = 'Your intake form was submitted'
            '${intake['submitted_at'] != null ? ' on ${intake['submitted_at']}' : ''}.';
        if (intake['payload'] is Map) {
          showReadonly((intake['payload'] as Map).cast<String, dynamic>());
        }
        form.style.display = 'none';
        saveBtn.style.display = 'none';
        submitBtn.style.display = 'none';
        return;
      }
      if (intake is Map && intake['payload'] is Map) {
        final payload = (intake['payload'] as Map).cast<String, dynamic>();
        inputs.forEach((name, input) {
          final v = payload[name];
          if (v == null) return;
          if (input.isA<HTMLInputElement>() &&
              (input as HTMLInputElement).type == 'checkbox') {
            (input as HTMLInputElement).checked = v == true;
          } else if (input.isA<HTMLInputElement>()) {
            (input as HTMLInputElement).value = v.toString();
          } else if (input.isA<HTMLTextAreaElement>()) {
            (input as HTMLTextAreaElement).value = v.toString();
          } else if (input.isA<HTMLSelectElement>()) {
            (input as HTMLSelectElement).value = v.toString();
          }
        });
        if (intake['status'] == 'draft') {
          statusLine.textContent = 'You have a saved draft — review and submit when ready.';
        }
      }
    } catch (e) {
      TrellisLogger.warn('Intake load failed: $e');
      statusLine.textContent = 'Could not load your intake form.';
    }
  }

  container.appendChild(statusLine);
  container.appendChild(form);
  container.appendChild(readonly);
  container.appendChild(error);
  container.appendChild(btnRow);
  load();
  return container;
}

/// Read an input/textarea/select value without dynamic dispatch —
/// `(x as dynamic).value` throws NoSuchMethodError under WASM.
String _inputValue(Object input) {
  if (input.isA<HTMLInputElement>()) {
    return (input as HTMLInputElement).value;
  }
  if (input.isA<HTMLTextAreaElement>()) {
    return (input as HTMLTextAreaElement).value;
  }
  if (input.isA<HTMLSelectElement>()) {
    return (input as HTMLSelectElement).value;
  }
  return '';
}

Future<bool> _save(ApiClient client, Map<String, dynamic> payload,
    {required bool submit}) async {
  try {
    final body = {'payload': payload};
    if (submit) {
      await client.postJson('/booking/intake/mine/submit', body: body);
    } else {
      await client.putJson('/booking/intake/mine', body: body);
    }
    return true;
  } catch (e) {
    TrellisLogger.warn('Intake save failed: $e');
    return false;
  }
}
