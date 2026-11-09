import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

HTMLDivElement initializeWebsiteRequestsRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '900px';
  final String h = config['height'] != null ? '${config['height']}px' : '600px';

  final service = WebsiteRequestsService();
  service.initialize();

  final notify = locator.get<NotificationService>();
  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card website-requests $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';

  final header = document.createElement('div') as HTMLDivElement
    ..className = 'trellis-widget-header';
  final headerTitle = document.createElement('span') as HTMLSpanElement
    ..innerText = '📥 WEBSITE REQUESTS';
  header.append(headerTitle);
  card.append(header);

  final tabBar = document.createElement('div') as HTMLDivElement
    ..className = 'tab-container';
  card.append(tabBar);

  final pane = document.createElement('div') as HTMLDivElement
    ..className = 'trellis-widget-content';
  pane.style.flex = '1';
  pane.style.overflowY = 'auto';
  pane.style.padding = '16px';
  card.append(pane);

  var activeStatus = 'pending';

  void loadInto() {
    pane.textContent = 'Loading…';
    service.getRequests(status: activeStatus).then((requests) {
      pane.textContent = '';
      if (requests.isEmpty) {
        final empty = document.createElement('div') as HTMLDivElement
          ..className = 'content-item-meta'
          ..textContent = 'No $activeStatus requests.';
        pane.append(empty);
        return;
      }
      for (final req in requests) {
        pane.append(_requestCard(req, service, notify, onChanged: loadInto));
      }
    }).catchError((e) {
      pane.textContent = 'Failed to load requests.';
      notify.announce('Website requests error: $e');
    });
  }

  // Status filter tabs.
  final statuses = <String, String>{
    'pending': 'Pending',
    'provisioned': 'Provisioned',
    'rejected': 'Rejected',
    'all': 'All',
  };
  final tabButtons = <HTMLButtonElement>[];
  statuses.forEach((value, label) {
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'tab-button'
      ..textContent = label;
    btn.addEventListener(
        'click',
        ((Event e) {
          for (final b in tabButtons) {
            b.className = 'tab-button';
          }
          btn.className = 'tab-button active';
          activeStatus = value;
          loadInto();
        }).toJS);
    tabButtons.add(btn);
    tabBar.append(btn);
  });

  tabButtons.first.className = 'tab-button active';
  loadInto();

  autoRefreshWidget(card, 'website_requests', const Duration(seconds: 60),
      () async => loadInto(),
      livePrefixes: const {
        '/api/admin/website-requests',
        '/api/wizard',
        'website-requests',
      });

  return card;
}

/// One request card: contact/business/type + requested config summary, with
/// approve/reject actions for pending requests.
HTMLDivElement _requestCard(
  Map<String, dynamic> req,
  WebsiteRequestsService service,
  NotificationService notify, {
  required void Function() onChanged,
}) {
  final id = req['id'] is int ? req['id'] as int : int.tryParse('${req['id']}')!;
  final status = req['status']?.toString() ?? 'pending';

  final box = document.createElement('div') as HTMLDivElement
    ..className = 'content-item';
  box.style.marginBottom = '10px';

  final title = document.createElement('div') as HTMLDivElement
    ..className = 'content-item-title'
    ..textContent =
        '${req['business_name'] ?? '(no business)'} · ${req['website_type'] ?? '?'}';
  box.append(title);

  final meta = document.createElement('div') as HTMLDivElement
    ..className = 'content-item-meta'
    ..textContent =
        '${req['contact_name'] ?? ''} <${req['contact_email'] ?? ''}> · '
            'status: $status';
  box.append(meta);

  // Requested config summary (pages / features).
  final cfg = req['requested_config'];
  if (cfg is Map) {
    final pages = cfg['pages'];
    final features = cfg['features'];
    final parts = <String>[];
    if (pages is List && pages.isNotEmpty) {
      parts.add('pages: ${pages.join(', ')}');
    }
    if (features is List && features.isNotEmpty) {
      parts.add('features: ${features.join(', ')}');
    }
    if (cfg['plan'] != null) parts.add('plan: ${cfg['plan']}');
    if (parts.isNotEmpty) {
      final cfgEl = document.createElement('div') as HTMLDivElement
        ..className = 'content-item-meta'
        ..textContent = parts.join(' · ');
      box.append(cfgEl);
    }
  }

  // Provisioned link / reviewer note for non-pending requests.
  final website = req['website'];
  if (website is Map && website['domain'] != null) {
    final wsEl = document.createElement('div') as HTMLDivElement
      ..className = 'content-item-meta'
      ..textContent = 'Provisioned: ${website['domain']} (${website['status']})';
    box.append(wsEl);
  }
  if (req['notes'] != null && req['notes'].toString().isNotEmpty) {
    final notesEl = document.createElement('div') as HTMLDivElement
      ..className = 'content-item-meta'
      ..textContent = 'Note: ${req['notes']}';
    box.append(notesEl);
  }

  // Actions — only pending requests can be approved/rejected.
  if (status == 'pending') {
    final actions = document.createElement('div') as HTMLDivElement;
    actions.style.display = 'flex';
    actions.style.gap = '8px';
    actions.style.marginTop = '8px';

    final approveBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-primary btn-small'
      ..textContent = '✔ Approve';
    approveBtn.addEventListener(
        'click',
        ((Event e) {
          // Suggest a domain from the business name.
          final suggested = (req['business_name']?.toString() ?? '')
              .toLowerCase()
              .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
              .replaceAll(RegExp(r'^-+|-+$'), '');
          final domain = window.prompt(
              'Domain for the provisioned site:',
              suggested.isEmpty ? '' : '$suggested.example.com');
          if (domain == null || domain.trim().isEmpty) return;

          approveBtn.disabled = true;
          approveBtn.textContent = 'Approving…';
          service.approve(id, domain.trim()).then((result) {
            final ws = result['website'];
            final createdDomain =
                (ws is Map ? ws['domain'] : null)?.toString() ?? domain.trim();
            notify.announce('Approved — site provisioned at $createdDomain. '
                'Open the Site Configurator to edit it.');
            onChanged();
          }).catchError((err) {
            approveBtn.disabled = false;
            approveBtn.textContent = '✔ Approve';
            notify.announce('Approve failed: $err');
          });
        }).toJS);
    actions.append(approveBtn);

    final rejectBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-danger btn-small'
      ..textContent = '✖ Reject';
    rejectBtn.addEventListener(
        'click',
        ((Event e) {
          final note = window.prompt('Reason for rejection (optional):', '');
          // A null return means the prompt was cancelled — abort.
          if (note == null) return;
          rejectBtn.disabled = true;
          service.reject(id, notes: note).then((_) {
            notify.announce('Request rejected.');
            onChanged();
          }).catchError((err) {
            rejectBtn.disabled = false;
            notify.announce('Reject failed: $err');
          });
        }).toJS);
    actions.append(rejectBtn);

    box.append(actions);
  }

  return box;
}
