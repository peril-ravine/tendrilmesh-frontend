library trellis_shared.presentation.sections.product_configurator;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';

/// Interactive product configurator — Teenage Engineering style.
///
/// Variant swatches switch the product image, price and spec table
/// inline. Fully client-side; no backend round-trips.
///
/// Content shape:
/// ```json
/// {
///   "name": "OP-1",
///   "tagline": "Field",
///   "description": "…",
///   "image": "…",
///   "priceCents": 199900,
///   "currency": "$",
///   "specs": {"Polyphony": "32 voices", "Inputs": "Mic + line"},
///   "variants": [
///     {"id":"black","name":"Black","swatch":"#111111","priceDelta":0,
///      "image":"…","specs":{"Polyphony":"32 voices"}},
///     {"id":"white","name":"White","swatch":"#f2f2f2","priceDelta":0}
///   ],
///   "cta": {"label":"Add to cart","href":"/cart","action":"add-cart"}
/// }
/// ```
/// `cta.action:"add-cart"` posts to /api/store/cart/items with
/// {slug: product slug} when `slug` is set; otherwise renders a link.
Element renderProductConfiguratorSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'pcfg';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) return container;

  final name = content['name'] as String? ?? '';
  final tagline = content['tagline'] as String? ?? '';
  final description = content['description'] as String? ?? '';
  final baseImage = content['image'] as String? ?? '';
  final slug = content['slug'] as String? ?? '';
  final sku = content['sku'] as String? ?? '';
  final itemKey = sku.isNotEmpty ? sku : slug;
  final currency = content['currency'] as String? ?? '\$';
  final basePriceCents = (content['priceCents'] as num?)?.toInt() ?? 0;
  final baseSpecs = Map<String, dynamic>.from(
      content['specs'] as Map<String, dynamic>? ?? {});
  final variants = (content['variants'] as List<dynamic>? ?? [])
      .whereType<Map>()
      .map((e) => e.cast<String, dynamic>())
      .toList();
  final cta = content['cta'] as Map<String, dynamic>? ?? {};

  String money(int cents) =>
      '$currency${(cents / 100).toStringAsFixed(cents % 100 == 0 ? 0 : 2)}';

  // --- media ---
  final media = document.createElement('div') as HTMLElement;
  media.className = 'pcfg-media';
  final img = document.createElement('img') as HTMLImageElement;
  img.className = 'pcfg-image';
  img.src = baseImage;
  img.alt = name;
  media.appendChild(img);
  container.appendChild(media);

  // --- info ---
  final info = document.createElement('div') as HTMLElement;
  info.className = 'pcfg-info';

  if (tagline.isNotEmpty) {
    final tag = document.createElement('div') as HTMLElement;
    tag.className = 'pcfg-tagline';
    tag.textContent = tagline;
    info.appendChild(tag);
  }
  final nameEl = document.createElement('h2') as HTMLElement;
  nameEl.className = 'pcfg-name';
  nameEl.textContent = name;
  info.appendChild(nameEl);
  if (description.isNotEmpty) {
    final desc = document.createElement('p') as HTMLElement;
    desc.className = 'pcfg-desc';
    desc.textContent = description;
    info.appendChild(desc);
  }

  final priceEl = document.createElement('div') as HTMLElement;
  priceEl.className = 'pcfg-price';
  priceEl.textContent = money(basePriceCents);
  info.appendChild(priceEl);

  // spec table
  final specTable = document.createElement('table') as HTMLElement;
  specTable.className = 'pcfg-specs';
  final tbody = document.createElement('tbody');
  void renderSpecs(Map<String, dynamic> specs) {
    tbody.innerHTML = ''.toJS;
    specs.forEach((k, v) {
      final tr = document.createElement('tr');
      final th = document.createElement('th') as HTMLElement;
      th.textContent = k;
      final td = document.createElement('td') as HTMLElement;
      td.textContent = '$v';
      tr.appendChild(th);
      tr.appendChild(td);
      tbody.appendChild(tr);
    });
  }

  renderSpecs(baseSpecs);
  specTable.appendChild(tbody);
  info.appendChild(specTable);

  // variant swatches
  if (variants.isNotEmpty) {
    final row = document.createElement('div') as HTMLElement;
    row.className = 'pcfg-variants';
    for (final v in variants) {
      final btn = document.createElement('button') as HTMLButtonElement;
      btn.type = 'button';
      btn.className = 'pcfg-variant';
      final swatch = v['swatch'] as String?;
      if (swatch != null && swatch.isNotEmpty) {
        final dot = document.createElement('span') as HTMLElement;
        dot.className = 'pcfg-swatch';
        dot.style.background = swatch;
        btn.appendChild(dot);
      }
      final label = document.createElement('span') as HTMLElement;
      label.className = 'pcfg-variant-name';
      label.textContent = v['name'] as String? ?? v['id'] as String? ?? '';
      btn.appendChild(label);

      btn.addEventListener('click', ((Event _) {
        final others = row.querySelectorAll('.pcfg-variant');
        for (var i = 0; i < others.length; i++) {
          (others.item(i) as Element?)
              ?.classList
              .remove('pcfg-variant--active');
        }
        btn.classList.add('pcfg-variant--active');
        final vImage = v['image'] as String?;
        if (vImage != null && vImage.isNotEmpty) img.src = vImage;
        final delta = (v['priceDelta'] as num?)?.toInt() ?? 0;
        priceEl.textContent = money(basePriceCents + delta);
        renderSpecs(Map<String, dynamic>.from(
            v['specs'] as Map<String, dynamic>? ?? baseSpecs));
      }).toJS);
      row.appendChild(btn);
    }
    info.appendChild(row);
  }

  // CTA
  final ctaLabel = cta['label'] as String? ?? 'Buy';
  final ctaHref = cta['href'] as String? ?? '';
  final ctaAction = cta['action'] as String? ?? '';
  if (ctaAction == 'add-cart' && itemKey.isNotEmpty) {
    final btn = document.createElement('button') as HTMLButtonElement;
    btn.type = 'button';
    btn.className = 'pcfg-cta';
    btn.textContent = ctaLabel;
    btn.addEventListener('click', ((Event _) {
      unawaited(() async {
        btn.disabled = true;
        try {
          final apiUrl = document
              .querySelector('meta[name="api-url"]') as HTMLMetaElement?;
          final api = ApiClient(baseUrl: apiUrl?.content ?? '');
          await api.post('/store/cart/items',
              body: {'sku': itemKey, 'qty': 1});
          btn.textContent = 'Added ✓';
        } catch (e) {
          btn.textContent = 'Sign in to buy';
          if (ctaHref.isNotEmpty) window.location.href = ctaHref;
        } finally {
          btn.disabled = false;
        }
      }());
    }).toJS);
    info.appendChild(btn);
  } else if (ctaHref.isNotEmpty) {
    final a = document.createElement('a') as HTMLAnchorElement;
    a.className = 'pcfg-cta';
    a.href = ctaHref;
    a.textContent = ctaLabel;
    info.appendChild(a);
  }

  container.appendChild(info);
  return container;
}
