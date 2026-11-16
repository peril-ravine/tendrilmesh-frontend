library trellis_shared.presentation.sections.social_community;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;
import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../widgets/social/social_service.dart';
import '../../widgets/social/social_widgets.dart';
import '../../widgets/village/village_service.dart';
import '../../widgets/widget_lifecycle.dart';

/// /social/community?slug=<slug> — the My Villages space: one
/// community's feed, scoped Market, Help & Give board, and Circle
/// (restorative-justice) space behind member-gated tabs. Works for
/// topic communities and geo villages alike — the backend keys both
/// by village slug.
Element renderSocialCommunitySection(
    Section section, DesignTokens? designTokens) {
  return _SocialCommunity(section).mount();
}

class _SocialCommunity {
  _SocialCommunity(this.section);

  final Section section;
  late final ApiClient _client;
  late final SocialService _service;
  late final VillageService _village;

  late final HTMLDivElement _wrap;
  late final HTMLDivElement _head;
  late final HTMLDivElement _tabs;
  late final HTMLDivElement _pane;
  late final HTMLParagraphElement _note;

  String? _slug;
  Map<String, dynamic>? _community;
  String? _myRole;
  int _memberCount = 0;
  bool _signedIn = false;
  String _tab = 'feed';

  static const _tabLabels = {
    'feed': 'Feed',
    'market': 'Market',
    'help': 'Help & Give',
    'circle': 'Circle',
  };

  Element mount() {
    final apiMeta =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiMeta == null) return document.createElement('div');
    _client = ApiClient(baseUrl: apiMeta.content)..initializeFromStorage();
    _service = SocialService(_client);
    _village = VillageService();

    _slug = (section.config['community'] as String?) ??
        Uri.base.queryParameters['slug'] ??
        Uri.base.queryParameters['community'];
    _slug = _slug?.trim();
    if (_slug?.isEmpty == true) _slug = null;

    _wrap = document.createElement('div') as HTMLDivElement
      ..className = 'social-community-space trellis-widget-content';
    _head = document.createElement('div') as HTMLDivElement
      ..className = 'social-community-head-block';
    _tabs = document.createElement('div') as HTMLDivElement
      ..className = 'social-tabs';
    _pane = document.createElement('div') as HTMLDivElement
      ..className = 'social-community-pane';
    _note = document.createElement('p') as HTMLParagraphElement
      ..className = 'social-note';
    _wrap.appendChild(_head);
    _wrap.appendChild(_tabs);
    _wrap.appendChild(_note);
    _wrap.appendChild(_pane);

