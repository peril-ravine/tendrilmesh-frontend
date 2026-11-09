import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: merch orders, donations, and payment/checkout link
/// settings. Admin-gated; backed by the node's /admin/commerce endpoints.
HTMLDivElement initializeCommerceAdminRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '800px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';

  final service = CommerceAdminService();
  service.refresh();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card commerce-admin-card $styleClassName';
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
    ..textContent = 'Commerce';
  header.appendChild(title);

  final refreshBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '↻';
  refreshBtn.addEventListener('click', ((Event e) { service.refresh(); }).toJS);
  header.appendChild(refreshBtn);
  card.appendChild(header);

  // --- Content area ---
  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'trellis-widget-content commerce-admin-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '0 12px 12px';
  card.appendChild(body);

  String activeTab = 'orders';

  void render() {
    body.textContent = '';
    if (service.error.isNotEmpty) {
      body.appendChild(document.createElement('p') as HTMLElement
        ..className = 'commerce-admin-error'
        ..textContent = service.error);
      return;
    }
    switch (activeTab) {
      case 'donations':
        _renderDonations(body, service);
      case 'settings':
        _renderSettings(body, service);
      default:
        _renderOrders(body, service);
    }
  }

  // --- Tabs ---
  final tabBar = document.createElement('div') as HTMLDivElement;
  tabBar.className = 'commerce-admin-tabs';
  tabBar.style.display = 'flex';
  tabBar.style.gap = '6px';
  tabBar.style.padding = '0 12px 8px';

  void paintTabs() {
    for (var i = 0; i < tabBar.children.length; i++) {
      final el = tabBar.children.item(i);
      if (el is HTMLElement) {
        el.style.opacity =
            el.dataset['tab'] == activeTab ? '1' : '0.55';
        el.style.fontWeight =
            el.dataset['tab'] == activeTab ? '600' : '400';
      }
    }
  }
  for (final entry in {
    'orders': 'Orders',
    'donations': 'Donations',
    'settings': 'Payment links',
  }.entries) {
    final btn = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'trellis-btn trellis-btn-sm commerce-admin-tab'
      ..textContent = entry.value
      ..dataset['tab'] = entry.key;
    btn.addEventListener('click', ((Event e) {
      activeTab = entry.key;
      paintTabs();
      render();
    }).toJS);
    tabBar.appendChild(btn);
  }
  card.insertBefore(tabBar, body);

  paintTabs();

  // Refresh the view whenever the service finishes a load.
  service.addListener(render);
  render();

  autoRefreshWidget(card, 'commerce_admin', const Duration(seconds: 30),
      service.refresh,
      livePrefixes: const {
        '/api/admin/merch-sales',
        '/api/admin/donations',
        '/api/admin/payment-settings',
        '/api/content/merch',
        '/api/commerce',
        '/api/donations',
        'merch',
      });

  return card;
}

// ---------------------------------------------------------------------------
// Tab renderers
// ---------------------------------------------------------------------------

void _renderOrders(HTMLDivElement body, CommerceAdminService service) {
  // Status filter
  final filter = document.createElement('select') as HTMLSelectElement
    ..className = 'commerce-admin-filter';
  for (final opt in ['', 'pending', 'paid', 'fulfilled', 'refunded']) {
    final o = document.createElement('option') as HTMLOptionElement
      ..value = opt
      ..textContent = opt.isEmpty ? 'All statuses' : opt;
    filter.appendChild(o);
  }
  filter.value = service.saleStatusFilter;
  filter.addEventListener('change', ((Event e) {
    service.saleStatusFilter = filter.value;
    service.refresh().then((_) {});
  }).toJS);
  body.appendChild(filter);

  if (service.sales.isEmpty) {
    body.appendChild(_empty('No merch orders yet.'));
    return;
  }

  for (final sale in service.sales) {
    body.appendChild(_saleRow(sale, service));
  }
}

