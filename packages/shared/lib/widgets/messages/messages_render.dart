import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: contact-form inbox + newsletter subscribers.
/// Admin-gated; backed by `/admin/messages` and
/// `/admin/newsletter-subscribers`.
HTMLDivElement initializeMessagesRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '700px';
  final String h = config['height'] != null ? '${config['height']}px' : '500px';

  final service = MessagesService();
  service.refresh();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card messages-card $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';

  // --- Header: title + refresh ---
  final header = document.createElement('div') as HTMLDivElement;
  header.className = 'trellis-widget-header';
  header.style.display = 'flex';
  header.style.alignItems = 'center';
  header.style.justifyContent = 'space-between';

  final title = document.createElement('span') as HTMLSpanElement
    ..className = 'trellis-widget-title'
    ..textContent = 'Messages & Newsletter';
  header.appendChild(title);

  final refreshBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '↻';
  refreshBtn.addEventListener('click', ((Event e) { service.refresh(); }).toJS);
  header.appendChild(refreshBtn);
  card.appendChild(header);

  // --- Tab bar ---
  final tabBar = document.createElement('div') as HTMLDivElement;
  tabBar.className = 'messages-tabs';
  tabBar.style.display = 'flex';
  tabBar.style.gap = '6px';
  tabBar.style.padding = '0 12px 8px';

  String activeTab = 'messages';
  final messagesTab = _tabButton('Messages', true);
  final subscribersTab = _tabButton('Subscribers', false);
  tabBar.append(messagesTab);
  tabBar.append(subscribersTab);
  card.appendChild(tabBar);

  // --- Content area ---
  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'trellis-widget-content messages-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '0 12px 12px';
  card.appendChild(body);

  void selectTab(String tab) {
    activeTab = tab;
    _styleTab(messagesTab, tab == 'messages');
    _styleTab(subscribersTab, tab == 'subscribers');
    _render(service, body, activeTab);
  }

  messagesTab.addEventListener(
      'click', ((Event e) { selectTab('messages'); }).toJS);
  subscribersTab.addEventListener(
      'click', ((Event e) { selectTab('subscribers'); }).toJS);

  // Status filter (messages tab only)
  final filterBar = document.createElement('div') as HTMLDivElement;
  filterBar.className = 'messages-filter';
  filterBar.style.display = 'flex';
  filterBar.style.gap = '6px';
  filterBar.style.padding = '4px 0 8px';

  final filterSelect = document.createElement('select') as HTMLSelectElement
    ..className = 'form-select';
  for (final entry in const [
    ['new', 'New'],
    ['read', 'Read'],
    ['archived', 'Archived'],
    ['', 'All'],
  ]) {
    final opt = document.createElement('option') as HTMLOptionElement
      ..value = entry[0]
      ..text = entry[1];
    filterSelect.appendChild(opt);
  }
  filterSelect.value = service.statusFilter;
  filterSelect.addEventListener(
      'change',
      ((Event e) {
        service.statusFilter = filterSelect.value;
        service.refresh();
      }).toJS);
  filterBar.appendChild(filterSelect);

  // Re-render on data changes; keep filter bar inside messages view.
  EventStreamProviders.messageEvent.forTarget(window).listen((event) {
    _render(service, body, activeTab, filterBar: filterBar);
  });

  _render(service, body, activeTab, filterBar: filterBar);

  return card;
}

HTMLButtonElement _tabButton(String label, bool active) {
  final btn = document.createElement('button') as HTMLButtonElement
    ..className = 'messages-tab'
    ..textContent = label;
  _styleTab(btn, active);
  return btn;
}

void _styleTab(HTMLButtonElement btn, bool active) {
  btn.style.padding = '4px 12px';
  btn.style.border = '1px solid var(--color-border, #444)';
  btn.style.borderRadius = '6px';
  btn.style.cursor = 'pointer';
  btn.style.background = active
      ? 'var(--color-accent, #c0392b)'
      : 'var(--color-surface, #1a1a1a)';
  btn.style.color = active ? '#fff' : 'var(--color-text, #eee)';
}

