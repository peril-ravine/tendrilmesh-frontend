library tendrilmesh_shared.infrastructure.api_client;

import 'dart:collection';
import 'dart:convert';
import 'dart:async';
import 'package:web/web.dart';
import 'dart:js_interop';
import '../domain/entities/site_config.dart';
import 'logger.dart';

final _log = TendrilMeshLogger.scope('api');

/// Thrown when a request fails authentication after refresh has been exhausted.
class UnauthorizedException implements Exception {
  final String message;
  UnauthorizedException([this.message = 'Unauthorized']);
  @override
  String toString() => 'UnauthorizedException: $message';
}

/// WASM-compliant API client using package:web XMLHttpRequest for fetching configuration.
///
/// Token model (aligns with control-server Phase 1.8.5):
///   - access token  (short-lived) attached as `Authorization: Bearer`
///   - refresh token (long-lived) exchanged via POST /api/auth/refresh on a 401
///
/// A global 401 interceptor transparently attempts a single token refresh and
/// retries the original request. If refresh fails, [onUnauthorized] fires so the
/// app can clear session state and route to login.
class ApiClient {
  final String _baseUrl;
  String? _token;
  String? _refreshToken;

  /// Invoked when a request is definitively unauthorized (refresh failed/absent).
  /// Apps wire this to clear localStorage + redirect to login.
  void Function()? onUnauthorized;

  /// Guards against concurrent refreshes — the first 401 owns the refresh,
  /// subsequent requests await the same future.
  Completer<bool>? _refreshInFlight;

  /// Outbound request shaping (Workstream X.1): cheap lamp hosts
  /// blacklist aggressive pollers, so XHR bursts are capped — at most
  /// [_maxInFlight] concurrent requests and at least [_minInterval]
  /// between dispatches. Steady-state polls are unaffected; mount-time
  /// bursts queue instead of hammering.
  static const int _maxInFlight = 4;
  static const Duration _minInterval = Duration(milliseconds: 40);

  int _inFlight = 0;
  DateTime _lastDispatch = DateTime.fromMillisecondsSinceEpoch(0);
  final Queue<Completer<void>> _dispatchWaiters = Queue();

  ApiClient({required String baseUrl}) : _baseUrl = baseUrl;

  String? get token => _token;

  set token(String? value) {
    _token = value;
  }

  String? get refreshToken => _refreshToken;

  set refreshToken(String? value) {
    _refreshToken = value;
  }

  String get baseUrl => _baseUrl;

  /// Hydrate tokens from localStorage so the client is authenticated from boot.
  void initializeFromStorage() {
    final storage = window.localStorage;
    _token = storage.getItem('auth_token');
    _refreshToken = storage.getItem('refresh_token');
  }

  /// Persist the current access + refresh tokens to localStorage.
  void persistTokens({String? accessToken, String? refreshToken}) {
    final storage = window.localStorage;
    if (accessToken != null) {
      _token = accessToken;
      storage.setItem('auth_token', accessToken);
    }
    if (refreshToken != null) {
      _refreshToken = refreshToken;
      storage.setItem('refresh_token', refreshToken);
    }
  }

  /// Clear all token state (used on definitive logout / auth failure).
  void clearTokens() {
    _token = null;
    _refreshToken = null;
    final storage = window.localStorage;
    storage.removeItem('auth_token');
    storage.removeItem('refresh_token');
  }

  /// Helper to convert XMLHttpRequest lifecycle to a clean, type-safe Future.
  ///
  /// On a 401 it will (once) attempt a token refresh and retry, unless
  /// [allowRefresh] is false (the refresh call itself passes false to avoid
  /// infinite recursion).
  Future<String> _makeRequest(String method, String url,
      {dynamic body, bool allowRefresh = true}) async {
    try {
      return await _rawRequest(method, url, body: body);
    } on _HttpStatusException catch (e) {
      if (e.status == 401 && allowRefresh) {
        final refreshed = await _attemptRefresh();
        if (refreshed) {
          // Retry once with the new access token.
          return await _rawRequest(method, url, body: body);
        }
        // Refresh failed — surface to the app and throw a typed error.
        onUnauthorized?.call();
        throw UnauthorizedException(e.responseText);
      }
      throw Exception('HTTP ${e.status}: ${e.responseText}');
    }
  }

  /// The bare XHR round-trip. Throws [_HttpStatusException] on non-2xx.
  /// Dispatches pass through the [_maxInFlight]/[_minInterval] gate.
  Future<String> _rawRequest(String method, String url, {dynamic body}) =>
      _throttled(() => _rawRequestNow(method, url, body: body));

