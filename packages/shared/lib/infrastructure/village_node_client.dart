import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart';

/// HTTP failure from a [VillageNodeClient] request — carries the status
/// and decoded body so callers can branch on 401/403/429 etc.
class VillageApiError implements Exception {
  VillageApiError(this.status, this.body);
  final int status;
  final Map<String, dynamic> body;
  @override
  String toString() => 'VillageApiError($status)';
}

/// Transport + session for a single village node's social API.
///
/// Village accounts are separate credentials from the Trellis site
/// session, so this client keeps its own token pair in localStorage
/// (keyed by node id) and talks to the node's `/api/*` directly. One
/// instance per selected node — switch nodes by constructing a new
/// client, not by mutating baseUrl.
class VillageNodeClient {
  VillageNodeClient({required String baseUrl, required this.storageKey})
      : _apiBase = '$baseUrl/api';

  final String _apiBase;
  final String storageKey;

  String? token;
  String? _refreshToken;
  Map<String, dynamic>? user;

  bool get isAuthenticated => token != null;

  /// Hydrate the session from localStorage (called once per node
  /// selection, before [validate]).
  void restore() {
    try {
      final raw = window.localStorage.getItem(storageKey);
      if (raw == null) return;
      final s = jsonDecode(raw);
      if (s is Map) {
        token = s['token']?.toString();
        _refreshToken = s['refresh_token']?.toString();
        final u = s['user'];
        user = u is Map ? u.cast<String, dynamic>() : null;
      }
    } catch (_) {}
  }

  void _save(Map<String, dynamic> body) {
    token = body['token']?.toString();
    _refreshToken = body['refresh_token']?.toString();
    final u = body['user'];
    user = u is Map ? u.cast<String, dynamic>() : user;
    if (token != null) {
      window.localStorage.setItem(
          storageKey,
          jsonEncode({
            'token': token,
            'refresh_token': _refreshToken,
            'user': user,
          }));
    }
  }

  void clear() {
    token = null;
    _refreshToken = null;
    user = null;
    window.localStorage.removeItem(storageKey);
  }

  Future<Map<String, dynamic>> req(String method, String path,
      {Map<String, dynamic>? body,
      bool auth = true,
      String? bearer}) async {
    final url = '$_apiBase$path';
    final headers = <String, String>{'Accept': 'application/json'};
    final t = bearer ?? (token != null && auth ? token : null);
    if (t != null) {
      headers['Authorization'] = 'Bearer $t';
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
        completer.completeError(VillageApiError(xhr.status, decoded));
      }
    }).toJS;
    xhr.onerror =
        ((Event _) => completer.completeError(VillageApiError(0, const {})))
            .toJS;
    xhr.send(payload?.toJS);
    return completer.future;
  }

  /// Authenticated request with one refresh-token replay on 401. The
  /// node's refresh contract: the refresh token itself is the bearer.
  Future<Map<String, dynamic>> authReq(String method, String path,
      {Map<String, dynamic>? body}) async {
    try {
      return await req(method, path, body: body);
    } on VillageApiError catch (e) {
      if (e.status != 401 || _refreshToken == null) rethrow;
      final refreshed =
          await req('POST', '/auth/refresh', bearer: _refreshToken);
      _save(refreshed);
      return req(method, path, body: body);
    }
  }

  /// Confirm a restored session is still valid; clears it on failure.
  Future<void> validate() async {
    try {
      final me = await authReq('GET', '/auth/me');
      final u = me['user'];
      if (u is Map) user = u.cast<String, dynamic>();
    } catch (_) {
      clear();
    }
  }

  /// Village credential login — separate from the site session.
  Future<void> login(String email, String password) async {
    final res = await req('POST', '/auth/login',
        body: {'email': email, 'password': password}, auth: false);
    _save(res);
    await validate();
  }

  /// Best-effort server revoke, then drop local state.
  Future<void> logout() async {
    if (token != null) {
      try {
        await req('POST', '/auth/logout', body: const {}, auth: true);
      } catch (_) {}
    }
    clear();
  }
}
