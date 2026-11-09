import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: contact inbox, comment moderation, newsletter
/// subscribers, and the fan registry. Admin-gated; backed by the node's
/// /admin/* community endpoints.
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

  // --- Header ---
  final header = document.createElement('div') as HTMLDivElement;
  header.className = 'trellis-widget-header';
  header.style.display = 'flex';
  header.style.alignItems = 'center';
  header.style.justifyContent = 'space-between';

  final title = document.createElement('span') as HTMLSpanElement
    ..className = 'trellis-widget-title'
    ..textContent = 'Messages & Community';
  header.appendChild(title);

  final refreshBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = '↻';
  refreshBtn.addEventListener('click', ((Event e) { service.refresh(); }).toJS);
  header.appendChild(refreshBtn);
  card.appendChild(header);

  // --- Content area (declared before tabs so closures can capture it) ---
  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'trellis-widget-content messages-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '0 12px 12px';
  card.appendChild(body);

  // --- Tabs ---
  final tabs = <String, HTMLButtonElement>{};
  final tabBar = document.createElement('div') as HTMLDivElement;
  tabBar.className = 'messages-tabs';
  tabBar.style.display = 'flex';
  tabBar.style.gap = '6px';
  tabBar.style.padding = '0 12px 8px';
  tabBar.style.flexWrap = 'wrap';

  String activeTab = 'messages';
  for (final entry in const [
    ['messages', 'Messages'],
    ['comments', 'Comments'],
    ['subscribers', 'Subscribers'],
    ['fans', 'Fans'],
    ['groups', 'Groups'],
  ]) {
    final btn = _tabButton(entry[1], entry[0] == activeTab);
    tabs[entry[0]] = btn;
    btn.addEventListener('click', ((Event e) {
      activeTab = entry[0];
      tabs.forEach((k, b) => _styleTab(b, k == activeTab));
      _render(service, body, activeTab);
    }).toJS);
    tabBar.appendChild(btn);
  }
  card.appendChild(tabBar);

  // Re-render on data changes.
  EventStreamProviders.messageEvent.forTarget(window).listen((event) {
    _render(service, body, activeTab);
  });

  _render(service, body, activeTab);

  autoRefreshWidget(card, 'messages', const Duration(seconds: 30),
      service.refresh,
      livePrefixes: const {
        '/api/admin/messages',
        '/api/admin/newsletter-subscribers',
        '/api/admin/fans',
        '/api/admin/fan-groups',
        '/api/admin/comments',
        '/api/support/tickets',
        'messages',
        'newsletter',
        'fans',
        'comments',
        'support',
      });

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

HTMLSelectElement _filterSelect(
    List<List<String>> options, String current, void Function(String) onChange) {
  final sel = document.createElement('select') as HTMLSelectElement
    ..className = 'form-select';
  for (final entry in options) {
    final opt = document.createElement('option') as HTMLOptionElement
      ..value = entry[0]
      ..text = entry[1];
    sel.appendChild(opt);
  }
  sel.value = current;
  sel.addEventListener('change', ((Event e) => onChange(sel.value)).toJS);
  return sel;
}

void _render(MessagesService service, HTMLDivElement body, String tab) {
  body.textContent = '';

  if (service.error != null) {
    final err = document.createElement('p') as HTMLParagraphElement
      ..className = 'messages-error'
      ..textContent = 'Failed to load: ${service.error}';
    body.appendChild(err);
    return;
  }

  switch (tab) {
    case 'comments':
      _renderComments(service, body);
    case 'subscribers':
      _renderSubscribers(service, body);
    case 'fans':
      _renderFans(service, body);
    case 'groups':
      _renderGroups(service, body);
    default:
      _renderMessages(service, body);
  }
}

void _filterRow(HTMLDivElement body, Node child) {
  final bar = document.createElement('div') as HTMLDivElement;
  bar.style.display = 'flex';
  bar.style.gap = '6px';
  bar.style.padding = '4px 0 8px';
  bar.appendChild(child);
  body.appendChild(bar);
}

void _renderMessages(MessagesService service, HTMLDivElement body) {
  _filterRow(
      body,
      _filterSelect(const [
        ['new', 'New'],
        ['read', 'Read'],
        ['archived', 'Archived'],
        ['', 'All'],
      ], service.statusFilter, (v) {
        service.statusFilter = v;
        service.refresh();
      }));

  if (service.messages.isEmpty) {
    body.appendChild(_empty(
        'No ${service.statusFilter.isEmpty ? '' : '${service.statusFilter} '}messages.'));
    return;
  }
  body.appendChild(_count('${service.messagesTotal} message(s)'));
  for (final m in service.messages) {
    body.appendChild(_messageCard(service, m));
  }
}