  /// Grant a dispatch slot: concurrency cap + minimum spacing between
  /// request starts. Waiters are served in FIFO order by [_pumpDispatch].
  Future<void> _acquireDispatch() {
    final completer = Completer<void>();
    _dispatchWaiters.add(completer);
    _pumpDispatch();

    return completer.future;
  }

  void _pumpDispatch() {
    while (_dispatchWaiters.isNotEmpty && _inFlight < _maxInFlight) {
      final elapsed = DateTime.now().difference(_lastDispatch);
      if (elapsed < _minInterval) {
        Timer(_minInterval - elapsed, _pumpDispatch);
        return;
      }
      _inFlight++;
      _lastDispatch = DateTime.now();
      _dispatchWaiters.removeFirst().complete();
    }
  }

  void _releaseDispatch() {
    _inFlight--;
    _pumpDispatch();
  }

  Future<T> _throttled<T>(Future<T> Function() fn) async {
    await _acquireDispatch();
    try {
      return await fn();
    } finally {
      _releaseDispatch();
    }
  }

  /// The actual XHR round-trip once a dispatch slot is held.
  Future<String> _rawRequestNow(String method, String url, {dynamic body}) {
    final completer = Completer<String>();
    final xhr = XMLHttpRequest();

    xhr.open(method, url);
    xhr.timeout = 30000;
    xhr.setRequestHeader('Accept', 'application/json');
    if (_token != null) {
      xhr.setRequestHeader('Authorization', 'Bearer $_token');
    }

    if (body != null) {
      xhr.setRequestHeader('Content-Type', 'application/json');
    }

    // Capture standard network lifecycle hook natively for WebAssembly
    xhr.onload = (Event event) {
      final status = xhr.status;
      TendrilMeshLogger.apiResponse(url, status);

      if (status >= 200 && status < 300) {
        completer.complete(xhr.responseText);
      } else {
        completer.completeError(
            _HttpStatusException(status, xhr.responseText));
      }
    }.toJS; // package:web callback wrapper definition require explicit .toJS cast on listeners

    xhr.onerror = (Event event) {
      TendrilMeshLogger.apiResponse(url, 500, 'Network request failed entirely');
      completer.completeError(
          Exception('Network error occurred on target endpoint context'));
    }.toJS;

    xhr.ontimeout = (Event event) {
      TendrilMeshLogger.apiResponse(url, 0, 'Request timed out');
      completer.completeError(Exception('Request timed out — please try again.'));
    }.toJS;

    if (body != null) {
      xhr.send(jsonEncode(body).toJS);
    } else {
      xhr.send();
    }

    return completer.future;
  }

  /// Attempt a single token refresh. Concurrent 401s share one refresh.
  /// Returns true if a new access token was obtained.
  Future<bool> _attemptRefresh() {
    if (_refreshInFlight != null) {
      return _refreshInFlight!.future;
    }
    final completer = Completer<bool>();
    _refreshInFlight = completer;

    () async {
      try {
        // Up to two attempts. Other ApiClient instances (other tabs, the
        // public app vs dashboard, widget-scoped clients) share
        // localStorage but hold their own in-memory tokens — a refresh
        // anywhere rotates the server-side refresh token, so always
        // re-read storage and retry once if it changed under us.
        for (var attempt = 0; attempt < 2; attempt++) {
          final stored = window.localStorage.getItem('refresh_token');
          if (stored != null) {
            _refreshToken = stored;
          }
          if (_refreshToken == null) {
            break;
          }
          final tried = _refreshToken;
          try {
            // The refresh token is presented as the bearer for this call.
            final priorAccess = _token;
            _token = _refreshToken;
            final response =
                await _rawRequest('POST', '$_baseUrl/auth/refresh');
            _token = priorAccess; // restored below by persistTokens

            final data = jsonDecode(response) as Map<String, dynamic>;
            persistTokens(
              accessToken: data['token'] as String?,
              refreshToken: data['refresh_token'] as String?,
            );
            _log.info('Access token refreshed');
            completer.complete(true);
            return;
          } catch (_) {
            // Another client may have rotated the token mid-flight —
            // adopt the stored value and retry once.
            final nowStored =
                window.localStorage.getItem('refresh_token');
            if (nowStored != null && nowStored != tried) {
              continue;
            }
            break;
          }
        }
        _log.warn('Token refresh failed');
        clearTokens();
        completer.complete(false);
      } finally {
        _refreshInFlight = null;
      }
    }();

    return completer.future;
  }

  /// Raw body of the most recent `/page-config` response — lets callers
  /// dedupe later fetches of the same endpoint by content, not by parse.
  String? lastPageConfigRaw;

