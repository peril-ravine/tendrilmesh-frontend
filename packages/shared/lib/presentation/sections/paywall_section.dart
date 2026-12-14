library tendrilmesh_shared.presentation.sections.paywall;

import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../widgets/widget_lifecycle.dart';

/// Scroll-triggered paywall / conversion banner — Bloomberg metered wall.
///
/// A fixed bottom card that slides in once the visitor scrolls past
/// `afterPercent` of the page (or `afterPx` pixels, whichever configured).
/// Dismissal is remembered per `storageKey` (default: page id) in
/// sessionStorage so it doesn't nag on every render.
///
/// Content shape:
/// ```json
/// {
///   "afterPercent": 55,
///   "headline": "You've read 3 free stories this month",
///   "body": "Subscribe for unlimited access.",
///   "cta": {"label":"Subscribe","href":"/subscribe"},
///   "dismissible": true
/// }
/// ```
Element renderPaywallSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'paywall';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) return container;

  final afterPercent = (content['afterPercent'] as num?)?.toDouble() ?? 55;
  final headline = content['headline'] as String? ?? '';
  final body = content['body'] as String? ?? '';
  final cta = content['cta'] as Map<String, dynamic>? ?? {};
  final dismissible = content['dismissible'] != false;
  final storageKey = 'paywall:${section.id}';

  try {
    if (window.sessionStorage.getItem(storageKey) == '1') {
      return container;
    }
  } catch (_) {}

  final card = document.createElement('div') as HTMLElement;
  card.className = 'paywall-card';
  card.style.display = 'none';

  final text = document.createElement('div') as HTMLElement;
  text.className = 'paywall-text';
  final h = document.createElement('strong') as HTMLElement;
  h.className = 'paywall-headline';
  h.textContent = headline;
  text.appendChild(h);
  if (body.isNotEmpty) {
    final b = document.createElement('p') as HTMLElement;
    b.className = 'paywall-body';
    b.textContent = body;
    text.appendChild(b);
  }
  card.appendChild(text);

  final ctaLabel = cta['label'] as String? ?? 'Continue';
  final ctaHref = cta['href'] as String? ?? '';
  if (ctaHref.isNotEmpty) {
    final a = document.createElement('a') as HTMLAnchorElement;
    a.className = 'paywall-cta';
    a.href = ctaHref;
    a.textContent = ctaLabel;
    card.appendChild(a);
  } else {
    final btn = document.createElement('button') as HTMLButtonElement;
    btn.type = 'button';
    btn.className = 'paywall-cta';
    btn.textContent = ctaLabel;
    card.appendChild(btn);
  }

  if (dismissible) {
    final x = document.createElement('button') as HTMLButtonElement;
    x.type = 'button';
    x.className = 'paywall-close';
    x.textContent = '×';
    x.setAttribute('aria-label', 'Dismiss');
    x.addEventListener('click', ((Event _) {
      card.style.display = 'none';
      try {
        window.sessionStorage.setItem(storageKey, '1');
      } catch (_) {}
    }).toJS);
    card.appendChild(x);
  }

  container.appendChild(card);

  var shown = false;
  void check() {
    if (shown) return;
    final doc = document.documentElement;
    final scrollable =
        ((doc?.scrollHeight ?? 0) - (window.innerHeight)) .clamp(1.0, 1e12);
    final pct = (window.scrollY / scrollable) * 100;
    if (pct >= afterPercent) {
      shown = true;
      card.style.display = '';
    }
  }

  // `shown` short-circuits further scroll events; the listener still
  // detaches when the section leaves the DOM.
  void onScroll(Event _) => check();
  window.addEventListener('scroll', onScroll.toJS);
  onWidgetRemoved(container as HTMLElement, () {
    window.removeEventListener('scroll', onScroll.toJS);
  });
  check();

  return container;
}