void _renderComments(MessagesService service, HTMLDivElement body) {
  _filterRow(
      body,
      _filterSelect(const [
        ['pending', 'Pending'],
        ['approved', 'Approved'],
        ['rejected', 'Rejected'],
        ['spam', 'Spam'],
        ['', 'All'],
      ], service.commentFilter, (v) {
        service.commentFilter = v;
        service.refresh();
      }));

  if (service.comments.isEmpty) {
    body.appendChild(_empty('No ${service.commentFilter.isEmpty ? '' : '${service.commentFilter} '}comments.'));
    return;
  }
  body.appendChild(_count('${service.commentsTotal} comment(s)'));
  for (final c in service.comments) {
    body.appendChild(_commentCard(service, c));
  }
}

void _renderSubscribers(MessagesService service, HTMLDivElement body) {
  if (service.subscribers.isEmpty) {
    body.appendChild(_empty('No subscribers yet.'));
    return;
  }
  body.appendChild(_count('${service.subscribers.length} subscriber(s)'));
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

void _renderFans(MessagesService service, HTMLDivElement body) {
  final search = document.createElement('input') as HTMLInputElement
    ..className = 'contact-input'
    ..placeholder = 'Search fans…'
    ..value = service.fanSearch;
  search.addEventListener('keydown', ((KeyboardEvent e) {
    if (e.key == 'Enter') {
      service.fanSearch = search.value;
      service.refresh();
    }
  }).toJS);
  final searchBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Search';
  searchBtn.addEventListener('click', ((Event e) {
    service.fanSearch = search.value;
    service.refresh();
  }).toJS);
  final bar = document.createElement('div') as HTMLDivElement;
  bar.style.display = 'flex';
  bar.style.gap = '6px';
  bar.style.padding = '4px 0 8px';
  bar.appendChild(search);
  bar.appendChild(searchBtn);
  body.appendChild(bar);

  if (service.fans.isEmpty) {
    body.appendChild(_empty('No fans found.'));
    return;
  }
  body.appendChild(_count('${service.fans.length} fan(s)'));
  for (final f in service.fans) {
    body.appendChild(_fanCard(service, f));
  }
}

HTMLParagraphElement _empty(String text) =>
    document.createElement('p') as HTMLParagraphElement
      ..className = 'messages-empty'
      ..textContent = text;

HTMLParagraphElement _count(String text) =>
    document.createElement('p') as HTMLParagraphElement
      ..className = 'messages-count'
      ..textContent = text;

HTMLDivElement _actionsRow() {
  final actions = document.createElement('div') as HTMLDivElement;
  actions.style.display = 'flex';
  actions.style.gap = '6px';
  actions.style.flexWrap = 'wrap';
  return actions;
}

HTMLButtonElement _actionBtn(String label, void Function() onClick) {
  final btn = document.createElement('button') as HTMLButtonElement
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = label;
  btn.addEventListener('click', ((Event e) => onClick()).toJS);
  return btn;
}

void _cardShell(HTMLDivElement card) {
  card.style.padding = '10px 0';
  card.style.borderBottom = '1px solid var(--color-border, #333)';
}

HTMLDivElement _messageCard(MessagesService service, Map<String, dynamic> m) {
  final card = document.createElement('div') as HTMLDivElement
    ..className = 'messages-item';
  _cardShell(card);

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

  final actions = _actionsRow();
  final id = (m['id'] as num?)?.toInt() ?? 0;
  final status = (m['status'] ?? 'new').toString();
  for (final entry in [
    ['new', 'Mark new'],
    ['read', 'Mark read'],
    ['archived', 'Archive'],
  ]) {
    if (entry[0] == status) continue;
    actions.appendChild(
        _actionBtn(entry[1], () => service.setMessageStatus(id, entry[0])));
  }
  card.appendChild(actions);
  return card;
}

HTMLDivElement _commentCard(MessagesService service, Map<String, dynamic> c) {
  final card = document.createElement('div') as HTMLDivElement
    ..className = 'messages-item';
  _cardShell(card);

  final head = document.createElement('div') as HTMLDivElement;
  head.style.display = 'flex';
  head.style.justifyContent = 'space-between';
  head.style.gap = '8px';
  final who = document.createElement('strong') as HTMLElement
    ..textContent = '${c['author_name'] ?? 'Anonymous'} '
        'on ${c['collection']}/${c['slug']}';
  final when = document.createElement('span') as HTMLSpanElement
    ..className = 'comment-date'
    ..textContent = (c['created_at'] ?? '').toString().substring(0, 10);
  head.append(who);
  head.append(when);
  card.appendChild(head);

  final bodyText = document.createElement('p') as HTMLParagraphElement
    ..className = 'messages-body-text'
    ..textContent = (c['body'] ?? '').toString();
  bodyText.style.margin = '6px 0';
  bodyText.style.whiteSpace = 'pre-wrap';
  card.appendChild(bodyText);

  final actions = _actionsRow();
  final id = (c['id'] as num?)?.toInt() ?? 0;
  final status = (c['status'] ?? 'pending').toString();
  if (status != 'approved') {
    actions.appendChild(
        _actionBtn('Approve', () => service.setCommentStatus(id, 'approved')));
  }
  if (status != 'rejected') {
    actions.appendChild(
        _actionBtn('Reject', () => service.setCommentStatus(id, 'rejected')));
  }
  if (status != 'spam') {
    actions.appendChild(
        _actionBtn('Spam', () => service.setCommentStatus(id, 'spam')));
  }
  actions.appendChild(_actionBtn('Delete', () => service.deleteComment(id)));
  card.appendChild(actions);
  return card;
}

HTMLDivElement _fanCard(MessagesService service, Map<String, dynamic> f) {
  final card = document.createElement('div') as HTMLDivElement
    ..className = 'messages-item';
  _cardShell(card);

  final head = document.createElement('div') as HTMLDivElement;
  head.style.display = 'flex';
  head.style.justifyContent = 'space-between';
  head.style.gap = '8px';
  final who = document.createElement('strong') as HTMLElement
    ..textContent = '${f['name'] ?? ''} <${f['email'] ?? ''}>'.replaceAll('  ', ' ');
  final badge = document.createElement('span') as HTMLSpanElement
    ..className = 'messages-count'
    ..textContent = (f['is_subscribed'] == true || f['is_subscribed'] == 1)
        ? 'subscribed'
        : 'unsubscribed';
  head.append(who);
  head.append(badge);
  card.appendChild(head);

  final meta = document.createElement('p') as HTMLParagraphElement
    ..className = 'messages-body-text'
    ..textContent =
        '${f['city'] ?? ''} · joined ${(f['join_date'] ?? '').toString().substring(0, 10)}';
  card.appendChild(meta);

  final actions = _actionsRow();
  final id = (f['id'] as num?)?.toInt() ?? 0;
  final subscribed = f['is_subscribed'] == true || f['is_subscribed'] == 1;
  actions.appendChild(_actionBtn(
      subscribed ? 'Unsubscribe' : 'Subscribe',
      () => service.setFanSubscribed(id, !subscribed)));
  actions.appendChild(_actionBtn('Delete', () => service.deleteFan(id)));
  card.appendChild(actions);
  return card;
}

void _renderGroups(MessagesService service, HTMLDivElement body) {
  // Create form
  final form = document.createElement('div') as HTMLDivElement
    ..style.display = 'flex'
    ..style.gap = '6px'
    ..style.padding = '4px 0 8px'
    ..style.flexWrap = 'wrap';
  final nameInput = document.createElement('input') as HTMLInputElement
    ..placeholder = 'Group name'
    ..style.cssText =
        'flex:2;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;';
  final descInput = document.createElement('input') as HTMLInputElement
    ..placeholder = 'Description (optional)'
    ..style.cssText =
        'flex:3;padding:5px 8px;background:var(--bg-secondary,#1a1a1a);border:1px solid var(--border);border-radius:4px;color:inherit;font-size:0.8rem;';
  final createBtn = document.createElement('button') as HTMLButtonElement
    ..type = 'button'
    ..className = 'trellis-btn trellis-btn-sm'
    ..textContent = 'Create';
  createBtn.addEventListener('click', ((Event e) {
    final name = nameInput.value.trim();
    if (name.isEmpty) return;
    service.createFanGroup({
      'name': name,
      'description': descInput.value.trim(),
      'status': 'active',
    });
    nameInput.value = '';
    descInput.value = '';
  }).toJS);
  form.appendChild(nameInput);
  form.appendChild(descInput);
  form.appendChild(createBtn);
  body.appendChild(form);

  if (service.fanGroups.isEmpty) {
    body.appendChild(document.createElement('p') as HTMLElement
      ..className = 'messages-empty'
      ..textContent = 'No fan groups yet.');
    return;
  }

  for (final g in service.fanGroups) {
    final row = document.createElement('div') as HTMLElement
      ..className = 'messages-row';
    final head = document.createElement('div') as HTMLElement
      ..className = 'messages-row-head';
    head.appendChild(document.createElement('strong') as HTMLElement
      ..textContent = (g['name'] ?? '').toString());
    head.appendChild(document.createElement('span') as HTMLElement
      ..className = 'messages-count'
      ..textContent = '${g['member_count'] ?? 0} members');
    row.appendChild(head);
    final meta = document.createElement('div') as HTMLElement
      ..className = 'messages-row-meta'
      ..textContent = [
        g['slug'],
        g['status'],
        (g['description'] ?? '').toString(),
      ].where((e) => '$e'.isNotEmpty).join(' · ');
    row.appendChild(meta);

    final actions = document.createElement('div') as HTMLElement
      ..style.display = 'flex'
      ..style.gap = '6px'
      ..style.marginTop = '6px';
    final status = (g['status'] ?? 'active').toString();
    void action(String label, void Function() fn) {
      final btn = document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className = 'trellis-btn trellis-btn-sm'
        ..textContent = label;
      btn.addEventListener('click', ((Event e) => fn()).toJS);
      actions.appendChild(btn);
    }

    action(status == 'active' ? 'Archive' : 'Activate', () {
      service.updateFanGroup((g['id'] as num).toInt(),
          {'status': status == 'active' ? 'archived' : 'active'});
    });
    action('Delete', () {
      service.deleteFanGroup((g['id'] as num).toInt());
    });
    row.appendChild(actions);
    body.appendChild(row);
  }
}
