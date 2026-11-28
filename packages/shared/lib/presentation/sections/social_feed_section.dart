library trellis_shared.presentation.sections.social_feed;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;
import 'package:web/web.dart';

import '../../application/services/realtime_service.dart';
import '../../application/services/service_locator.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../widgets/social/social_service.dart';
import '../../widgets/social/social_widgets.dart';
import 'client_portal_common.dart';
import '../../widgets/widget_lifecycle.dart';

/// /social feed — the 3-degree-of-separation stream: your posts,
/// friends' statuses, and friends-of-friends. With `community` set
/// in section config it renders that community's member feed
/// instead. Anonymous visitors get a sign-in nudge.
Element renderSocialFeedSection(
    Section section, DesignTokens? designTokens) {
  return _SocialFeed(section).mount();
}

class _SocialFeed {
  _SocialFeed(this.section);

  final Section section;
  late final ApiClient _client;
  late final SocialService _service;
  Timer? _timer;
  StreamSubscription<Map<String, dynamic>>? _liveSub;

  late final HTMLDivElement _wrap;
  late final HTMLDivElement _list;
  late final HTMLParagraphElement _note;
  HTMLTextAreaElement? _composer;
  HTMLButtonElement? _postBtn;
  int? _communityId;
  String? _communitySlug;
  int? _cursor;
  bool _loadingMore = false;

  /// Rendered post cards keyed by post id, with a content signature so
  /// edits/resolution/permission flips rebuild only that card. Page-1
  /// ids track which rows belong to the refreshed head of the feed —
  /// "load more" rows live below and are never treated as stale.
  final Map<int, Element> _postRows = {};
  final Map<int, String> _postSignatures = {};
  Set<int> _pageIds = {};

