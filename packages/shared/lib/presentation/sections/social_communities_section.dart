library trellis_shared.presentation.sections.social_communities;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;
import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../widgets/social/social_service.dart';
import '../../widgets/widget_lifecycle.dart';
import 'client_portal_common.dart';

/// /social communities — topic villages: shared-interest groups
/// ("hair cutting", clubs, causes) that aren't geo settlements.
/// Lists communities with member counts, join/leave for members,
/// and a create form. Signed-in users get full controls; anonymous
/// visitors browse the list.
Element renderSocialCommunitiesSection(
    Section section, DesignTokens? designTokens) {
  return _SocialCommunities(section).mount();
}

class _SocialCommunities {
  _SocialCommunities(this.section);

  final Section section;
  late final ApiClient _client;
  late final SocialService _service;

  late final HTMLDivElement _wrap;
  late final HTMLDivElement _list;
  late final HTMLParagraphElement _note;
  int? _myId;
  final Map<int, String?> _roles = {};

  Element mount() {
    final apiMeta =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiMeta == null) return document.createElement('div');
    _client = ApiClient(baseUrl: apiMeta.content)..initializeFromStorage();
    _service = SocialService(_client);

    _wrap = document.createElement('div') as HTMLDivElement
      ..className = 'social-communities trellis-widget-content';
    _wrap.appendChild(document.createElement('h2') as HTMLHeadingElement
      ..className = 'social-title'
      ..textContent = 'Communities');
    _note = document.createElement('p') as HTMLParagraphElement
      ..className = 'social-note';
    _list = document.createElement('div') as HTMLDivElement
      ..className = 'social-community-list';
    _wrap.appendChild(_note);
    _wrap.appendChild(_list);
    _createBox = _createForm();
    _wrap.appendChild(_createBox!);

    // Deferred: mount() runs before the element is attached, so an
    // immediate _refresh() would bail on the isConnected guard.
    scheduleMicrotask(() => unawaited(_refresh()));
    onWidgetRemoved(_wrap, () {});
    return _wrap;
  }

  HTMLDetailsElement? _createBox;

  HTMLDetailsElement _createForm() {
    final det = document.createElement('details') as HTMLDetailsElement
      ..className = 'social-create';
    det.append(document.createElement('summary') as HTMLElement
      ..textContent = 'Start a community');
    final name = document.createElement('input') as HTMLInputElement
      ..className = 'social-input'
      ..placeholder = 'Community name (e.g. "Hair Cutting Circle")'
      ..maxLength = 80;
    final desc = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'social-input'
      ..rows = 2
      ..maxLength = 500
      ..placeholder = 'What is this community about?';
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn social-btn-primary'
      ..type = 'button'
      ..textContent = 'Create';
    btn.addEventListener('click', (web.MouseEvent _) {
      unawaited(() async {
        btn.disabled = true;
        final res = await _service.createCommunity(
            name.value.trim(), desc.value.trim());
        btn.disabled = false;
        if (res != null) {
          name.value = '';
          desc.value = '';
          det.setAttribute('open', '');
          unawaited(_refresh());
        } else {
          _note.textContent = 'Could not create — sign in and try again.';
          _note.style.display = '';
        }
      }());
    }.toJS);
    det.appendChild(name);
    det.appendChild(desc);
    det.appendChild(btn);
    return det;
  }

  Future<void> _refresh() async {
    if (!_wrap.isConnected) return;
    try {
      final me = await _service.me();
      _myId = (me['user']?['id'] as num?)?.toInt();
    } catch (_) {
      _myId = null;
      _createBox?.style.display = 'none';
    }
    final communities = await _service.communities();
    if (!_wrap.isConnected) return;
    _roles.clear();
    for (final c in communities) {
      _roles[(c['id'] as num?)?.toInt() ?? 0] = c['my_role'] as String?;
    }
    _render(communities);
  }

  void _render(List<Map<String, dynamic>> communities) {
    _list.textContent = '';
    if (communities.isEmpty) {
      _note.textContent =
          'No communities yet — start one and gather your people.';
      _note.style.display = '';
      return;
    }
    _note.style.display = 'none';
    for (final c in communities) {
      _list.appendChild(_card(c));
    }
  }

  HTMLDivElement _card(Map<String, dynamic> c) {
    final card = document.createElement('div') as HTMLDivElement
      ..className = 'social-community';
    final head = document.createElement('div') as HTMLDivElement
      ..className = 'social-community-head';
    head.append(document.createElement('a') as HTMLAnchorElement
      ..className = 'social-community-name'
      ..href = '/social/community?slug=${c['slug']}'
      ..textContent = '${c['name'] ?? 'Community'}');
    head.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-community-count'
      ..textContent = '${c['member_count'] ?? 0} members');
    card.appendChild(head);
    final desc = (c['description'] as String?) ?? '';
    if (desc.isNotEmpty) {
      card.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-community-desc'
        ..textContent = desc);
    }
    final vid = (c['id'] as num?)?.toInt() ?? 0;
    final slug = '${c['slug'] ?? ''}';
    if (_myId != null) {
      final btn = document.createElement('button') as HTMLButtonElement
        ..className = 'social-btn'
        ..type = 'button';
      void paint() {
        final isMember = _roles[vid] != null;
        btn.textContent = isMember ? 'Leave' : 'Join';
        btn.classList.toggle('social-btn-active', isMember);
      }

      paint();
      btn.addEventListener('click', (web.MouseEvent _) {
        unawaited(() async {
          btn.disabled = true;
          final res = await _service.communityMembership(
              slug, _roles[vid] == null ? 'join' : 'leave');
          btn.disabled = false;
          if (res != null) {
            _roles[vid] = res['member'] == true
                ? (res['role'] as String? ?? 'denizen')
                : null;
            paint();
          }
        }());
      }.toJS);
      card.appendChild(btn);
    } else {
      card.appendChild(portalSignInButton(
          label: 'Sign in to join', cls: 'social-btn'));
    }
    return card;
  }
}
