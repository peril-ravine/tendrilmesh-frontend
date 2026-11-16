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

  Element mount() {
    final apiMeta =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiMeta == null) return document.createElement('div');
    _client = ApiClient(baseUrl: apiMeta.content)..initializeFromStorage();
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
      final domainMeta = document
          .querySelector('meta[name="domain"]') as HTMLMetaElement?;
      final host = domainMeta?.content ?? window.location.hostname;
      realtime.subscribe('village-updates.$host');
      _liveSub = realtime.events.listen((event) {
        if (!_wrap.isConnected) return;
        unawaited(_refresh());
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
            'This community feed is for members — join to read it.';
      } else {
        _note.textContent =
            'Sign in to see your circle — posts from friends and friends-of-friends.';
      }
      _note.style.display = '';
      _list.textContent = '';
      _composer?.style.display = 'none';
      _postBtn?.style.display = 'none';
      return;
    }
    _note.style.display = 'none';
    _composer?.style.display = '';
    _postBtn?.style.display = '';
    final posts = (res['posts'] as List? ?? const [])
        .whereType<Map>()
        .map((p) => p.cast<String, dynamic>())
        .toList();
    _render(posts);
  }

  void _render(List<Map<String, dynamic>> posts) {
    _list.textContent = '';
    if (posts.isEmpty) {
      _note.textContent = _communitySlug == null
          ? 'Nothing in your circle yet — find friends to grow it.'
          : 'No posts yet — be the first.';
      _note.style.display = '';
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    for (final p in posts) {
      _list.appendChild(_postCard(p, now));
    }
  }

  HTMLDivElement _postCard(Map<String, dynamic> post, int now) {
    final card = document.createElement('div') as HTMLDivElement
      ..className = 'social-post';
    final author = (post['author'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final head = document.createElement('div') as HTMLDivElement
      ..className = 'social-post-head';
    head.appendChild(socialUserChip(author));
    final degree = (post['degree'] as num?)?.toInt();
    if (degree == 2) {
      head.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-degree'
        ..textContent = 'friend of friend');
    }
    final community = post['community'] as Map?;
    if (community != null) {
      head.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-degree'
        ..textContent = 'in ${community['name'] ?? 'community'}');
    }
    head.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-post-when'
      ..textContent = socialWhen(
          (post['created_at'] is String)
              ? _parseTs(post['created_at'] as String)
              : 0,
          now));
    card.appendChild(head);
    card.append(document.createElement('p') as HTMLParagraphElement
      ..className = 'social-post-body'
      ..textContent = '${post['body'] ?? ''}');
    return card;
  }

  /// Server timestamps are 'YYYY-MM-DD HH:MM:SS' UTC.
  static int _parseTs(String raw) {
    final dt = DateTime.tryParse(raw.replaceFirst(' ', 'T') + 'Z');
    return (dt?.millisecondsSinceEpoch ?? 0) ~/ 1000;
  }
}
