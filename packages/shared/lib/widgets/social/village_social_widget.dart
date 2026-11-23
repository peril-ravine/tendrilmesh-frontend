import 'dart:async';
import 'dart:js_interop';

import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

import '../../infrastructure/village_node_client.dart';

/// Village Social widget — the village *social network* client inside
/// the Control dashboard. Distinct from the village game widgets
/// (village_control / village_widget), which render
/// the first-person world; this one is the member social surface:
/// sign in with village credentials, read the feed, post, sign out.
///
/// Village accounts are separate from Trellis-Control accounts, so the
/// widget keeps its own session per node in localStorage and calls the
/// node's `/api/*` directly (nodes emit `Access-Control-Allow-Origin: *`).
///
/// Node discovery goes through Control's village admin API
/// (`/admin/village/nodes`, village-flagged nodes only); with a single
/// village the picker is hidden.
HTMLDivElement initializeVillageSocialRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '640px';
  final String h = config['height'] != null ? '${config['height']}px' : '560px';

  final card = document.createElement('div') as HTMLDivElement
    ..className = 'template-widget village-social'
    ..style.cssText =
        'width:$w;height:$h;overflow:hidden;display:flex;flex-direction:column;'
        'font-size:0.85rem;border:1px solid var(--border,rgba(128,128,128,0.25));'
        'border-radius:12px;background:var(--surface,#1a1a1a);color:var(--text,#eee);';

  final state = _VillageSocialState(card);
  unawaited(state.boot());

  autoRefreshWidget(card, 'village-social', const Duration(seconds: 60),
      state.refreshFeed);

  return card;
}

class _VillageSocialState {
  _VillageSocialState(this.card);

  final HTMLDivElement card;
  final ApiClient _control = locator.get<ApiClient>();

  /// Village node rows from `/admin/village/nodes`.
  List<Map<String, dynamic>> _nodes = const [];
  int _nodeIndex = 0;

  /// Village session — separate credentials from Control, one
  /// [VillageNodeClient] per selected node (transport lives in
  /// infrastructure; this widget owns discovery + rendering only).
  VillageNodeClient? _village;
  String? get _token => _village?.token;
  Map<String, dynamic>? get _user => _village?.user;

  /// Feed state — head page plus accumulated "load more" rows, diffed
  /// by post id so refreshes append/update instead of rebuilding.
  final List<Map<String, dynamic>> _headPosts = [];
  final List<Map<String, dynamic>> _extraPosts = [];
  final Map<int, Element> _postRows = {};
  final Map<int, String> _postSigs = {};
  bool _feedLoading = false;
  String? _error;

  /// Persistent app shell — built once per sign-in; refreshes update
  /// the feed rows in place so the composer draft survives polls.
  HTMLDivElement? _appCol;
  HTMLSpanElement? _userEl;
  HTMLDivElement? _errEl;
  HTMLDivElement? _feedEl;
  HTMLButtonElement? _moreBtn;
  HTMLDivElement? _emptyEl;

  String get _nodeBase =>
      '${_nodes[_nodeIndex]['address']}'.replaceAll(RegExp(r'/+$'), '');

  // ------------------------------------------------------------------
  // Boot / node discovery
  // ------------------------------------------------------------------

  Future<void> boot() async {
    _renderLoading('Finding village nodes…');
    try {
      final res = await _control.getJson('/admin/village/nodes');
      final raw = res['nodes'];
      _nodes = raw is List
          ? raw
              .whereType<Map>()
              .map((e) => e.cast<String, dynamic>())
              .where((n) => (n['address'] ?? '').toString().isNotEmpty)
              .toList()
          : const [];
    } catch (e) {
      _renderError('Could not list village nodes: $e');
      return;
    }
    if (_nodes.isEmpty) {
      _renderError('No village servers online.');
      return;
    }
    _selectNode(0);
    if (_token != null) {
      await _validateSession();
    }
    if (_token == null) {
      _renderLogin();
    } else {
      await refreshFeed();
    }
  }

  /// (Re)create the session client for the selected node and hydrate
  /// any stored credentials.
  void _selectNode(int index) {
    _nodeIndex = index;
    _resetFeed();
    _village = VillageNodeClient(
      baseUrl: _nodeBase,
      storageKey: 'trellis.villageSocial.${_nodes[_nodeIndex]['id']}',
    )..restore();
  }

  void _clearSession() {
    _village?.clear();
    _resetFeed();
  }

  /// Village HTTP — delegated to [VillageNodeClient] (infrastructure).
  Future<Map<String, dynamic>> _authReq(String method, String path,
          {Map<String, dynamic>? body}) =>
      _village!.authReq(method, path, body: body);

