library trellis_shared.presentation.sections.social_onboarding;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;
import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../widgets/social/social_service.dart';
import '../../widgets/social/social_widgets.dart';
import '../../widgets/widget_lifecycle.dart';

/// /social onboarding — shown to signed-in users who haven't
/// completed social onboarding (`me.onboarded == false`). Collects
/// an optional bio and friend picks (village co-members + search),
/// then marks the account onboarded. Renders nothing once done or
/// for anonymous visitors.
Element renderSocialOnboardingSection(
    Section section, DesignTokens? designTokens) {
  return _SocialOnboarding(section).mount();
}

class _SocialOnboarding {
  _SocialOnboarding(this.section);

  final Section section;
  late final ApiClient _client;
  late final SocialService _service;

  late final HTMLDivElement _wrap;
  late final HTMLDivElement _body;
  final Set<int> _picked = {};

  Element mount() {
    final apiMeta =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiMeta == null) return document.createElement('div');
    _client = ApiClient(baseUrl: apiMeta.content)..initializeFromStorage();
    _service = SocialService(_client);

    _wrap = document.createElement('div') as HTMLDivElement
      ..className = 'social-onboarding trellis-widget-content';
    _wrap.style.display = 'none';
    _wrap.appendChild(document.createElement('h2') as HTMLHeadingElement
      ..className = 'social-title'
      ..textContent = 'Welcome to the village social circle');
    _body = document.createElement('div') as HTMLDivElement
      ..className = 'social-onboarding-body';
    _wrap.appendChild(_body);

    unawaited(_boot());
    onWidgetRemoved(_wrap, () {});
    return _wrap;
  }

  Future<void> _boot() async {
    Map<String, dynamic> me;
    try {
      me = await _service.me();
    } catch (_) {
      return; // anonymous — nothing to onboard
    }
    if (me['onboarded'] == true || !_wrap.isConnected) return;
    _wrap.style.display = '';
    _render(me);
  }

  void _render(Map<String, dynamic> me) {
    _body.textContent = '';

    _body.append(document.createElement('p') as HTMLParagraphElement
      ..className = 'social-note'
      ..textContent =
          'A few quick things so your circle can find you. All optional — '
          'you can finish anytime.');

    // Bio.
    final bioLabel = document.createElement('label') as HTMLLabelElement
      ..className = 'social-field';
    bioLabel.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-field-label'
      ..textContent = 'Bio');
    final bio = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'social-input'
      ..rows = 2
      ..maxLength = 500
      ..placeholder = 'A line or two about yourself…';
    bioLabel.appendChild(bio);
    _body.appendChild(bioLabel);

    // Friend picks — village co-members first, then directory search.
    final picksTitle = document.createElement('h3') as HTMLHeadingElement
      ..className = 'social-subhead'
      ..textContent = 'People you may know';
    _body.appendChild(picksTitle);
    final picks = document.createElement('div') as HTMLDivElement
      ..className = 'social-picks';
    _body.appendChild(picks);

    final search = document.createElement('input') as HTMLInputElement
      ..className = 'social-input'
      ..type = 'search'
      ..placeholder = 'Or search by name…';
    final searchResults = document.createElement('div') as HTMLDivElement
      ..className = 'social-picks';
    var searchTimer = Timer(const Duration(milliseconds: 350), () {});
    search.onInput.listen((_) {
      searchTimer.cancel();
      searchTimer = Timer(const Duration(milliseconds: 350), () {
        unawaited(_search(search.value, searchResults));
      });
    });
    _body.appendChild(search);
    _body.appendChild(searchResults);

    unawaited(_loadSuggestions(picks));

    // Finish.
    final finish = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn social-btn-primary'
      ..type = 'button'
      ..textContent = 'Start exploring';
    finish.addEventListener('click', (web.MouseEvent _) {
      unawaited(() async {
        finish.disabled = true;
        final res = await _service.onboarding(
            bio: bio.value.trim(), followIds: _picked.toList());
        if (res != null) {
          _wrap.style.display = 'none';
        } else {
          finish.disabled = false;
        }
      }());
    }.toJS);
    _body.appendChild(finish);
  }

  Future<void> _loadSuggestions(HTMLDivElement host) async {
    final suggestions = await _service.suggestions();
    if (!host.isConnected) return;
    if (suggestions.isEmpty) {
      host.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'No suggestions yet — join a village or search '
            'for people above.');
      return;
    }
    for (final u in suggestions) {
      host.appendChild(_pickCard(u));
    }
  }

  Future<void> _search(String q, HTMLDivElement host) async {
    if (q.trim().length < 2) {
      host.textContent = '';
      return;
    }
    final users = await _service.directory(q);
    if (!host.isConnected) return;
    host.textContent = '';
    for (final u in users) {
      host.appendChild(_pickCard(u));
    }
  }

  HTMLDivElement _pickCard(Map<String, dynamic> user) {
    final card = document.createElement('div') as HTMLDivElement
      ..className = 'social-pick';
    card.appendChild(socialUserChip(user));
    final villages = (user['villages'] as List? ?? const [])
        .whereType<Map>()
        .map((v) => v['name']?.toString() ?? '')
        .where((n) => n.isNotEmpty)
        .take(2)
        .join(', ');
    if (villages.isNotEmpty) {
      card.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-pick-meta'
        ..textContent = villages);
    }
    final uid = (user['id'] as num?)?.toInt() ?? 0;
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn'
      ..type = 'button'
      ..textContent = 'Add';
    void paint() {
      btn.textContent = _picked.contains(uid) ? 'Added ✓' : 'Add';
      btn.classList.toggle('social-btn-active', _picked.contains(uid));
    }

    paint();
    btn.addEventListener('click', (web.MouseEvent _) {
      if (_picked.contains(uid)) {
        _picked.remove(uid);
      } else {
        _picked.add(uid);
      }
      paint();
    }.toJS);
    card.appendChild(btn);
    return card;
  }
}
