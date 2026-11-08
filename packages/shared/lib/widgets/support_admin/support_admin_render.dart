import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: support ticket triage across nodes. Backed by
/// /admin/support/tickets (control) or /support/tickets (node admin).
HTMLDivElement initializeSupportAdminRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '800px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';

  final service = SupportAdminService();
  service.refresh();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card support-admin-card $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';

  // --- Header ---
  final header = document.createElement('div') as HTMLDivElement;
  header.className = 'trellis-widget-header';
  header.style.display = 'flex';
  header.style.alignItems = 'center';
  header.style.justifyContent = 'space-between';
  header.appendChild(document.createElement('span') as HTMLSpanElement
    ..className = 'trellis-widget-title'
    ..textContent = '🎫 Support Tickets');

  final controls = document.createElement('div') as HTMLElement
    ..style.display = 'flex'
    ..style.gap = '6px';
  final filter = document.createElement('select') as HTMLSelectElement
    ..className = 'support-admin-filter'
    ..style.padding = '2px 6px'
    ..style.background = 'var(--bg-secondary,#1a1a1a)'
    ..style.border = '1px solid var(--border)'
    ..style.borderRadius = '4px'
    ..style.color = 'inherit'
    ..style.fontSize = '0.75rem';
  for (final s in ['open', 'in_progress', 'resolved', 'closed', 'all']) {
    filter.appendChild(document.createElement('option') as HTMLOptionElement
      ..value = s
      ..text = s);
  }
  filter.value = service.statusFilter;
  filter.addEventListener('change', ((web.Event e) {
    service.setStatusFilter(filter.value);
    service.refresh();
  }).toJS);
  controls.appendChild(filter);
  final refreshBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '↻';
  refreshBtn.addEventListener('click', ((web.Event e) { service.refresh(); }).toJS);
  controls.appendChild(refreshBtn);
  header.appendChild(controls);
  card.appendChild(header);

  // --- Summary strip ---
  final summaryEl = document.createElement('div') as HTMLElement
    ..className = 'support-admin-summary'
    ..style.display = 'flex'
    ..style.gap = '10px'
    ..style.padding = '4px 12px'
    ..style.fontSize = '0.75rem'
    ..style.color = 'var(--text-muted,#888)';
  card.appendChild(summaryEl);

  // --- List body ---
  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'trellis-widget-content support-admin-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '8px 12px 12px';
  card.appendChild(body);

  Element _row(Map<String, dynamic> t) {
    final id = (t['id'] as num?)?.toInt() ?? 0;
    final row = document.createElement('div') as HTMLElement
      ..className = 'support-admin-row';

    final head = document.createElement('div') as HTMLElement
      ..className = 'support-admin-row-head';
    head.appendChild(document.createElement('strong') as HTMLElement
      ..textContent = '#$id ${t['subject'] ?? ''}');
    final status = '${t['status'] ?? 'open'}';
    head.appendChild(document.createElement('span') as HTMLElement
      ..className = 'support-admin-status support-admin-status-$status'
      ..textContent = status.replaceAll('_', ' '));
    row.appendChild(head);

    final text = document.createElement('div') as HTMLElement
      ..className = 'support-admin-row-body'
      ..textContent = '${t['body'] ?? ''}';
    row.appendChild(text);

    final meta = [
      t['node_domain'],
      t['submitter_name'] ?? t['submitter_email'],
      t['priority'],
      t['created_at'],
    ].where((e) => e != null && '$e'.isNotEmpty).join(' · ');
    row.appendChild(document.createElement('div') as HTMLElement
      ..className = 'support-admin-row-meta'
      ..textContent = meta);

    final actions = document.createElement('div') as HTMLElement
      ..className = 'support-admin-actions';

    void btn(String label, String newStatus) {
      final b = document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className = 'trellis-btn trellis-btn-sm'
        ..textContent = label;
      b.addEventListener('click', ((web.Event e) {
        service.setStatus(id, newStatus).then((ok) {
          if (ok) service.refresh();
        });
      }).toJS);
      actions.appendChild(b);
    }

    if (status != 'in_progress') btn('In progress', 'in_progress');
    if (status != 'resolved') btn('Resolve', 'resolved');
    if (status != 'closed') btn('Close', 'closed');
    if (status != 'open') btn('Reopen', 'open');
    row.appendChild(actions);

    return row;
  }

  void render() {
    body.textContent = '';
    summaryEl.textContent = service.summary.entries
        .map((e) => '${e.key}: ${e.value}')
        .join('  ·  ');
    if (service.error.isNotEmpty) {
      body.appendChild(document.createElement('p') as HTMLElement
        ..className = 'support-admin-error'
        ..textContent = service.error);
      return;
    }
    if (service.tickets.isEmpty) {
      body.appendChild(document.createElement('p') as HTMLElement
        ..className = 'support-admin-empty'
        ..textContent = 'No ${service.statusFilter} tickets.');
      return;
    }
    for (final t in service.tickets) {
      body.appendChild(_row(t));
    }
  }

  service.addListener(render);
  render();

  return card;
}
