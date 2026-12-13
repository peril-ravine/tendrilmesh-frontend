library trellis_shared.presentation.sections.member_home;

import 'package:web/web.dart';

import '../../application/services/domicile_service.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import 'client_portal_common.dart';
import 'member_section_common.dart';

/// The member-space landing: greeting + one quick-stat chip per
/// surface the node carries (notifications, messages, appointments,
/// orders, village standing). All values flow through the bind
/// channel (map handlers, diff-gated writes).
Element renderMemberHomeSection(Section section, DesignTokens? designTokens) {
  final card = memberCard('Welcome', id: 'member-home');
  final body = card.querySelector('.trellis-member-card-body') as HTMLElement;

  final hello = document.createElement('p') as HTMLElement;
  hello.className = 'trellis-member-hello';
  body.appendChild(hello);
  writeText(hello, '…');

  final grid = document.createElement('div') as HTMLElement;
  grid.className = 'trellis-member-chips';
  body.appendChild(grid);

  // A chip per surface; each pairs a hidden bind anchor with a
  // guarded textContent update on its value cell.
  HTMLElement chip(String key, String label) {
    final el = document.createElement('div') as HTMLElement;
    el.className = 'trellis-member-chip';
    final v = document.createElement('span') as HTMLElement;
    v.className = 'trellis-member-chip-value';
    v.textContent = '…';
    final l = document.createElement('span') as HTMLElement;
    l.className = 'trellis-member-chip-label';
    l.textContent = label;
    el..appendChild(v)..appendChild(l);
    grid.appendChild(el);
    el.appendChild(bindAnchor(key));
    return v;
  }

  final notif = chip('notifications', 'unread');
  final msgs = chip('messages', 'conversations');
  final appts = chip('appointments', 'appointments');
  final orders = chip('orders', 'orders');
  final village = chip('village_standing', 'village');

  final svc = domicileService();

  void mount(String key, void Function(Map<String, dynamic>) fn) {
    svc.bind.registerMapHandler(key, fn);
  }

  mount('profile', (p) {
    writeText(hello, 'Welcome back, ${p['name'] ?? 'member'}.');
  });

  mount('notifications', (p) {
    writeText(notif, '${p['unread'] ?? 0}');
  });

  mount('messages', (p) {
    writeText(msgs, '${p['total'] ?? 0}');
  });

  mount('appointments', (p) {
    final list = (p['appointments'] as List?) ?? const [];
    final upcoming = list
        .where((a) => a is Map && (a['starts_at'] ?? '') > '')
        .where((a) => _isFuture((a as Map)['starts_at'] as String? ?? ''))
        .length;
    writeText(appts, '$upcoming');
  });

  mount('orders', (p) {
    final list = (p['orders'] as List?) ?? const [];
    writeText(orders, '${list.length}');
  });

  mount('village_standing', (p) {
    final member = p['member'] as Map?;
    final role = member?['role'] as String?;
    final rank = (p['role_rank'] ?? 0) as num;
    writeText(
        village, role ?? (rank > 0 ? 'member' : 'stranger'));
  });

  return card;
}

bool _isFuture(String iso) {
  if (iso.isEmpty) return false;
  try {
    return parseApiUtc(iso).isAfter(DateTime.now().toUtc());
  } catch (_) {
    return false;
  }
}