  /// Fetch page configuration for current domain and route
  Future<SiteConfig> fetchPageConfig() async {
    final url = '$_baseUrl/page-config';
    TendrilMeshLogger.apiRequest('GET', url);

    try {
      final response = await _makeRequest('GET', url);
      lastPageConfigRaw = response;
      final json = jsonDecode(response) as Map<String, dynamic>;
      return SiteConfig.fromJson(json);
    } catch (e, stackTrace) {
      _log.error('Failed to fetch page config', e, stackTrace);
      rethrow;
    }
  }

  /// Fetch full site configuration
  Future<SiteConfig> fetchSiteConfig() async {
    final url = '$_baseUrl/site-config';
    TendrilMeshLogger.apiRequest('GET', url);

    try {
      final response = await _makeRequest('GET', url);
      final json = jsonDecode(response) as Map<String, dynamic>;
      return SiteConfig.fromJson(json);
    } catch (e, stackTrace) {
      _log.error('Failed to fetch site config', e, stackTrace);
      rethrow;
    }
  }

  /// Generic GET request returning text response string
  Future<String> get(String endpoint) async {
    final url = '$_baseUrl$endpoint';
    TendrilMeshLogger.apiRequest('GET', url);

    try {
      return await _makeRequest('GET', url);
    } catch (e, stackTrace) {
      _log.error('GET request failed', e, stackTrace);
      rethrow;
    }
  }

  /// Generic POST request
  Future<String> post(String endpoint, {Map<String, dynamic>? body}) async {
    final url = '$_baseUrl$endpoint';
    TendrilMeshLogger.apiRequest('POST', url);

    try {
      return await _makeRequest('POST', url, body: body);
    } catch (e, stackTrace) {
      _log.error('POST request failed', e, stackTrace);
      rethrow;
    }
  }

  /// Generic PUT request
  Future<String> put(String endpoint, {Map<String, dynamic>? body}) async {
    final url = '$_baseUrl$endpoint';
    TendrilMeshLogger.apiRequest('PUT', url);

    try {
      return await _makeRequest('PUT', url, body: body);
    } catch (e, stackTrace) {
      _log.error('PUT request failed', e, stackTrace);
      rethrow;
    }
  }

  /// Generic PATCH request
  Future<String> patch(String endpoint, {Map<String, dynamic>? body}) async {
    final url = '$_baseUrl$endpoint';
    TendrilMeshLogger.apiRequest('PATCH', url);

    try {
      return await _makeRequest('PATCH', url, body: body);
    } catch (e, stackTrace) {
      _log.error('PATCH request failed', e, stackTrace);
      rethrow;
    }
  }

  /// Generic DELETE request
  Future<String> delete(String endpoint) async {
    final url = '$_baseUrl$endpoint';
    TendrilMeshLogger.apiRequest('DELETE', url);

    try {
      return await _makeRequest('DELETE', url);
    } catch (e, stackTrace) {
      _log.error('DELETE request failed', e, stackTrace);
      rethrow;
    }
  }

  /// Upload file using FormData. [fields] are appended as extra text
  /// parts alongside the file (e.g. title, share flags).
  Future<String> uploadFile(
      String endpoint, File file, String fieldName,
      {Map<String, String>? fields}) async {
    final url = '$_baseUrl$endpoint';
    TendrilMeshLogger.apiRequest('POST', url);

    final completer = Completer<String>();
    final xhr = XMLHttpRequest();
    final formData = FormData();

    formData.append(fieldName, file);
    fields?.forEach((key, value) {
      formData.append(key, value.toJS);
    });

    xhr.open('POST', url);
    xhr.timeout = 120000;
    xhr.setRequestHeader('Accept', 'application/json');
    if (_token != null) {
      xhr.setRequestHeader('Authorization', 'Bearer $_token');
    }

    xhr.onload = (Event event) {
      final status = xhr.status;
      TendrilMeshLogger.apiResponse(url, status);

      if (status >= 200 && status < 300) {
        completer.complete(xhr.responseText);
      } else {
        completer.completeError(Exception('HTTP $status: ${xhr.responseText}'));
      }
    }.toJS;

    xhr.onerror = (Event event) {
      TendrilMeshLogger.apiResponse(url, 500, 'Network request failed entirely');
      completer.completeError(
          Exception('Network error occurred on target endpoint context'));
    }.toJS;

    xhr.ontimeout = (Event event) {
      TendrilMeshLogger.apiResponse(url, 0, 'Upload timed out');
      completer.completeError(Exception('Upload timed out — please try again.'));
    }.toJS;

    xhr.send(formData);

    return completer.future;
  }

