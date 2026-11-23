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
import 'client_portal_common.dart';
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
  List<Map<String, dynamic>> _members = const [];
  final Map<String, int?> _cursors = {};
  bool _signedIn = false;
  String _tab = 'feed';

  /// Per-kind board diff state: post cards persist across tab switches
  /// and reloads (re-attached to each fresh shell), rebuilt only when
  /// their content signature changes. `_boardOrder` is the desired DOM
  /// order — head page first, then load-more rows.
  final Map<String, Map<int, Element>> _boardRows = {};
  final Map<String, Map<int, String>> _boardSigs = {};
  final Map<String, List<int>> _boardOrder = {};

  static const _tabLabels = {
    'feed': 'Feed',
    'market': 'Market',
    'help': 'Help & Give',
    'circle': 'Circle',
    'guilds': 'Guilds',
  };

  Element mount() {
    final client = nodeApiClient();
    if (client == null) return document.createElement('div');
    _client = client;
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
    _members = (detail['members'] as List? ?? const [])
        .whereType<Map>()
        .map((m) => m.cast<String, dynamic>())
        .toList();
    _memberCount = _members.length;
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
      meta.append(portalSignInButton(
          label: 'Sign in to join', cls: 'social-btn'));
    }
    _head.appendChild(meta);
    if (_members.isNotEmpty) {
      final chips = document.createElement('div') as HTMLDivElement
        ..className = 'social-member-chips';
      for (final m in _members.take(12)) {
        final u = (m['user'] as Map?)?.cast<String, dynamic>() ?? m;
        chips.appendChild(socialUserChip(u));
      }
      if (_members.length > 12) {
        chips.append(document.createElement('span') as HTMLSpanElement
          ..className = 'social-community-count'
          ..textContent = '+${_members.length - 12} more');
      }
      _head.appendChild(chips);
    }
  }

  void _renderTabs() {
    _tabs.textContent = '';
    // Guilds are a geo-village institution — topic communities skip it.
    final isGeo = '${_community?['kind'] ?? 'topic'}' == 'geo';
    for (final entry in _tabLabels.entries) {
      if (entry.key == 'guilds' && !isGeo) continue;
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
      case 'guilds':
        unawaited(_loadGuilds());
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

  Future<void> _loadPosts(String kind, HTMLDivElement shell,
      {bool append = false, int? before}) async {
    if (!_gatePane()) return;
    if (!append) _pane.appendChild(shell);
    final res = await _service.communityFeed(_slug!,
        kind: kind, before: before);
    if (!_wrap.isConnected) return;
    if (res == null) {
      if (!append) {
        _clearBoardNotes(shell);
        shell.append(document.createElement('p') as HTMLParagraphElement
          ..className = 'social-note'
          ..textContent = 'Could not load — try again.');
      }
      return;
    }
    final posts = (res['posts'] as List? ?? const [])
        .whereType<Map>()
        .map((p) => p.cast<String, dynamic>())
        .toList();
    _cursors[kind] =
        posts.isEmpty ? null : (posts.last['id'] as num?)?.toInt();
    if (!append) {
      _clearBoardNotes(shell);
      if (_isMember) {
        final existing = shell.querySelector('.social-composer');
        if (existing == null) {
          shell.insertBefore(_composer(kind), shell.firstChild);
        }
      }
      if (posts.isEmpty) {
        shell.append(document.createElement('p') as HTMLParagraphElement
          ..className = 'social-note'
          ..textContent = 'Nothing here yet.');
        _updateLoadMore(kind, shell);
        return;
      }
    }
    _syncBoardPosts(kind, shell, posts, isHead: !append);
    _updateLoadMore(kind, shell);
  }

  /// Remove transient note paragraphs from a board shell — post rows,
  /// the composer, and the load-more button are managed separately.
  void _clearBoardNotes(HTMLDivElement shell) {
    final notes = shell.querySelectorAll('.social-note');
    for (var i = 0; i < notes.length; i++) {
      (notes.item(i) as Element?)?.remove();
    }
  }

  /// Content signature — a change rebuilds just that card.
  static String _boardSignature(Map<String, dynamic> p) {
    return '${p['body']}|${p['resolved_at']}|${p['can_edit']}|'
        '${p['can_delete']}|${p['can_report']}|${p['can_moderate']}';
  }

  /// Incremental board sync: reuse unchanged cards (re-attaching them
  /// to the current shell), rebuild changed ones, and place every row
  /// in feed order — head page first, then load-more rows — with the
  /// composer first and the load-more button last.
  void _syncBoardPosts(String kind, HTMLDivElement shell,
      List<Map<String, dynamic>> posts,
      {required bool isHead}) {
    final rows = _boardRows.putIfAbsent(kind, () => {});
    final sigs = _boardSigs.putIfAbsent(kind, () => {});
    final order = _boardOrder.putIfAbsent(kind, () => []);
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final fetchedIds = <int>[];

    for (final p in posts) {
      final id = (p['id'] as num?)?.toInt();
      if (id == null) continue;
      fetchedIds.add(id);
      final sig = _boardSignature(p);
      final existing = rows[id];
      if (existing != null && sigs[id] == sig) {
        continue;
      }
      existing?.remove();
      final card = _postCard(p, now);
      rows[id] = card;
      sigs[id] = sig;
    }

    if (isHead) {
      // Head page is authoritative for its window: rows that were on
      // the previous head page but fell off are dropped; load-more
      // rows (never head members) keep their place below.
      final newPage = fetchedIds.toSet();
      final prevHead = _boardHeadIds.putIfAbsent(kind, () => {});
      final stale = prevHead
          .where((id) => !newPage.contains(id) && rows.containsKey(id))
          .toList();
      for (final id in stale) {
        rows.remove(id)?.remove();
        sigs.remove(id);
        order.remove(id);
      }
      prevHead
        ..clear()
        ..addAll(newPage);
      // Rebuild order: head ids in feed order, then surviving extras.
      final extras = order.where((id) => !newPage.contains(id)).toList();
      order
        ..clear()
        ..addAll(fetchedIds)
        ..addAll(extras.where(rows.containsKey));
    } else {
      // Append fetch: new ids slot in after everything already shown.
      for (final id in fetchedIds) {
        if (!order.contains(id)) order.add(id);
      }
    }

    // Sequential insertBefore moves/attaches every row into place —
    // no card is recreated, only repositioned.
    for (final id in order) {
      final row = rows[id];
      if (row != null) _insertBoardRow(shell, row);
    }
  }

  /// Per-kind set of ids that appeared on the last head-page sync —
  /// used to tell "fell off the head window" (drop) from "load-more
  /// row" (keep).
  final Map<String, Set<int>> _boardHeadIds = {};

  /// Insert a board row above the load-more button (or at the end).
  void _insertBoardRow(HTMLDivElement shell, Element row) {
    final btn = shell.querySelector('.social-load-more');
    if (btn != null) {
      shell.insertBefore(row, btn);
    } else {
      shell.appendChild(row);
    }
  }

  void _updateLoadMore(String kind, HTMLDivElement shell) {
    var btn = shell.querySelector('.social-load-more') as HTMLButtonElement?;
    if (_cursors[kind] == null) {
      btn?.remove();
      return;
    }
    if (btn == null) {
      btn = document.createElement('button') as HTMLButtonElement
        ..className = 'social-btn social-load-more'
        ..type = 'button'
        ..textContent = 'Load more';
      btn.addEventListener('click', (web.MouseEvent _) {
        unawaited(_loadPosts(kind, shell,
            append: true, before: _cursors[kind]));
      }.toJS);
      shell.appendChild(btn);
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
    return socialPostCard(post,
        now: now,
        onDelete: (p) async {
          final id = (p['id'] as num?)?.toInt();
          if (id == null) return;
          if (await _service.deletePost(id)) _selectTab(_tab);
        },
        onEdit: (p, body) async {
          final id = (p['id'] as num?)?.toInt();
          if (id == null) return;
          if (await _service.updatePost(id, body)) _selectTab(_tab);
        },
        onReport: (p, reason) async {
          final id = (p['id'] as num?)?.toInt();
          if (id == null) return;
          if (await _service.reportPost(id, reason)) {
            _note.textContent = 'Thanks — our moderators will take a look.';
            _note.style.display = '';
          }
        },
        onResolve: (p) async {
          final id = (p['id'] as num?)?.toInt();
          if (id == null || _slug == null) return;
          final updated = await _service.resolvePost(_slug!, id);
          if (updated != null) _selectTab(_tab);
        });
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
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return socialListingCard(l,
        now: now,
        onInquire: _signedIn
            ? (id) async {
                final msg = window.prompt('Message to the seller:');
                if (msg == null || msg.trim().isEmpty) return;
                final err = await _village.marketInquireScoped(
                    _slug!, id, msg.trim());
                if (err != null) {
                  _note.textContent = err;
                  _note.style.display = '';
                } else {
                  _selectTab('market');
                }
              }
            : null,
        onDelete: (id) async {
          final ok = await _village.marketDeleteScoped(_slug!, id);
          if (ok) {
            _selectTab('market');
          }
        });
  }

  // ------------------------------------------------------------------
  // Guilds — geo villages only (village institutions, not topic boards)
  // ------------------------------------------------------------------

  Future<void> _loadGuilds() async {
    if (!_gatePane()) return;
    final shell = _boardShell('Loading guilds…');
    _pane.appendChild(shell);
    final res = await _village.guildsFor(_slug!);
    if (!_wrap.isConnected) return;
    shell.textContent = '';
    if (res == null) {
      shell.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'Could not load guilds.');
      return;
    }
    final guilds = (res['guilds'] as List? ?? const [])
        .whereType<Map>()
        .map((g) => g.cast<String, dynamic>())
        .toList();
    final invitations = (res['invitations'] as List? ?? const [])
        .whereType<Map>()
        .map((g) => g.cast<String, dynamic>())
        .toList();
    if (invitations.isNotEmpty) {
      shell.appendChild(_invitationsPanel(invitations));
    }
    if (guilds.isEmpty) {
      shell.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'No guilds yet — villagers form them in the village.');
    } else {
      for (final g in guilds) {
        shell.appendChild(_guildCard(g));
      }
    }
    if (_isMember) shell.appendChild(_foundGuildPanel());
  }

  /// Pending guild invitations with accept/decline.
  HTMLDivElement _invitationsPanel(List<Map<String, dynamic>> invites) {
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'social-board';
    box.append(document.createElement('h3') as HTMLHeadingElement
      ..className = 'social-subhead'
      ..textContent = 'Guild invitations');
    for (final inv in invites) {
      final row = document.createElement('div') as HTMLDivElement
        ..className = 'social-result social-request-row';
      row.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-conv-title'
        ..textContent = 'Invited to ${inv['guild_name'] ?? 'a guild'}');
      final gid = (inv['guild_id'] as num?)?.toInt() ??
          (inv['id'] as num?)?.toInt() ??
          0;
      for (final action in ['accept', 'decline']) {
        final btn = document.createElement('button') as HTMLButtonElement
          ..className = 'social-btn social-btn-small'
          ..type = 'button'
          ..textContent = action == 'accept' ? 'Accept' : 'Decline';
        btn.addEventListener('click', (web.MouseEvent _) {
          unawaited(() async {
            btn.disabled = true;
            final ok = await _village.guildAction(gid, action,
                village: _slug);
            btn.disabled = false;
            if (ok) _selectTab('guilds');
          }());
        }.toJS);
        row.appendChild(btn);
      }
      box.appendChild(row);
    }
    return box;
  }

  /// Found-a-guild composer: name + invitee picked from members.
  HTMLDetailsElement _foundGuildPanel() {
    final det = document.createElement('details') as HTMLDetailsElement
      ..className = 'social-create';
    det.append(document.createElement('summary') as HTMLElement
      ..textContent = 'Found a guild');
    final name = document.createElement('input') as HTMLInputElement
      ..className = 'social-input'
      ..type = 'text'
      ..maxLength = 80
      ..placeholder = 'Guild name…';
    det.appendChild(name);
    final select = document.createElement('select') as HTMLSelectElement
      ..className = 'social-input';
    det.appendChild(select);
    for (final m in _members) {
      final u = (m['user'] as Map?)?.cast<String, dynamic>() ?? m;
      final uid = (u['id'] as num?)?.toInt() ?? 0;
      if (uid == 0) continue;
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = '$uid'
        ..textContent = socialUserName(u);
      select.appendChild(opt);
    }
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn social-btn-primary'
      ..type = 'button'
      ..textContent = 'Propose guild';
    btn.addEventListener('click', (web.MouseEvent _) {
      unawaited(() async {
        final guildName = name.value.trim();
        final invitee = int.tryParse(select.value) ?? 0;
        if (guildName.isEmpty || invitee == 0) return;
        btn.disabled = true;
        final ok = await _village.guildProposeFor(
            _slug!, guildName, invitee);
        btn.disabled = false;
        if (ok) _selectTab('guilds');
      }());
    }.toJS);
    det.appendChild(btn);
    return det;
  }

  HTMLDivElement _guildCard(Map<String, dynamic> g) {
    final card = document.createElement('div') as HTMLDivElement
      ..className = 'social-listing';
    final members = (g['members'] as List? ?? const [])
        .whereType<Map>()
        .map((m) => m.cast<String, dynamic>())
        .where((m) => '${m['status'] ?? 'joined'}' != 'invited')
        .toList();
    final head = document.createElement('div') as HTMLDivElement
      ..className = 'social-post-head';
    head.append(document.createElement('strong') as HTMLElement
      ..textContent = '${g['name'] ?? 'Guild'}');
    head.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-listing-meta'
      ..textContent =
          '${members.length} member${members.length == 1 ? '' : 's'}');
    final myRole = g['my_role'] as String?;
    if (myRole != null) {
      head.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-role-badge'
        ..textContent = myRole);
    }
    card.appendChild(head);
    final desc = (g['description'] as String?) ??
        (g['tagline'] as String?) ??
        (g['rules'] as String?) ??
        '';
    if (desc.isNotEmpty) {
      card.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-post-body'
        ..textContent = desc);
    }
    if (members.isNotEmpty) {
      final names = document.createElement('p') as HTMLParagraphElement
        ..className = 'social-listing-meta'
        ..textContent = members
            .map((m) => '${m['user_name'] ?? 'Member'}'
                '${m['role'] == 'founder' ? ' ★' : ''}')
            .join(' · ');
      card.appendChild(names);
    }
    // Officers can invite community members who aren't in the guild.
    final gid = (g['id'] as num?)?.toInt() ?? 0;
    if ((myRole == 'founder' || myRole == 'officer') && gid > 0) {
      card.appendChild(_guildInviteRow(g, members));
    }
    // Classifieds — published listings pinned to this guild.
    final classifieds = (g['classifieds'] as List? ?? const [])
        .whereType<Map>()
        .map((l) => l.cast<String, dynamic>())
        .toList();
    if (classifieds.isNotEmpty) {
      final box = document.createElement('div') as HTMLDivElement
        ..className = 'social-guild-classifieds';
      for (final l in classifieds) {
        box.appendChild(_classifiedRow(l));
      }
      card.appendChild(box);
    }
    // Guild members may post classifieds.
    if (myRole != null && gid > 0) {
      card.appendChild(_classifiedComposer(gid));
    }
    return card;
  }

  HTMLDivElement _classifiedRow(Map<String, dynamic> l) {
    final row = document.createElement('div') as HTMLDivElement
      ..className = 'social-listing social-classified';
    final head = document.createElement('div') as HTMLDivElement
      ..className = 'social-post-head';
    head.append(document.createElement('strong') as HTMLElement
      ..textContent = '${l['title'] ?? 'Classified'}');
    final author = (l['author_name'] as String?) ?? '';
    if (author.isNotEmpty) {
      head.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-listing-meta'
        ..textContent = 'by $author');
    }
    row.appendChild(head);
    final desc = (l['description'] as String?) ?? '';
    if (desc.isNotEmpty) {
      row.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-post-body'
        ..textContent = desc);
    }
    return row;
  }

  HTMLDetailsElement _classifiedComposer(int guildId) {
    final det = document.createElement('details') as HTMLDetailsElement
      ..className = 'social-create';
    det.append(document.createElement('summary') as HTMLElement
      ..textContent = 'Post a classified');
    final title = document.createElement('input') as HTMLInputElement
      ..className = 'social-input'
      ..type = 'text'
      ..maxLength = 120
      ..placeholder = 'Title…';
    det.appendChild(title);
    final desc = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'social-input social-composer-input'
      ..rows = 2
      ..maxLength = 2000
      ..placeholder = 'Details…';
    det.appendChild(desc);
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn social-btn-small'
      ..type = 'button'
      ..textContent = 'Post';
    btn.addEventListener('click', (web.MouseEvent _) {
      unawaited(() async {
        final t = title.value.trim();
        if (t.isEmpty) return;
        btn.disabled = true;
        final ok = await _village.guildListingPost(
            _slug!, guildId, t, desc.value.trim());
        btn.disabled = false;
        if (ok) _selectTab('guilds');
      }());
    }.toJS);
    det.appendChild(btn);
    return det;
  }

  /// Officer invite picker — members of this community not yet in
  /// the guild (joined or invited).
  HTMLDetailsElement _guildInviteRow(
      Map<String, dynamic> g, List<Map<String, dynamic>> members) {
    final gid = (g['id'] as num?)?.toInt() ?? 0;
    final inGuild = members
        .map((m) => (m['user_id'] as num?)?.toInt())
        .whereType<int>()
        .toSet();
    final det = document.createElement('details') as HTMLDetailsElement
      ..className = 'social-create';
    det.append(document.createElement('summary') as HTMLElement
      ..textContent = 'Invite a member');
    final select = document.createElement('select') as HTMLSelectElement
      ..className = 'social-input';
    var options = 0;
    for (final m in _members) {
      final u = (m['user'] as Map?)?.cast<String, dynamic>() ?? m;
      final uid = (u['id'] as num?)?.toInt() ?? 0;
      if (uid == 0 || inGuild.contains(uid)) continue;
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = '$uid'
        ..textContent = socialUserName(u);
      select.appendChild(opt);
      options++;
    }
    if (options == 0) {
      det.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'Everyone here is already in the guild.');
      return det;
    }
    det.appendChild(select);
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn social-btn-small'
      ..type = 'button'
      ..textContent = 'Invite';
    btn.addEventListener('click', (web.MouseEvent _) {
      unawaited(() async {
        final target = int.tryParse(select.value) ?? 0;
        if (target == 0) return;
        btn.disabled = true;
        final ok = await _village.guildAction(gid, 'invite',
            userId: target, village: _slug);
        btn.disabled = false;
        if (ok) _selectTab('guilds');
      }());
    }.toJS);
    det.appendChild(btn);
    return det;
  }
}