Element _saleRow(Map<String, dynamic> sale, CommerceAdminService service) {
  final row = document.createElement('div') as HTMLElement
    ..className = 'commerce-admin-row';

  final customer = sale['customer_info'] is Map
      ? (sale['customer_info'] as Map).cast<String, dynamic>()
      : <String, dynamic>{};
  final name = (customer['name'] ?? '').toString();
  final email = (customer['email'] ?? '').toString();

  final head = document.createElement('div') as HTMLElement
    ..className = 'commerce-admin-row-head';
  head.appendChild(document.createElement('strong') as HTMLElement
    ..textContent =
        '${sale['merch_slug'] ?? '?'} ×${sale['quantity'] ?? 1}');
  head.appendChild(document.createElement('span') as HTMLElement
    ..className = 'commerce-admin-total'
    ..textContent =
        '\$${(sale['total'] as num?)?.toStringAsFixed(2) ?? '0.00'}');
  row.appendChild(head);

  final meta = document.createElement('div') as HTMLElement
    ..className = 'commerce-admin-row-meta'
    ..textContent =
        '$name <$email> · ${sale['status'] ?? ''} · ${sale['fulfillment_status'] ?? ''}'
        '${sale['sale_date'] != null ? ' · ${sale['sale_date']}' : ''}';
  row.appendChild(meta);

  // Actions: status + fulfillment selects
  final actions = document.createElement('div') as HTMLElement
    ..className = 'commerce-admin-actions';

  final statusSel = document.createElement('select') as HTMLSelectElement;
  for (final s in ['pending', 'paid', 'refunded', 'cancelled']) {
    final o = document.createElement('option') as HTMLOptionElement
      ..value = s
      ..textContent = s;
    statusSel.appendChild(o);
  }
  statusSel.value = (sale['status'] ?? 'pending').toString();
  final fulfillSel = document.createElement('select') as HTMLSelectElement;
  for (final f in ['unfulfilled', 'fulfilled', 'shipped']) {
    final o = document.createElement('option') as HTMLOptionElement
      ..value = f
      ..textContent = f;
    fulfillSel.appendChild(o);
  }
  fulfillSel.value = (sale['fulfillment_status'] ?? 'unfulfilled').toString();

  void save() {
    service.updateSale((sale['id'] as num).toInt(), {
      'status': statusSel.value,
      'fulfillment_status': fulfillSel.value,
    }).then((ok) {
      if (ok) service.refresh();
    });
  }

  statusSel.addEventListener('change', ((Event e) => save()).toJS);
  fulfillSel.addEventListener('change', ((Event e) => save()).toJS);
  actions.appendChild(statusSel);
  actions.appendChild(fulfillSel);
  row.appendChild(actions);

  return row;
}

void _renderDonations(HTMLDivElement body, CommerceAdminService service) {
  if (service.donations.isEmpty) {
    body.appendChild(_empty('No donations yet.'));
    return;
  }
  for (final d in service.donations) {
    final row = document.createElement('div') as HTMLElement
      ..className = 'commerce-admin-row';

    final donor = d['donor_info'] is Map
        ? (d['donor_info'] as Map).cast<String, dynamic>()
        : <String, dynamic>{};
    final name = (donor['name'] ?? 'Anonymous').toString();

    final head = document.createElement('div') as HTMLElement
      ..className = 'commerce-admin-row-head';
    head.appendChild(document.createElement('strong') as HTMLElement
      ..textContent =
          '\$${(d['amount'] as num?)?.toStringAsFixed(2) ?? '0.00'}');
    head.appendChild(document.createElement('span') as HTMLElement
      ..className = 'commerce-admin-total'
      ..textContent = d['acknowledged'] == true ? 'acknowledged' : 'new');
    row.appendChild(head);

    final meta = document.createElement('div') as HTMLElement
      ..className = 'commerce-admin-row-meta'
      ..textContent =
          '$name · ${d['payment_method'] ?? ''} · ${d['status'] ?? ''}'
          '${(d['message'] ?? '').toString().isEmpty ? '' : ' — ${d['message']}'}';
    row.appendChild(meta);

    if (d['acknowledged'] != true) {
      final btn = document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className = 'trellis-btn trellis-btn-sm'
        ..textContent = 'Acknowledge';
      btn.addEventListener('click', ((Event e) {
        service.updateDonation((d['id'] as num).toInt(),
            {'acknowledge': true}).then((ok) {
          if (ok) service.refresh();
        });
      }).toJS);
      row.appendChild(btn);
    }
    body.appendChild(row);
  }
}

void _renderSettings(HTMLDivElement body, CommerceAdminService service) {
  body.appendChild(document.createElement('p') as HTMLElement
    ..className = 'commerce-admin-hint'
    ..textContent =
        'Checkout links used for donations and products without their own URL.');

  if (service.settings.isEmpty) {
    body.appendChild(_empty('No payment settings configured.'));
  }
  for (final s in service.settings) {
    final row = document.createElement('div') as HTMLElement
      ..className = 'commerce-admin-row';
    final config = s['config'] is Map
        ? (s['config'] as Map).cast<String, dynamic>()
        : <String, dynamic>{};

    row.appendChild(document.createElement('strong') as HTMLElement
      ..textContent = (s['platform'] ?? '').toString());
    final urlInput = document.createElement('input') as HTMLInputElement
      ..className = 'commerce-admin-url-input'
      ..placeholder = 'https://… checkout URL'
      ..value = (config['checkout_url'] ?? config['url'] ?? '').toString();
    final activeCb = document.createElement('input') as HTMLInputElement
      ..type = 'checkbox'
      ..checked = s['is_active'] == true;

    void save() {
      service.saveSetting({
        'platform': s['platform'],
        'is_active': activeCb.checked,
        'config': {'checkout_url': urlInput.value.trim()},
      }).then((ok) {
        if (ok) service.refresh();
      });
    }

    urlInput.addEventListener('change', ((Event e) => save()).toJS);
    activeCb.addEventListener('change', ((Event e) => save()).toJS);

    final line = document.createElement('div') as HTMLElement
      ..className = 'commerce-admin-setting-line';
    line.appendChild(urlInput);
    line.appendChild(activeCb);
    row.appendChild(line);
    body.appendChild(row);
  }
}

HTMLElement _empty(String text) => document.createElement('p') as HTMLElement
  ..className = 'commerce-admin-empty'
  ..textContent = text;
