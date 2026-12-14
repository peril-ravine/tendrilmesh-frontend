library tendrilmesh_shared.application.domicile_service;

import 'dart:async';

import '../../infrastructure/api_client.dart';
import 'bind_service.dart';
import 'service_locator.dart';

/// The member-space service (Roadmap Workstream P).
///
/// One shared surface for everything the domicile sections need:
/// - the site definition's `domicile` block (views allowlist + home
///   flag), fetched through `/site-config` and cached;
/// - a single [BindService] whose fetcher hits the node's
///   `GET /api/domicile/bind?keys=…` aggregate, so every member view
///   shares one request and the render-on-change rules of Code Guide
///   §6.6 (quiet poll → zero DOM writes) apply to the whole space.
///
/// The service is host-agnostic: the app shell registers its
/// ApiClient in the locator; sections falling back to the meta-tag
/// client still work (same pattern as `nodeApiClient`).
class DomicileService {
  DomicileService._() {
    bind = BindService(fetcher: _fetch);
  }

  static final DomicileService instance = DomicileService._();

  /// The shared bind channel for member keys.
  late final BindService bind;

  ApiClient? _client;
  Map<String, dynamic>? _block;
  Future<Map<String, dynamic>?>? _blockLoad;

  /// A hydrated API client — the app-registered instance when the
  /// shell registered one, else the meta-tag fallback.
  ApiClient? get client {
    if (_client != null) return _client;
    try {
      _client = locator.get<ApiClient>();
      return _client;
    } catch (_) {
      return null;
    }
  }

  /// The member-space bind fetcher: one batched request for every
  /// key currently on screen.
  Future<Map<String, dynamic>> _fetch(Set<String> keys) async {
    final api = client;
    if (api == null) {
      throw StateError('No ApiClient available for the domicile bind channel');
    }
    final data =
        await api.getJson('/domicile/bind?keys=${keys.join(',')}');
    final bd = data['bind_data'];
    if (bd is Map) return bd.cast<String, dynamic>();
    // A 401 while anonymous — surfaces show their sign-in gate.
    throw StateError('bind channel returned no bind_data');
  }

  /// The site definition's `domicile` block (top level or under
  /// `site`), fetched once and cached. Null when the node serves no
  /// config (the kernel always injects a default block, so null here
  /// means "unreachable", not "unconfigured").
  Future<Map<String, dynamic>?> block() {
    return _blockLoad ??= _loadBlock();
  }

  Future<Map<String, dynamic>?> _loadBlock() async {
    final api = client;
    if (api == null) return null;
    try {
      final config = await api.getJson('/site-config');
      final raw = config['domicile'] ??
          (config['site'] is Map
              ? (config['site'] as Map)['domicile']
              : null);
      if (raw is Map) {
        _block = raw.cast<String, dynamic>();
      }
    } catch (_) {
      // Unreachable config — the shell shows its error state; the
      // cached block (if any) stays.
    }
    return _block;
  }

  /// Whether signed-in visitors should be routed here from the
  /// public site (`domicile.home`, default true on injected blocks).
  Future<bool> isHome() async {
    final block = await this.block();
    return (block?['home'] ?? true) != false;
  }

  /// The normalized member views: `{id, label?, requires?}` maps in
  /// declaration order. Site definitions may use bare id strings or
  /// objects — both normalize here.
  Future<List<Map<String, dynamic>>> views() async {
    final block = await this.block();
    final out = <Map<String, dynamic>>[];
    final views = block?['views'];
    if (views is List) {
      for (final v in views) {
        if (v is Map) {
          out.add(v.cast<String, dynamic>());
        } else if (v is String && v.isNotEmpty) {
          out.add({'id': v});
        }
      }
    }
    return out;
  }

  /// Prime + start the shared channel. The app shell calls this once
  /// after mounting; sections register their handlers before it.
  void startPolling({Duration interval = const Duration(seconds: 30)}) {
    bind.startPolling(interval: interval);
  }

  void stopPolling() => bind.stopPolling();

  /// After an imperative mutation (profile save, session revoke,
  /// mark-read), bust the key and pull fresh data.
  Future<void> refreshKey(String key) {
    bind.invalidate(key);
    return bind.refresh(force: true);
  }
}

/// The shared member-space service instance.
DomicileService domicileService() => DomicileService.instance;
