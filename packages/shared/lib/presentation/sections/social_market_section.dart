library trellis_shared.presentation.sections.social_market;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;
import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../widgets/social/social_widgets.dart';
import 'client_portal_common.dart';
import '../../widgets/village/village_service.dart';
import '../../widgets/widget_lifecycle.dart';

/// /social market — the global board: every reachable node's
/// listings federated into one conventional marketplace. Read is
/// public; posting/inquiring needs membership in the node's home
/// village (payments stay parked — inquiries only).
Element renderSocialMarketSection(
    Section section, DesignTokens? designTokens) {
  return _SocialMarket(section).mount();
}

class _SocialMarket {
  _SocialMarket(this.section);

  final Section section;
  late final VillageService _village;

  late final HTMLDivElement _wrap;
  late final HTMLDivElement _list;
  late final HTMLParagraphElement _note;
  bool _canPost = false;
  bool _anon = false;

  Element mount() {
    final apiMeta =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiMeta == null) return document.createElement('div');
    _village = VillageService();

    _wrap = document.createElement('div') as HTMLDivElement
      ..className = 'social-market trellis-widget-content';
    _wrap.appendChild(document.createElement('h2') as HTMLHeadingElement
      ..className = 'social-title'
      ..textContent = 'Market');
    _note = document.createElement('p') as HTMLParagraphElement
      ..className = 'social-note';
    _list = document.createElement('div') as HTMLDivElement
      ..className = 'social-listings';
    _wrap.appendChild(_note);
    _wrap.appendChild(_list);

    unawaited(_boot());
    onWidgetRemoved(_wrap, () {});
    return _wrap;
  }

  Future<void> _boot() async {
    try {
      final me = await _village.me();
      _canPost = me['member'] != null;
    } catch (_) {
      _canPost = false;
      _anon = true;
    }
    await _refresh();
  }

  Future<void> _refresh() async {
    if (!_wrap.isConnected) return;
    final res = await _village.marketList();
    if (!_wrap.isConnected) return;
    _list.textContent = '';
    if (_canPost) _list.appendChild(_postForm());
    if (res == null) {
      _note.textContent = 'Could not load the market — try again.';
      _note.style.display = '';
      return;
    }
    final listings = (res['listings'] as List? ?? const [])
        .whereType<Map>()
        .map((l) => l.cast<String, dynamic>())
        .toList();
    if (listings.isEmpty) {
      _note.textContent =
          'No listings yet — the market is open to villagers and community members.';
      _note.style.display = '';
      return;
    }
    _note.style.display = 'none';
    if (_anon) {
      final bar = document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note';
      bar.append(document.createTextNode(
          'Browsing is open to everyone — ') as Node);
      bar.appendChild(portalSignInButton(
          label: 'Sign in to post listings', cls: 'social-btn'));
      _list.insertBefore(bar, _list.firstChild);
    } else if (!_canPost) {
      final bar = document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note';
      bar.append(document.createTextNode(
          'Browsing is open to everyone — posting requires village '
          'membership. ') as Node);
      final join = document.createElement('a') as HTMLAnchorElement
        ..href = '/village'
        ..textContent = 'Enter the village to join →'
        ..className = 'social-btn';
      bar.appendChild(join);
      _list.insertBefore(bar, _list.firstChild);
    }
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    for (final l in listings) {
      _list.appendChild(socialListingCard(l,
          now: now,
          onInquire: (id) async {
            final msg = window.prompt('Message to the seller:');
            if (msg == null || msg.trim().isEmpty) return;
            final err =
                await _village.marketInquire(id, msg.trim());
            if (err != null) {
              _note.textContent = err;
              _note.style.display = '';
            }
          },
          onDelete: (id) async {
            final ok = await _village.marketDelete(id);
            if (ok) unawaited(_refresh());
          }));
    }
  }

  HTMLDetailsElement _postForm() {
    final det = document.createElement('details') as HTMLDetailsElement
      ..className = 'social-create';
    det.append(document.createElement('summary') as HTMLElement
      ..textContent = 'Post a listing');
    final title = document.createElement('input') as HTMLInputElement
      ..className = 'social-input'
      ..placeholder = 'What are you offering?'
      ..maxLength = 140;
    final business = document.createElement('input') as HTMLInputElement
      ..className = 'social-input'
      ..placeholder = 'Business or name (optional)'
      ..maxLength = 120;
    final price = document.createElement('input') as HTMLInputElement
      ..className = 'social-input'
      ..placeholder = 'Price (optional)'
      ..maxLength = 60;
    final desc = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'social-input'
      ..rows = 2
      ..maxLength = 2000
      ..placeholder = 'Details…';
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn social-btn-primary'
      ..type = 'button'
      ..textContent = 'List it';
    btn.addEventListener('click', (web.MouseEvent _) {
      unawaited(() async {
        if (title.value.trim().isEmpty) return;
        btn.disabled = true;
        final ok = await _village.marketPost(
            title: title.value.trim(),
            business: business.value.trim(),
            price: price.value.trim(),
            description: desc.value.trim());
        btn.disabled = false;
        if (ok) {
          title.value = '';
          business.value = '';
          price.value = '';
          desc.value = '';
          det.setAttribute('open', '');
          unawaited(_refresh());
        } else {
          _note.textContent = 'Could not post — village members only.';
          _note.style.display = '';
        }
      }());
    }.toJS);
    det.appendChild(title);
    det.appendChild(business);
    det.appendChild(price);
    det.appendChild(desc);
    det.appendChild(btn);
    return det;
  }
}
