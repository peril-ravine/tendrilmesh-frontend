library tendrilmesh_shared.presentation.sections.member_notifications;

import 'dart:js_interop';

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import 'member_section_common.dart';

/// Notifications: unread-first list with mark-read / read-all.
/// Rows sync append-only through the bind channel.
Element renderMemberNotificationsSection(
    Section section, DesignTokens? designTokens) {
  final card = memberCard('Notifications', id: 'member-notifications');
  final body = card.querySelector('.tendrilmesh-member-card-body') as HTMLElement;

  final list = document.createElement('div') as HTMLElement;
  list.className = 'tendrilmesh-member-list';
  body.appendChild(list);

  final empty = document.createElement('p') as HTMLElement;
  empty.className = 'tendrilmesh-member-empty';
  empty.textContent = 'No notifications yet.';
  empty.hidden = true.toJS;
  body.appendChild(empty);

  final readAll = document.createElement('button') as HTMLButtonElement;
  readAll.type = 'button';
  readAll.className = 'tendrilmesh-btn tendrilmesh-btn--ghost';
  readAll.textContent = 'Mark all read';
  readAll.hidden = true.toJS;
  body.appendChild(readAll);

  final rows = MemberRowList(list, _buildRow);

  final svc = domicileService();
  body.appendChild(bindAnchor('notifications'));
  svc.bind.registerMapHandler('notifications', (p) {
    final items = (p['data'] as List?) ?? const [];
    rows.sync(items,
        keyOf: (n) => '${n['id'] ?? ''}',
        sigOf: (n) =>
            '${n['read_at'] ?? ''}|${n['title'] ?? n['body'] ?? ''}',
        update: (el, n) {
          final value =
              el.querySelector('.tendrilmesh-member-row-value');
          if (value != null) {
            writeText(value, _label(n));
          }
          el.classList.toggle('is-unread', n['read_at'] == null);
        });

    empty.hidden = (rows.length > 0).toJS;
    readAll.hidden = (rows.length == 0 || (p['unread'] ?? 0) == 0).toJS;
  });

  readAll.onClick.listen((_) async {
    try {
      final api = svc.client;
      if (api == null) return;
      await api.postJson('/notifications/read-all', body: const {});
      await svc.refreshKey('notifications');
    } catch (_) {
      // Leave the list as-is; the next poll retries implicitly.
    }
  });

  return card;
}

HTMLElement _buildRow(Map<String, dynamic> n) {
  final el = document.createElement('div') as HTMLElement;
  el.className = 'tendrilmesh-member-row-item is-unread';
  final value = document.createElement('span') as HTMLElement;
  value.className = 'tendrilmesh-member-row-value';
  value.textContent = _label(n);
  el.appendChild(value);
  final id = '${n['id'] ?? ''}';
  if (n['read_at'] == null && id.isNotEmpty) {
    final mark = document.createElement('button') as HTMLButtonElement;
    mark.type = 'button';
    mark.className = 'tendrilmesh-member-row-action';
    mark.textContent = 'Mark read';
    final api = domicileService().client;
    mark.onClick.listen((_) async {
      try {
        if (api == null) return;
        await api.postJson('/notifications/$id/read', body: const {});
        await domicileService().refreshKey('notifications');
      } catch (_) {}
    });
    el.appendChild(mark);
  }
  return el;
}

String _label(Map<String, dynamic> n) {
  final title = (n['title'] ?? n['body'] ?? 'Notification').toString();
  final at = relativeTime(n['created_at'] as String?);
  return at.isEmpty ? title : '$title · $at';
}
