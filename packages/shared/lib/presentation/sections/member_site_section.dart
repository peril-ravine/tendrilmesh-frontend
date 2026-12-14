library tendrilmesh_shared.presentation.sections.member_site;

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import 'member_section_common.dart';

/// Site status: the member's provisioning requests, live sites, and
/// control-link state. Backed by the `site_status` bind key.
Element renderMemberSiteSection(
    Section section, DesignTokens? designTokens) {
  final card = memberCard('Your sites', id: 'member-site');
  final body = card.querySelector('.tendrilmesh-member-card-body') as HTMLElement;

  final sitesList = document.createElement('div') as HTMLElement;
  sitesList.className = 'tendrilmesh-member-list';
  body.appendChild(sitesList);

  final requestsList = document.createElement('div') as HTMLElement;
  requestsList.className = 'tendrilmesh-member-list';
  body.appendChild(requestsList);

  final note = document.createElement('p') as HTMLElement;
  note.className = 'tendrilmesh-member-empty';
  note.textContent = 'Loading…';
  body.appendChild(note);

  final sites = MemberRowList(sitesList, _siteRow);
  final requests = MemberRowList(requestsList, _requestRow);

  final svc = domicileService();
  body.appendChild(bindAnchor('site_status'));
  svc.bind.registerMapHandler('site_status', (p) {
    final provisioned = (p['provisioned'] as List?) ?? const [];
    sites.sync(provisioned,
        keyOf: (s) => '${s['domain'] ?? ''}',
        sigOf: (s) => '${s['domain'] ?? ''}',
        update: (el, s) {
          final value = el.querySelector('.tendrilmesh-member-row-value');
          if (value != null) {
            writeText(value, 'Live — ${s['domain'] ?? ''}');
          }
          final link = el.querySelector('a.tendrilmesh-member-row-link');
          if (link != null) {
            (link as HTMLAnchorElement).href =
                'https://${s['domain'] ?? ''}';
          }
        });

    final reqs = (p['requests'] as List?) ?? const [];
    requests.sync(reqs,
        keyOf: (r) => '${r['id'] ?? r['domain'] ?? ''}',
        sigOf: (r) => '${r['status'] ?? ''}|${r['domain'] ?? ''}',
        update: (el, r) {
          final value = el.querySelector('.tendrilmesh-member-row-value');
          if (value != null) writeText(value, _requestLabel(r));
        });

    final control = (p['control'] ?? '').toString();
    final parts = <String>[];
    if (sites.length == 0 && requests.length == 0) {
      parts.add('No sites yet.');
    }
    if (control == 'not_linked') {
      parts.add('Control account not linked.');
    }
    note.textContent = parts.join(' ');
  });

  return card;
}

HTMLElement _siteRow(Map<String, dynamic> s) {
  final el = document.createElement('div') as HTMLElement;
  el.className = 'tendrilmesh-member-row-item';
  final value = document.createElement('span') as HTMLElement;
  value.className = 'tendrilmesh-member-row-value';
  value.textContent = 'Live — ${s['domain'] ?? ''}';
  el.appendChild(value);
  final link = document.createElement('a') as HTMLAnchorElement;
  link.className = 'tendrilmesh-member-row-link';
  link.textContent = 'Open';
  link.href = 'https://${s['domain'] ?? ''}';
  link.target = '_blank';
  el.appendChild(link);
  return el;
}

HTMLElement _requestRow(Map<String, dynamic> r) {
  final el = document.createElement('div') as HTMLElement;
  el.className = 'tendrilmesh-member-row-item';
  final value = document.createElement('span') as HTMLElement;
  value.className = 'tendrilmesh-member-row-value';
  value.textContent = _requestLabel(r);
  el.appendChild(value);
  return el;
}

String _requestLabel(Map<String, dynamic> r) {
  final domain = (r['domain'] ?? r['name'] ?? 'request').toString();
  final status = (r['status'] ?? '').toString();
  return status.isEmpty ? domain : '$domain — $status';
}