  Future<String> uploadAssetFile(String endpoint, File file, String assetType,
      String assetCategory) async {
    final url = '$_baseUrl$endpoint';
    TendrilMeshLogger.apiRequest('POST', url);

    final completer = Completer<String>();
    final xhr = XMLHttpRequest();
    final formData = FormData();

    // Append exactly what Laravel AssetController validates against
    formData.append('file', file);
    formData.append('asset_type', assetType.toJS);
    formData.append('asset_category', assetCategory.toJS);

    xhr.open('POST', url);
    xhr.timeout = 120000;
    xhr.setRequestHeader('Accept', 'application/json');
    if (_token != null) {
      xhr.setRequestHeader('Authorization', 'Bearer $_token');
    }

    xhr.onload = (Event event) {
      final status = xhr.status;
      TendrilMeshLogger.apiResponse(url, status);

      if (status >= 200 && status < 300) {
        completer.complete(xhr.responseText);
      } else {
        completer.completeError(Exception('HTTP $status: ${xhr.responseText}'));
      }
    }.toJS;

    xhr.onerror = (Event event) {
      TendrilMeshLogger.apiResponse(url, 500, 'Network request failed entirely');
      completer.completeError(Exception(
          'Network error occurred on target asset multipart upload context'));
    }.toJS;

    xhr.ontimeout = (Event event) {
      TendrilMeshLogger.apiResponse(url, 0, 'Upload timed out');
      completer.completeError(Exception('Upload timed out — please try again.'));
    }.toJS;

    xhr.send(formData);
    return completer.future;
  }

  // ---------------------------------------------------------------------------
  // Typed helpers for Phase 1–3 endpoints.
  //
  // These return decoded JSON (Map or List) so callers/services don't repeat
  // jsonDecode. All go through the interceptor-aware get/post/put/delete above.
  // ---------------------------------------------------------------------------

  /// GET returning a decoded JSON object.
  Future<Map<String, dynamic>> getJson(String endpoint) async {
    final raw = await get(endpoint);
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  /// GET returning a decoded JSON array.
  Future<List<dynamic>> getJsonList(String endpoint) async {
    final raw = await get(endpoint);
    return jsonDecode(raw) as List<dynamic>;
  }

  /// POST returning a decoded JSON object.
  Future<Map<String, dynamic>> postJson(String endpoint,
      {Map<String, dynamic>? body}) async {
    final raw = await post(endpoint, body: body);
    final data = jsonDecode(raw) as Map<String, dynamic>;
    // Auth endpoints (login/register via declarative data-post forms on
    // public pages) return a session — persist it like AuthService does.
    if (data['token'] is String && data['refresh_token'] is String) {
      persistTokens(
        accessToken: data['token'] as String,
        refreshToken: data['refresh_token'] as String,
      );
      if (data['user'] is Map) {
        window.localStorage
            .setItem('current_user', jsonEncode(data['user']));
      }
    }
    return data;
  }

  /// PUT returning a decoded JSON object.
  Future<Map<String, dynamic>> putJson(String endpoint,
      {Map<String, dynamic>? body}) async {
    final raw = await put(endpoint, body: body);
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  /// PATCH returning a decoded JSON object.
  Future<Map<String, dynamic>> patchJson(String endpoint,
      {Map<String, dynamic>? body}) async {
    final raw = await patch(endpoint, body: body);
    return jsonDecode(raw) as Map<String, dynamic>;
  }
}

/// Internal carrier so the interceptor can inspect the HTTP status without
/// parsing exception message strings.
class _HttpStatusException implements Exception {
  final int status;
  final String responseText;
  _HttpStatusException(this.status, this.responseText);
  @override
  String toString() => 'HTTP $status: $responseText';
}

/// Extract a human-readable message from an [ApiClient] HTTP failure
/// (`Exception('HTTP <status>: <json body>')`). Prefers the server's
/// `message`, then the first `errors` field message (422 validation),
/// then a generic fallback. Rate-limit (429) responses get a friendly
/// message. Use this in every form catch block instead of showing a
/// blanket "something went wrong".
String apiErrorMessage(
  Object error, [
  String fallback = 'Something went wrong. Please try again.',
]) {
  final msg = error.toString();
  if (msg.contains('429')) {
    return 'Too many attempts — please wait a minute and try again.';
  }
  final jsonStart = msg.indexOf('{');
  if (jsonStart >= 0) {
    try {
      final data = jsonDecode(msg.substring(jsonStart)) as Map<String, dynamic>;
      final serverMsg = data['message'] ?? data['error'];
      if (serverMsg is String && serverMsg.isNotEmpty) return serverMsg;
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty && first.first is String) {
          return first.first as String;
        }
        if (first is String && first.isNotEmpty) return first;
      }
    } catch (_) {}
  }
  return fallback;
}
