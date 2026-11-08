import 'package:trellis_shared/trellis_shared.dart';

/// Backs the generic dashboard "content admin" widget: CRUD over a
/// `/content/{collection}` items collection (blog, projects, events,
/// gallery, merch, statuses, ...). `?all=1` returns every status —
/// admin-gated server-side.
class ContentAdminService {
  ContentAdminService(this.collection);

  final String collection;
  List<Map<String, dynamic>> items = [];
  String filter = '';
  String error = '';

  final List<void Function()> _listeners = [];

  void addListener(void Function() listener) => _listeners.add(listener);

  void updateFilter(String value) {
    filter = value;
    _notify();
  }

  void _notify() {
    for (final l in List.of(_listeners)) {
      l();
    }
  }

  List<Map<String, dynamic>> get visible {
    if (filter.isEmpty) return items;
    final q = filter.toLowerCase();
    return items.where((item) {
      final hay = [
        item['title'],
        item['name'],
        item['slug'],
        item['excerpt'],
        item['content'],
        item['body'],
      ].map((e) => '$e').join(' ').toLowerCase();
      return hay.contains(q);
    }).toList();
  }

  Future<void> refresh() async {
    error = '';
    try {
      final api = locator.get<ApiClient>();
      final data = await api.getJson('/content/$collection?all=1');
      final raw = data['items'];
      items = raw is List
          ? [
              for (final i in raw)
                if (i is Map) i.cast<String, dynamic>(),
            ]
          : const [];
    } catch (e) {
      error = 'Failed to load $collection';
      TrellisLogger.error('ContentAdminService($collection).refresh failed', e);
    }
    _notify();
  }

  /// Create (slug == null) or update one item. The payload is the full
  /// item object — the API upserts by slug.
  Future<bool> save(Map<String, dynamic> payload, String? slug) async {
    try {
      final api = locator.get<ApiClient>();
      if (slug == null || slug.isEmpty) {
        payload.remove('slug');
        await api.postJson('/content/$collection', body: payload);
      } else {
        payload['slug'] = slug;
        await api.putJson(
            '/content/$collection/${Uri.encodeComponent(slug)}',
            body: payload);
      }
      return true;
    } catch (e) {
      TrellisLogger.error('content save failed: $collection', e);
      return false;
    }
  }

  Future<bool> remove(String slug) async {
    try {
      await locator
          .get<ApiClient>()
          .delete('/content/$collection/${Uri.encodeComponent(slug)}');
      return true;
    } catch (e) {
      TrellisLogger.error('content delete failed: $collection/$slug', e);
      return false;
    }
  }
}
