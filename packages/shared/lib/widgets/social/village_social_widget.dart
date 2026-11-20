import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

/// Village Social widget — the village *social network* client inside
/// the Control dashboard. Distinct from the village game widgets
/// (village_avatar / village_control / village_widget), which render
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

  /// Village session — separate credentials from Control.
  String? _token;
  String? _refreshToken;
  Map<String, dynamic>? _user;
  String _storageKey = '';

  /// Feed state.
  final List<Map<String, dynamic>> _posts = [];
  bool _feedLoading = false;
  String? _error;

  String get _nodeBase =>
      '${_nodes[_nodeIndex]['address']}'.replaceAll(RegExp(r'/+$'), '');
  String get _apiBase => '$_nodeBase/api';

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
    _restoreSession();
    if (_token != null) {
      await _validateSession();
    }
    if (_token == null) {
      _renderLogin();
    } else {
      await refreshFeed();
    }
  }

  void _restoreSession() {
    _storageKey = 'trellis.villageSocial.${_nodes[_nodeIndex]['id']}';
    try {
      final raw = window.localStorage.getItem(_storageKey);
      if (raw == null) return;
      final s = jsonDecode(raw);
      if (s is Map) {
        _token = s['token']?.toString();
        _refreshToken = s['refresh_token']?.toString();
        final u = s['user'];
        _user = u is Map ? u.cast<String, dynamic>() : null;
      }
    } catch (_) {}
  }

  void _saveSession(Map<String, dynamic> body) {
    _token = body['token']?.toString();
    _refreshToken = body['refresh_token']?.toString();
    final u = body['user'];
    _user = u is Map ? u.cast<String, dynamic>() : _user;
    if (_token != null) {
      window.localStorage.setItem(
          _storageKey,
          jsonEncode({
            'token': _token,
            'refresh_token': _refreshToken,
            'user': _user,
          }));
    }
  }

  void _clearSession() {
    _token = null;
    _refreshToken = null;
    _user = null;
    window.localStorage.removeItem(_storageKey);
  }

  // ------------------------------------------------------------------
  // Village HTTP — direct to the node with the village bearer token.
  // ------------------------------------------------------------------

  Future<Map<String, dynamic>> _req(String method, String path,
      {Map<String, dynamic>? body, bool auth = true, String? bearer}) async {
    final url = '$_apiBase$path';
    final headers = <String, String>{'Accept': 'application/json'};
    final token = bearer ?? (_token != null && auth ? _token : null);
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    String? payload;
    if (body != null) {
      headers['Content-Type'] = 'application/json';
      payload = jsonEncode(body);
    }

    final completer = Completer<Map<String, dynamic>>();
    final xhr = XMLHttpRequest();
    xhr.open(method, url);
    headers.forEach((k, v) => xhr.setRequestHeader(k, v));
    xhr.onload = ((Event _) {
      Map<String, dynamic> decoded = const {};
      try {
        final j = jsonDecode(xhr.responseText);
        if (j is Map) decoded = j.cast<String, dynamic>();
      } catch (_) {}
      if (xhr.status >= 200 && xhr.status < 300) {
        completer.complete(decoded);
      } else {
        completer.completeError(_VillageApiError(xhr.status, decoded));
      }
    }).toJS;
    xhr.onerror = ((Event _) => completer
            .completeError(_VillageApiError(0, const {})))
        .toJS;
    xhr.send(payload?.toJS);
    return completer.future;
  }

  /// On 401, try one refresh-token exchange then replay once.
  Future<Map<String, dynamic>> _authReq(String method, String path,
      {Map<String, dynamic>? body}) async {
    try {
      return await _req(method, path, body: body);
    } on _VillageApiError catch (e) {
      if (e.status != 401 || _refreshToken == null) rethrow;
      // Node refresh contract: the refresh token itself is the bearer.
      final refreshed = await _req('POST', '/auth/refresh',
          bearer: _refreshToken);
      _saveSession(refreshed);
      return _req(method, path, body: body);
    }
  }

  Future<void> _validateSession() async {
    try {
      final me = await _authReq('GET', '/auth/me');
      final u = me['user'];
      if (u is Map) _user = u.cast<String, dynamic>();
    } catch (_) {
      _clearSession();
    }
  }

  // ------------------------------------------------------------------
  // Feed
  // ------------------------------------------------------------------

  Future<void> refreshFeed() async {
    if (_token == null || _feedLoading) return;
    _feedLoading = true;
    try {
      final res = await _authReq('GET', '/social/feed?limit=30');
      final posts = res['posts'];
      _posts
        ..clear()
        ..addAll(posts is List
            ? posts
                .whereType<Map>()
                .map((e) => e.cast<String, dynamic>())
                .toList()
            : const []);
      _error = null;
    } on _VillageApiError catch (e) {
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
    if (_token == null || _posts.isEmpty || _feedLoading) return;
    _feedLoading = true;
    try {
      final before = _posts.last['id'];
      final res = await _authReq(
          'GET', '/social/feed?limit=30&before=${before ?? ''}');
      final posts = res['posts'];
      if (posts is List) {
        _posts.addAll(posts
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .where((p) => !_posts.any((x) => x['id'] == p['id'])));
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
    } on _VillageApiError catch (e) {
      _error = e.status == 429
          ? 'Slow down — too many posts this hour.'
          : 'Post failed (${e.status}).';
      _renderApp();
    }
  }

  Future<void> removePost(int id) async {
    try {
      await _authReq('DELETE', '/social/posts/$id');
      _posts.removeWhere((p) => p['id'] == id);
      _renderApp();
    } catch (_) {}
  }

  Future<void> villageLogin(String email, String password) async {
    _renderLoading('Signing in to the village…');
    try {
      final res = await _req('POST', '/auth/login',
          body: {'email': email, 'password': password}, auth: false);
      _saveSession(res);
      await _validateSession();
      await refreshFeed();
    } on _VillageApiError catch (e) {
      final msg = e.status == 401 || e.status == 422
          ? 'Invalid village credentials.'
          : 'Sign-in failed (${e.status}).';
      _renderLogin(error: msg);
    } catch (_) {
      _renderLogin(error: 'Village node unreachable.');
    }
  }

  void villageLogout() {
    // Best-effort server revoke, then drop local state.
    if (_token != null) {
      unawaited(_req('POST', '/auth/logout', body: const {}, auth: true)
          .catchError((_) => <String, dynamic>{}));
    }
    _clearSession();
    _posts.clear();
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
        _nodeIndex = int.tryParse(sel.value) ?? 0;
        _token = null;
        _restoreSession();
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

  void _renderApp() {
    _clear();
    final col = document.createElement('div') as HTMLDivElement
      ..style.cssText = 'flex:1;display:flex;flex-direction:column;min-height:0;';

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
        _nodeIndex = int.tryParse(sel.value) ?? 0;
        _restoreSession();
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
    if (_user != null) {
      final who = document.createElement('span') as HTMLElement
        ..textContent = '${_user!['name'] ?? _user!['email'] ?? 'member'}'
        ..style.cssText = 'font-size:0.78rem;opacity:.7;';
      head.appendChild(who);
    }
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

    if (_error != null) {
      final e = document.createElement('div') as HTMLDivElement
        ..textContent = _error
        ..style.cssText =
            'padding:7px 14px;font-size:0.78rem;color:#e0705f;border-bottom:1px solid var(--border,rgba(128,128,128,0.15));';
      col.appendChild(e);
    }

    // Composer.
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
      unawaited(post(ta.value));
      ta.value = '';
    }).toJS);
    composer.appendChild(ta);
    composer.appendChild(send);
    col.appendChild(composer);

    // Feed.
    final feed = document.createElement('div') as HTMLDivElement
      ..style.cssText = 'flex:1;overflow-y:auto;padding:10px 14px;';
    if (_posts.isEmpty && !_feedLoading) {
      final empty = document.createElement('div') as HTMLDivElement
        ..textContent = 'No posts yet — be the first to share.'
        ..style.cssText = 'text-align:center;opacity:.55;padding:2rem 0;';
      feed.appendChild(empty);
    }
    for (final p in _posts) {
      feed.appendChild(_postCard(p));
    }
    if (_posts.isNotEmpty) {
      final more = document.createElement('button') as HTMLButtonElement
        ..textContent = _feedLoading ? 'Loading…' : 'Load more'
        ..style.cssText =
            'display:block;margin:8px auto;padding:6px 18px;font-size:0.78rem;border-radius:999px;border:1px solid var(--border,rgba(128,128,128,0.3));background:transparent;color:inherit;cursor:pointer;';
      more.addEventListener('click', ((Event _) => unawaited(loadMore())).toJS);
      feed.appendChild(more);
    }
    col.appendChild(feed);
    card.appendChild(col);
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

class _VillageApiError implements Exception {
  _VillageApiError(this.status, this.body);
  final int status;
  final Map<String, dynamic> body;
  @override
  String toString() => 'VillageApiError($status)';
}
