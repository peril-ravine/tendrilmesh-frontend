import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'package:web/web.dart';

import 'social_service.dart';

/// Small shared builders for the /social sections — user chips,
/// post cards, follow buttons. All take plain JSON maps from
/// SocialService; no domain types (the API is the contract).

/// Display name for a user map (`{id, name, avatar_path, bio}`).
String socialUserName(Map<String, dynamic> user) =>
    (user['name'] as String?)?.trim().isNotEmpty == true
        ? user['name'] as String
        : 'Villager';

/// Avatar initial circle — avatar_path images aren't wired yet, so a
/// themed initial keeps profiles readable.
HTMLSpanElement socialAvatar(Map<String, dynamic> user,
    {String cls = 'social-avatar'}) {
  final name = socialUserName(user);
  final el = document.createElement('span') as HTMLSpanElement
    ..className = cls
    ..textContent = name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
  return el;
}

/// Server timestamps are 'YYYY-MM-DD HH:MM:SS' UTC → epoch seconds.
int socialParseTs(String raw) {
  final dt = DateTime.tryParse(raw.replaceFirst(' ', 'T') + 'Z');
  return (dt?.millisecondsSinceEpoch ?? 0) ~/ 1000;
}

/// "2h" / "3d" / date — same convention as the village journal.
String socialWhen(int ts, [int? nowSec]) {
  final now = nowSec ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final d = now - ts;
  if (d < 60) return 'now';
  if (d < 3600) return '${d ~/ 60}m';
  if (d < 86400) return '${d ~/ 3600}h';
  if (d < 86400 * 14) return '${d ~/ 86400}d';
  final dt = DateTime.fromMillisecondsSinceEpoch(ts * 1000);
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[dt.month - 1]} ${dt.day}';
}

/// Follow-state button for a user card. [status] is the API's
/// follow_status (`friends`/`requested`/`incoming`/null); [onChanged]
/// fires after a successful mutation with the new status.
HTMLButtonElement socialFollowButton(
  SocialService service,
  int userId,
  String? status, {
  void Function(String? status)? onChanged,
}) {
  final btn = document.createElement('button') as HTMLButtonElement
    ..type = 'button'
    ..className = 'social-btn social-follow-btn';
  void paint(String? s) {
    switch (s) {
      case 'friends':
        btn.textContent = 'Friends ✓';
        btn.classList.add('social-btn-active');
      case 'requested':
        btn.textContent = 'Requested';
        btn.disabled = true;
      case 'incoming':
        btn.textContent = 'Accept';
        btn.classList.add('social-btn-primary');
      default:
        btn.textContent = 'Add friend';
        btn.disabled = false;
        btn.classList.remove('social-btn-active');
        btn.classList.remove('social-btn-primary');
    }
  }

  paint(status);
  btn.addEventListener('click', (web.MouseEvent _) {
    unawaited(() async {
      btn.disabled = true;
      String? next;
      if (status == 'incoming') {
        next = await service.acceptFollow(userId) ? 'friends' : status;
      } else if (status == 'friends' || status == 'requested') {
        next = await service.unfollow(userId) ? null : status;
      } else {
        next = await service.follow(userId);
      }
      status = next;
      paint(next);
      onChanged?.call(next);
    }());
  }.toJS);
  return btn;
}

/// Compact user chip: avatar + name (+ optional meta text).
HTMLAnchorElement socialUserChip(Map<String, dynamic> user,
    {String? meta}) {
  final a = document.createElement('a') as HTMLAnchorElement
    ..className = 'social-user-chip'
    ..href = '/social/profile?id=${user['id']}';
  a.appendChild(socialAvatar(user));
  final text = document.createElement('span') as HTMLSpanElement
    ..className = 'social-user-chip-text';
  text.append(document.createElement('span') as HTMLSpanElement
    ..className = 'social-user-chip-name'
    ..textContent = socialUserName(user));
  if (meta != null && meta.isNotEmpty) {
    text.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-user-chip-meta'
      ..textContent = meta);
  }
  a.appendChild(text);
  return a;
}