  Future<void> _validateSession() => _village!.validate();

  // ------------------------------------------------------------------
  // Feed
  // ------------------------------------------------------------------

  /// All loaded posts in display order: head page, then load-more.
  List<Map<String, dynamic>> get _orderedPosts =>
      [..._headPosts, ..._extraPosts];

  int? _postId(Map<String, dynamic> p) {
    final id = p['id'];
    return id is int ? id : int.tryParse('$id');
  }

  String _postSig(Map<String, dynamic> p) => [
        p['body'],
        p['kind'],
        p['created_at'],
        p['can_delete'],
        p['author'] is Map ? p['author']['name'] : null,
        p['community'] is Map ? p['community']['name'] : null,
      ].join('|');

  /// Drop all feed state — called on node switch and sign-out.
  void _resetFeed() {
    _headPosts.clear();
    _extraPosts.clear();
    _postRows.clear();
    _postSigs.clear();
    _error = null;
  }

  Future<void> refreshFeed() async {
    if (_token == null || _feedLoading) return;
    _feedLoading = true;
    try {
      final res = await _authReq('GET', '/social/feed?limit=30');
      final posts = res['posts'];
      _headPosts
        ..clear()
        ..addAll(posts is List
            ? posts
                .whereType<Map>()
                .map((e) => e.cast<String, dynamic>())
                .toList()
            : const []);
      _error = null;
    } on VillageApiError catch (e) {
      if (e.status == 401) {
        _clearSession();
        _renderLogin(error: 'Session expired — sign in again.');
        return;
      }
      _error = 'Feed unavailable (${e.status}).';
    } catch (e) {
      _error = 'Feed unavailable.';
    } finally {
      _feedLoading = false;
      _renderApp();
    }
  }

  Future<void> loadMore() async {
    final all = _orderedPosts;
    if (_token == null || all.isEmpty || _feedLoading) return;
    _feedLoading = true;
    try {
      final before = all.last['id'];
      final res = await _authReq(
          'GET', '/social/feed?limit=30&before=${before ?? ''}');
      final posts = res['posts'];
      if (posts is List) {
        _extraPosts.addAll(posts
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .where((p) => !_orderedPosts.any((x) => x['id'] == p['id'])));
      }
    } catch (_) {}
    _feedLoading = false;
    _renderApp();
  }

  Future<void> post(String body) async {
    body = body.trim();
    if (body.isEmpty || _token == null) return;
    try {
      await _authReq('POST', '/social/posts', body: {'body': body});
      await refreshFeed();
    } on VillageApiError catch (e) {
      _error = e.status == 429
          ? 'Slow down — too many posts this hour.'
          : 'Post failed (${e.status}).';
      _renderApp();
    }
  }

  Future<void> removePost(int id) async {
    try {
      await _authReq('DELETE', '/social/posts/$id');
      _headPosts.removeWhere((p) => _postId(p) == id);
      _extraPosts.removeWhere((p) => _postId(p) == id);
      _postRows.remove(id)?.remove();
      _postSigs.remove(id);
      _renderApp();
    } catch (_) {}
  }

  Future<void> villageLogin(String email, String password) async {
    _renderLoading('Signing in to the village…');
    try {
      await _village!.login(email, password);
      await refreshFeed();
    } on VillageApiError catch (e) {
      final msg = e.status == 401 || e.status == 422
          ? 'Invalid village credentials.'
          : 'Sign-in failed (${e.status}).';
      _renderLogin(error: msg);
    } catch (_) {
      _renderLogin(error: 'Village node unreachable.');
    }
  }

  void villageLogout() {
    unawaited(_village?.logout());
    _clearSession();
    _renderLogin();
  }

  // ------------------------------------------------------------------
  // Render
  // ------------------------------------------------------------------

  void _clear() {
    card.innerHTML = ''.toJS;
  }

  void _renderLoading(String msg) {
    _clear();
    final el = document.createElement('div') as HTMLDivElement
      ..style.cssText =
          'flex:1;display:flex;align-items:center;justify-content:center;opacity:.7;';
    el.textContent = msg;
    card.appendChild(el);
  }

  void _renderError(String msg) {
    _clear();
    final el = document.createElement('div') as HTMLDivElement
      ..style.cssText =
          'flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:10px;opacity:.8;padding:1rem;text-align:center;';
    final p = document.createElement('p') as HTMLParagraphElement
      ..textContent = msg;
    el.appendChild(p);
    card.appendChild(el);
  }

