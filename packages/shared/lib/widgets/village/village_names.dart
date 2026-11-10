import 'dart:math';

/// Theme-flavoured avatar names. Each village theme has its own pool so a
/// fairy village populates with willow-and-ember types while a meadow
/// village gets bramble-and-hazel types. Names are picked at random once
/// and persisted in [VillagePrefs]; players can override them in the
/// dashboard avatar editor.
class VillageNames {
  VillageNames._();

  static const _fairy = [
    'Willow', 'Ember', 'Luna', 'Sorrel', 'Thistle', 'Briar', 'Moth',
    'Pip', 'Fern', 'Aster', 'Clover', 'Rowan', 'Sedge', 'Tansy',
    'Wren', 'Ivy', 'Hazel', 'Marigold', 'Nightshade', 'Poppy',
  ];

  static const _gnome = [
    'Bramble', 'Hazel', 'Pike', 'Tock', 'Burdock', 'Cob', 'Nettle',
    'Sorrel', 'Tansy', 'Wisp', 'Barley', 'Clover', 'Dock', 'Fennel',
    'Gorse', 'Hollis', 'Jasper', 'Kestrel', 'Lichen', 'Moss',
  ];

  static const _generic = [
    'Ash', 'Birch', 'Cedar', 'Dove', 'Elm', 'Finch', 'Gale', 'Holly',
    'Iris', 'Jay', 'Kestrel', 'Lark', 'Maple', 'Newt', 'Otter', 'Quill',
    'Robin', 'Sparrow', 'Thorne', 'Vale',
  ];

  /// Pick a random name for [themeId] ('fairy', 'meadow', ...). Unknown
  /// themes fall back to the generic pool.
  static String random(String themeId, [int? seed]) {
    final pool = switch (themeId) {
      'fairy' => _fairy,
      'meadow' || 'forest' || 'garden' => _gnome,
      _ => _generic,
    };
    final rng = seed == null ? Random() : Random(seed);
    return pool[rng.nextInt(pool.length)];
  }
}
