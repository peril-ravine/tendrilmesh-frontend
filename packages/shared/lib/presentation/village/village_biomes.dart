/// Rural surround tiles: deterministic biome assignment for non-village
/// atlas cells. Every client generates identical countryside from the
/// cell coordinates alone — no server state required.
library;

/// Biome ids in priority order for hash lookup.
const wildBiomes = [
  'meadow',
  'forest',
  'farm',
  'swamp',
  'mountain',
  'desert',
];

/// Stable integer hash of a grid cell (+ optional salt). Same inputs
/// always produce the same value on every platform.
int wildHash(int gx, int gy, [int salt = 0]) {
  var h = gx * 0x8da6b343 ^ gy * 0xd8163841 ^ salt * 0x9e3779b9;
  h = (h ^ (h >> 16)) * 0x45d9f3b;
  h = (h ^ (h >> 16)) * 0x45d9f3b;
  h ^= h >> 16;
  return h.abs();
}

/// Biome for an atlas cell, or null when [occupied] contains 'gx,gy'
/// (a village lives there instead).
String? wildBiomeAt(int gx, int gy, Set<String> occupied) {
  if (occupied.contains('$gx,$gy')) return null;
  return wildBiomes[wildHash(gx, gy) % wildBiomes.length];
}

/// Map a hub world-map terrain id to a renderable biome. Returns null
/// for unknown ids (caller falls back to [wildBiomeAt]).
String? terrainToBiome(String terrain) => switch (terrain) {
      'meadow' || 'forest' || 'hill' || 'mountain' || 'desert' ||
      'river' =>
        terrain,
      'marsh' || 'swamp' => 'swamp',
      _ => null,
    };

/// Ground biome under a village cell: hub terrain wins, otherwise the
/// same seeded hash biome the cell would have as unclaimed countryside.
String villageTerrainBiome(String? terrain, int gx, int gy) {
  final mapped = terrain == null ? null : terrainToBiome(terrain);
  return mapped ?? wildBiomeAt(gx, gy, const <String>{}) ?? 'meadow';
}

/// Ground fill color (0xRRGGBB) per biome/terrain.
int wildGroundColor(String biome) => switch (biome) {
      'forest' => 0x3E7C3A,
      'farm' => 0x6FA84F,
      'swamp' => 0x4E6B3A,
      'mountain' => 0x7A8B6A,
      'desert' => 0xD9B878,
      'hill' => 0x6FA85A,
      'river' => 0x5E8EA8,
      _ => 0x69B356, // meadow
    };

/// Foliage/leaf tint per biome (0xRRGGBB).
int wildLeafColor(String biome) => switch (biome) {
      'forest' => 0x2E6B2E,
      'farm' => 0x4E9A44,
      'swamp' => 0x3E7A3A,
      'mountain' => 0x2E5E46,
      'desert' => 0x6FA860,
      'hill' => 0x55A83E,
      'river' => 0x4E7A3E,
      _ => 0x55A83E,
    };

/// Parse a '#rrggbb' (or bare 'rrggbb') CSS color to 0xRRGGBB.
/// Returns null for anything else.
int? parseHexColor(String css) {
  var s = css.trim();
  if (s.startsWith('#')) s = s.substring(1);
  if (s.length != 6) return null;
  final v = int.tryParse(s, radix: 16);
  return v == null ? null : v;
}

/// Multiply an 0xRRGGBB color's channels by [f] (1.0 = unchanged) —
/// used for sub-cell ground tinting (glades, thicket floors, jitter).
int shadeRgb(int c, double f) {
  int ch(int v) => (v * f).round().clamp(0, 255);
  return (ch((c >> 16) & 0xff) << 16) |
      (ch((c >> 8) & 0xff) << 8) |
      ch(c & 0xff);
}

/// Linear blend of two 0xRRGGBB colors — [t] 0 keeps [a], 1 gives [b].
int blendRgb(int a, int b, double t) {
  int ch(int x, int y) =>
      (x + (y - x) * t).round().clamp(0, 255);
  return (ch((a >> 16) & 0xff, (b >> 16) & 0xff) << 16) |
      (ch((a >> 8) & 0xff, (b >> 8) & 0xff) << 8) |
      ch(a & 0xff, b & 0xff);
}

/// Domicile wall palette shared by the 3D village and the atlas map —
/// keeps map house glyphs the same colours as the cottages they mark.
const villageDomicilePalette = [
  0xC8A06A, 0xB8895A, 0xA8B088, 0xC8B090, 0x9A8AB8, 0xB08A6A,
];

/// Display label for the atlas map.
String wildLabel(String biome) => switch (biome) {
      'forest' => 'Forest',
      'farm' => 'Farmland',
      'swamp' => 'Marsh',
      'mountain' => 'Highlands',
      'desert' => 'Wastes',
      'hill' => 'Uplands',
      'river' => 'River',
      _ => 'Meadow',
    };
