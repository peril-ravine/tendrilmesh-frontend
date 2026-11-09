import 'dart:convert';

import 'package:web/web.dart';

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
        'appearance': {'coat': coatColors.first, 'body': 'average'},
        'behaviour': {'wander': false, 'sleepwalk': false},
      };

  /// Load prefs from localStorage, merged over defaults.
  static Map<String, dynamic> load() {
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
      return base;
    } catch (_) {
      return _defaults();
    }
  }

  /// Persist locally. Callers should also [sync] to the node.
  static void save(Map<String, dynamic> prefs) {
    try {
      window.localStorage.setItem(_key, jsonEncode(prefs));
    } catch (_) {}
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
  static bool wanderEnabled() =>
      load()['behaviour']?['wander'] == true;

  static bool sleepwalkEnabled() =>
      load()['behaviour']?['sleepwalk'] == true;
}
