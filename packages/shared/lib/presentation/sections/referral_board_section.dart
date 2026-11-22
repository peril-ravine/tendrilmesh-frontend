library trellis_shared.presentation.sections.referral_board;

import 'dart:async';
import 'dart:convert';

import 'package:web/web.dart';
import 'dart:js_interop';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import 'client_portal_common.dart' show showPortalSignIn;

/// Village referral board — villagers post "seeking" or "offering"
/// cards for referrals (a client looking for a specialist, a
/// practitioner offering to take referrals).
///
/// Backed by `/api/village/referrals` on the node kernel. Public read;
/// posting needs village membership (sojourner+). Content keys:
/// `title`, `subtitle`, `village` (slug override).
Element renderReferralBoardSection(
    Section section, DesignTokens? designTokens) {
  return _ReferralBoard(section).mount();
}

class _ReferralBoard {
  _ReferralBoard(this.section);

  final Section section;
  late final ApiClient _client;
  late final HTMLElement _container;
  Map<String, dynamic> _me = const {};
  int _myUserId = 0;

  Element mount() {
    final content = _content();
    _container = document.createElement('div') as HTMLElement
      ..className = 'referral-board trellis-widget-content';

    final header = document.createElement('div') as HTMLElement
      ..className = 'referral-board-header';
    final title = content['title']?.toString() ?? 'Referral board';
    header.appendChild(document.createElement('h2') as HTMLElement
      ..className = 'referral-board-title'
      ..textContent = title);
    final subtitle = content['subtitle']?.toString() ??
        'Villagers looking for — or offering — referrals.';
    if (subtitle.isNotEmpty) {
      header.appendChild(document.createElement('p') as HTMLElement
        ..className = 'referral-board-subtitle'
        ..textContent = subtitle);
    }
    _container.appendChild(header);

    final board = document.createElement('div') as HTMLElement
      ..className = 'referral-board-body';
    final note = document.createElement('p') as HTMLElement
      ..className = 'referral-board-note'
      ..textContent = 'Loading the board…';
    board.appendChild(note);
    _container.appendChild(board);

    final apiMeta =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiMeta == null) {
      note.textContent = 'The referral board is unavailable.';
      return _container;
    }
    _client = ApiClient(baseUrl: apiMeta.content)..initializeFromStorage();
    final rawUser = window.localStorage.getItem('current_user');
    if (rawUser != null && rawUser.isNotEmpty) {
      try {
        final stored = jsonDecode(rawUser);
        if (stored is Map) {
          _myUserId = (stored['id'] as num?)?.toInt() ?? 0;
        }
      } catch (_) {}
    }

