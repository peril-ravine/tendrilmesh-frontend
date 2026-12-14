library tendrilmesh_shared.presentation.sections.member_sessions;

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import 'member_section_common.dart';

/// Sessions + devices: the member's active tokens, current one
/// flagged, others revocable. Backed by the member sessions API
/// (GET/DELETE /api/domicile/sessions).
Element renderMemberSessionsSection(
    Section section, DesignTokens? designTokens) {
  final card = memberCard('Sessions', id: 'member-sessions');
  final body = card.querySelector('.tendrilmesh-member-card-body') as HTMLElement;

  final list = document.createElement('div') as HTMLElement;
  list.className = 'tendrilmesh-member-list';
  body.appendChild(list);

  final note = document.createElement('p') as HTMLElement;
  note.className = 'tendrilmesh-member-empty';
  note.textContent = 'Loading sessions…';
  body.appendChild(note);

  final rows = MemberRowList(list, _buildRow);

  final svc = domicileService();
  body.appendChild(bindAnchor('sessions'));
  svc.bind.registerMapHandler('sessions', (p) {
    final items = (p['sessions'] as List?) ?? const [];
    rows.sync(items,
        keyOf: (s) => '${s['id'] ?? ''}',
        sigOf: (s) =>
            '${s['last_used_at'] ?? ''}|${s['current'] ?? false}',
        update: (el, s) {
          final value = el.querySelector('.tendrilmesh-member-row-value');
          if (value != null) writeText(value, _label(s));
          el.classList.toggle('is-current', s['current'] == true);
        });

    note.textContent =
        rows.length == 0 ? 'No active sessions.' : '';
  });

  return card;
}

HTMLElement _buildRow(Map<String, dynamic> s) {
  final el = document.createElement('div') as HTMLElement;
  el.className = 'tendrilmesh-member-row-item';
  if (s['current'] == true) el.classList.add('is-current');
  final value = document.createElement('span') as HTMLElement;
  value.className = 'tendrilmesh-member-row-value';
  value.textContent = _label(s);
  el.appendChild(value);

  if (s['current'] != true) {
    final revoke = document.createElement('button') as HTMLButtonElement;
    revoke.type = 'button';
    revoke.className = 'tendrilmesh-member-row-action tendrilmesh-member-row-action--danger';
    revoke.textContent = 'Revoke';
    final id = (s['id'] ?? 0).toString();
    revoke.onClick.listen((_) async {
      revoke.disabled = true;
      try {
        final api = domicileService().client;
        if (api == null) return;
        await api.delete('/domicile/sessions/$id');
        await domicileService().refreshKey('sessions');
      } catch (_) {
        revoke.disabled = false;
      }
    });
    el.appendChild(revoke);
  }
  return el;
}

String _label(Map<String, dynamic> s) {
  final kind = (s['kind'] ?? 'session').toString();
  final used = relativeTime(s['last_used_at'] as String?);
  final current = s['current'] == true ? ' · this device' : '';
  final at = used.isEmpty ? 'never used' : 'active $used';
  return '$kind $at$current';
}
