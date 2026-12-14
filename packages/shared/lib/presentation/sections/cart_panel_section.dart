library tendrilmesh_shared.presentation.sections.cart_panel;

import 'dart:js_interop';

import 'package:web/web.dart';
import '../../application/services/cart_store.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';

/// Shopping cart + checkout — port of PerilRavine's ShoppingCart.vue and
/// Checkout.vue, adapted to the node's per-item `/api/commerce/checkout`.
/// Cart state lives in localStorage via [CartStore] (`tendrilmesh.cart`).
///
/// Content options:
///   title       — heading (default 'Cart')
///   merchPath   — catalog path for the empty-state link (default '/merch')
Element renderCartPanelSection(
    Section section, DesignTokens? designTokens) {
  return _CartPanel(section, designTokens).mount();
}

class _CartPanel {
  _CartPanel(this.section, this.designTokens);

  final Section section;
  final DesignTokens? designTokens;

  late final ApiClient _client;
  late final CartStore _cart = CartStore.instance;
  late final HTMLElement _itemsEl;
  late final HTMLElement _summaryEl;

  String get _title =>
      (section.content is Map
              ? (section.content as Map)['title']
              : null)
          ?.toString() ??
      'Cart';
  String get _merchPath =>
      (section.content is Map
              ? (section.content as Map)['merchPath']
              : null)
          ?.toString() ??
      '/merch';

  Element mount() {
    final container = document.createElement('div');
    container.className = 'cart-panel';

    final heading = document.createElement('h2') as HTMLElement
      ..className = 'cart-title'
      ..textContent = _title;
    container.appendChild(heading);

    final apiUrl =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiUrl == null) return container;
    _client = ApiClient(baseUrl: apiUrl.content);

    final layout = document.createElement('div') as HTMLElement
      ..className = 'cart-layout';
    _itemsEl = document.createElement('div') as HTMLElement
      ..className = 'cart-items';
    _summaryEl = document.createElement('aside') as HTMLElement
      ..className = 'cart-summary';
    layout.appendChild(_itemsEl);
    layout.appendChild(_summaryEl);
    container.appendChild(layout);

    _cart.addListener(_renderItems);
    _renderItems();

