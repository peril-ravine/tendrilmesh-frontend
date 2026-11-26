library trellis_shared.presentation.sections.social_chat;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;
import 'package:web/web.dart';

import '../../application/services/realtime_service.dart';
import '../../application/services/service_locator.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../node/models.dart' show kQuickReactions;
import '../../widgets/social/social_service.dart';
import '../../widgets/social/social_widgets.dart';
import 'client_portal_common.dart';
import '../../widgets/widget_lifecycle.dart';

/// /social/chat — user chat over the node's conversation API.
/// Friends list powers the new-chat picker; threads poll every 15s
/// (realtime channel for conversations is a later upgrade).
Element renderSocialChatSection(
    Section section, DesignTokens? designTokens) {
  return _SocialChat(section).mount();
}

class _SocialChat {
  _SocialChat(this.section);

  final Section section;
  late final ApiClient _client;
  late final SocialService _service;
  Timer? _timer;
  StreamSubscription<Map<String, dynamic>>? _liveSub;

  late final HTMLDivElement _wrap;
  late final HTMLDivElement _list;
  late final HTMLDivElement _thread;
  late final HTMLParagraphElement _note;
  int? _openId;
  int _myId = 0;

  Element mount() {
    final client = nodeApiClient();
    if (client == null) return document.createElement('div');
    _client = client;
    _service = SocialService(_client);

    _wrap = document.createElement('div') as HTMLDivElement
      ..className = 'social-chat trellis-widget-content';
    _wrap.appendChild(document.createElement('h2') as HTMLHeadingElement
      ..className = 'social-title'
      ..textContent = 'Messages');
    _note = document.createElement('p') as HTMLParagraphElement
      ..className = 'social-note';
    final layout = document.createElement('div') as HTMLDivElement
      ..className = 'social-chat-layout';
    _list = document.createElement('div') as HTMLDivElement
      ..className = 'social-chat-list';
    _thread = document.createElement('div') as HTMLDivElement
      ..className = 'social-chat-thread';
    layout.appendChild(_list);
    layout.appendChild(_thread);
    _wrap.appendChild(_note);
    _wrap.appendChild(_notificationsPanel());
    _wrap.appendChild(layout);

    unawaited(_boot());
    _connectLive();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!web.document.hidden) unawaited(_refresh());
    });
    onWidgetRemoved(_wrap, () {
      _timer?.cancel();
      unawaited(_liveSub?.cancel() ?? Future.value());
    });
    return _wrap;
  }

  /// Live pings from the node's social channel — messages and
  /// notifications trigger a refresh; polling remains as fallback.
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

  // ------------------------------------------------------------------
  // Notifications
  // ------------------------------------------------------------------

  HTMLDetailsElement _notificationsPanel() {
    final det = document.createElement('details') as HTMLDetailsElement
      ..className = 'social-create social-notifications';
    final summary = document.createElement('summary') as HTMLElement
      ..textContent = 'Notifications';
    det.appendChild(summary);
    final badge = document.createElement('span') as HTMLSpanElement
      ..className = 'social-conv-unread social-notif-badge';
    summary.appendChild(badge);
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'social-friend-picker';
    det.appendChild(box);
    det.addEventListener('toggle', (web.Event _) {
      if (det.open) unawaited(_renderNotifications(box, badge));
    }.toJS);
    unawaited(_renderNotifications(box, badge));
    return det;
  }

  Future<void> _renderNotifications(
      HTMLDivElement box, HTMLSpanElement badge) async {
    final res = await _service.notifications();
    if (!box.isConnected) return;
    final unread = (res?['unread'] as num?)?.toInt() ?? 0;
    badge.textContent = unread > 0 ? '$unread' : '';
    badge.style.display = unread > 0 ? '' : 'none';
    box.textContent = '';
    final items = (res?['data'] as List? ?? const [])
        .whereType<Map>()
        .map((n) => n.cast<String, dynamic>())
        .take(20)
        .toList();
    if (items.isEmpty) {
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'Nothing yet.');
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    for (final n in items) {
      box.appendChild(_notificationRow(n, now));
    }
    final clearBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn social-btn-small'
      ..type = 'button'
      ..textContent = 'Mark all read';
    clearBtn.addEventListener('click', (web.MouseEvent _) {
      unawaited(() async {
        clearBtn.disabled = true;
        if (await _service.markAllNotificationsRead()) {
          unawaited(_renderNotifications(box, badge));
        }
        clearBtn.disabled = false;
      }());
    }.toJS);
    box.appendChild(clearBtn);
  }

  HTMLDivElement _notificationRow(Map<String, dynamic> n, int now) {
    final row = document.createElement('div') as HTMLDivElement
      ..className = 'social-result social-notification';
    if (n['read_at'] == null) row.classList.add('social-notification-unread');
    final data = (n['data'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};
    final type = '${n['type'] ?? ''}';
    final text = switch (type) {
      'message.new' =>
        '${data['sender_name'] ?? 'Someone'}: ${data['preview'] ?? 'sent you a message'}',
      'market.inquiry' =>
        '${data['from_name'] ?? 'Someone'} inquired about "${data['title'] ?? 'a listing'}"',
      'guild.invite' =>
        'Invited to the ${data['guild_name'] ?? 'guild'} guild',
      _ => type.replaceAll('.', ' '),
    };
    row.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-conv-title'
      ..textContent = text);
    row.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-post-when'
      ..textContent = socialWhen(
          socialParseTs('${n['created_at'] ?? ''}'), now));
    final nid = (n['id'] as num?)?.toInt();
    // Guild invites deep-link into the community's guilds tab;
    // market inquiries offer a chat handoff with the buyer.
    final village = data['village'] as String?;
    if (type == 'guild.invite' && village != null && village.isNotEmpty) {
      row.classList.add('social-notification-link');
      row.addEventListener('click', (web.MouseEvent _) {
        window.location.href =
            '/social/community?slug=${Uri.encodeQueryComponent(village)}';
      }.toJS);
    } else if (type == 'market.inquiry') {
      final buyerId = (data['from_user_id'] as num?)?.toInt();
      if (buyerId != null && buyerId > 0) {
        row.classList.add('social-notification-link');
        row.title = 'Open a chat with the buyer';
        row.addEventListener('click', (web.MouseEvent _) {
          unawaited(() async {
            final conv = await _service.startConversation(buyerId);
            final cid = (conv?['id'] as num?)?.toInt();
            if (cid != null) {
              window.location.href = '/social/chat?c=$cid';
            }
          }());
        }.toJS);
      }
    }
    if (nid != null && n['read_at'] == null) {
      row.addEventListener('click', (web.MouseEvent _) {
        unawaited(() async {
          await _service.markNotificationRead(nid);
          final det = row.closest('details') as HTMLDetailsElement?;
          final badge =
              det?.querySelector('.social-notif-badge') as HTMLSpanElement?;
          final box = det?.querySelector('.social-friend-picker')
              as HTMLDivElement?;
          if (box != null && badge != null) {
            unawaited(_renderNotifications(box, badge));
          }
        }());
      }.toJS);
    }
    return row;
  }

  Future<void> _boot() async {
    try {
      final me = await _service.me();
      _myId = (me['user']?['id'] as num?)?.toInt() ?? 0;
    } catch (_) {
      _note.textContent = 'Sign in to use messages. ';
      _note.style.display = '';
      _note.appendChild(portalSignInButton(cls: 'social-btn'));
      return;
    }
    await _refreshList();
    // Deep link — /social/chat?c=<id> opens a conversation directly
    // (profile "Message" button lands here).
    final cid = int.tryParse(Uri.base.queryParameters['c'] ?? '');
    if (cid != null) {
      _openId = cid;
      await _openThread(cid);
      unawaited(_refreshList(silent: true));
    }
  }

  Future<void> _refresh() async {
    if (!_wrap.isConnected) return;
    await _refreshList(silent: true);
    if (_openId != null) await _openThread(_openId!, silent: true);
  }

  // ------------------------------------------------------------------
  // Conversation list + new chat — diffed by conversation id: rows are
  // created once, re-created only when their visible signature changes,
  // and reordered by appendChild moves. The "new message"/"new group"
  // panels are persistent elements so an open panel survives refreshes.
  // ------------------------------------------------------------------

  final Map<int, Element> _convRows = {};
  final Map<int, String> _convSig = {};
  HTMLDetailsElement? _chatPanel;
  HTMLDetailsElement? _groupPanel;

  Future<void> _refreshList({bool silent = false}) async {
    final convs = await _service.conversations();
    if (!_wrap.isConnected) return;
    if (!silent && convs.isEmpty) {
      _note.textContent = 'No conversations yet — start one with a friend.';
      _note.style.display = '';
    } else if (!silent) {
      _note.style.display = 'none';
    }

    final wanted = <int>{};
    final ordered = <int>[];
    for (final c in convs) {
      final id = (c['id'] as num?)?.toInt() ?? 0;
      if (id == 0) continue;
      wanted.add(id);
      ordered.add(id);
      final sig =
          '${_convTitle(c)}|${c['last_message'] ?? ''}|${c['unread_count'] ?? 0}|${id == _openId}';
      if (_convSig[id] == sig) continue;
      final row = _convRow(c);
      _convRows[id] = row;
      _convSig[id] = sig;
      _list.appendChild(row);
    }
    final stale = _convRows.keys
        .where((id) => !wanted.contains(id))
        .toList();
    for (final id in stale) {
      _convRows.remove(id)?.remove();
      _convSig.remove(id);
    }
    for (final id in ordered) {
      final row = _convRows[id];
      if (row != null) _list.appendChild(row);
    }
    // Panels are created once and kept — rebuilding them on every
    // refresh used to collapse an open "New message" panel and drop
    // the user's half-typed group selections.
    _chatPanel ??= _newChatPanel();
    _groupPanel ??= _newGroupPanel();
    _list.appendChild(_chatPanel!);
    _list.appendChild(_groupPanel!);
  }

  String _convTitle(Map<String, dynamic> c) {
    final subject = (c['subject'] as String?) ?? '';
    if (subject.isNotEmpty) return subject;
    if (c['type'] == 'direct') {
      final peer = (c['peer_name'] as String?) ?? '';
      if (peer.isNotEmpty) return peer;
      return 'Direct message';
    }
    if (c['type'] == 'group') {
      final n = (c['participant_count'] as num?)?.toInt() ?? 0;
      return n > 0 ? 'Group chat ($n)' : 'Group chat';
    }
    return switch (c['type']) {
      'support' => 'Support',
      _ => 'Conversation',
    };
  }

  HTMLButtonElement _convRow(Map<String, dynamic> c) {
    final id = (c['id'] as num?)?.toInt() ?? 0;
    final unread = (c['unread_count'] as num?)?.toInt() ?? 0;
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-conv'
      ..type = 'button';
    if (id == _openId) btn.classList.add('social-conv-active');
    btn.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-conv-title'
      ..textContent = _convTitle(c));
    final preview = (c['last_message'] as String?) ?? '';
    if (preview.isNotEmpty) {
      btn.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-conv-preview'
        ..textContent = preview);
    }
    if (unread > 0) {
      btn.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-conv-unread'
        ..textContent = '$unread');
    }
    btn.addEventListener('click', (web.MouseEvent _) {
      unawaited(() async {
        _openId = id;
        await _openThread(id);
        unawaited(_refreshList(silent: true));
      }());
    }.toJS);
    return btn;
  }

  HTMLDetailsElement _newChatPanel() {
    final det = document.createElement('details') as HTMLDetailsElement
      ..className = 'social-create social-new-chat';
    det.append(document.createElement('summary') as HTMLElement
      ..textContent = 'New message');
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'social-friend-picker';
    det.appendChild(box);
    unawaited(() async {
      final friends = await _service.friends();
      if (!det.isConnected) return;
      box.textContent = '';
      if (friends.isEmpty) {
        box.append(document.createElement('p') as HTMLParagraphElement
          ..className = 'social-note'
          ..textContent = 'Add friends first — the directory is on /social.');
        return;
      }
      for (final f in friends) {
        box.appendChild(_friendRow(f));
      }
    }());
    return det;
  }

  HTMLDetailsElement _newGroupPanel() {
    final det = document.createElement('details') as HTMLDetailsElement
      ..className = 'social-create social-new-chat';
    det.append(document.createElement('summary') as HTMLElement
      ..textContent = 'New group');
    final subject = document.createElement('input') as HTMLInputElement
      ..className = 'social-input'
      ..type = 'text'
      ..maxLength = 120
      ..placeholder = 'Group name…';
    det.appendChild(subject);
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'social-friend-picker';
    det.appendChild(box);
    final createBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn social-btn-primary'
      ..type = 'button'
      ..textContent = 'Create group';
    det.appendChild(createBtn);
    final checks = <int, HTMLInputElement>{};
    unawaited(() async {
      final friends = await _service.friends();
      if (!det.isConnected) return;
      box.textContent = '';
      if (friends.isEmpty) {
        box.append(document.createElement('p') as HTMLParagraphElement
          ..className = 'social-note'
          ..textContent = 'Add friends first — the directory is on /social.');
        return;
      }
      for (final f in friends) {
        final id = (f['id'] as num?)?.toInt() ?? 0;
        if (id == 0 || id == _myId) continue;
        final label = document.createElement('label') as HTMLLabelElement
          ..className = 'social-group-member';
        final cb = document.createElement('input') as HTMLInputElement
          ..type = 'checkbox';
        checks[id] = cb;
        label.appendChild(cb);
        label.appendChild(socialAvatar(f));
        label.append(document.createElement('span') as HTMLSpanElement
          ..className = 'social-conv-title'
          ..textContent = socialUserName(f));
        box.appendChild(label);
      }
    }());
    createBtn.addEventListener('click', (web.MouseEvent _) {
      unawaited(() async {
        final ids = checks.entries
            .where((e) => e.value.checked)
            .map((e) => e.key)
            .toList();
        if (ids.isEmpty) return;
        createBtn.disabled = true;
        final name = subject.value.trim();
        final conv = await _service.createGroup(
            name.isEmpty ? 'Group chat' : name, ids);
        createBtn.disabled = false;
        if (conv != null) {
          det.removeAttribute('open');
          final cid = (conv['id'] as num?)?.toInt();
          if (cid != null) {
            _openId = cid;
            await _openThread(cid);
            unawaited(_refreshList(silent: true));
          }
        }
      }());
    }.toJS);
    return det;
  }

  HTMLButtonElement _friendRow(Map<String, dynamic> user) {
    final id = (user['id'] as num?)?.toInt() ?? 0;
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-conv social-friend-row'
      ..type = 'button';
    btn.appendChild(socialAvatar(user));
    btn.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-conv-title'
      ..textContent = socialUserName(user));
    btn.addEventListener('click', (web.MouseEvent _) {
      unawaited(() async {
        btn.disabled = true;
        final conv = await _service.startConversation(id);
        btn.disabled = false;
        if (conv != null) {
          final cid = (conv['id'] as num?)?.toInt();
          if (cid != null) {
            _openId = cid;
            await _openThread(cid);
            unawaited(_refreshList(silent: true));
          }
        }
      }());
    }.toJS);
    return btn;
  }

  // ------------------------------------------------------------------
  // Thread — the shell (title, scroller, composer) is built once per
  // conversation; message syncs append new bubbles and drop vanished
  // ones. The composer is persistent, so an incoming message never
  // wipes a half-typed draft.
  // ------------------------------------------------------------------

  int? _threadConvId;
  HTMLDivElement? _scroller;
  final Map<String, Element> _msgRows = {};
  final Map<String, String> _msgSig = {};

  Future<void> _openThread(int id, {bool silent = false}) async {
    final conv = await _service.conversation(id);
    if (!_wrap.isConnected) return;
    if (conv == null) {
      _thread.textContent = '';
      _msgRows.clear();
      _msgSig.clear();
      _scroller = null;
      _threadConvId = null;
      _thread.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'Conversation unavailable.');
      return;
    }
    unawaited(_service.markConversationRead(id));

    if (_threadConvId != id ||
        _scroller == null ||
        !_scroller!.isConnected) {
      _rebuildThreadShell(conv, id);
    }
    _syncMessages(conv);
  }

  void _rebuildThreadShell(Map<String, dynamic> conv, int id) {
    _thread.textContent = '';
    _msgRows.clear();
    _msgSig.clear();
    _threadConvId = id;

    // Direct threads title by the other participant.
    var titleText = _convTitle(conv);
    if (conv['type'] == 'direct') {
      for (final p in (conv['participants'] as List? ?? const [])
          .whereType<Map>()) {
        if ((p['user_id'] as num?)?.toInt() != _myId) {
          titleText = '${p['name'] ?? 'Chat'}';
          break;
        }
      }
    }
    _thread.appendChild(document.createElement('div') as HTMLDivElement
      ..className = 'social-thread-title'
      ..textContent = titleText);

    _scroller = document.createElement('div') as HTMLDivElement
      ..className = 'social-thread-messages';
    _thread.appendChild(_scroller!);
    _thread.appendChild(_msgComposer(id));
  }

  /// Append bubbles for messages not yet rendered, remove any that
  /// vanished, and refresh relative timestamps in place. Scrolls to the
  /// newest message only when the user was already near the bottom.
  void _syncMessages(Map<String, dynamic> conv) {
    final scroller = _scroller;
    if (scroller == null) return;
    final msgs = (conv['messages'] as List? ?? const [])
        .whereType<Map>()
        .map((m) => m.cast<String, dynamic>())
        .toList();
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final wasNearBottom = scroller.scrollHeight -
            scroller.scrollTop -
            scroller.clientHeight <
        120;

    final seen = <String>{};
    var appended = false;
    for (final m in msgs) {
      final key = m['id']?.toString() ??
          '${m['created_at']}|${m['body']}';
      seen.add(key);
      // Reactions change without the message changing — fold them into
      // the row signature so a reaction rebuilds just that bubble.
      final sig =
          '${m['created_at']}|${jsonEncode(m['reactions'] ?? const [])}';
      final existing = _msgRows[key];
      if (existing != null && _msgSig[key] == sig) {
        final when = existing.querySelector('.social-msg-when');
        if (when != null) {
          when.textContent = socialWhen(
              socialParseTs('${m['created_at'] ?? ''}'), now);
        }
        continue;
      }
      existing?.remove();
      final bubble = _msgBubble(m, now);
      _msgRows[key] = bubble;
      _msgSig[key] = sig;
      scroller.appendChild(bubble);
      appended = true;
    }
    final stale = _msgRows.keys
        .where((k) => !seen.contains(k))
        .toList();
    for (final k in stale) {
      _msgRows.remove(k)?.remove();
      _msgSig.remove(k);
    }
    if (appended && (wasNearBottom || _msgRows.length == msgs.length)) {
      scroller.scrollTop = scroller.scrollHeight.toDouble();
    }
  }

  HTMLDivElement _msgBubble(Map<String, dynamic> m, int now) {
    final mine = (m['sender_id'] as num?)?.toInt() == _myId;
    final row = document.createElement('div') as HTMLDivElement
      ..className = mine ? 'social-msg social-msg-mine' : 'social-msg';
    row.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-msg-sender'
      ..textContent = mine
          ? 'You'
          : '${m['sender_name'] ?? 'Someone'}');
    row.append(document.createElement('p') as HTMLParagraphElement
      ..className = 'social-msg-body'
      ..textContent = '${m['body'] ?? ''}');

    // Reaction chips — one pill per emoji with count; highlighted
    // when the viewer is among the reactors.
    final reactions = (m['reactions'] as List? ?? const [])
        .whereType<Map>()
        .map((r) => r.cast<String, dynamic>())
        .toList();
    if (reactions.isNotEmpty) {
      final chips = document.createElement('div') as HTMLDivElement
        ..className = 'social-msg-reactions';
      for (final r in reactions) {
        final chip = document.createElement('button') as HTMLButtonElement
          ..className = 'social-reaction'
          ..type = 'button';
        if (r['reacted_by_me'] == true) {
          chip.classList.add('social-reaction-mine');
        }
        final count = (r['count'] as num?)?.toInt() ?? 0;
        chip.textContent =
            '${r['emoji']}${count > 1 ? ' $count' : ''}';
        final mid = (m['id'] as num?)?.toInt();
        final cid = _threadConvId;
        final emoji = '${r['emoji'] ?? ''}';
        chip.title = 'Toggle reaction';
        chip.addEventListener('click', (web.MouseEvent e) {
          e.stopPropagation();
          if (mid == null || cid == null || emoji.isEmpty) return;
          unawaited(() async {
            await _service.reactMessage(cid, mid, emoji);
            unawaited(_openThread(cid, silent: true));
          }());
        }.toJS);
        chips.appendChild(chip);
      }
      row.appendChild(chips);
    }

    final foot = document.createElement('div') as HTMLDivElement
      ..className = 'social-msg-foot';
    foot.append(document.createElement('span') as HTMLSpanElement
      ..className = 'social-msg-when'
      ..textContent =
          socialWhen(socialParseTs('${m['created_at'] ?? ''}'), now));
    final mid = (m['id'] as num?)?.toInt();
    if (mid != null) {
      foot.appendChild(_reactButton(m, mid));
    }
    row.appendChild(foot);
    return row;
  }

  /// Small ☺ toggle that opens the quick-react emoji bar under the
  /// message. Clicking an emoji posts the toggle and refreshes.
  HTMLButtonElement _reactButton(Map<String, dynamic> m, int messageId) {
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-msg-react'
      ..type = 'button'
      ..textContent = '☺'
      ..title = 'React';
    btn.addEventListener('click', (web.MouseEvent e) {
      e.stopPropagation();
      final cid = _threadConvId;
      if (cid == null) return;
      final row = btn.closest('.social-msg') as HTMLDivElement?;
      if (row == null) return;
      final existing = row.querySelector('.social-react-bar');
      if (existing != null) {
        existing.remove();
        return;
      }
      final bar = document.createElement('div') as HTMLDivElement
        ..className = 'social-react-bar';
      for (final emoji in kQuickReactions) {
        final opt = document.createElement('button') as HTMLButtonElement
          ..className = 'social-react-option'
          ..type = 'button'
          ..textContent = emoji;
        opt.addEventListener('click', (web.MouseEvent ev) {
          ev.stopPropagation();
          bar.remove();
          unawaited(() async {
            await _service.reactMessage(cid, messageId, emoji);
            unawaited(_openThread(cid, silent: true));
          }());
        }.toJS);
        bar.appendChild(opt);
      }
      row.appendChild(bar);
    }.toJS);
    return btn;
  }

  HTMLDivElement _msgComposer(int conversationId) {
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'social-composer social-msg-composer';
    final input = document.createElement('input') as HTMLInputElement
      ..className = 'social-input'
      ..type = 'text'
      ..maxLength = 10000
      ..placeholder = 'Write a message…';
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'social-btn social-btn-primary'
      ..type = 'button'
      ..textContent = 'Send';
    void send() {
      unawaited(() async {
        final body = input.value.trim();
        if (body.isEmpty) return;
        btn.disabled = true;
        final msg = await _service.sendMessage(conversationId, body);
        btn.disabled = false;
        if (msg != null) {
          input.value = '';
          unawaited(_openThread(conversationId, silent: true));
        }
      }());
    }

    btn.addEventListener('click', (web.MouseEvent _) {
      send();
    }.toJS);
    input.addEventListener('keydown', (web.KeyboardEvent e) {
      if (e.key == 'Enter') send();
    }.toJS);
    box.appendChild(input);
    box.appendChild(btn);
    return box;
  }
}
