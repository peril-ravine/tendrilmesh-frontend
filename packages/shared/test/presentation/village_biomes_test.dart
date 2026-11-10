import 'package:trellis_shared/presentation/village/village_biomes.dart';
import 'package:test/test.dart';

void main() {
  group('villageTerrainBiome', () {
    test('prefers hub terrain ids', () {
      expect(villageTerrainBiome('marsh', 4, -3), 'swamp');
      expect(villageTerrainBiome('swamp', 4, -3), 'swamp');
      expect(villageTerrainBiome('river', 0, 0), 'river');
      expect(villageTerrainBiome('forest', -2, 5), 'forest');
    });

    test('falls back to the seeded biome for null or unknown terrain', () {
      for (final terrain in [null, 'unknown']) {
        expect(
          villageTerrainBiome(terrain, 3, -2),
          wildBiomeAt(3, -2, const <String>{}),
        );
      }
    });
  });
}