    return container;
  }

  static String _fmt(double v) => '\$${v.toStringAsFixed(2)}';

  void _renderItems() {
    _itemsEl.textContent = '';
    final items = _cart.items;

    if (items.isEmpty) {
      final empty = document.createElement('div') as HTMLElement
        ..className = 'cart-empty';
      empty.appendChild(document.createElement('p')
        ..textContent = 'Your cart is empty.');
      final link = document.createElement('a') as HTMLAnchorElement
        ..href = _merchPath
        ..className = 'cart-empty-link'
        ..textContent = 'Browse merchandise →';
      empty.appendChild(link);
      _itemsEl.appendChild(empty);
      _renderSummary();
      return;
    }

    for (final item in items) {
      _itemsEl.appendChild(_itemRow(item));
    }
    _renderSummary();
  }

  Element _itemRow(Map<String, dynamic> item) {
    final row = document.createElement('div') as HTMLElement
      ..className = 'cart-item';

    final imageUrl = item['image_url']?.toString() ?? '';
    if (imageUrl.isNotEmpty) {
      final img = document.createElement('img') as HTMLImageElement
        ..className = 'cart-item-image'
        ..src = imageUrl
        ..alt = ''
        ..loading = 'lazy';
      row.appendChild(img);
    }

    final info = document.createElement('div') as HTMLElement
      ..className = 'cart-item-info';
    final slug = item['id']?.toString() ?? '';
    info.appendChild(document.createElement('a') as HTMLAnchorElement
      ..href = '$_merchPath/$slug'
      ..className = 'cart-item-name'
      ..textContent = item['name']?.toString() ?? '');
    info.appendChild(document.createElement('p') as HTMLElement
      ..className = 'cart-item-price'
      ..textContent = _fmt((item['price'] as num?)?.toDouble() ?? 0));
    row.appendChild(info);

    final qty = document.createElement('input') as HTMLInputElement
      ..type = 'number'
      ..min = '1'
      ..value = '${item['quantity'] ?? 1}'
      ..className = 'cart-item-qty';
    qty.addEventListener('change', ((Event e) {
      _cart.updateQuantity(slug, int.tryParse(qty.value) ?? 1);
    }).toJS);
    row.appendChild(qty);

    final remove = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'cart-item-remove'
      ..textContent = 'Remove';
    remove.addEventListener('click', ((Event e) => _cart.remove(slug)).toJS);
    row.appendChild(remove);

    return row;
  }

  void _renderSummary() {
    _summaryEl.textContent = '';
    if (_cart.isEmpty) return;

    _summaryEl.appendChild(document.createElement('h3') as HTMLElement
      ..className = 'cart-summary-title'
      ..textContent = 'Order summary');

    final sub = document.createElement('div') as HTMLElement
      ..className = 'cart-subtotal';
    sub.appendChild(document.createElement('span')
      ..textContent =
          'Subtotal (${_cart.count} item${_cart.count == 1 ? '' : 's'})');
    sub.appendChild(document.createElement('strong')
      ..textContent = _fmt(_cart.subtotal));
    _summaryEl.appendChild(sub);

    final form = _checkoutForm();
    _summaryEl.appendChild(form);

    final clear = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'cart-clear'
      ..textContent = 'Clear cart';
    clear.addEventListener('click', ((Event e) => _cart.clear()).toJS);
    _summaryEl.appendChild(clear);
  }

  HTMLFormElement _checkoutForm() {
    final form = document.createElement('form') as HTMLFormElement
      ..className = 'cart-checkout-form';

    void addField(String id, String label, String type,
        {bool required = false, bool isArea = false}) {
      final wrap = document.createElement('div') as HTMLElement
        ..className = 'cart-field';
      wrap.appendChild(document.createElement('label') as HTMLLabelElement
        ..htmlFor = id
        ..textContent = label);
      if (isArea) {
        wrap.appendChild(document.createElement('textarea') as HTMLTextAreaElement
          ..id = id
          ..rows = 3);
      } else {
        wrap.appendChild(document.createElement('input') as HTMLInputElement
          ..id = id
          ..type = type
          ..required = required);
      }
      form.appendChild(wrap);
    }

    addField('cart-name', 'Name', 'text', required: true);
    addField('cart-email', 'Email', 'email', required: true);
    addField('cart-address', 'Shipping address (if needed)', 'text',
        isArea: true);

    final status = document.createElement('p') as HTMLElement
      ..className = 'cart-status';
    final submit = document.createElement('button') as HTMLButtonElement
      ..type = 'submit'
      ..className = 'cart-checkout-btn'
      ..textContent = 'Place order';
    form.appendChild(status);
    form.appendChild(submit);

    form.addEventListener('submit', ((Event e) {
      e.preventDefault();
      _checkout(form, submit, status);
    }).toJS);

    return form;
  }

  Future<void> _checkout(
      HTMLFormElement form, HTMLButtonElement submit, HTMLElement status) async {
    submit.disabled = true;
    status.textContent = '';
    status.className = 'cart-status';

    String inputVal(String selector) =>
        (form.querySelector(selector) as HTMLInputElement?)?.value.trim() ?? '';
    final address =
        (form.querySelector('#cart-address') as HTMLTextAreaElement?)
                ?.value
                .trim() ??
            '';

    final customer = <String, dynamic>{
      'name': inputVal('#cart-name'),
      'email': inputVal('#cart-email'),
      if (address.isNotEmpty) 'address': address,
    };

    var failures = 0;
    String? firstCheckoutUrl;

    for (final item in List.of(_cart.items)) {
      try {
        final data = await _client.postJson('/commerce/checkout', body: {
          'slug': item['id'],
          'quantity': item['quantity'] ?? 1,
          'customer': customer,
        });
        final url = data['checkout_url']?.toString();
        if (url != null && url.isNotEmpty && firstCheckoutUrl == null) {
          firstCheckoutUrl = url;
        }
      } catch (e) {
        failures++;
        TendrilMeshLogger.error('cart checkout failed for ${item['id']}', e);
      }
    }

    submit.disabled = false;

    if (failures == _cart.items.length && _cart.items.isNotEmpty) {
      status.textContent = 'Checkout failed — please try again.';
      status.classList.add('cart-status-error');
      return;
    }

    _cart.clear();

    if (firstCheckoutUrl != null) {
      window.location.href = firstCheckoutUrl;
      return;
    }

    _renderItems();
    final done = document.createElement('p') as HTMLElement
      ..className = 'cart-status cart-status-info'
      ..textContent = failures > 0
          ? 'Order recorded — ${failures} item(s) could not be checked out.'
          : 'Order recorded — the artist will be in touch.';
    _summaryEl.appendChild(done);
  }
}
