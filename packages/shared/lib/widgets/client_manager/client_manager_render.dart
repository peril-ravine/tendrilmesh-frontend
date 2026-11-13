import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: client list with visit stats and intake review.
/// Backed by /api/booking/admin/clients + /api/booking/admin/intake.
HTMLDivElement initializeClientManagerRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '800px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';

  final service = ClientManagerService();
  service.refresh();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card client-manager-card $styleClassName';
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

  final title = document.createElement('span') as HTMLSpanElement
    ..className = 'trellis-widget-title'
    ..textContent = 'Clients';
  header.appendChild(title);

  final refreshBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '↻';
  refreshBtn.addEventListener('click', ((Event e) { service.refresh(); }).toJS);
  header.appendChild(refreshBtn);
  card.appendChild(header);

  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'client-manager-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '0 12px 12px';
  card.appendChild(body);

  void render() {
    body.innerHTML = ''.toJS;
    if (service.loading && service.clients.isEmpty) {
      body.appendChild(_note('Loading clients…'));
      return;
    }
    if (service.error.isNotEmpty) {
      body.appendChild(_note(service.error));
      return;
    }
    if (service.providers.isEmpty) {
      body.appendChild(_note(
          'No booking provider yet — finish setup to manage clients.'));
      return;
    }
    if (service.clients.isEmpty) {
      body.appendChild(_note('No clients yet.'));
      return;
    }
    for (final c in service.clients) {
      body.appendChild(_clientRow(c, service));
    }
    body.appendChild(_intakePanel(service));
  }

  service.addListener(render);
  render();

  autoRefreshWidget(card, 'client-manager', const Duration(seconds: 60),
      service.refresh,
      livePrefixes: const {'/api/booking'});

  return card;
}

HTMLElement _note(String text) {
  final p = document.createElement('p') as HTMLElement;
  p.className = 'client-manager-note';
  p.style.padding = '12px 0';
  p.style.opacity = '0.7';
  p.style.fontSize = '0.85rem';
  p.textContent = text;
  return p;
}

String _fmtDate(String? iso) {
  final d = DateTime.tryParse(iso ?? '');
  if (d == null) return '—';
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  return '${months[d.month - 1]} ${d.day}, ${d.year}';
}

HTMLElement _clientRow(
    Map<String, dynamic> c, ClientManagerService service) {
  final row = document.createElement('div') as HTMLDivElement;
  row.className = 'client-manager-row';
  row.style.display = 'flex';
  row.style.alignItems = 'center';
  row.style.gap = '8px';
  row.style.padding = '8px 0';
  row.style.borderBottom = '1px solid rgba(128,128,128,0.15)';

  final name = document.createElement('div') as HTMLDivElement;
  name.style.flex = '1';
  name.style.minWidth = '0';
  final nameEl = document.createElement('div') as HTMLDivElement
    ..textContent = '${c['name'] ?? 'Client'}'
    ..style.cssText = 'font-size:0.9rem;font-weight:600;';
  final sub = document.createElement('div') as HTMLDivElement
    ..textContent =
        '${c['appointments']} appts · last ${_fmtDate(c['last_visit'] as String?)} · next ${_fmtDate(c['next_visit'] as String?)}';
  sub.style.cssText = 'font-size:0.72rem;opacity:0.65;';
  name.appendChild(nameEl);
  name.appendChild(sub);
  row.appendChild(name);

  final intake = c['intake_status'] as String? ?? 'none';
  final badge = document.createElement('span') as HTMLSpanElement
    ..textContent = intake == 'submitted' ? 'intake ✓' : intake
    ..style.cssText = 'font-size:0.7rem;padding:1px 6px;border-radius:8px;'
        'border:1px solid rgba(128,128,128,0.4);opacity:0.8;';
  row.appendChild(badge);

  final btn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Intake';
  btn.addEventListener('click', ((Event e) {
    service.reviewIntake((c['client_user_id'] as num).toInt());
  }).toJS);
  row.appendChild(btn);

  return row;
}

HTMLElement _intakePanel(ClientManagerService service) {
  final panel = document.createElement('div') as HTMLDivElement;
  panel.className = 'client-manager-intake';
  panel.style.marginTop = '12px';
  panel.style.padding = '10px';
  panel.style.border = '1px solid rgba(128,128,128,0.25)';
  panel.style.borderRadius = '6px';

  if (service.intakeClientName == null) {
    panel.style.display = 'none';
    return panel;
  }

  final head = document.createElement('div') as HTMLDivElement;
  head.style.display = 'flex';
  head.style.justifyContent = 'space-between';
  head.style.alignItems = 'center';
  head.style.marginBottom = '6px';

  final title = document.createElement('span') as HTMLSpanElement
    ..textContent = 'Intake — ${service.intakeClientName} (${service.intakeStatus})'
    ..style.cssText = 'font-weight:600;font-size:0.85rem;';
  head.appendChild(title);

  final close = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '✕';
  close.addEventListener('click', ((Event e) { service.clearIntake(); }).toJS);
  head.appendChild(close);
  panel.appendChild(head);

  if (service.intakeLoading) {
    panel.appendChild(_note('Loading intake…'));
    return panel;
  }
  final payload = service.intakePayload;
  if (payload == null || payload.isEmpty) {
    panel.appendChild(_note(service.intakeStatus == 'none'
        ? 'No intake form submitted yet.'
        : 'Intake submitted with no form fields.'));
    return panel;
  }
  for (final entry in payload.entries) {
    final row = document.createElement('div') as HTMLDivElement;
    row.style.marginBottom = '6px';
    final label = document.createElement('div') as HTMLDivElement
      ..textContent = _humanize(entry.key)
      ..style.cssText = 'font-size:0.72rem;opacity:0.65;text-transform:uppercase;letter-spacing:0.03em;';
    final value = document.createElement('div') as HTMLDivElement
      ..textContent = entry.value?.toString() ?? '—'
      ..style.cssText = 'font-size:0.85rem;white-space:pre-wrap;';
    row.appendChild(label);
    row.appendChild(value);
    panel.appendChild(row);
  }
  return panel;
}

String _humanize(String key) {
  final words = key.replaceAll('_', ' ').trim();
  if (words.isEmpty) return key;
  return words[0].toUpperCase() + words.substring(1);
}
