import 'dart:convert';

import 'package:web/web.dart' as web;

import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';

/// A single queued write that could not reach the node (dead zone,
/// offline field work). Replayed in order by [OfflineOutbox.flush].
class QueuedRequest {
  QueuedRequest({
    required this.method,
    required this.endpoint,
    this.body,
    required this.enqueuedAt,
  });

  final String method;
  final String endpoint;
  final Map<String, dynamic>? body;
  final DateTime enqueuedAt;

  Map<String, dynamic> toJson() => {
        'method': method,
        'endpoint': endpoint,
        'body': body,
        'enqueued_at': enqueuedAt.toIso8601String(),
      };

  static QueuedRequest fromJson(Map<String, dynamic> json) => QueuedRequest(
        method: json['method'] as String,
        endpoint: json['endpoint'] as String,
        body: (json['body'] as Map?)?.cast<String, dynamic>(),
        enqueuedAt:
            DateTime.tryParse(json['enqueued_at'] as String? ?? '') ??
                DateTime.now(),
      );
}

/// Client-side offline outbox (H.3 primitive 8, client half).
///
/// Field-report forms call [enqueue] when the node is unreachable;
/// requests persist in localStorage so they survive reloads, and
/// [flush] replays them in order once connectivity returns. Safe to
/// share one instance per app — state is persisted, not in-memory.
class OfflineOutbox {
  OfflineOutbox(this._client, {this.storageKey = defaultStorageKey});

  static const defaultStorageKey = 'tendrilmesh.offline_outbox.v1';

  final ApiClient _client;
  final String storageKey;
  bool _flushing = false;
  List<QueuedRequest>? _items;

  /// Queue a write for later replay. Returns the queued entry.
  QueuedRequest enqueue(String method, String endpoint,
      {Map<String, dynamic>? body}) {
    final entry = QueuedRequest(
      method: method.toUpperCase(),
      endpoint: endpoint,
      body: body,
      enqueuedAt: DateTime.now(),
    );
    queue().add(entry);
    _persist();
    TendrilMeshLogger.info('OfflineOutbox: queued ${entry.method} ${entry.endpoint}');
    return entry;
  }

  int get pendingCount => queue().length;

  List<QueuedRequest> pending() => List.unmodifiable(queue());

  /// Replay queued requests in order. Stops at the first failure so
  /// ordering is preserved; returns (sent, remaining).
  Future<({int sent, int remaining})> flush() async {
    if (_flushing) {
      return (sent: 0, remaining: pendingCount);
    }
    _flushing = true;
    var sent = 0;
    try {
      final items = queue();
      while (items.isNotEmpty) {
        final next = items.first;
        try {
          switch (next.method) {
            case 'POST':
              await _client.post(next.endpoint, body: next.body);
            case 'PUT':
              await _client.put(next.endpoint, body: next.body);
            case 'PATCH':
              await _client.patch(next.endpoint, body: next.body);
            case 'DELETE':
              await _client.delete(next.endpoint);
            default:
              throw UnsupportedError('OfflineOutbox cannot replay ${next.method}');
          }
          items.removeAt(0);
          _persist();
          sent++;
        } catch (e, st) {
          TendrilMeshLogger.error(
              'OfflineOutbox: replay failed for ${next.endpoint}', e, st);
          break;
        }
      }
    } finally {
      _flushing = false;
    }
    return (sent: sent, remaining: pendingCount);
  }

  /// Drop the queue (e.g. user discards unsent reports).
  void clear() {
    queue().clear();
    _persist();
  }

  List<QueuedRequest> queue() {
    final cached = _items;
    if (cached != null) {
      return cached;
    }
    final raw = web.window.localStorage.getItem(storageKey);
    if (raw == null || raw.isEmpty) {
      return _items = [];
    }
    try {
      final decoded = jsonDecode(raw) as List;
      return _items = decoded
          .map((e) => QueuedRequest.fromJson((e as Map).cast<String, dynamic>()))
          .toList();
    } catch (_) {
      return _items = [];
    }
  }

  void _persist() {
    web.window.localStorage.setItem(
        storageKey, jsonEncode(queue().map((e) => e.toJson()).toList()));
  }
}
