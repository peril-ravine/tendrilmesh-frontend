/// Stable integer hash of a village atlas cell (+ optional salt).
///
/// Same inputs always produce the same value on every platform — the
/// foundation for deterministic scene generation (G.2). Moved here from
/// `presentation/village/village_biomes.dart` so the domain-layer scene
/// generator can use it without importing presentation code;
/// `village_biomes.dart` re-exports it for existing callers.
library;

/// Stable integer hash of a grid cell (+ optional salt). Same inputs
/// always produce the same value on every platform.
int wildHash(int gx, int gy, [int salt = 0]) {
  var h = gx * 0x8da6b343 ^ gy * 0xd8163841 ^ salt * 0x9e3779b9;
  h = (h ^ (h >> 16)) * 0x45d9f3b;
  h = (h ^ (h >> 16)) * 0x45d9f3b;
  h ^= h >> 16;
  return h.abs();
}
