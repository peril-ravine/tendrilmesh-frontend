library trellis_shared.presentation.sections.social_bulletin;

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
import '../../widgets/widget_lifecycle.dart';

/// /social bulletin — the announcement board. Posts are global
/// `bulletin`-kind statuses reachable within 3 degrees of separation,
/// same audience rule as the main feed.
Element renderSocialBulletinSection(
    Section section, DesignTokens? designTokens) {
  return _SocialBulletin(section).mount();
}

class _SocialBulletin {
  _SocialBulletin(this.section);

  final Section section;
  late final ApiClient _client;
  late final SocialService _service;

  late final HTMLDivElement _wrap;
  late final HTMLDivElement _list;
  late final HTMLParagraphElement _note;
  HTMLTextAreaElement? _composer;
  HTMLButtonElement? _postBtn;
  HTMLButtonElement? _loadMore;
  int? _cursor;
  bool _loadingMore = false;
  bool _signedIn = false;

  /// Rendered post cards keyed by id with content signatures — refreshes
  /// rebuild only new/changed cards; head-page order is restored by
  /// node moves. Load-more rows persist below the head page.
  final Map<int, Element> _postRows = {};
  final Map<int, String> _postSignatures = {};
  Set<int> _pageIds = {};

  Element mount() {
    final client = nodeApiClient();
    if (client == null) return document.createElement('div');
    _client = client;
    _service = SocialService(_client);

    _wrap = document.createElement('div') as HTMLDivElement
      ..className = 'social-bulletin trellis-widget-content';
    _wrap.appendChild(document.createElement('h2') as HTMLHeadingElement
      ..className = 'social-title'
      ..textContent = 'Bulletin board');
    _note = document.createElement('p') as HTMLParagraphElement
      ..className = 'social-note';
    _composer = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'social-input social-composer-input'
      ..rows = 2
      ..maxLength = 2000
      ..placeholder = 'Pin an announcement for your circle…';
    _postBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn social-btn-primary'
      ..type = 'button'
      ..textContent = 'Post';
    _list = document.createElement('div') as HTMLDivElement
      ..className = 'social-posts';
    final composerBox = document.createElement('div') as HTMLDivElement
      ..className = 'social-composer';
    composerBox.appendChild(_composer!);
    composerBox.appendChild(_postBtn!);
    _wrap.appendChild(_note);
    _wrap.appendChild(composerBox);
    _wrap.appendChild(_list);
    _wrap.appendChild(_loadMoreBtn());

    _postBtn!.addEventListener('click', (web.MouseEvent _) {
      unawaited(_post());
    }.toJS);
    unawaited(_boot());
    onWidgetRemoved(_wrap, () {});
    return _wrap;
  }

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

  Future<void> _boot() async {
    try {
      await _service.me();
      _signedIn = true;
    } catch (_) {
      _signedIn = false;
    }
    if (!_signedIn) {
      _composer!.style.display = 'none';
      _postBtn!.style.display = 'none';
    }
    await _refresh();
  }

  Future<void> _post() async {
    final body = _composer?.value.trim() ?? '';
    if (body.isEmpty) return;
    _postBtn?.disabled = true;
    final post = await _service.createPost(body, kind: 'bulletin');
    _postBtn?.disabled = false;
    if (post != null) {
      _composer!.value = '';
      unawaited(_refresh());
    } else {
      _note.textContent = 'Could not post — try again.';
      _note.style.display = '';
    }
  }

  Future<void> _refresh() async {
    if (!_wrap.isConnected) return;
    final res = await _service.feed(kind: 'bulletin');
    if (!_wrap.isConnected) return;
    final posts = res == null
        ? const <Map<String, dynamic>>[]
        : (res['posts'] as List? ?? const [])
            .whereType<Map>()
            .map((p) => p.cast<String, dynamic>())
            .toList();
    if (res == null) {
      for (final row in _postRows.values) {
        row.remove();
      }
      _postRows.clear();
      _postSignatures.clear();
      _pageIds = {};
      _cursor = null;
      _loadMore?.style.display = 'none';
      _note.textContent =
          'Sign in to see the bulletin — announcements reach friends and friends-of-friends. ';
      _note.style.display = '';
      _note.appendChild(portalSignInButton(cls: 'social-btn'));
      return;
    }
    _cursor = posts.isEmpty ? null : (posts.last['id'] as num?)?.toInt();
    _syncPosts(posts, isHead: true);
  }

  Future<void> _loadMorePosts() async {
    if (_cursor == null || _loadingMore) return;
    _loadingMore = true;
    _loadMore?.disabled = true;
    final res = await _service.feed(kind: 'bulletin', before: _cursor);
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

  /// Content signature — a change rebuilds just that card (edit,
  /// resolution, permission flip).
  static String _postSignature(Map<String, dynamic> p) {
    return '${p['body']}|${p['resolved_at']}|${p['can_edit']}|'
        '${p['can_delete']}|${p['can_report']}|${p['can_moderate']}';
  }

  /// Incremental sync — see social_feed_section for the same pattern.
  void _syncPosts(List<Map<String, dynamic>> posts, {required bool isHead}) {
    if (posts.isEmpty) {
      if (isHead) {
        _note.textContent = 'No announcements yet.';
        _note.style.display = '';
        _loadMore?.style.display = 'none';
      }
      return;
    }
    _loadMore?.style.display = _cursor == null ? 'none' : '';
    if (isHead) _note.style.display = 'none';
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
      _postRows.remove(id)?.remove();
      final card = _postCard(p, now);
      _postRows[id] = card;
      _postSignatures[id] = sig;
      _list.appendChild(card);
      if (isHead) headIds.add(id);
    }

    if (isHead) {
      final newPage = headIds.toSet();
      for (final id in _pageIds) {
        if (newPage.contains(id)) continue;
        _postRows.remove(id)?.remove();
        _postSignatures.remove(id);
      }
      _pageIds = newPage;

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
    return socialPostCard(post,
        now: now,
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