    unawaited(_load(content));
    return _container;
  }

  Map<String, dynamic> _content() {
    return section.content is Map
        ? (section.content as Map).cast<String, dynamic>()
        : <String, dynamic>{};
  }

  String _qs(Map<String, dynamic> content) {
    final village = content['village']?.toString();
    return village == null || village.isEmpty
        ? ''
        : '?village=${Uri.encodeQueryComponent(village)}';
  }

  Future<void> _load(Map<String, dynamic> content) async {
    final board = _container.querySelector('.referral-board-body') as HTMLElement?;
    if (board == null) return;
    final note = board.querySelector('.referral-board-note');
    try {
      // Membership state decides whether the post form appears.
      if (_client.token != null) {
        try {
          _me = await _client.getJson('/village/me${_qs(content)}');
        } catch (_) {
          _me = const {};
        }
      }
      final data = await _client.getJson('/village/referrals${_qs(content)}');
      if (!_container.isConnected) return;
      note?.remove();
      _renderBoard(board, (data['referrals'] as List?) ?? []);
      _renderComposer(board, content);
    } catch (_) {
      if (note != null) {
        note.textContent =
            'The referral board is offline right now — the rest of the site is still up.';
      }
    }
  }

  int get _roleRank => (_me['role_rank'] as num?)?.toInt() ?? 0;

  void _renderBoard(HTMLElement board, List<dynamic> referrals) {
    final open = referrals
        .where((r) => (r as Map)['status'] == 'open')
        .toList();
    final resolved = referrals
        .where((r) => (r as Map)['status'] != 'open')
        .toList();

    final seeking = open
        .where((r) => (r as Map)['kind'] == 'seeking')
        .toList();
    final offering = open
        .where((r) => (r as Map)['kind'] != 'seeking')
        .toList();

    if (referrals.isEmpty) {
      board.appendChild(_el('p', 'referral-board-empty',
          'No referrals yet — be the first to post one.'));
      return;
    }

    board.appendChild(_group('Seeking referrals', seeking, 'seeking'));
    board.appendChild(_group('Offering referrals', offering, 'offering'));
    if (resolved.isNotEmpty) {
      final details = document.createElement('details') as HTMLElement
        ..className = 'referral-board-resolved';
      details.appendChild(document.createElement('summary') as HTMLElement
        ..textContent = 'Resolved (${resolved.length})');
      for (final raw in resolved) {
        details.appendChild(_card((raw as Map).cast<String, dynamic>()));
      }
      board.appendChild(details);
    }
  }

  HTMLElement _group(String label, List<dynamic> items, String kind) {
    final wrap = document.createElement('div') as HTMLElement
      ..className = 'referral-board-group referral-board-$kind';
    wrap.appendChild(document.createElement('h3') as HTMLElement
      ..className = 'referral-board-group-title'
      ..textContent = label);
    if (items.isEmpty) {
      wrap.appendChild(_el('p', 'referral-board-empty', 'Nothing here yet.'));
    } else {
      for (final raw in items) {
        wrap.appendChild(_card((raw as Map).cast<String, dynamic>()));
      }
    }
    return wrap;
  }

  HTMLElement _card(Map<String, dynamic> r) {
    final card = document.createElement('article') as HTMLElement
      ..className = 'referral-card referral-card-${r['kind'] ?? 'seeking'}';
    final head = document.createElement('div') as HTMLElement
      ..className = 'referral-card-head';
    head.appendChild(document.createElement('strong') as HTMLElement
      ..className = 'referral-card-title'
      ..textContent = r['title']?.toString() ?? '');
    final status = r['status']?.toString() ?? 'open';
    if (status != 'open') {
      head.appendChild(document.createElement('span') as HTMLElement
        ..className = 'referral-card-status referral-card-status-$status'
        ..textContent = status);
    }
    card.appendChild(head);
    final body = r['body']?.toString() ?? '';
    if (body.isNotEmpty) {
      card.appendChild(_el('p', 'referral-card-body', body));
    }
    final contact = r['contact']?.toString() ?? '';
    if (contact.isNotEmpty) {
      card.appendChild(_el('p', 'referral-card-contact', 'Contact: $contact'));
    }
    final meta = document.createElement('p') as HTMLElement
      ..className = 'referral-card-meta'
      ..textContent =
          '${r['author_name'] ?? 'villager'} · ${_dayLabel(r['created_at']?.toString())}';
    card.appendChild(meta);
    _maybeCardActions(card, r);
    return card;
  }

  void _maybeCardActions(HTMLElement card, Map<String, dynamic> r) {
    final authorId = (r['author_user_id'] as num?)?.toInt() ?? 0;
    final isAuthor = _myUserId > 0 && authorId == _myUserId;
    final canModerate = _roleRank >= 3; // steward+
    if (!isAuthor && !canModerate) return;

    final row = document.createElement('div') as HTMLElement
      ..className = 'referral-card-actions';
    void action(String label, String method, Map<String, dynamic>? body,
        String confirmText) {
      final btn = document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className = 'referral-card-action'
        ..textContent = label;
      btn.onClick.listen((_) async {
        if (confirmText.isNotEmpty &&
            !window.confirm(confirmText)) {
          return;
        }
        try {
          if (method == 'DELETE') {
            await _client.delete(
                '/village/referrals/${r['id']}${_qs(_content())}');
          } else {
            await _client.patchJson(
                '/village/referrals/${r['id']}${_qs(_content())}',
                body: body ?? const {});
          }
          unawaited(_reload());
        } catch (_) {
          window.alert('Could not update the referral — please try again.');
        }
      });
      row.appendChild(btn);
    }

    final status = r['status']?.toString() ?? 'open';
    if (status == 'open') {
      action('Mark filled', 'PATCH', {'status': 'filled'}, '');
      action('Close', 'PATCH', {'status': 'closed'}, '');
    } else {
      action('Reopen', 'PATCH', {'status': 'open'}, '');
    }
    if (isAuthor) {
      action('Delete', 'DELETE', null, 'Delete this referral?');
    }
    card.appendChild(row);
  }

  void _renderComposer(HTMLElement board, Map<String, dynamic> content) {
    if (_client.token == null) {
      final p = _el('p', 'referral-board-note',
          'Sign in and join the village to post a referral.');
      final link = document.createElement('button') as HTMLButtonElement
        ..type = 'button'
        ..className = 'cta-button'
        ..textContent = 'Sign in / Join the village';
      link.onClick.listen((_) => showPortalSignIn());
      board.appendChild(p);
      board.appendChild(link);
      return;
    }
    if (_roleRank < 1) {
      board.appendChild(_el('p', 'referral-board-note',
          'Join the village to post a referral — see the Village page.'));
      return;
    }

    final details = document.createElement('details') as HTMLElement
      ..className = 'referral-board-composer';
    details.appendChild(document.createElement('summary') as HTMLElement
      ..textContent = 'Post a referral');
    board.appendChild(details);

    final kind = document.createElement('select') as HTMLSelectElement
      ..className = 'referral-board-input';
    for (final opt in ['seeking', 'offering']) {
      final o = document.createElement('option') as HTMLOptionElement
        ..value = opt
        ..textContent = opt == 'seeking' ? 'Seeking' : 'Offering';
      kind.appendChild(o);
    }
    final title = document.createElement('input') as HTMLInputElement
      ..className = 'referral-board-input'
      ..placeholder = 'Short title — e.g. "Seeking craniosacral therapist"';
    final body = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'referral-board-input referral-board-body'
      ..rows = 3
      ..placeholder = 'Details (optional)';
    final contact = document.createElement('input') as HTMLInputElement
      ..className = 'referral-board-input'
      ..placeholder = 'How to reach you (optional)';
    final error = _el('p', 'referral-board-error', '');
    error.style.display = 'none';
    final btn = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'cta-button'
      ..textContent = 'Post referral';

    btn.onClick.listen((_) async {
      if (title.value.trim().isEmpty) {
        error.textContent = 'A title is required.';
        error.style.display = '';
        return;
      }
      btn.disabled = true;
      try {
        await _client.postJson('/village/referrals${_qs(content)}', body: {
          'kind': kind.value,
          'title': title.value.trim(),
          'body': body.value.trim(),
          'contact': contact.value.trim(),
        });
        unawaited(_reload());
      } catch (e) {
        error.textContent = e.toString().contains('403')
            ? 'Only villagers can post — join the village first.'
            : 'Could not post — please try again.';
        error.style.display = '';
        btn.disabled = false;
      }
    });

    for (final el in [kind, title, body, contact, error, btn]) {
      details.appendChild(el);
    }
  }

  Future<void> _reload() async {
    final body = _container.querySelector('.referral-board-body');
    if (body == null) return;
    body.innerHTML = ''.toJS;
    (body as HTMLElement).appendChild(
        _el('p', 'referral-board-note', 'Loading the board…'));
    await _load(_content());
  }

  String _dayLabel(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    final d = DateTime.tryParse(iso.replaceFirst(' ', 'T'))?.toLocal();
    if (d == null) return iso;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[d.month - 1]} ${d.day}';
  }

  HTMLElement _el(String tag, String className, String text) {
    final el = document.createElement(tag) as HTMLElement;
    el.className = className;
    el.textContent = text;
    return el;
  }
}
