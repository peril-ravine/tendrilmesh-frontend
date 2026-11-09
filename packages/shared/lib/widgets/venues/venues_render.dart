import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: venue CRUD. Admin-gated; backed by /admin/venues.
HTMLDivElement initializeVenuesRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '800px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';

  final service = VenuesService();
  service.refresh();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card venues-card $styleClassName';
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
    ..textContent = 'Venues');

  final addBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '+ New';
  header.appendChild(addBtn);
  final refreshBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '↻';
  refreshBtn.addEventListener('click', ((Event e) { service.refresh(); }).toJS);
  header.appendChild(refreshBtn);
  card.appendChild(header);

  // --- Create form ---
  final form = document.createElement('form') as HTMLFormElement
    ..className = 'venues-form'
    ..style.display = 'none'
    ..style.padding = '0 12px 8px';

  void field(String name, String label) {
    final wrap = document.createElement('div') as HTMLElement
      ..className = 'venues-field';
    wrap.appendChild(document.createElement('label') as HTMLLabelElement
      ..textContent = label
      ..style.fontSize = '0.75rem'
      ..style.color = 'var(--text-muted,#999)');
    final input = document.createElement('input') as HTMLInputElement
      ..name = name
      ..type = 'text'
      ..className = 'venues-input';
    wrap.appendChild(input);
    form.appendChild(wrap);
  }

  field('name', 'Name *');
  field('location', 'Location (city, region)');
  field('address', 'Address');
  field('notes', 'Notes');

  final formStatus = document.createElement('p') as HTMLElement
    ..className = 'venues-status';
  final saveBtn = document.createElement('button') as HTMLButtonElement
    ..type = 'button'
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Create venue';
  final formRow = document.createElement('div') as HTMLElement
    ..style.display = 'flex'
    ..style.gap = '8px';
  formRow.appendChild(saveBtn);
  formRow.appendChild(formStatus);
  form.appendChild(formRow);
  card.appendChild(form);

  String val(String name) {
    final el = form.elements.namedItem(name);
    return el is HTMLInputElement ? el.value.trim() : '';
  }

  void submitForm() {
    final name = val('name');
    if (name.isEmpty) {
      formStatus.textContent = 'Name is required.';
      return;
    }
    service.create({
      'name': name,
      'location': val('location'),
      'address': val('address'),
      'notes': val('notes'),
      'status': 'active',
    }).then((ok) {
      formStatus.textContent = ok ? 'Created.' : 'Create failed.';
      if (ok) {
        form.reset();
        form.style.display = 'none';
        service.refresh();
      }
    });
  }

  saveBtn.addEventListener('click', ((Event e) => submitForm()).toJS);
  addBtn.addEventListener('click', ((Event e) {
    form.style.display = form.style.display == 'none' ? 'block' : 'none';
  }).toJS);

  // --- Search + list ---
  final search = document.createElement('input') as HTMLInputElement
    ..className = 'venues-search'
    ..placeholder = 'Search venues…'
    ..style.margin = '0 12px 8px'
    ..style.padding = '5px 8px'
    ..style.background = 'var(--bg-secondary,#1a1a1a)'
    ..style.border = '1px solid var(--border)'
    ..style.borderRadius = '4px'
    ..style.color = 'inherit'
    ..style.fontSize = '0.8rem';
  search.addEventListener('input', ((Event e) {
    service.search = search.value;
    service.refresh();
  }).toJS);
  card.appendChild(search);

  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'trellis-widget-content venues-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '0 12px 12px';
  card.appendChild(body);

  void render() {
    body.textContent = '';
    if (service.error.isNotEmpty) {
      body.appendChild(document.createElement('p') as HTMLElement
        ..className = 'venues-error'
        ..textContent = service.error);
      return;
    }
    if (service.venues.isEmpty) {
      body.appendChild(document.createElement('p') as HTMLElement
        ..className = 'venues-empty'
        ..textContent = 'No venues yet.');
      return;
    }
    for (final v in service.venues) {
      body.appendChild(_venueRow(v, service));
    }
  }

  service.addListener(render);
  render();

  autoRefreshWidget(card, 'venues', const Duration(seconds: 30),
      service.refresh,
      livePrefixes: const {
        '/api/admin/venues',
        '/api/content/venues',
        '/api/content/events',
        '/api/events',
        'venues',
        'events',
      });

  return card;
}

Element _venueRow(Map<String, dynamic> venue, VenuesService service) {
  final row = document.createElement('div') as HTMLElement
    ..className = 'venues-row';

  final head = document.createElement('div') as HTMLElement
    ..className = 'venues-row-head';
  head.appendChild(document.createElement('strong') as HTMLElement
    ..textContent = (venue['name'] ?? '').toString());
  head.appendChild(document.createElement('span') as HTMLElement
    ..className = 'venues-status-tag'
    ..textContent = (venue['status'] ?? 'active').toString());
  row.appendChild(head);

  final meta = document.createElement('div') as HTMLElement
    ..className = 'venues-row-meta'
    ..textContent = [
      venue['location'],
      venue['address'],
    ].where((e) => e != null && '$e'.isNotEmpty).join(' · ');
  row.appendChild(meta);

  final actions = document.createElement('div') as HTMLElement
    ..className = 'venues-actions';

  void action(String label, Map<String, dynamic> fields) {
    final btn = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = label;
    btn.addEventListener('click', ((Event e) {
      service.update((venue['id'] as num).toInt(), fields).then((ok) {
        if (ok) service.refresh();
      });
    }).toJS);
    actions.appendChild(btn);
  }

  final status = (venue['status'] ?? 'active').toString();
  action(
      status == 'active' ? 'Archive' : 'Restore',
      {'status': status == 'active' ? 'archived' : 'active'});

  final del = document.createElement('button') as HTMLButtonElement
    ..type = 'button'
    ..className = 'trellis-btn trellis-btn-sm venues-delete'
    ..textContent = 'Delete';
  del.addEventListener('click', ((Event e) {
    service.remove((venue['id'] as num).toInt()).then((ok) {
      if (ok) service.refresh();
    });
  }).toJS);
  actions.appendChild(del);
  row.appendChild(actions);

  return row;
}