    if (_slug == null) {
      _note.textContent = 'No community specified.';
      _note.style.display = '';
    } else {
      unawaited(_boot());
    }
    onWidgetRemoved(_wrap, () {});
    return _wrap;
  }

  Future<void> _boot() async {
    final detail = await _service.community(_slug!);
    if (!_wrap.isConnected) return;
    if (detail == null) {
      // Geo villages aren't in the topic-community list endpoint —
      // try the village info surface as a fallback.
      _note.textContent = 'Community not found.';
      _note.style.display = '';
      return;
    }
    _community = (detail['community'] as Map?)?.cast<String, dynamic>();
    _myRole = detail['my_role'] as String?;
    _memberCount = (detail['members'] as List? ?? const []).length;
    try {
      await _service.me();
      _signedIn = true;
    } catch (_) {
      _signedIn = false;
    }
    _renderHead();
    _renderTabs();
    _selectTab(_tab);
  }

  bool get _isMember => _myRole != null;

  void _renderHead() {
    _head.textContent = '';
    final c = _community ?? const <String, dynamic>{};
    final titleRow = document.createElement('div') as HTMLDivElement
      ..className = 'social-community-title-row';
    titleRow.append(document.createElement('h2') as HTMLHeadingElement
      ..className = 'social-title'
      ..textContent = '${c['name'] ?? _slug}');
    titleRow.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-community-count'
      ..textContent = '$_memberCount members');
    _head.appendChild(titleRow);
    final desc = (c['description'] as String?) ?? '';
    if (desc.isNotEmpty) {
      _head.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-community-desc'
        ..textContent = desc);
    }
    final meta = document.createElement('div') as HTMLDivElement
      ..className = 'social-community-meta';
    if (_myRole != null) {
      meta.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-role-badge'
        ..textContent = _myRole);
    }
    if (_signedIn) {
      if ('${c['kind'] ?? 'topic'}' == 'geo') {
        // Geo villages join by petition on the village page, not here.
        meta.append(document.createElement('a') as HTMLAnchorElement
          ..className = 'social-btn'
          ..href = '/village'
          ..textContent = 'Visit village');
      } else {
        final btn = document.createElement('button') as HTMLButtonElement
          ..className = 'social-btn'
          ..type = 'button';
        void paint() {
          final member = _myRole != null;
          btn.textContent = member ? 'Leave' : 'Join';
          btn.classList.toggle('social-btn-active', member);
        }

        paint();
        btn.addEventListener('click', (web.MouseEvent _) {
          unawaited(() async {
            btn.disabled = true;
            final res = await _service.communityMembership(
                _slug!, _myRole == null ? 'join' : 'leave');
            btn.disabled = false;
            if (res != null) {
              _myRole = res['member'] == true
                  ? (res['role'] as String? ?? 'denizen')
                  : null;
              _renderHead();
              _selectTab(_tab);
            } else {
              _note.textContent = 'Could not update membership — try again.';
              _note.style.display = '';
            }
          }());
        }.toJS);
        meta.appendChild(btn);
      }
    } else {
      meta.append(document.createElement('a') as HTMLAnchorElement
        ..className = 'social-btn'
        ..href = '/domicile?next=/social/community?slug=$_slug'
        ..textContent = 'Sign in to join');
    }
    _head.appendChild(meta);
  }

  void _renderTabs() {
    _tabs.textContent = '';
    for (final entry in _tabLabels.entries) {
      final btn = document.createElement('button') as HTMLButtonElement
        ..className = 'social-tab'
        ..type = 'button'
        ..setAttribute('data-tab', entry.key)
        ..textContent = entry.value;
      if (entry.key == _tab) btn.classList.add('social-tab-active');
      btn.addEventListener('click', (web.MouseEvent _) {
        _selectTab(entry.key);
      }.toJS);
      _tabs.appendChild(btn);
    }
  }

  void _selectTab(String tab) {
    _tab = tab;
    final tabBtns = _tabs.querySelectorAll('.social-tab');
    for (var i = 0; i < tabBtns.length; i++) {
      final b = tabBtns.item(i) as Element?;
      if (b == null) continue;
      b.classList.toggle('social-tab-active',
          b.getAttribute('data-tab') == tab);
    }
    _pane.textContent = '';
    _note.style.display = 'none';
    switch (tab) {
      case 'market':
        unawaited(_loadMarket());
      case 'help':
        unawaited(_loadPosts('help,give', _helpGivePane()));
      case 'circle':
        unawaited(_loadPosts('circle', _circlePane()));
      default:
        unawaited(_loadPosts('post', _feedPane()));
    }
  }

  bool _gatePane() {
    if (_isMember || _tab == 'market') return true;
    _note.textContent =
        'This space is for community members — join to read and post.';
    _note.style.display = '';
    return false;
  }

  // ------------------------------------------------------------------
  // Feed / Help & Give / Circle — social_posts boards
  // ------------------------------------------------------------------

  HTMLDivElement _boardShell(String placeholder) {
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'social-board';
    box.append(document.createElement('p') as HTMLParagraphElement
      ..className = 'social-note'
      ..textContent = placeholder);
    return box;
  }

  HTMLDivElement _feedPane() => _boardShell('Loading feed…');
  HTMLDivElement _helpGivePane() => _boardShell('Loading Help & Give…');
  HTMLDivElement _circlePane() => _boardShell('Loading Circle…');

  Future<void> _loadPosts(String kind, HTMLDivElement shell) async {
    if (!_gatePane()) return;
    _pane.appendChild(shell);
    final res = await _service.communityFeed(_slug!, kind: kind);
    if (!_wrap.isConnected) return;
    shell.textContent = '';
    if (res == null) {
      shell.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'Could not load — try again.');
      return;
    }
    final posts = (res['posts'] as List? ?? const [])
        .whereType<Map>()
        .map((p) => p.cast<String, dynamic>())
        .toList();
    if (_isMember) shell.appendChild(_composer(kind));
    if (posts.isEmpty) {
      shell.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'Nothing here yet.');
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    for (final p in posts) {
      shell.appendChild(_postCard(p, now));
    }
  }

  HTMLDivElement _composer(String kind) {
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'social-composer';
    final input = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'social-input social-composer-input'
      ..rows = 2
      ..maxLength = 2000;
    switch (kind) {
      case 'help,give':
        input.placeholder =
            'Ask for help or offer something free… (choose below)';
      case 'circle':
        input.placeholder =
            'Raise a concern for the peace circle — facilitators respond…';
      default:
        input.placeholder = 'Share with the community…';
    }
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn social-btn-primary'
      ..type = 'button'
      ..textContent = 'Post';
    if (kind == 'help,give') {
      // Two submit paths: "I need…" (help) vs "Free…" (give).
      final helpBtn = btn;
      helpBtn.textContent = 'I need help';
      final giveBtn = document.createElement('button') as HTMLButtonElement
        ..className = 'social-btn'
        ..type = 'button'
        ..textContent = 'Free stuff';
      void submit(String k) {
        unawaited(() async {
          final body = input.value.trim();
          if (body.isEmpty) return;
          helpBtn.disabled = true;
          giveBtn.disabled = true;
          final cid = (_community?['id'] as num?)?.toInt();
          final post = await _service.createPost(body,
              communityId: cid, kind: k);
          helpBtn.disabled = false;
          giveBtn.disabled = false;
          if (post != null) {
            input.value = '';
            _selectTab(_tab);
          }
        }());
      }

      helpBtn.addEventListener('click', (web.MouseEvent _) {
        submit('help');
      }.toJS);
      giveBtn.addEventListener('click', (web.MouseEvent _) {
        submit('give');
      }.toJS);
      box.appendChild(input);
      box.appendChild(helpBtn);
      box.appendChild(giveBtn);
      return box;
    }
    btn.addEventListener('click', (web.MouseEvent _) {
      unawaited(() async {
        final body = input.value.trim();
        if (body.isEmpty) return;
        btn.disabled = true;
        final cid = (_community?['id'] as num?)?.toInt();
        final postKind = kind == 'post' ? 'post' : kind;
        final post = await _service.createPost(body,
            communityId: cid, kind: postKind);
        btn.disabled = false;
        if (post != null) {
          input.value = '';
          _selectTab(_tab);
        }
      }());
    }.toJS);
    box.appendChild(input);
    box.appendChild(btn);
    return box;
  }

  HTMLDivElement _postCard(Map<String, dynamic> post, int now) {
    final card = document.createElement('div') as HTMLDivElement
      ..className = 'social-post';
    final kind = '${post['kind'] ?? 'post'}';
    if (kind != 'post') {
      card.classList.add('social-post-$kind');
    }
    final author = (post['author'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final head = document.createElement('div') as HTMLDivElement
      ..className = 'social-post-head';
    head.appendChild(socialUserChip(author));
    if (kind == 'help') {
      head.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-kind-badge social-kind-help'
        ..textContent = 'Help needed');
    } else if (kind == 'give') {
      head.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-kind-badge social-kind-give'
        ..textContent = 'Free stuff');
    } else if (kind == 'circle') {
      head.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-kind-badge social-kind-circle'
        ..textContent = 'Circle');
    }
    if (post['resolved_at'] != null) {
      head.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-kind-badge social-kind-resolved'
        ..textContent = 'Resolved');
    }
    head.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-post-when'
      ..textContent = socialWhen(
          socialParseTs('${post['created_at'] ?? ''}'), now));
    card.appendChild(head);
    card.append(document.createElement('p') as HTMLParagraphElement
      ..className = 'social-post-body'
      ..textContent = '${post['body'] ?? ''}');
    // Facilitator resolve/reopen on circle posts — mayor-facing;
    // the API also allows node admins.
    if (kind == 'circle' && _myRole == 'mayor') {
      final pid = (post['id'] as num?)?.toInt() ?? 0;
      final resolved = post['resolved_at'] != null;
      final btn = document.createElement('button') as HTMLButtonElement
        ..className = 'social-btn social-btn-small'
        ..type = 'button'
        ..textContent = resolved ? 'Reopen' : 'Resolve';
      btn.addEventListener('click', (web.MouseEvent _) {
        unawaited(() async {
          btn.disabled = true;
          final updated = await _service.resolvePost(_slug!, pid);
          btn.disabled = false;
          if (updated != null) _selectTab(_tab);
        }());
      }.toJS);
      card.appendChild(btn);
    }
    return card;
  }

  // ------------------------------------------------------------------
  // Market — village/community-scoped listings
  // ------------------------------------------------------------------

  Future<void> _loadMarket() async {
    if (!_gatePane()) return;
    final shell = _boardShell('Loading market…');
    _pane.appendChild(shell);
    final res = await _village.marketListScoped(_slug!);
    if (!_wrap.isConnected) return;
    shell.textContent = '';
    if (res == null) {
      shell.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'Could not load the market.');
      return;
    }
    final listings = (res['listings'] as List? ?? const [])
        .whereType<Map>()
        .map((l) => l.cast<String, dynamic>())
        .toList();
    if (_isMember) shell.appendChild(_listingForm());
    if (listings.isEmpty) {
      shell.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'No listings yet — members can advertise here.');
      return;
    }
    for (final l in listings) {
      shell.appendChild(_listingCard(l));
    }
  }

  HTMLDetailsElement _listingForm() {
    final det = document.createElement('details') as HTMLDetailsElement
      ..className = 'social-create';
    det.append(document.createElement('summary') as HTMLElement
      ..textContent = 'Post a listing');
    final title = document.createElement('input') as HTMLInputElement
      ..className = 'social-input'
      ..placeholder = 'What are you offering?'
      ..maxLength = 140;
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
        final ok = await _village.marketPostScoped(_slug!,
            title: title.value.trim(),
            price: price.value.trim(),
            description: desc.value.trim());
        btn.disabled = false;
        if (ok) {
          title.value = '';
          price.value = '';
          desc.value = '';
          det.setAttribute('open', '');
          _selectTab('market');
        }
      }());
    }.toJS);
    det.appendChild(title);
    det.appendChild(price);
    det.appendChild(desc);
    det.appendChild(btn);
    return det;
  }

  HTMLDivElement _listingCard(Map<String, dynamic> l) {
    final card = document.createElement('div') as HTMLDivElement
      ..className = 'social-listing';
    final head = document.createElement('div') as HTMLDivElement
      ..className = 'social-post-head';
    head.append(document.createElement('strong') as HTMLElement
      ..textContent = '${l['title'] ?? 'Listing'}');
    final price = (l['price'] as String?) ?? '';
    if (price.isNotEmpty) {
      head.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-listing-price'
        ..textContent = price);
    }
    final when = l['created_at'];
    head.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-post-when'
      ..textContent = when is String
          ? socialWhen(socialParseTs(when))
          : '');
    card.appendChild(head);
    final author = (l['author_name'] as String?) ?? '';
    if (author.isNotEmpty) {
      card.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-listing-meta'
        ..textContent = 'by $author');
    }
    final desc = (l['description'] as String?) ?? '';
    if (desc.isNotEmpty) {
      card.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-post-body'
        ..textContent = desc);
    }
    final actions = document.createElement('div') as HTMLDivElement
      ..className = 'social-listing-actions';
    final inquiries = (l['inquiry_count'] as num?)?.toInt() ?? 0;
    if (inquiries > 0) {
      actions.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-listing-meta'
        ..textContent = '$inquiries inquiry${inquiries == 1 ? '' : 'ies'}');
    }
    // Inquiries thread for managers.
    final rawInquiries = l['inquiries'];
    if (rawInquiries is List && rawInquiries.isNotEmpty) {
      for (final iq in rawInquiries.whereType<Map>()) {
        final m = iq.cast<String, dynamic>();
        actions.append(document.createElement('p') as HTMLParagraphElement
          ..className = 'social-listing-inquiry'
          ..textContent =
              '${m['from_name'] ?? 'Someone'}: ${m['message'] ?? ''}');
      }
    }
    final lid = (l['id'] as num?)?.toInt() ?? 0;
    if (l['can_inquire'] == true && _signedIn) {
      final btn = document.createElement('button') as HTMLButtonElement
        ..className = 'social-btn social-btn-small'
        ..type = 'button'
        ..textContent = 'Inquire';
      btn.addEventListener('click', (web.MouseEvent _) {
        unawaited(() async {
          final msg = window.prompt('Message to the seller:');
          if (msg == null || msg.trim().isEmpty) return;
          btn.disabled = true;
          final err = await _village.marketInquireScoped(
              _slug!, lid, msg.trim());
          btn.disabled = false;
          if (err == null) {
            btn.textContent = 'Inquired ✓';
            btn.disabled = true;
          } else {
            _note.textContent = err;
            _note.style.display = '';
          }
        }());
      }.toJS);
      actions.appendChild(btn);
    }
    if (l['can_delete'] == true) {
      final btn = document.createElement('button') as HTMLButtonElement
        ..className = 'social-btn social-btn-small social-btn-danger'
        ..type = 'button'
        ..textContent = 'Remove';
      btn.addEventListener('click', (web.MouseEvent _) {
        unawaited(() async {
          btn.disabled = true;
          final ok = await _village.marketDeleteScoped(_slug!, lid);
          if (ok) {
            _selectTab('market');
          } else {
            btn.disabled = false;
          }
        }());
      }.toJS);
      actions.appendChild(btn);
    }
    if (actions.hasChildNodes()) card.appendChild(actions);
    return card;
  }
}
