library trellis_shared.presentation.sections.donation_form;

import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';

/// Donation form — posts to `POST /api/donations` on the node and
/// redirects to the returned external `checkout_url` when one is
/// configured via payment settings.
///
/// Content options:
///   title        — heading (default "Support the artist")
///   presets      — list of suggested amounts, e.g. [5, 10, 25, 50]
///   submitText   — button label (default "Donate")
///   recordedText — message when no checkout URL is configured
Element renderDonationFormSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'donation-form';

  final content = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  final title = content['title'] as String? ?? 'Support the artist';
  if (title.isNotEmpty) {
    final heading = document.createElement('h3') as HTMLElement
      ..className = 'donation-title'
      ..textContent = title;
    container.appendChild(heading);
  }

  final form = document.createElement('form') as HTMLFormElement
    ..className = 'donation-form-inner contact-form';

  // Suggested amount presets
  final presets = (content['presets'] as List?)
          ?.map((e) => e is num ? e.toDouble() : double.tryParse('$e') ?? 0)
          .where((e) => e > 0)
          .toList() ??
      <double>[];
  double selectedAmount = presets.isNotEmpty ? presets.first : 0;
  final amountInput = document.createElement('input') as HTMLInputElement
    ..type = 'number'
    ..name = 'amount'
    ..min = '0.01'
    ..step = '0.01'
    ..required = true
    ..placeholder = 'Amount'
    ..className = 'contact-input donation-amount';

  if (presets.isNotEmpty) {
    final presetWrap = document.createElement('div') as HTMLElement
      ..className = 'donation-presets';
    for (final amount in presets) {
      final btn = document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className = 'donation-preset'
        ..textContent = '\$${amount.toStringAsFixed(amount == amount.roundToDouble() ? 0 : 2)}';
      btn.addEventListener('click', ((Event e) {
        selectedAmount = amount;
        amountInput.value = amount.toString();
        final els = presetWrap.querySelectorAll('.donation-preset');
        for (var i = 0; i < els.length; i++) {
          final el = els.item(i) as Element?;
          if (el != null) el.className = 'donation-preset';
        }
        btn.className = 'donation-preset donation-preset-active';
      }).toJS);
      if (amount == selectedAmount) btn.className = 'donation-preset donation-preset-active';
      presetWrap.appendChild(btn);
    }
    form.appendChild(presetWrap);
  }

  final amountWrap = document.createElement('div') as HTMLElement
    ..className = 'contact-field';
  final amountLabel = document.createElement('label') as HTMLLabelElement
    ..className = 'contact-label'
    ..textContent = 'Amount'
    ..htmlFor = 'donation-amount';
  amountInput.id = 'donation-amount';
  amountWrap.append(amountLabel);
  amountWrap.append(amountInput);
  form.appendChild(amountWrap);

  void addField(String fieldName, String label, String type,
      {bool required = false, String placeholder = ''}) {
    final wrap = document.createElement('div') as HTMLElement
      ..className = 'contact-field';
    final input = document.createElement('input') as HTMLInputElement
      ..type = type
      ..name = fieldName
      ..required = required
      ..placeholder = placeholder
      ..className = 'contact-input';
    final labelEl = document.createElement('label') as HTMLLabelElement
      ..className = 'contact-label'
      ..textContent = label
      ..htmlFor = 'donation-$fieldName';
    input.id = 'donation-$fieldName';
    wrap.append(labelEl);
    wrap.append(input);
    form.appendChild(wrap);
  }

  addField('name', 'Name', 'text', placeholder: 'Anonymous');
  addField('email', 'Email', 'email', placeholder: 'you@example.com');

  final messageWrap = document.createElement('div') as HTMLElement
    ..className = 'contact-field';
  final messageInput = document.createElement('textarea') as HTMLTextAreaElement
    ..name = 'message'
    ..placeholder = 'Leave a message (optional)'
    ..className = 'contact-input'
    ..id = 'donation-message';
  final messageLabel = document.createElement('label') as HTMLLabelElement
    ..className = 'contact-label'
    ..textContent = 'Message'
    ..htmlFor = 'donation-message';
  messageWrap.append(messageLabel);
  messageWrap.append(messageInput);
  form.appendChild(messageWrap);

  final status = document.createElement('p') as HTMLElement
    ..className = 'donation-form-status'
    ..style.display = 'none';
  final submit = document.createElement('button') as HTMLButtonElement
    ..type = 'submit'
    ..className = 'contact-submit'
    ..textContent = content['submitText'] as String? ?? 'Donate';

  form.append(submit);
  form.append(status);
  container.appendChild(form);

  form.onSubmit.listen((event) async {
    event.preventDefault();
    submit.disabled = true;
    status.style.display = 'none';

    String fieldValue(String name) {
      final el = form.elements.namedItem(name);
      if (el.isA<HTMLInputElement>()) {
        return (el as HTMLInputElement).value;
      }
      if (el.isA<HTMLTextAreaElement>()) {
        return (el as HTMLTextAreaElement).value;
      }
      return '';
    }

    try {
      final apiUrl =
          document.querySelector('meta[name="api-url"]') as HTMLMetaElement;
      final client = ApiClient(baseUrl: apiUrl.content);
      final raw = await client.post('/donations', body: {
        'amount': double.tryParse(fieldValue('amount')) ?? selectedAmount,
        'donor': {'name': fieldValue('name'), 'email': fieldValue('email')},
        'message': fieldValue('message'),
      });
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final checkoutUrl = data['checkout_url'] as String?;

      if (checkoutUrl != null && checkoutUrl.isNotEmpty) {
        window.location.href = checkoutUrl;
        return;
      }

      status.textContent = content['recordedText'] as String? ??
          'Thank you! We will be in touch with payment details.';
      status.className = 'donation-form-status donation-form-ok';
      status.style.display = 'block';
      form.reset();
      TrellisLogger.userAction('donation_submit');
    } catch (e) {
      status.textContent = apiErrorMessage(e);
      status.className = 'donation-form-status donation-form-error';
      status.style.display = 'block';
      TrellisLogger.error('Donation submit failed', e);
    } finally {
      submit.disabled = false;
    }
  });

  return container;
}
