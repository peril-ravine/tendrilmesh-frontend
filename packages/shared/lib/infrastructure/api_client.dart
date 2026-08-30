library trellis_shared.infrastructure.api_client;

import 'dart:convert';
import 'dart:async';
import 'package:web/web.dart';
import 'dart:js_interop';
import '../domain/entities/site_config.dart';
import 'logger.dart';

/// WASM-compliant API client using package:web XMLHttpRequest for fetching configuration
class ApiClient {
  final String _baseUrl;
  String? _token;

  ApiClient({required String baseUrl}) : _baseUrl = baseUrl;

  String? get token => _token;

  set token(String? value) {
    _token = value;
  }

  String get baseUrl => _baseUrl;

  /// Helper to convert XMLHttpRequest lifecycle to a clean, type-safe Future
  Future<String> _makeRequest(String method, String url, {dynamic body}) {
    final completer = Completer<String>();
    final xhr = XMLHttpRequest();

    xhr.open(method, url);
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
      TrellisLogger.apiResponse(url, status);

      if (status >= 200 && status < 300) {
        completer.complete(xhr.responseText);
      } else {
        completer.completeError(Exception('HTTP $status: ${xhr.responseText}'));
      }
    }.toJS; // package:web callback wrapper definition require explicit .toJS cast on listeners

    xhr.onerror = (Event event) {
      TrellisLogger.apiResponse(url, 500, 'Network request failed entirely');
      completer.completeError(
          Exception('Network error occurred on target endpoint context'));
    }.toJS;

    if (body != null) {
      xhr.send(jsonEncode(body).toJS);
    } else {
      xhr.send();
    }

    return completer.future;
  }

  /// Fetch page configuration for current domain and route
  Future<SiteConfig> fetchPageConfig() async {
    final url = '$_baseUrl/page-config';
    TrellisLogger.apiRequest('GET', url);

    try {
      final response = await _makeRequest('GET', url);
      final json = jsonDecode(response) as Map<String, dynamic>;
      return SiteConfig.fromJson(json);
    } catch (e, stackTrace) {
      TrellisLogger.error('Failed to fetch page config', e, stackTrace);
      rethrow;
    }
  }

  /// Fetch full site configuration
  Future<SiteConfig> fetchSiteConfig() async {
    final url = '$_baseUrl/site-config';
    TrellisLogger.apiRequest('GET', url);

    try {
      final response = await _makeRequest('GET', url);
      final json = jsonDecode(response) as Map<String, dynamic>;
      return SiteConfig.fromJson(json);
    } catch (e, stackTrace) {
      TrellisLogger.error('Failed to fetch site config', e, stackTrace);
      rethrow;
    }
  }

  /// Generic GET request returning text response string
  Future<String> get(String endpoint) async {
    final url = '$_baseUrl$endpoint';
    TrellisLogger.apiRequest('GET', url);

    try {
      return await _makeRequest('GET', url);
    } catch (e, stackTrace) {
      TrellisLogger.error('GET request failed', e, stackTrace);
      rethrow;
    }
  }

  /// Generic POST request
  Future<String> post(String endpoint, {Map<String, dynamic>? body}) async {
    final url = '$_baseUrl$endpoint';
    TrellisLogger.apiRequest('POST', url);

    try {
      return await _makeRequest('POST', url, body: body);
    } catch (e, stackTrace) {
      TrellisLogger.error('POST request failed', e, stackTrace);
      rethrow;
    }
  }

  /// Generic PUT request
  Future<String> put(String endpoint, {Map<String, dynamic>? body}) async {
    final url = '$_baseUrl$endpoint';
    TrellisLogger.apiRequest('PUT', url);

    try {
      return await _makeRequest('PUT', url, body: body);
    } catch (e, stackTrace) {
      TrellisLogger.error('PUT request failed', e, stackTrace);
      rethrow;
    }
  }

  /// Generic DELETE request
  Future<String> delete(String endpoint) async {
    final url = '$_baseUrl$endpoint';
    TrellisLogger.apiRequest('DELETE', url);

    try {
      return await _makeRequest('DELETE', url);
    } catch (e, stackTrace) {
      TrellisLogger.error('DELETE request failed', e, stackTrace);
      rethrow;
    }
  }

  /// Upload file using FormData
  Future<String> uploadFile(
      String endpoint, File file, String fieldName) async {
    final url = '$_baseUrl$endpoint';
    TrellisLogger.apiRequest('POST', url);

    final completer = Completer<String>();
    final xhr = XMLHttpRequest();
    final formData = FormData();

    formData.append(fieldName, file);

    xhr.open('POST', url);
    xhr.setRequestHeader('Accept', 'application/json');
    if (_token != null) {
      xhr.setRequestHeader('Authorization', 'Bearer $_token');
    }

    xhr.onload = (Event event) {
      final status = xhr.status;
      TrellisLogger.apiResponse(url, status);

      if (status >= 200 && status < 300) {
        completer.complete(xhr.responseText);
      } else {
        completer.completeError(Exception('HTTP $status: ${xhr.responseText}'));
      }
    }.toJS;

    xhr.onerror = (Event event) {
      TrellisLogger.apiResponse(url, 500, 'Network request failed entirely');
      completer.completeError(
          Exception('Network error occurred on target endpoint context'));
    }.toJS;

    xhr.send(formData);

    return completer.future;
  }

  Future<String> uploadAssetFile(String endpoint, File file, String assetType,
      String assetCategory) async {
    final url = '$_baseUrl$endpoint';
    TrellisLogger.apiRequest('POST', url);

    final completer = Completer<String>();
    final xhr = XMLHttpRequest();
    final formData = FormData();

    // Append exactly what Laravel AssetController validates against
    formData.append('file', file);
    formData.append('asset_type', assetType.toJS);
    formData.append('asset_category', assetCategory.toJS);

    xhr.open('POST', url);
    xhr.setRequestHeader('Accept', 'application/json');
    if (_token != null) {
      xhr.setRequestHeader('Authorization', 'Bearer $_token');
    }

    xhr.onload = (Event event) {
      final status = xhr.status;
      TrellisLogger.apiResponse(url, status);

      if (status >= 200 && status < 300) {
        completer.complete(xhr.responseText);
      } else {
        completer.completeError(Exception('HTTP $status: ${xhr.responseText}'));
      }
    }.toJS;

    xhr.onerror = (Event event) {
      TrellisLogger.apiResponse(url, 500, 'Network request failed entirely');
      completer.completeError(Exception(
          'Network error occurred on target asset multipart upload context'));
    }.toJS;

    xhr.send(formData);
    return completer.future;
  }
}
