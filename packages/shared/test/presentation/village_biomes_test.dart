import 'package:tendrilmesh_shared/presentation/village/village_biomes.dart';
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

  group('parseHexColor', () {
    test('parses #rrggbb and bare rrggbb', () {
      expect(parseHexColor('#6aa84f'), 0x6AA84F);
      expect(parseHexColor('6aa84f'), 0x6AA84F);
      expect(parseHexColor('  #A0B0C0  '), 0xA0B0C0);
    });

    test('rejects malformed input', () {
      expect(parseHexColor(''), isNull);
      expect(parseHexColor('#fff'), isNull);
      expect(parseHexColor('red'), isNull);
      expect(parseHexColor('#gggggg'), isNull);
    });
  });

  group('blendRgb', () {
    test('endpoints and midpoint', () {
      expect(blendRgb(0x000000, 0xFFFFFF, 0), 0x000000);
      expect(blendRgb(0x000000, 0xFFFFFF, 1), 0xFFFFFF);
      expect(blendRgb(0x000000, 0xFFFFFF, 0.5), 0x808080);
    });

    test('blends per channel', () {
      expect(blendRgb(0xFF0000, 0x0000FF, 0.5), 0x800080);
      expect(blendRgb(0x102030, 0x102030, 0.7), 0x102030);
    });
  });
}
