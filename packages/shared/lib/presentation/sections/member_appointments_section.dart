library tendrilmesh_shared.presentation.sections.member_appointments;

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import 'member_section_common.dart';

/// Appointments: the member's booking appointments plus intake
/// status. Backed by the `appointments` domicile bind key.
Element renderMemberAppointmentsSection(
    Section section, DesignTokens? designTokens) {
  final card = memberCard('Appointments', id: 'member-appointments');
  final body = card.querySelector('.tendrilmesh-member-card-body') as HTMLElement;

  final list = document.createElement('div') as HTMLElement;
  list.className = 'tendrilmesh-member-list';
  body.appendChild(list);

  final intakeNote = document.createElement('p') as HTMLElement;
  intakeNote.className = 'tendrilmesh-member-empty';
  body.appendChild(intakeNote);

  final note = document.createElement('p') as HTMLElement;
  note.className = 'tendrilmesh-member-empty';
  note.textContent = 'Loading appointments…';
  body.appendChild(note);

  final rows = MemberRowList(list, _buildRow);

  final svc = domicileService();
  body.appendChild(bindAnchor('appointments'));
  svc.bind.registerMapHandler('appointments', (p) {
    final items = (p['appointments'] as List?) ?? const [];
    rows.sync(items,
        keyOf: (a) => '${a['id'] ?? ''}',
        sigOf: (a) =>
            '${a['starts_at'] ?? ''}|${a['status'] ?? ''}|${a['intake_status'] ?? ''}',
        update: (el, a) {
          final value = el.querySelector('.tendrilmesh-member-row-value');
          if (value != null) writeText(value, _label(a));
        });

    final intake = p['intake'];
    final intakeStatus =
        intake is Map ? (intake['status'] ?? intake['intake_status']) : null;
    intakeNote.textContent = intakeStatus == 'submitted'
        ? 'Intake submitted — awaiting review.'
        : intakeStatus == 'draft'
            ? 'Intake in progress.'
            : '';

    note.textContent =
        rows.length == 0 ? 'No appointments.' : '';
  });

  return card;
}

HTMLElement _buildRow(Map<String, dynamic> a) {
  final el = document.createElement('div') as HTMLElement;
  el.className = 'tendrilmesh-member-row-item';
  final value = document.createElement('span') as HTMLElement;
  value.className = 'tendrilmesh-member-row-value';
  value.textContent = _label(a);
  el.appendChild(value);
  return el;
}

String _label(Map<String, dynamic> a) {
  final service = (a['service_name'] ?? 'Appointment').toString();
  final when = _when(a['starts_at']);
  final status = (a['status'] ?? '').toString();
  final parts = <String>[service];
  if (when.isNotEmpty) parts.add(when);
  if (status.isNotEmpty && status != 'confirmed') parts.add(status);
  final price = a['price_cents'];
  if (price is num && price > 0) {
    parts.add('\$${(price / 100).toStringAsFixed(2)}');
  }
  final intake = (a['intake_status'] ?? '').toString();
  if (intake.isNotEmpty && intake != 'done' && intake != 'complete') {
    parts.add('intake: $intake');
  }
  return parts.join(' · ');
}

String _when(dynamic iso) {
  if (iso is! String || iso.isEmpty) return '';
  final dt = DateTime.tryParse(iso);
  if (dt == null) return '';
  final l = dt.toLocal();
  final hh = l.hour.toString().padLeft(2, '0');
  final mm = l.minute.toString().padLeft(2, '0');
  return '${l.year}-${l.month.toString().padLeft(2, '0')}-${l.day.toString().padLeft(2, '0')} $hh:$mm';
}
