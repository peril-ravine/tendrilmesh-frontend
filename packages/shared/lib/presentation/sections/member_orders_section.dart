library tendrilmesh_shared.presentation.sections.member_orders;

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import 'member_section_common.dart';

/// Orders: the member's storefront orders. Backed by the `orders`
/// domicile bind key ({orders: [...]}).
Element renderMemberOrdersSection(
    Section section, DesignTokens? designTokens) {
  final card = memberCard('Orders', id: 'member-orders');
  final body = card.querySelector('.tendrilmesh-member-card-body') as HTMLElement;

  final list = document.createElement('div') as HTMLElement;
  list.className = 'tendrilmesh-member-list';
  body.appendChild(list);

  final note = document.createElement('p') as HTMLElement;
  note.className = 'tendrilmesh-member-empty';
  note.textContent = 'Loading orders…';
  body.appendChild(note);

  final rows = MemberRowList(list, _buildRow);

  final svc = domicileService();
  body.appendChild(bindAnchor('orders'));
  svc.bind.registerMapHandler('orders', (p) {
    final items = (p['orders'] as List?) ?? const [];
    rows.sync(items,
        keyOf: (o) => '${o['id'] ?? ''}',
        sigOf: (o) =>
            '${o['status'] ?? ''}|${o['total_cents'] ?? o['total'] ?? ''}|${o['created_at'] ?? o['created'] ?? ''}',
        update: (el, o) {
          final value = el.querySelector('.tendrilmesh-member-row-value');
          if (value != null) writeText(value, _label(o));
        });

    note.textContent =
        rows.length == 0 ? 'No orders.' : '';
  });

  return card;
}

HTMLElement _buildRow(Map<String, dynamic> o) {
  final el = document.createElement('div') as HTMLElement;
  el.className = 'tendrilmesh-member-row-item';
  final value = document.createElement('span') as HTMLElement;
  value.className = 'tendrilmesh-member-row-value';
  value.textContent = _label(o);
  el.appendChild(value);
  return el;
}

String _label(Map<String, dynamic> o) {
  final id = o['id'];
  final status = (o['status'] ?? '').toString();
  final total = o['total_cents'] ?? o['total'];
  final created = _when(o['created_at'] ?? o['created']);
  final parts = <String>[
    id != null ? 'Order #$id' : 'Order',
  ];
  if (status.isNotEmpty) parts.add(status);
  if (total is num && total > 0) {
    parts.add('\$${(total / 100).toStringAsFixed(2)}');
  }
  if (created.isNotEmpty) parts.add(created);
  return parts.join(' · ');
}

String _when(dynamic iso) {
  if (iso is! String || iso.isEmpty) return '';
  return relativeTime(iso);
}