  void _renderLogin({String? error}) {
    _clear();
    final wrap = document.createElement('div') as HTMLDivElement
      ..style.cssText =
          'flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:10px;padding:1.25rem;';

    final title = document.createElement('div') as HTMLDivElement
      ..textContent = 'Village Social'
      ..style.cssText = 'font-weight:700;font-size:1.05rem;';
    wrap.appendChild(title);

    final sub = document.createElement('div') as HTMLDivElement
      ..textContent =
          'Sign in with your village account — separate from your Control login.'
      ..style.cssText = 'font-size:0.78rem;opacity:.65;text-align:center;max-width:26rem;';
    wrap.appendChild(sub);

    if (_nodes.length > 1) {
      final sel = document.createElement('select') as HTMLSelectElement
        ..style.cssText =
            'padding:5px 8px;font-size:0.8rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;';
      for (var i = 0; i < _nodes.length; i++) {
        final n = _nodes[i];
        final opt = document.createElement('option') as HTMLOptionElement
          ..value = '$i'
          ..text = '${n['display_name']}'
          ..selected = i == _nodeIndex;
        sel.appendChild(opt);
      }
      sel.addEventListener('change', ((Event _) {
        _selectNode(int.tryParse(sel.value) ?? 0);
        _renderLogin();
      }).toJS);
      wrap.appendChild(sel);
    } else {
      final node = document.createElement('div') as HTMLDivElement
        ..textContent = '${_nodes.first['display_name']}'
        ..style.cssText = 'font-size:0.75rem;opacity:.55;';
      wrap.appendChild(node);
    }

    if (error != null) {
      final e = document.createElement('div') as HTMLDivElement
        ..textContent = error
        ..style.cssText = 'color:#e0705f;font-size:0.8rem;';
      wrap.appendChild(e);
    }

    final email = document.createElement('input') as HTMLInputElement
      ..type = 'email'
      ..placeholder = 'Village email'
      ..autocomplete = 'username'
      ..style.cssText = _inputStyle;
    final pass = document.createElement('input') as HTMLInputElement
      ..type = 'password'
      ..placeholder = 'Village password'
      ..autocomplete = 'current-password'
      ..style.cssText = _inputStyle;
    final btn = document.createElement('button') as HTMLButtonElement
      ..textContent = 'Sign in to the village'
      ..className = 'trellis-btn trellis-btn-primary'
      ..style.cssText = 'padding:7px 18px;font-size:0.85rem;cursor:pointer;';

    btn.addEventListener('click', ((Event _) {
      if (email.value.trim().isEmpty || pass.value.isEmpty) return;
      unawaited(villageLogin(email.value.trim(), pass.value));
    }).toJS);

    wrap.appendChild(email);
    wrap.appendChild(pass);
    wrap.appendChild(btn);
    card.appendChild(wrap);
  }

