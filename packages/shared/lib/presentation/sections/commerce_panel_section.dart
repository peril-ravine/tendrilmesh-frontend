library trellis_shared.presentation.sections.commerce_panel;

import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';

/// Commerce panel — buy box for a merch product on dynamic detail pages.
///
/// Reads the product from `content['item']` (injected by the frontend on
/// pattern routes) or fetches `content/{collection}/{slug}` when only a
/// slug is configured. Checkout posts to `POST /api/commerce/checkout`
/// and redirects to the returned external `checkout_url`.
Element renderCommercePanelSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'commerce-panel';

  final content = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  final item = content['item'] is Map
      ? (content['item'] as Map).cast<String, dynamic>()
      : const <String, dynamic>{};

  void build(Map<String, dynamic> product) {
    container.innerHTML = ''.toJS;

    final name = (product['name'] ?? product['title'] ?? '').toString();
    final price = (product['price'] ?? '').toString();
    final slug = (product['slug'] ?? content['slug'] ?? '').toString();
    final description = (product['description'] ?? '').toString();

    if (name.isNotEmpty) {
      final heading = document.createElement('h3') as HTMLElement
        ..className = 'commerce-panel-title'
        ..textContent = name;
      container.appendChild(heading);
    }
    if (price.isNotEmpty) {
      final priceEl = document.createElement('div') as HTMLElement
        ..className = 'commerce-panel-price'
        ..textContent = price;
      container.appendChild(priceEl);
    }
    if (description.isNotEmpty) {
      final descEl = document.createElement('p') as HTMLElement
        ..className = 'commerce-panel-desc'
        ..textContent = description;
      container.appendChild(descEl);
    }

    final form = document.createElement('form') as HTMLFormElement
      ..className = 'commerce-form';

    // Quantity
    final qtyWrap = document.createElement('div') as HTMLElement
      ..className = 'contact-field';
    final qtyInput = document.createElement('input') as HTMLInputElement
      ..type = 'number'
      ..name = 'quantity'
      ..min = '1'
      ..value = '1'
      ..required = true
      ..className = 'contact-input';
    final qtyLabel = document.createElement('label') as HTMLLabelElement
      ..className = 'contact-label'
      ..textContent = 'Quantity'
      ..htmlFor = 'commerce-qty';
    qtyInput.id = 'commerce-qty';
    qtyWrap.append(qtyLabel);
    qtyWrap.append(qtyInput);
    form.appendChild(qtyWrap);

    void addField(String fieldName, String label, String type,
        {bool required = false}) {
      final wrap = document.createElement('div') as HTMLElement
        ..className = 'contact-field';
      final input = document.createElement('input') as HTMLInputElement
        ..type = type
        ..name = fieldName
        ..required = required
        ..className = 'contact-input';
      final labelEl = document.createElement('label') as HTMLLabelElement
        ..className = 'contact-label'
        ..textContent = label
        ..htmlFor = 'commerce-$fieldName';
      input.id = 'commerce-$fieldName';
      wrap.append(labelEl);
      wrap.append(input);
      form.appendChild(wrap);
    }

    addField('name', 'Name', 'text', required: true);
    addField('email', 'Email', 'email', required: true);

    final status = document.createElement('p') as HTMLElement
      ..className = 'commerce-form-status'
      ..style.display = 'none';
    final submit = document.createElement('button') as HTMLButtonElement
      ..type = 'submit'
      ..className = 'contact-submit'
      ..textContent = content['buyText'] as String? ?? 'Buy now';

    form.append(submit);
    form.append(status);
    container.appendChild(form);

    form.onSubmit.listen((event) async {
      event.preventDefault();
      if (slug.isEmpty) return;
      submit.disabled = true;
      status.style.display = 'none';

      try {
        final apiUrl = document
            .querySelector('meta[name="api-url"]') as HTMLMetaElement;
        final client = ApiClient(baseUrl: apiUrl.content);
        final raw = await client.post('/commerce/checkout', body: {
          'slug': slug,
          'quantity': int.tryParse(qtyInput.value) ?? 1,
          'customer': {
            'name': (form.elements.namedItem('name') as HTMLInputElement).value,
            'email': (form.elements.namedItem('email') as HTMLInputElement).value,
          },
        });
        final data = jsonDecode(raw) as Map<String, dynamic>;
        final checkoutUrl = data['checkout_url'] as String?;

        if (checkoutUrl != null && checkoutUrl.isNotEmpty) {
          window.location.href = checkoutUrl;
          return;
        }

        status.textContent = content['recordedText'] as String? ??
            'Order recorded — we will be in touch with payment details.';
        status.className = 'commerce-form-status commerce-form-ok';
        status.style.display = 'block';
        TrellisLogger.userAction('commerce_checkout', {'slug': slug});
      } catch (e) {
        status.textContent = 'Checkout failed — please try again.';
        status.className = 'commerce-form-status commerce-form-error';
        status.style.display = 'block';
        TrellisLogger.error('Commerce checkout failed', e);
      } finally {
        submit.disabled = false;
      }
    });
  }

  if (item.isNotEmpty) {
    build(item);
    return container;
  }

  // No injected item — fetch it from the content API.
  final collection = (content['collection'] ??
          (content['dynamic'] is Map
              ? (content['dynamic'] as Map)['collection']
              : null) ??
          '')
      .toString();
  final slug = (content['slug'] ??
          (content['dynamic'] is Map ? (content['dynamic'] as Map)['slug'] : null) ??
          '')
      .toString();
  if (collection.isEmpty || slug.isEmpty) {
    return container;
  }

  final placeholder = document.createElement('p') as HTMLElement
    ..className = 'commerce-panel-loading'
    ..textContent = 'Loading…';
  container.appendChild(placeholder);

  final apiUrl =
      document.querySelector('meta[name="api-url"]') as HTMLMetaElement;
  ApiClient(baseUrl: apiUrl.content)
      .getJson('/content/$collection/${Uri.encodeComponent(slug)}')
      .then((item) {
    build(item);
  }).catchError((e) {
    TrellisLogger.warn('Commerce panel fetch failed for $collection/$slug: $e');
    placeholder.remove();
  });

  return container;
}
