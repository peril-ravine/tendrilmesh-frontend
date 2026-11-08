import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

/// Dashboard widget: comment moderation. Admin-gated; backed by
/// /admin/comments (pending/approved/spam filter + approve/reject/delete).
HTMLDivElement initializeCommentsAdminRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '800px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';

  final service = CommentsAdminService();
  service.refresh();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card comments-admin-card $styleClassName';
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
    ..textContent = '💬 Comments');

  final controls = document.createElement('div') as HTMLElement
    ..style.display = 'flex'
    ..style.gap = '6px';
  final filter = document.createElement('select') as HTMLSelectElement
    ..className = 'comments-admin-filter'
    ..style.padding = '2px 6px'
    ..style.background = 'var(--bg-secondary,#1a1a1a)'
    ..style.border = '1px solid var(--border)'
    ..style.borderRadius = '4px'
    ..style.color = 'inherit'
    ..style.fontSize = '0.75rem';
  for (final s in ['pending', 'approved', 'spam', 'all']) {
    filter.appendChild(document.createElement('option') as HTMLOptionElement
      ..value = s
      ..text = s);
  }
  filter.value = service.statusFilter;
  filter.addEventListener('change', ((web.Event e) {
    service.statusFilter = filter.value;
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

  // --- List body ---
  final body = document.createElement('div') as HTMLDivElement;
  body.className = 'trellis-widget-content comments-admin-body';
  body.style.flex = '1';
  body.style.overflowY = 'auto';
  body.style.padding = '8px 12px 12px';
  card.appendChild(body);

  Element _row(Map<String, dynamic> c) {
    final id = (c['id'] as num?)?.toInt() ?? 0;
    final row = document.createElement('div') as HTMLElement
      ..className = 'comments-admin-row';

    final head = document.createElement('div') as HTMLElement
      ..className = 'comments-admin-row-head';
    head.appendChild(document.createElement('strong') as HTMLElement
      ..textContent = '${c['author_name'] ?? 'Anonymous'}');
    head.appendChild(document.createElement('span') as HTMLElement
      ..className = 'comments-admin-target'
      ..textContent = '${c['collection'] ?? ''}/${c['slug'] ?? ''}');
    row.appendChild(head);

    final text = document.createElement('div') as HTMLElement
      ..className = 'comments-admin-row-body'
      ..textContent = '${c['body'] ?? ''}';
    row.appendChild(text);

    final meta = [
      c['created_at'],
      c['status'],
    ].where((e) => e != null && '$e'.isNotEmpty).join(' · ');
    row.appendChild(document.createElement('div') as HTMLElement
      ..className = 'comments-admin-row-meta'
      ..textContent = meta);

    final actions = document.createElement('div') as HTMLElement
      ..className = 'comments-admin-actions';

    void btn(String label, void Function() fn,
        {String cls = 'trellis-btn trellis-btn-sm'}) {
      final b = document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className = cls
        ..textContent = label;
      b.addEventListener('click', ((web.Event e) => fn()).toJS);
      actions.appendChild(b);
    }

    final status = '${c['status'] ?? 'pending'}';
    if (status != 'approved') {
      btn('Approve', () {
        service.setStatus(id, 'approved').then((ok) {
          if (ok) service.refresh();
        });
      });
    }
    if (status != 'spam') {
      btn('Spam', () {
        service.setStatus(id, 'spam').then((ok) {
          if (ok) service.refresh();
        });
      });
    }
    if (status != 'pending') {
      btn('Pending', () {
        service.setStatus(id, 'pending').then((ok) {
          if (ok) service.refresh();
        });
      });
    }
    btn('Delete', () {
      if (web.window.confirm('Delete this comment?')) {
        service.remove(id).then((ok) {
          if (ok) service.refresh();
        });
      }
    }, cls: 'trellis-btn trellis-btn-sm comments-admin-delete');
    row.appendChild(actions);

    return row;
  }

  void render() {
    body.textContent = '';
    if (service.error.isNotEmpty) {
      body.appendChild(document.createElement('p') as HTMLElement
        ..className = 'comments-admin-error'
        ..textContent = service.error);
      return;
    }
    if (service.comments.isEmpty) {
      body.appendChild(document.createElement('p') as HTMLElement
        ..className = 'comments-admin-empty'
        ..textContent = 'No ${service.statusFilter} comments.');
      return;
    }
    for (final c in service.comments) {
      body.appendChild(_row(c));
    }
  }

  service.addListener(render);
  render();

  return card;
}