  /// Ensure the persistent app shell exists (built once per card
  /// mount; rebuilt only after a full _clear from another state).
  void _ensureAppShell() {
    if (_appCol != null && _appCol!.isConnected) return;

    final col = document.createElement('div') as HTMLDivElement
      ..style.cssText = 'flex:1;display:flex;flex-direction:column;min-height:0;';
    _appCol = col;

    // Header — village node, signed-in member, controls.
    final head = document.createElement('div') as HTMLDivElement
      ..style.cssText =
          'display:flex;align-items:center;gap:8px;padding:10px 14px;border-bottom:1px solid var(--border,rgba(128,128,128,0.2));flex-wrap:wrap;';
    final name = document.createElement('strong') as HTMLElement
      ..textContent = 'Village Social'
      ..style.cssText = 'font-size:0.9rem;';
    head.appendChild(name);
    if (_nodes.length > 1) {
      final sel = document.createElement('select') as HTMLSelectElement
        ..style.cssText =
            'padding:3px 6px;font-size:0.75rem;border-radius:6px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;';
      for (var i = 0; i < _nodes.length; i++) {
        final n = _nodes[i];
        final opt = document.createElement('option') as HTMLOptionElement
          ..value = '$i'
          ..text = '${n['display_name']}'
          ..selected = i == _nodeIndex;
        sel.appendChild(opt);
      }
      sel.addEventListener('change', ((Event _) {
        final i = int.tryParse(sel.value) ?? 0;
        _selectNode(i);
        if (_token == null) {
          _renderLogin();
        } else {
          unawaited(refreshFeed());
        }
      }).toJS);
      head.appendChild(sel);
    }
    final spacer = document.createElement('span') as HTMLElement
      ..style.cssText = 'flex:1;';
    head.appendChild(spacer);
    final who = document.createElement('span') as HTMLSpanElement
      ..style.cssText = 'font-size:0.78rem;opacity:.7;';
    _userEl = who;
    head.appendChild(who);
    final refresh = document.createElement('button') as HTMLButtonElement
      ..textContent = '↻'
      ..title = 'Refresh feed'
      ..setAttribute('aria-label', 'Refresh feed')
      ..style.cssText =
          'background:none;border:none;color:inherit;cursor:pointer;font-size:0.95rem;padding:2px 6px;opacity:.7;';
    refresh.addEventListener('click', ((Event _) => unawaited(refreshFeed())).toJS);
    head.appendChild(refresh);
    final out = document.createElement('button') as HTMLButtonElement
      ..textContent = 'Sign out'
      ..style.cssText =
          'background:none;border:1px solid var(--border,rgba(128,128,128,0.3));border-radius:6px;color:inherit;cursor:pointer;font-size:0.72rem;padding:3px 9px;opacity:.75;';
    out.addEventListener('click', ((Event _) => villageLogout()).toJS);
    head.appendChild(out);
    col.appendChild(head);

    final err = document.createElement('div') as HTMLDivElement
      ..style.cssText =
          'padding:7px 14px;font-size:0.78rem;color:#e0705f;border-bottom:1px solid var(--border,rgba(128,128,128,0.15));display:none;';
    _errEl = err;
    col.appendChild(err);

    // Composer — persistent so drafts survive polls.
    final composer = document.createElement('div') as HTMLDivElement
      ..style.cssText =
          'display:flex;gap:8px;padding:10px 14px;border-bottom:1px solid var(--border,rgba(128,128,128,0.15));';
    final ta = document.createElement('textarea') as HTMLTextAreaElement
      ..placeholder = 'Share something with the village…'
      ..rows = 2
      ..style.cssText =
          'flex:1;resize:vertical;padding:7px 10px;font-size:0.82rem;border-radius:8px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;font-family:inherit;';
    final send = document.createElement('button') as HTMLButtonElement
      ..textContent = 'Post'
      ..className = 'trellis-btn trellis-btn-primary'
      ..style.cssText = 'align-self:flex-end;padding:7px 16px;font-size:0.82rem;cursor:pointer;';
    send.addEventListener('click', ((Event _) {
      final v = ta.value;
      unawaited(post(v));
      ta.value = '';
    }).toJS);
    composer.appendChild(ta);
    composer.appendChild(send);
    col.appendChild(composer);

    // Feed container — rows are diffed into it by _syncFeed.
    final feed = document.createElement('div') as HTMLDivElement
      ..style.cssText = 'flex:1;overflow-y:auto;padding:10px 14px;';
    _feedEl = feed;
    col.appendChild(feed);
    card.appendChild(col);
  }

  void _renderApp() {
    _ensureAppShell();
    final user = _user;
    _userEl?.textContent =
        user != null ? '${user['name'] ?? user['email'] ?? 'member'}' : '';
    final err = _errEl;
    if (err != null) {
      if (_error != null) {
        err.textContent = _error;
        err.style.display = '';
      } else {
        err.style.display = 'none';
      }
    }
    _syncFeed();
  }

  /// Diff loaded posts into the feed container: unchanged rows keep
  /// their DOM (no flicker, delete buttons stay wired), new posts
  /// insert, vanished posts drop. Head page + load-more rows share
  /// the keyed map; the "Load more" button stays last.
  void _syncFeed() {
    final feed = _feedEl;
    if (feed == null) return;
    final all = _orderedPosts;
    final orderedIds = <int>[];
    for (final p in _headPosts) {
      final id = _postId(p);
      if (id != null) orderedIds.add(id);
    }
    for (final p in _extraPosts) {
      final id = _postId(p);
      if (id != null) orderedIds.add(id);
    }

    // Rebuild only rows whose content signature changed.
    var i = 0;
    for (final p in all) {
      final id = _postId(p);
      if (id == null) continue;
      final sig = _postSig(p);
      var row = _postRows[id];
      if (row == null || _postSigs[id] != sig) {
        row?.remove();
        row = _postCard(p);
        _postRows[id] = row;
        _postSigs[id] = sig;
      }
      // Position: insert before whatever currently occupies slot i
      // (a row, the empty note, or the Load-more button).
      final ref = i < feed.children.length ? feed.children.item(i) : null;
      if (ref != row) {
        feed.insertBefore(row, ref);
      }
      i++;
    }

    // Drop rows no longer present.
    final live = orderedIds.toSet();
    for (final id in _postRows.keys.toList()) {
      if (!live.contains(id)) {
        _postRows.remove(id)?.remove();
        _postSigs.remove(id);
      }
    }

    // Empty state + Load more button.
    if (all.isEmpty && !_feedLoading) {
      if (_emptyEl == null) {
        _emptyEl = document.createElement('div') as HTMLDivElement
          ..textContent = 'No posts yet — be the first to share.'
          ..style.cssText = 'text-align:center;opacity:.55;padding:2rem 0;';
        feed.insertBefore(_emptyEl!, _moreBtn);
      }
    } else {
      _emptyEl?.remove();
      _emptyEl = null;
    }
    if (all.isNotEmpty) {
      if (_moreBtn == null) {
        _moreBtn = document.createElement('button') as HTMLButtonElement
          ..style.cssText =
              'display:block;margin:8px auto;padding:6px 18px;font-size:0.78rem;border-radius:999px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;cursor:pointer;';
        _moreBtn!.addEventListener('click',
            ((Event _) => unawaited(loadMore())).toJS);
        feed.appendChild(_moreBtn!);
      }
      _moreBtn!.textContent = _feedLoading ? 'Loading…' : 'Load more';
    } else {
      _moreBtn?.remove();
      _moreBtn = null;
    }
  }