void _render(MessagesService service, HTMLDivElement body, String tab,
    {HTMLDivElement? filterBar}) {
  body.textContent = '';

  if (service.error != null) {
    final err = document.createElement('p') as HTMLParagraphElement
      ..className = 'messages-error'
      ..textContent = 'Failed to load: ${service.error}';
    body.appendChild(err);
    return;
  }

  if (tab == 'messages') {
    if (filterBar != null) body.appendChild(filterBar);
    if (service.messages.isEmpty) {
      body.appendChild(_empty('No ${service.statusFilter.isEmpty ? '' : '${service.statusFilter} '}messages.'));
      return;
    }
    final count = document.createElement('p') as HTMLParagraphElement
      ..className = 'messages-count'
      ..textContent = '${service.messagesTotal} message(s)';
    body.appendChild(count);

    for (final m in service.messages) {
      body.appendChild(_messageCard(service, m));
    }
  } else {
    if (service.subscribers.isEmpty) {
      body.appendChild(_empty('No subscribers yet.'));
      return;
    }
    body.appendChild(_empty('${service.subscribers.length} subscriber(s)',
        isCount: true));
    for (final s in service.subscribers) {
      final row = document.createElement('div') as HTMLDivElement
        ..className = 'messages-subscriber';
      row.style.padding = '6px 0';
      row.style.borderBottom = '1px solid var(--color-border, #333)';
      final email = document.createElement('strong') as HTMLElement
        ..textContent = (s['email'] ?? '').toString();
      final meta = document.createElement('span') as HTMLSpanElement
        ..textContent =
            '  ${(s['name'] ?? '').toString()} · ${(s['created_at'] ?? '').toString().substring(0, 10)}';
      row.append(email);
      row.append(meta);
      body.appendChild(row);
    }
  }
}

HTMLParagraphElement _empty(String text, {bool isCount = false}) {
  final p = document.createElement('p') as HTMLParagraphElement
    ..className = isCount ? 'messages-count' : 'messages-empty'
    ..textContent = text;
  return p;
}

HTMLDivElement _messageCard(MessagesService service, Map<String, dynamic> m) {
  final card = document.createElement('div') as HTMLDivElement
    ..className = 'messages-item';
  card.style.padding = '10px 0';
  card.style.borderBottom = '1px solid var(--color-border, #333)';

  final head = document.createElement('div') as HTMLDivElement;
  head.style.display = 'flex';
  head.style.justifyContent = 'space-between';
  head.style.gap = '8px';

  final who = document.createElement('strong') as HTMLElement
    ..textContent =
        '${m['name'] ?? ''} <${m['email'] ?? ''}>'.replaceAll('  ', ' ');
  final subject = document.createElement('span') as HTMLSpanElement
    ..textContent = (m['subject'] ?? '').toString();
  head.append(who);
  head.append(subject);
  card.appendChild(head);

  final bodyText = document.createElement('p') as HTMLParagraphElement
    ..className = 'messages-body-text'
    ..textContent = (m['body'] ?? '').toString();
  bodyText.style.margin = '6px 0';
  bodyText.style.whiteSpace = 'pre-wrap';
  card.appendChild(bodyText);

  final actions = document.createElement('div') as HTMLDivElement;
  actions.style.display = 'flex';
  actions.style.gap = '6px';

  final id = (m['id'] as num?)?.toInt() ?? 0;
  final status = (m['status'] ?? 'new').toString();
  for (final entry in [
    ['new', 'Mark new'],
    ['read', 'Mark read'],
    ['archived', 'Archive'],
  ]) {
    if (entry[0] == status) continue;
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'trellis-btn trellis-btn-sm'
      ..textContent = entry[1];
    btn.addEventListener(
        'click',
        ((Event e) { service.setMessageStatus(id, entry[0]); }).toJS);
    actions.appendChild(btn);
  }
  card.appendChild(actions);
  return card;
}
