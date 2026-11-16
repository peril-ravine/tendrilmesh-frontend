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
  bool _signedIn = false;

  Element mount() {
    final apiMeta =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiMeta == null) return document.createElement('div');
    _client = ApiClient(baseUrl: apiMeta.content)..initializeFromStorage();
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

    _postBtn!.addEventListener('click', (web.MouseEvent _) {
      unawaited(_post());
    }.toJS);
    unawaited(_boot());
    onWidgetRemoved(_wrap, () {});
    return _wrap;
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
    _list.textContent = '';
    if (res == null) {
      _note.textContent =
          'Sign in to see the bulletin — announcements reach friends and friends-of-friends.';
      _note.style.display = '';
      return;
    }
    final posts = (res['posts'] as List? ?? const [])
        .whereType<Map>()
        .map((p) => p.cast<String, dynamic>())
        .toList();
    if (posts.isEmpty) {
      _note.textContent = 'No announcements yet.';
      _note.style.display = '';
      return;
    }
    _note.style.display = 'none';
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    for (final p in posts) {
      _list.appendChild(_postCard(p, now));
    }
  }

  HTMLDivElement _postCard(Map<String, dynamic> post, int now) {
    final card = document.createElement('div') as HTMLDivElement
      ..className = 'social-post social-post-bulletin';
    final author = (post['author'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final head = document.createElement('div') as HTMLDivElement
      ..className = 'social-post-head';
    head.appendChild(socialUserChip(author));
    head.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-kind-badge social-kind-bulletin'
      ..textContent = 'Bulletin');
    final degree = (post['degree'] as num?)?.toInt();
    if (degree == 2) {
      head.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-degree'
        ..textContent = 'friend of friend');
    }
    head.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-post-when'
      ..textContent = socialWhen(socialParseTs('${post['created_at'] ?? ''}'), now));
    card.appendChild(head);
    card.append(document.createElement('p') as HTMLParagraphElement
      ..className = 'social-post-body'
      ..textContent = '${post['body'] ?? ''}');
    return card;
  }
}