  HTMLElement _postCard(Map<String, dynamic> p) {
    final el = document.createElement('div') as HTMLDivElement
      ..style.cssText =
          'border:1px solid var(--border,rgba(128,128,128,0.18));border-radius:10px;padding:10px 12px;margin-bottom:9px;';

    final meta = document.createElement('div') as HTMLDivElement
      ..style.cssText =
          'display:flex;align-items:center;gap:8px;margin-bottom:5px;flex-wrap:wrap;';
    final author = p['author'];
    final authorName = author is Map
        ? (author['name'] ?? 'villager').toString()
        : 'villager';
    final nameEl = document.createElement('strong') as HTMLElement
      ..textContent = authorName
      ..style.cssText = 'font-size:0.83rem;';
    meta.appendChild(nameEl);

    final kind = p['kind']?.toString() ?? 'post';
    if (kind != 'post') {
      final chip = document.createElement('span') as HTMLElement
        ..textContent = kind
        ..style.cssText =
            'font-size:0.66rem;text-transform:uppercase;letter-spacing:0.04em;background:rgba(128,128,128,0.15);border-radius:5px;padding:1px 6px;opacity:.8;';
      meta.appendChild(chip);
    }
    final community = p['community'];
    if (community is Map && community['name'] != null) {
      final c = document.createElement('span') as HTMLElement
        ..textContent = 'in ${community['name']}'
        ..style.cssText = 'font-size:0.72rem;opacity:.6;';
      meta.appendChild(c);
    }
    final spacer = document.createElement('span') as HTMLElement
      ..style.cssText = 'flex:1;';
    meta.appendChild(spacer);
    final time = document.createElement('span') as HTMLElement
      ..textContent = _timeAgo(p['created_at']?.toString())
      ..style.cssText = 'font-size:0.7rem;opacity:.55;';
    meta.appendChild(time);
    if (p['can_delete'] == true) {
      final del = document.createElement('button') as HTMLButtonElement
        ..textContent = '✕'
        ..title = 'Delete post'
        ..setAttribute('aria-label', 'Delete post')
        ..style.cssText =
            'background:none;border:none;color:inherit;cursor:pointer;font-size:0.75rem;opacity:.5;padding:0 4px;';
      final id = p['id'];
      if (id != null) {
        del.addEventListener('click',
            ((Event _) => unawaited(removePost(id is int ? id : int.parse('$id')))).toJS);
      }
      meta.appendChild(del);
    }
    el.appendChild(meta);

    final body = document.createElement('div') as HTMLDivElement
      ..textContent = p['body']?.toString() ?? ''
      ..style.cssText = 'white-space:pre-wrap;line-height:1.45;font-size:0.85rem;';
    el.appendChild(body);
    return el;
  }

  static const String _inputStyle =
      'width:100%;box-sizing:border-box;padding:8px 10px;font-size:0.82rem;'
      'border-radius:8px;border:1px solid var(--border,rgba(128,128,128,0.3));'
      'background:transparent;color:inherit;font-family:inherit;';

  String _timeAgo(String? raw) {
    if (raw == null) return '';
    final dt = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
    if (dt == null) return '';
    var diff = DateTime.now().difference(dt.toLocal());
    if (diff.isNegative) diff = Duration.zero;
    if (diff.inMinutes < 1) return 'now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    return '${(diff.inDays / 7).floor()}w';
  }
}