  Element mount() {
    final client = nodeApiClient();
    if (client == null) return document.createElement('div');
    _client = client;
    _service = SocialService(_client);

    _communitySlug =
        (section.config['community'] as String?) ??
            Uri.base.queryParameters['community'];
    _communitySlug = _communitySlug?.trim();
    if (_communitySlug?.isEmpty == true) _communitySlug = null;

    _wrap = document.createElement('div') as HTMLDivElement
      ..className = 'social-feed trellis-widget-content';
    _wrap.appendChild(document.createElement('h2') as HTMLHeadingElement
      ..className = 'social-title'
      ..textContent = _communitySlug == null
          ? 'Community feed'
          : 'Community — $_communitySlug');
    _note = document.createElement('p') as HTMLParagraphElement
      ..className = 'social-note';
    _list = document.createElement('div') as HTMLDivElement
      ..className = 'social-posts';
    _wrap.appendChild(_note);
    _wrap.appendChild(_composerBox());
    _wrap.appendChild(_list);
    _wrap.appendChild(_loadMoreBtn());

    unawaited(_boot());
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!web.document.hidden) unawaited(_refresh());
    });
    _connectLive();
    onWidgetRemoved(_wrap, () {
      _timer?.cancel();
      unawaited(_liveSub?.cancel() ?? Future.value());
    });
    return _wrap;
  }

  /// Resolve community id once (needed for posting), then load feed.
  Future<void> _boot() async {
    if (_communitySlug != null) {
      final communities = await _service.communities();
      for (final c in communities) {
        if (c['slug'] == _communitySlug) {
          _communityId = (c['id'] as num?)?.toInt();
          break;
        }
      }
      if (_communityId == null) {
        _note.textContent = 'Community not found.';
        _note.style.display = '';
        return;
      }
    }
    try {
      await _service.me();
    } catch (_) {
      // Anonymous — feed may still render public content; composer hides.
    }
    await _refresh();
  }

  void _connectLive() {
    try {
      final realtime = locator.get<RealtimeService>();
      if (!realtime.isLive) return;
      realtime.subscribe(socialUpdatesChannel());
      _liveSub = realtime.events.listen((event) {
        if (!_wrap.isConnected) return;
        final name = (event['event'] ?? event['type'])?.toString() ?? '';
        if (name == 'social.updated' || name == 'message.new') {
          unawaited(_refresh());
        }
      });
    } catch (_) {}
  }

  HTMLDivElement _composerBox() {
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'social-composer';
    _composer = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'social-input social-composer-input'
      ..rows = 2
      ..placeholder = _communitySlug == null
          ? 'Share something with your circle…'
          : 'Post to this community…';
    _postBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn social-btn-primary'
      ..type = 'button'
      ..textContent = 'Post';
    _postBtn!.addEventListener('click', (web.MouseEvent _) {
      unawaited(_post());
    }.toJS);
    box.appendChild(_composer!);
    box.appendChild(_postBtn!);
    return box;
  }

  Future<void> _post() async {
    final body = _composer?.value.trim() ?? '';
    if (body.isEmpty) return;
    _postBtn?.disabled = true;
    final post = await _service.createPost(body,
        communityId: _communityId);
    _postBtn?.disabled = false;
    if (post != null) {
      if (_composer != null) _composer!.value = '';
      unawaited(_refresh());
    } else {
      _note.textContent = 'Could not post — sign in and try again.';
      _note.style.display = '';
    }
  }

  Future<void> _refresh() async {
    if (!_wrap.isConnected) return;
    Map<String, dynamic>? res;
    if (_communitySlug != null) {
      res = await _service.communityFeed(_communitySlug!);
    } else {
      res = await _service.feed();
    }
    if (res == null) {
      if (_communitySlug != null) {
        _note.textContent =
            'This community feed is for members — join to read it. ';
      } else {
        _note.textContent =
            'Sign in to see your circle — posts from friends and friends-of-friends. ';
      }
      _note.style.display = '';
      _note.appendChild(portalSignInButton(cls: 'social-btn social-btn-primary'));
      for (final row in _postRows.values) {
        row.remove();
      }
      _postRows.clear();
      _postSignatures.clear();
      _pageIds = {};
      _composer?.style.display = 'none';
      _postBtn?.style.display = 'none';
      _loadMore?.style.display = 'none';
      return;
    }
    _note.style.display = 'none';
    _composer?.style.display = '';
    _postBtn?.style.display = '';
    final posts = (res['posts'] as List? ?? const [])
        .whereType<Map>()
        .map((p) => p.cast<String, dynamic>())
        .toList();
    _cursor = posts.isEmpty ? null : (posts.last['id'] as num?)?.toInt();
    _syncPosts(posts, isHead: true);
  }

  HTMLButtonElement? _loadMore;

  HTMLButtonElement _loadMoreBtn() {
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn social-load-more'
      ..type = 'button'
      ..textContent = 'Load more'
      ..style.display = 'none';
    btn.addEventListener('click', (web.MouseEvent _) {
      unawaited(_loadMorePosts());
    }.toJS);
    _loadMore = btn;
    return btn;
  }

  Future<void> _loadMorePosts() async {
    if (_cursor == null || _loadingMore) return;
    _loadingMore = true;
    _loadMore?.disabled = true;
    final Map<String, dynamic>? res;
    if (_communitySlug != null) {
      res = await _service.communityFeed(_communitySlug!, before: _cursor);
    } else {
      res = await _service.feed(before: _cursor);
    }
    _loadingMore = false;
    _loadMore?.disabled = false;
    if (res == null || !_wrap.isConnected) return;
    final posts = (res['posts'] as List? ?? const [])
        .whereType<Map>()
        .map((p) => p.cast<String, dynamic>())
        .toList();
    _cursor =
        posts.isEmpty ? null : (posts.last['id'] as num?)?.toInt();
    _syncPosts(posts, isHead: false);
  }

  /// Content signature — a change means the card must be rebuilt (edit,
  /// resolution, permission flip). Everything else keeps its node.
  static String _postSignature(Map<String, dynamic> p) {
    return '${p['body']}|${p['resolved_at']}|${p['can_edit']}|'
        '${p['can_delete']}|${p['can_report']}|${p['can_moderate']}';
  }

  /// Incremental feed sync: new posts get a card, changed posts get
  /// theirs rebuilt in place, vanished head posts are removed, and head
  /// order is restored — without touching "load more" rows or any card
  /// whose content didn't change.
  void _syncPosts(List<Map<String, dynamic>> posts, {required bool isHead}) {
    if (posts.isEmpty) {
      if (isHead) {
        _note.textContent = _communitySlug == null
            ? 'Nothing in your circle yet — find friends to grow it.'
            : 'No posts yet — be the first.';
        _note.style.display = '';
      }
      _loadMore?.style.display = 'none';
      return;
    }
    _loadMore?.style.display = _cursor == null ? 'none' : '';
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final headIds = <int>[];

    for (final p in posts) {
      final id = (p['id'] as num?)?.toInt();
      if (id == null) continue;
      final sig = _postSignature(p);
      if (_postSignatures[id] == sig && _postRows.containsKey(id)) {
        if (isHead) headIds.add(id);
        continue;
      }
      // New or changed — (re)build just this card.
      _postRows.remove(id)?.remove();
      final card = _postCard(p, now);
      _postRows[id] = card;
      _postSignatures[id] = sig;
      _list.appendChild(card);
      if (isHead) headIds.add(id);
    }

    if (isHead) {
      final newPage = headIds.toSet();
      // The head page is authoritative: a row that was on the previous
      // head page but isn't on the new one has been deleted, moderated,
      // or pushed past the window — drop it entirely. Load-more rows
      // were never head members, so they survive below the fold.
      for (final id in _pageIds) {
        if (newPage.contains(id)) continue;
        _postRows.remove(id)?.remove();
        _postSignatures.remove(id);
      }
      _pageIds = newPage;

      // Restore head order at the top of the list: page rows first (in
      // feed order), then everything else (load-more rows) below.
      final headEls = <Element>[
        for (final id in headIds)
          if (_postRows[id] != null) _postRows[id]!
      ];
      final headSet = headEls.toSet();
      Node? anchor = _list.firstChild;
      while (anchor != null &&
          anchor.isA<Element>() &&
          headSet.contains(anchor as Element)) {
        anchor = anchor.nextSibling;
      }
      for (final el in headEls) {
        _list.insertBefore(el, anchor);
      }
    }
  }

  HTMLDivElement _postCard(Map<String, dynamic> post, int now) {
    String? degreeLabel;
    if ((post['degree'] as num?)?.toInt() == 2) {
      degreeLabel = 'friend of friend';
    }
    String? communityLabel;
    final community = post['community'] as Map?;
    if (community != null) {
      communityLabel = 'in ${community['name'] ?? 'community'}';
    }
    return socialPostCard(post,
        now: now,
        degreeLabel: degreeLabel,
        communityLabel: communityLabel,
        onDelete: (p) async {
          final id = (p['id'] as num?)?.toInt();
          if (id == null) return;
          if (await _service.deletePost(id)) unawaited(_refresh());
        },
        onEdit: (p, body) async {
          final id = (p['id'] as num?)?.toInt();
          if (id == null) return;
          if (await _service.updatePost(id, body)) unawaited(_refresh());
        },
        onReport: (p, reason) async {
          final id = (p['id'] as num?)?.toInt();
          if (id == null) return;
          if (await _service.reportPost(id, reason)) {
            _note.textContent = 'Thanks — our moderators will take a look.';
            _note.style.display = '';
          }
        });
  }
}
