library tendrilmesh_shared.presentation.sections.member_messages;

import 'dart:js_interop';

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import 'member_section_common.dart';

/// Conversation summary: most recent conversations with unread
/// counts, linking into the messaging workspace (Office).
Element renderMemberMessagesSection(
    Section section, DesignTokens? designTokens) {
  final card = memberCard('Messages', id: 'member-messages');
  final body = card.querySelector('.tendrilmesh-member-card-body') as HTMLElement;

  final list = document.createElement('div') as HTMLElement;
  list.className = 'tendrilmesh-member-list';
  body.appendChild(list);

  final empty = document.createElement('p') as HTMLElement;
  empty.className = 'tendrilmesh-member-empty';
  empty.textContent = 'No conversations yet.';
  empty.hidden = true.toJS;
  body.appendChild(empty);

  final rows = MemberRowList(list, _buildRow);

  final svc = domicileService();
  body.appendChild(bindAnchor('messages'));
  svc.bind.registerMapHandler('messages', (p) {
    final items = (p['conversations'] as List?) ?? const [];
    rows.sync(items,
        keyOf: (c) => '${c['id'] ?? ''}',
        sigOf: (c) =>
            '${c['last_message_at'] ?? ''}|${c['unread_count'] ?? 0}',
        update: (el, c) {
          final value = el.querySelector('.tendrilmesh-member-row-value');
          if (value != null) writeText(value, _label(c));
          el.classList.toggle('is-unread',
              ((c['unread_count'] ?? 0) as num) > 0);
        });

    empty.hidden = (rows.length > 0).toJS;
  });

  return card;
}

HTMLElement _buildRow(Map<String, dynamic> c) {
  final el = document.createElement('div') as HTMLElement;
  el.className = 'tendrilmesh-member-row-item';
  if (((c['unread_count'] ?? 0) as num) > 0) {
    el.classList.add('is-unread');
  }
  final value = document.createElement('span') as HTMLElement;
  value.className = 'tendrilmesh-member-row-value';
  value.textContent = _label(c);
  el.appendChild(value);
  return el;
}

String _label(Map<String, dynamic> c) {
  final with_ = (c['with_name'] ?? c['title'] ?? 'Conversation').toString();
  final unread = (c['unread_count'] ?? 0) as num;
  final at = relativeTime(c['last_message_at'] as String?);
  final badge = unread > 0 ? ' · $unread unread' : '';
  return at.isEmpty ? '$with_$badge' : '$with_$at$badge';
}
