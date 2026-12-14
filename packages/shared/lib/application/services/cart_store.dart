import 'dart:convert';

import 'package:web/web.dart';

/// Client-side shopping cart — port of PerilRavine's cart Pinia store.
/// Items persist in localStorage (`tendrilmesh.cart`) as
/// `{id, name, price, image_url, quantity}` where `id` is the merch slug.
class CartStore {
  CartStore._();

  static const String storageKey = 'tendrilmesh.cart';
  static final CartStore instance = CartStore._();

  static const String _changedEvent = 'tendrilmesh:cart-changed';

  List<Map<String, dynamic>> _items = [];
  bool _loaded = false;

  /// Notifies listeners (and dispatches a window event) on every mutation.
  final List<void Function()> _listeners = [];

  List<Map<String, dynamic>> get items {
    _ensureLoaded();
    return List.unmodifiable(_items);
  }

  int get count =>
      items.fold(0, (sum, i) => sum + ((i['quantity'] as num?)?.toInt() ?? 0));

  double get subtotal => items.fold(
      0.0,
      (sum, i) =>
          sum +
          (((i['price'] as num?)?.toDouble() ?? 0) *
              ((i['quantity'] as num?)?.toInt() ?? 0)));

  bool get isEmpty => items.isEmpty;

  void addListener(void Function() listener) => _listeners.add(listener);

  void removeListener(void Function() listener) => _listeners.remove(listener);

  void _notify() {
    for (final l in List.of(_listeners)) {
      l();
    }
    window.dispatchEvent(CustomEvent(_changedEvent));
  }

  void _ensureLoaded() {
    if (_loaded) return;
    _loaded = true;
    try {
      final raw = window.localStorage.getItem(storageKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _items = decoded
              .whereType<Map>()
              .map((e) => e.cast<String, dynamic>())
              .toList();
        }
      }
    } catch (_) {
      _items = [];
    }
  }

  void _persist() {
    window.localStorage.setItem(storageKey, jsonEncode(_items));
  }

  /// Add a product — merges quantity when the slug already exists.
  void add({
    required String id,
    required String name,
    required double price,
    String? imageUrl,
  }) {
    _ensureLoaded();
    final existing =
        _items.where((i) => i['id']?.toString() == id).firstOrNull;
    if (existing != null) {
      existing['quantity'] =
          ((existing['quantity'] as num?)?.toInt() ?? 0) + 1;
    } else {
      _items.add({
        'id': id,
        'name': name,
        'price': price,
        'image_url': imageUrl,
        'quantity': 1,
      });
    }
    _persist();
    _notify();
  }

  void updateQuantity(String id, int quantity) {
    _ensureLoaded();
    final item = _items.where((i) => i['id']?.toString() == id).firstOrNull;
    if (item == null) return;
    item['quantity'] = quantity < 1 ? 1 : quantity;
    _persist();
    _notify();
  }

  void remove(String id) {
    _ensureLoaded();
    _items.removeWhere((i) => i['id']?.toString() == id);
    _persist();
    _notify();
  }

  void clear() {
    _ensureLoaded();
    _items = [];
    _persist();
    _notify();
  }
}
