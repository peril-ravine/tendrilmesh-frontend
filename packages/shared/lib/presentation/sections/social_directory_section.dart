library trellis_shared.presentation.sections.social_directory;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;
import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../widgets/social/social_service.dart';
import '../../widgets/social/social_widgets.dart';
import 'client_portal_common.dart';
import '../../widgets/widget_lifecycle.dart';

/// /social directory — find friends: name search plus pending
/// incoming/outgoing requests. Signed-in only; anonymous visitors
/// get a sign-in nudge.
Element renderSocialDirectorySection(
    Section section, DesignTokens? designTokens) {
  return _SocialDirectory(section).mount();
}

class _SocialDirectory {
  _SocialDirectory(this.section);

  final Section section;
  late final ApiClient _client;
  late final SocialService _service;

  late final HTMLDivElement _wrap;
  late final HTMLDivElement _results;
  late final HTMLParagraphElement _note;
  late final HTMLInputElement _search;
  Timer? _debounce;
  Timer? _poll;

  Element mount() {
    final apiMeta =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiMeta == null) return document.createElement('div');
    _client = ApiClient(baseUrl: apiMeta.content)..initializeFromStorage();
    _service = SocialService(_client);

    _wrap = document.createElement('div') as HTMLDivElement
      ..className = 'social-directory trellis-widget-content';
    _wrap.appendChild(document.createElement('h2') as HTMLHeadingElement
      ..className = 'social-title'
      ..textContent = 'Find friends');
    _note = document.createElement('p') as HTMLParagraphElement
      ..className = 'social-note';
    _search = document.createElement('input') as HTMLInputElement
      ..className = 'social-input'
      ..type = 'search'
      ..placeholder = 'Search by name…';
    _results = document.createElement('div') as HTMLDivElement
      ..className = 'social-results';
    _wrap.appendChild(_note);
    _wrap.appendChild(_search);
    _wrap.appendChild(_results);
    _wrap.appendChild(_blockedPanel());

    _search.onInput.listen((_) {
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 350), () {
        unawaited(_runSearch());
      });
    });

    unawaited(_boot());
    // Pending requests change as friends respond — refresh periodically.
    _poll = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!web.document.hidden) unawaited(_renderRequests());
    });
    onWidgetRemoved(_wrap, () {
      _debounce?.cancel();
      _poll?.cancel();
    });
    return _wrap;
  }

  Future<void> _boot() async {
    try {
      await _service.me();
    } catch (_) {
      _note.textContent = 'Sign in to find friends. ';
      _note.style.display = '';
      _note.appendChild(portalSignInButton(cls: 'social-btn'));
      _search.style.display = 'none';
      _results.textContent = '';
      return;
    }
    _note.style.display = 'none';
    await _renderRequests();
  }

  /// Incoming + outgoing pending requests at the top of the directory.
  Future<void> _renderRequests() async {
    if (!_wrap.isConnected) return;
    final incoming = await _service.follows('followers', status: 'pending');
    final outgoing = await _service.follows('following', status: 'pending');
    if (!_wrap.isConnected) return;
    final rows = <HTMLDivElement>[];
    for (final f in incoming?['follows'] as List? ?? const []) {
      final u = (f is Map ? f['other'] : null) as Map?;
      if (u == null) continue;
      final row = _requestRow(u.cast<String, dynamic>(), true);
      rows.add(row);
    }
    for (final f in outgoing?['follows'] as List? ?? const []) {
      final u = (f is Map ? f['other'] : null) as Map?;
      if (u == null) continue;
      final row = _requestRow(u.cast<String, dynamic>(), false);
      rows.add(row);
    }
    // Requests render above search results — keep them in a dedicated
    // container so searches don't wipe them.
    var host = _results.previousElementSibling as HTMLDivElement?;
    if (host == null || !host.classList.contains('social-requests')) {
      host = document.createElement('div') as HTMLDivElement
        ..className = 'social-requests';
      _results.parentNode?.insertBefore(host, _results);
    }
    host.textContent = '';
    if (rows.isEmpty) return;
    host.append(document.createElement('h3') as HTMLHeadingElement
      ..className = 'social-subhead'
      ..textContent = 'Friend requests');
    for (final r in rows) {
      host.appendChild(r);
    }
  }

  HTMLDivElement _requestRow(Map<String, dynamic> user, bool incoming) {
    final row = document.createElement('div') as HTMLDivElement
      ..className = 'social-result social-request-row';
    row.appendChild(socialUserChip(user));
    final uid = (user['id'] as num?)?.toInt() ?? 0;
    row.appendChild(socialFollowButton(_service, uid,
        incoming ? 'incoming' : 'requested',
        onChanged: (_) => unawaited(_renderRequests())));
    return row;
  }

  /// Collapsible list of blocked users with unblock buttons.
  HTMLDetailsElement _blockedPanel() {
    final det = document.createElement('details') as HTMLDetailsElement
      ..className = 'social-create social-blocked';
    det.append(document.createElement('summary') as HTMLElement
      ..textContent = 'Blocked users');
    final box = document.createElement('div') as HTMLDivElement
      ..className = 'social-friend-picker';
    det.appendChild(box);
    det.addEventListener('toggle', (web.Event _) {
      if (det.open) unawaited(_renderBlocked(box));
    }.toJS);
    return det;
  }

  Future<void> _renderBlocked(HTMLDivElement box) async {
    final users = await _service.blockedUsers();
    if (!box.isConnected) return;
    box.textContent = '';
    if (users.isEmpty) {
      box.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'Nobody blocked.');
      return;
    }
    for (final u in users) {
      final row = document.createElement('div') as HTMLDivElement
        ..className = 'social-result social-request-row';
      row.appendChild(socialUserChip(u));
      final uid = (u['id'] as num?)?.toInt() ?? 0;
      final btn = document.createElement('button') as HTMLButtonElement
        ..className = 'social-btn social-btn-small'
        ..type = 'button'
        ..textContent = 'Unblock';
      btn.addEventListener('click', (web.MouseEvent _) {
        unawaited(() async {
          btn.disabled = true;
          if (await _service.unblockUser(uid)) {
            unawaited(_renderBlocked(box));
          } else {
            btn.disabled = false;
          }
        }());
      }.toJS);
      row.appendChild(btn);
      box.appendChild(row);
    }
  }

  Future<void> _runSearch() async {
    final q = _search.value.trim();
    if (q.length < 2) {
      _results.textContent = '';
      return;
    }
    final users = await _service.directory(q);
    if (!_results.isConnected) return;
    _results.textContent = '';
    if (users.isEmpty) {
      _results.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'social-note'
        ..textContent = 'No one by that name.');
      return;
    }
    for (final u in users) {
      _results.appendChild(_resultRow(u));
    }
  }

  HTMLDivElement _resultRow(Map<String, dynamic> user) {
    final row = document.createElement('div') as HTMLDivElement
      ..className = 'social-result';
    row.appendChild(socialUserChip(user));
    final villages = (user['villages'] as List? ?? const [])
        .whereType<Map>()
        .map((v) => v['name']?.toString() ?? '')
        .where((n) => n.isNotEmpty)
        .take(2)
        .join(', ');
    if (villages.isNotEmpty) {
      row.append(document.createElement('span') as HTMLSpanElement
        ..className = 'social-pick-meta'
        ..textContent = villages);
    }
    final uid = (user['id'] as num?)?.toInt() ?? 0;
    final status = user['follow_status'] as String?;
    row.appendChild(socialFollowButton(_service, uid, status,
        onChanged: (_) => unawaited(_renderRequests())));
    return row;
  }
}
