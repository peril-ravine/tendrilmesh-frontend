library tendrilmesh_shared.presentation.sections.member_village;

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import 'member_section_common.dart';

/// Village standing: the member's village membership, role, and
/// petition state. Backed by the `village_standing` bind key
/// (payload mirrors /api/village/me).
Element renderMemberVillageSection(
    Section section, DesignTokens? designTokens) {
  final card = memberCard('Village', id: 'member-village');
  final body = card.querySelector('.tendrilmesh-member-card-body') as HTMLElement;

  final note = document.createElement('p') as HTMLElement;
  note.className = 'tendrilmesh-member-empty';
  note.textContent = 'Loading…';
  body.appendChild(note);

  HTMLElement? detail;

  final svc = domicileService();
  body.appendChild(bindAnchor('village_standing'));
  svc.bind.registerMapHandler('village_standing', (p) {
    detail?.remove();
    detail = null;

    final village = (p['village'] ?? '').toString();
    final member = p['member'];
    final roleRank = p['role_rank'];
    final petition = p['petition'];

    final d = document.createElement('div') as HTMLElement;
    d.className = 'tendrilmesh-member-village-detail';
    detail = d;

    if (member is Map) {
      final role = (member['role'] ?? 'member').toString();
      final name = (member['name'] ?? member['email'] ?? '').toString();
      final line = document.createElement('p') as HTMLElement;
      line.className = 'tendrilmesh-member-empty';
      line.textContent = name.isEmpty
          ? 'Role: $role'
          : '$name — $role${roleRank is num ? ' (rank $roleRank)' : ''}';
      d.appendChild(line);
    } else if (petition is Map) {
      final status = (petition['status'] ?? 'pending').toString();
      final line = document.createElement('p') as HTMLElement;
      line.className = 'tendrilmesh-member-empty';
      line.textContent =
          'Join petition $status — awaiting village approval.';
      d.appendChild(line);
    } else {
      final line = document.createElement('p') as HTMLElement;
      line.className = 'tendrilmesh-member-empty';
      line.textContent = 'Not a member of this village yet.';
      d.appendChild(line);
    }

    if (village.isNotEmpty) {
      final link = document.createElement('a') as HTMLAnchorElement;
      link.className = 'tendrilmesh-member-row-link';
      link.href = '/village';
      link.textContent = 'Open the village →';
      d.appendChild(link);
    }

    body.insertBefore(d, note);
    note.textContent = '';
  });

  return card;
}
