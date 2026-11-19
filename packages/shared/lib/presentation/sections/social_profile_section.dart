library trellis_shared.presentation.sections.social_profile;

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

/// /social profile — public profile page. Reads the user id from the
/// route (`/social/profile/<id>`); falls back to the signed-in user
/// on `/social/me`. Shows bio, villages, friend count, recent posts,
/// and a follow/unfollow control for other viewers.
Element renderSocialProfileSection(
    Section section, DesignTokens? designTokens) {
  return _SocialProfile(section).mount();
}

class _SocialProfile {
  _SocialProfile(this.section);

  final Section section;
  late final ApiClient _client;
  late final SocialService _service;

  late final HTMLDivElement _wrap;
  late final HTMLDivElement _body;
  bool _signedIn = false;

  Element mount() {
    final apiMeta =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiMeta == null) return document.createElement('div');
    _client = ApiClient(baseUrl: apiMeta.content)..initializeFromStorage();
    _service = SocialService(_client);

    _wrap = document.createElement('div') as HTMLDivElement
      ..className = 'social-profile trellis-widget-content';
    _body = document.createElement('div') as HTMLDivElement
      ..className = 'social-profile-body';
    _wrap.appendChild(_body);

    unawaited(_boot());
    onWidgetRemoved(_wrap, () {});
    return _wrap;
  }

  int? _routeUserId() {
    // Page routes are exact-match — profiles arrive as ?id=N; the
    // path form is kept for future wildcard routing.
    final q = Uri.base.queryParameters['id'];
    if (q != null) return int.tryParse(q);
    final m = RegExp(r'/social/profile/(\d+)').firstMatch(
        window.location.pathname);
    return m != null ? int.tryParse(m.group(1)!) : null;
  }

  Future<void> _boot() async {
    var targetId = _routeUserId();
    if (targetId == null) {
      try {
        final me = await _service.me();
        targetId = (me['user']?['id'] as num?)?.toInt();
      } catch (_) {}
    }
    if (targetId == null) {
      _body.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'Profile not found.');
      return;
    }
    try {
      await _service.me();
      _signedIn = true;
    } catch (_) {
      _signedIn = false;
    }
    final profile = await _service.profile(targetId);
    if (profile == null || !_wrap.isConnected) {
      _body.textContent = '';
      _body.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'Profile not found.');
      return;
    }
    _render(profile);
  }

  void _render(Map<String, dynamic> profile) {
    _body.textContent = '';
    final user = (profile['user'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};

    // Header card.
    final head = document.createElement('div') as HTMLDivElement
      ..className = 'social-profile-head';
    head.appendChild(socialAvatar(user, cls: 'social-avatar social-avatar-lg'));
    final info = document.createElement('div') as HTMLDivElement
      ..className = 'social-profile-info';
    info.append(document.createElement('h2') as HTMLHeadingElement
      ..className = 'social-title'
      ..textContent = socialUserName(user));
    final bio = (user['bio'] as String?) ?? '';
    if (bio.isNotEmpty) {
      info.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-bio'
        ..textContent = bio);
    }
    info.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-profile-meta'
      ..textContent =
          '${profile['friend_count'] ?? 0} friends');
    head.appendChild(info);
    final uid = (user['id'] as num?)?.toInt() ?? 0;
    final isSelf = profile['is_self'] == true;
    if (!isSelf) {
      final actions = document.createElement('div') as HTMLDivElement
        ..className = 'social-profile-actions';
      if (_signedIn) {
        final msgBtn = document.createElement('button') as HTMLButtonElement
          ..className = 'social-btn'
          ..type = 'button'
          ..textContent = 'Message';
        msgBtn.addEventListener('click', (web.MouseEvent _) {
          unawaited(() async {
            msgBtn.disabled = true;
            final conv = await _service.startConversation(uid);
            msgBtn.disabled = false;
            final cid = (conv?['id'] as num?)?.toInt();
            if (cid != null) {
              window.location.href = '/social/chat?c=$cid';
            }
          }());
        }.toJS);
        actions.appendChild(msgBtn);

        var blocked = profile['blocked'] == true;
        final blockBtn = document.createElement('button') as HTMLButtonElement
          ..className = 'social-btn social-btn-small'
          ..type = 'button'
          ..textContent = blocked ? 'Unblock' : 'Block';
        void paintBlock() {
          blockBtn.textContent = blocked ? 'Unblock' : 'Block';
          blockBtn.classList.toggle('social-btn-danger', !blocked);
        }

        paintBlock();
        blockBtn.addEventListener('click', (web.MouseEvent _) {
          unawaited(() async {
            blockBtn.disabled = true;
            final ok = blocked
                ? await _service.unblockUser(uid)
                : await _service.blockUser(uid);
            blockBtn.disabled = false;
            if (ok) {
              blocked = !blocked;
              paintBlock();
            }
          }());
        }.toJS);
        actions.appendChild(blockBtn);
      }
      if (_signedIn) {
        actions.appendChild(socialFollowButton(
            _service, uid, profile['follow_status'] as String?,
            onChanged: (_) => unawaited(_boot())));
      } else {
        actions.appendChild(portalSignInButton(
            label: 'Sign in to connect', cls: 'social-btn'));
      }
      head.appendChild(actions);
    }
    _body.appendChild(head);

    // Villages.
    final villages = (profile['villages'] as List? ?? const [])
        .whereType<Map>()
        .map((v) => v.cast<String, dynamic>())
        .toList();
    if (villages.isNotEmpty) {
      _body.append(document.createElement('h3') as HTMLHeadingElement
        ..className = 'social-subhead'
        ..textContent = 'Villages & communities');
      final row = document.createElement('div') as HTMLDivElement
        ..className = 'social-village-row';
      for (final v in villages) {
        row.append(document.createElement('span') as HTMLSpanElement
          ..className = 'social-tag'
          ..textContent = '${v['name'] ?? ''}');
      }
      _body.appendChild(row);
    }

    // Recent posts.
    final posts = (profile['posts'] as List? ?? const [])
        .whereType<Map>()
        .map((p) => p.cast<String, dynamic>())
        .toList();
    _body.append(document.createElement('h3') as HTMLHeadingElement
      ..className = 'social-subhead'
      ..textContent = 'Recent posts');
    if (posts.isEmpty) {
      _body.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'No posts yet.');
    }
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    for (final p in posts) {
      _body.appendChild(socialPostCard(p,
          now: now,
          onDelete: (post) async {
            final id = (post['id'] as num?)?.toInt();
            if (id == null) return;
            if (await _service.deletePost(id)) unawaited(_boot());
          },
          onEdit: (post, body) async {
            final id = (post['id'] as num?)?.toInt();
            if (id == null) return;
            if (await _service.updatePost(id, body)) unawaited(_boot());
          },
          onReport: (post, reason) async {
            final id = (post['id'] as num?)?.toInt();
            if (id == null) return;
            await _service.reportPost(id, reason);
          }));
    }
  }
}
