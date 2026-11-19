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

/// Market listing card — shared by the community Market tab and the
/// global /social Market board. [onInquire]/[onDelete] are optional
/// async callbacks (caller owns the service call + error surfacing);
/// buttons only render when the listing flags allow and a callback
/// is provided.
HTMLDivElement socialListingCard(Map<String, dynamic> l,
    {FutureOr<void> Function(int id)? onInquire,
    FutureOr<void> Function(int id)? onDelete,
    int now = 0}) {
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
  final business = (l['business'] as String?) ?? '';
  if (business.isNotEmpty && business != 'The village') {
    head.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-listing-meta'
      ..textContent = business);
  }
  final when = l['created_at'];
  head.append(document.createElement('span') as HTMLSpanElement
    ..className = 'social-post-when'
    ..textContent = when is String ? socialWhen(socialParseTs(when), now) : '');
  card.appendChild(head);
  final author = (l['author_name'] as String?) ?? '';
  if (author.isNotEmpty) {
    card.append(document.createElement('p') as HTMLParagraphElement
      ..className = 'social-listing-meta'
      ..textContent = 'by $author');
  }
  final origin = (l['origin'] as String?) ?? '';
  if (origin.isNotEmpty) {
    card.append(document.createElement('p') as HTMLParagraphElement
      ..className = 'social-listing-meta'
      ..textContent = 'via $origin');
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
  final lid = l['id'];
  final localId = lid is int ? lid : (lid is num ? lid.toInt() : null);
  if (l['can_inquire'] == true && onInquire != null && localId != null) {
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn social-btn-small'
      ..type = 'button'
      ..textContent = 'Inquire';
    btn.addEventListener('click', (web.MouseEvent _) {
      unawaited(() async {
        final msg = window.prompt('Message to the seller:');
        if (msg == null || msg.trim().isEmpty) return;
        btn.disabled = true;
        await onInquire(localId);
      }());
    }.toJS);
    actions.appendChild(btn);
  }
  if (l['can_delete'] == true && onDelete != null && localId != null) {
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn social-btn-small social-btn-danger'
      ..type = 'button'
      ..textContent = 'Remove';
    btn.addEventListener('click', (web.MouseEvent _) {
      unawaited(() async {
        btn.disabled = true;
        await onDelete(localId);
      }());
    }.toJS);
    actions.appendChild(btn);
  }
  if (actions.hasChildNodes()) card.appendChild(actions);
  return card;
}

/// Post card shared by the feed, bulletin, community boards, and
/// profiles. Action buttons render only when the server-annotated
/// flags allow (`can_delete`/`can_report`/`can_moderate`) and the
/// matching callback is provided.
HTMLDivElement socialPostCard(Map<String, dynamic> post,
    {required int now,
    String? degreeLabel,
    String? communityLabel,
    FutureOr<void> Function(Map<String, dynamic> post)? onDelete,
    FutureOr<void> Function(Map<String, dynamic> post, String? reason)?
        onReport,
    FutureOr<void> Function(Map<String, dynamic> post)? onResolve,
    FutureOr<void> Function(Map<String, dynamic> post, String body)?
        onEdit}) {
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
  const kindLabels = {
    'help': 'Help needed',
    'give': 'Free stuff',
    'circle': 'Circle',
    'bulletin': 'Bulletin',
  };
  final kindLabel = kindLabels[kind];
  if (kindLabel != null) {
    head.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-kind-badge social-kind-$kind'
      ..textContent = kindLabel);
  }
  if (post['resolved_at'] != null) {
    head.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-kind-badge social-kind-resolved'
      ..textContent = 'Resolved');
  }
  if (degreeLabel != null) {
    head.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-degree'
      ..textContent = degreeLabel);
  }
  if (communityLabel != null) {
    head.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-degree'
      ..textContent = communityLabel);
  }
  final when = post['created_at'];
  head.append(document.createElement('span') as HTMLSpanElement
    ..className = 'social-post-when'
    ..textContent =
        when is String ? socialWhen(socialParseTs(when), now) : '');
  card.appendChild(head);
  card.append(document.createElement('p') as HTMLParagraphElement
    ..className = 'social-post-body'
    ..textContent = '${post['body'] ?? ''}');

  final actions = document.createElement('div') as HTMLDivElement
    ..className = 'social-post-actions';
  var hasActions = false;
  void addBtn(String label, String cls,
      FutureOr<void> Function() fn) {
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn social-btn-small $cls'
      ..type = 'button'
      ..textContent = label;
    btn.addEventListener('click', (web.MouseEvent _) {
      unawaited(() async {
        btn.disabled = true;
        await fn();
        btn.disabled = false;
      }());
    }.toJS);
    actions.appendChild(btn);
    hasActions = true;
  }

  if (kind == 'circle' && post['can_moderate'] == true &&
      onResolve != null) {
    final resolved = post['resolved_at'] != null;
    addBtn(resolved ? 'Reopen' : 'Resolve', 'social-btn-resolve',
        () => onResolve(post));
  }
  if (post['can_edit'] == true && onEdit != null) {
    addBtn('Edit', '', () async {
      final current = '${post['body'] ?? ''}';
      final next = window.prompt('Edit post:', current);
      if (next == null || next.trim().isEmpty || next.trim() == current) {
        return;
      }
      await onEdit(post, next.trim());
    });
  }
  if (post['can_delete'] == true && onDelete != null) {
    addBtn('Delete', 'social-btn-danger', () async {
      if (window.confirm('Delete this post?')) await onDelete(post);
    });
  }
  if (post['can_report'] == true && onReport != null) {
    addBtn('Report', '', () async {
      final reason = window.prompt('Why are you reporting this? (optional)');
      if (reason == null) return;
      await onReport(post, reason.trim().isEmpty ? null : reason.trim());
    });
  }
  if (hasActions) card.appendChild(actions);
  return card;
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

/// Reverb channel carrying social mutations (`social.updated`) and
/// message pings (`message.new`). The node broadcasts on the site
/// *domain* (`social-updates.thevillage.com`), which differs from the
/// request host when browsed via IP/localhost — prefer the
/// `site-domain` meta SiteShell emits, then `domain`, then hostname.
String socialUpdatesChannel() {
  String meta(String name) =>
      (document.querySelector('meta[name="$name"]') as HTMLMetaElement?)
          ?.content ??
      '';
  final domain = meta('site-domain').isNotEmpty
      ? meta('site-domain')
      : (meta('domain').isNotEmpty
          ? meta('domain')
          : window.location.hostname);
  return 'social-updates.$domain';
}
