import 'dart:convert';
import 'dart:math';

import 'package:web/web.dart';

import 'village_names.dart';

/// Per-user village avatar preferences — appearance (coat colour, body
/// type) and behaviour toggles (wander while on the dashboard,
/// sleepwalk). Persisted in localStorage and synced to the node via
/// `POST /api/village/prefs`; the node merges them into presence so every
/// client renders the same avatar.
class VillagePrefs {
  VillagePrefs._();

  static const _key = 'trellis.village.prefs';

  /// Body types offered in the avatar editor. Drives proportions in the
  /// first-person renderer.
  static const bodyTypes = ['stocky', 'average', 'tall', 'lanky'];

  static const coatColors = [
    '#b55a4a', '#4a7fb5', '#7a5ab5', '#b59a4a', '#4ab58a', '#b54a8f',
    '#e8c86a', '#8a8a96',
  ];

  static Map<String, dynamic> _defaults() => {
        'name': '',
        'appearance': {'coat': coatColors.first, 'body': 'average'},
        'behaviour': {'wander': false, 'sleepwalk': false},
      };

  /// Decoded prefs memo — load() runs on HUD ticks and presence posts,
  /// and the 'explored' map can hold hundreds of entries, so re-parsing
  /// localStorage JSON each call is waste. Invalidated on every save;
  /// all writes to this key go through [save].
  static Map<String, dynamic>? _cache;

  /// Load prefs from localStorage, merged over defaults.
  static Map<String, dynamic> load() {
    final cached = _cache;
    if (cached != null) return cached;
    try {
      final raw = window.localStorage.getItem(_key);
      if (raw == null || raw.isEmpty) return _defaults();
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return _defaults();
      final base = _defaults();
      final appearance =
          (decoded['appearance'] as Map?)?.cast<String, dynamic>() ?? {};
      final behaviour =
          (decoded['behaviour'] as Map?)?.cast<String, dynamic>() ?? {};
      base['appearance'] = {
        ...base['appearance'] as Map,
        ...appearance,
      };
      base['behaviour'] = {
        ...base['behaviour'] as Map,
        ...behaviour,
      };
      if (decoded['name'] is String) base['name'] = decoded['name'];
      // Preserve extension keys (e.g. 'explored' known-lands map).
      for (final e in decoded.entries) {
        if (!base.containsKey(e.key)) base[e.key] = e.value;
      }
      return _cache = base;
    } catch (_) {
      return _cache = _defaults();
    }
  }

  /// Persist locally. Callers should also [sync] to the node.
  static void save(Map<String, dynamic> prefs) {
    try {
      window.localStorage.setItem(_key, jsonEncode(prefs));
      _cache = prefs;
    } catch (_) {}
  }

  /// The avatar's display name. Empty until [ensureName] runs; callers
  /// that post presence should use [avatarName] so a theme-appropriate
  /// random name is generated and persisted on first use.
  static String avatarName(String themeId) {
    final prefs = load();
    final existing = prefs['name']?.toString() ?? '';
    if (existing.isNotEmpty) return existing;
    final name = VillageNames.random(themeId);
    final next = Map<String, dynamic>.from(prefs)..['name'] = name;
    save(next);
    return name;
  }

  /// Anonymous-visitor identity for village presence. Signed-in users
  /// are keyed by account (`u<id>`) server-side; guests get a stable
  /// per-browser id so strangers don't all share one avatar.
  static String guestId() {
    const key = 'trellis.village.guest';
    try {
      final existing = window.localStorage.getItem(key);
      if (existing != null && existing.isNotEmpty) return existing;
      final id = 'g${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}'
          '${Random().nextInt(0xFFFFFF).toRadixString(36)}';
      window.localStorage.setItem(key, id);
      return id;
    } catch (_) {
      return 'g-anon';
    }
  }

  /// Set an explicit avatar name (empty resets to auto-generated).
  static Map<String, dynamic> withName(
      Map<String, dynamic> prefs, String name) {
    final next = Map<String, dynamic>.from(prefs)..['name'] = name.trim();
    save(next);
    return next;
  }

  /// Convenience mutators used by the settings UI.
  static Map<String, dynamic> withAppearance(
      Map<String, dynamic> prefs, String coat, String body) {
    final next = Map<String, dynamic>.from(prefs);
    next['appearance'] = {'coat': coat, 'body': body};
    save(next);
    return next;
  }

  static Map<String, dynamic> withBehaviour(
      Map<String, dynamic> prefs, String key, bool value) {
    final next = Map<String, dynamic>.from(prefs);
    final behaviour =
        Map<String, dynamic>.from(next['behaviour'] as Map? ?? {});
    behaviour[key] = value;
    next['behaviour'] = behaviour;
    save(next);
    return next;
  }

  /// True when the avatar should wander while the user is on the
  /// dashboard (not inside the village scene).
  /// The avatar's own known map: atlas cells ('v:gx,gy' villages,
  /// 'w:gx,gy' wild tiles) it has visited, keyed to a display label.
  /// Persisted locally — each avatar remembers where it has been.
  static void recordExplored(String key, String label) {
    final prefs = load();
    final raw = prefs['explored'];
    final map = <String, String>{
      if (raw is Map)
        for (final e in raw.entries) '${e.key}': '${e.value}',
    };
    if (map.containsKey(key)) return;
    map[key] = label;
    while (map.length > 400) {
      map.remove(map.keys.first);
    }
    prefs['explored'] = map;
    save(prefs);
  }

  /// How many atlas cells this avatar knows.
  static int exploredCount() {
    final e = load()['explored'];
    return e is Map ? e.length : 0;
  }

  static bool wanderEnabled() =>
      load()['behaviour']?['wander'] == true;

  static bool sleepwalkEnabled() =>
      load()['behaviour']?['sleepwalk'] == true;
}
