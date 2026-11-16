import 'dart:convert';

import 'package:test/test.dart';
import 'package:trellis_shared/domain/village_scene/village_scene_generator.dart';
import 'package:trellis_shared/domain/village_scene/village_scene_model.dart';

VillageSceneTileSpec spec({
  int gx = 0,
  int gy = 0,
  int members = 0,
  int guilds = 0,
  int market = 0,
  bool self = true,
}) =>
    VillageSceneTileSpec(
      gx: gx,
      gy: gy,
      name: 'Test Village',
      self: self,
      members: members,
      guilds: guilds,
      market: market,
      theme: 'meadow',
    );

List<VillageSceneEntity> byKind(VillageSceneTile t, String kind) =>
    t.entities.where((e) => e.kind == kind).toList();

void main() {
  const gen = VillageSceneGenerator();

  test('deterministic: same spec + home state → identical JSON', () {
    const home = VillageSceneHomeState(
      cottageCount: 8,
      constructionLoaded: true,
      constructionProgress: {'cottage-1': 0.5, 'smithy': 0.9},
      tentCount: 4,
    );
    final a = gen.generate(spec(members: 12, guilds: 2, market: 3),
        home: home);
    final b = gen.generate(spec(members: 12, guilds: 2, market: 3),
        home: home);
    expect(jsonEncode(a.toJson()), jsonEncode(b.toJson()));
  });

  test('different cells produce different layouts', () {
    final a = gen.generate(spec(gx: 0, gy: 0, members: 6), home: null);
    final b = gen.generate(spec(gx: 3, gy: -2, members: 6), home: null);
    expect(jsonEncode(a.toJson()), isNot(jsonEncode(b.toJson())));
  });

  test('core gating: hall hidden under 2 members, guild hall without guilds', () {
    final small = gen.generate(spec(members: 1, guilds: 0), home: null);
    final ids = small.entities.map((e) => e.id).toSet();
    expect(ids.contains('hall'), isFalse);
    expect(ids.contains('chimney'), isFalse);
    expect(ids.contains('guild_hall'), isFalse);
    expect(ids.contains('bulletin_board'), isTrue);
    expect(ids.contains('commons'), isTrue);

    final grown = gen.generate(spec(members: 3, guilds: 1), home: null);
    final grownIds = grown.entities.map((e) => e.id).toSet();
    expect(grownIds.contains('hall'), isTrue);
    expect(grownIds.contains('guild_hall'), isTrue);
  });

  test('domiciles grow with members, capped at 10', () {
    final few = gen.generate(spec(members: 3), home: null);
    expect(byKind(few, 'domicile').length, 3);
    final many = gen.generate(spec(members: 25), home: null);
    expect(byKind(many, 'domicile').length, 10);
    final none = gen.generate(spec(members: 0), home: null);
    expect(byKind(none, 'domicile'), isEmpty);
  });

  test('civic tiers unlock at member thresholds; market via market count', () {
    final t2 = gen.generate(spec(members: 2), home: null);
    final civicIds = byKind(t2, 'civic').map((e) => e.id).toSet();
    expect(civicIds, containsAll(['tavern', 'smithy']));
    expect(civicIds.contains('mill'), isFalse);

    final marketOnly = gen.generate(spec(members: 0, market: 1), home: null);
    expect(
        byKind(marketOnly, 'civic').map((e) => e.id), contains('market'));

    final big = gen.generate(spec(members: 12, guilds: 1), home: null);
    final bigIds = byKind(big, 'civic').map((e) => e.id).toSet();
    expect(bigIds, containsAll(
        ['tavern', 'smithy', 'mill', 'school', 'market', 'shop', 'watchtower', 'chapel']));
    expect(bigIds.contains('storehouse'), isFalse); // construction-gated
  });

  test('storehouse appears only with construction progress on self tile', () {
    const home = VillageSceneHomeState(
      constructionLoaded: true,
      constructionProgress: {'storehouse': 0.4},
    );
    final self = gen.generate(spec(members: 0), home: home);
    expect(byKind(self, 'civic').map((e) => e.id), contains('storehouse'));

    final peer = gen.generate(spec(members: 0, self: false), home: home);
    expect(
        byKind(peer, 'civic').map((e) => e.id), isNot(contains('storehouse')));
    expect(byKind(peer, 'npc_home'), isEmpty);
    expect(byKind(peer, 'tent'), isEmpty);
  });

  test('npc cottages and pending sites only on self tile', () {
    const home = VillageSceneHomeState(
      cottageCount: 5,
      constructionLoaded: true,
      constructionProgress: {'cottage-1': 0.3, 'cottage-2': 1.0},
    );
    final self = gen.generate(spec(members: 4), home: home);
    expect(byKind(self, 'npc_home').length, 5);
    final sites = byKind(self, 'cottage_site');
    expect(sites.length, 1);
    expect(sites.single.id, 'cottage-1');

    final peer = gen.generate(spec(members: 4, self: false), home: home);
    expect(byKind(peer, 'npc_home'), isEmpty);
    expect(byKind(peer, 'cottage_site'), isEmpty);
  });

  test('tents emit up to tentCount with tint indices', () {
    const home = VillageSceneHomeState(tentCount: 3);
    final t = gen.generate(spec(members: 1), home: home);
    final tents = byKind(t, 'tent');
    expect(tents.length, 3);
    expect(tents.map((e) => e.tint).toList(), [0, 1, 2]);
  });

  test('civic props attach to their building via parentId', () {
    final t = gen.generate(spec(members: 6), home: null);
    final smithy = t.entities.firstWhere((e) => e.id == 'smithy');
    final props =
        t.entities.where((e) => e.parentId == 'smithy').toList();
    expect(props.length, 2);
    for (final p in props) {
      expect(p.kind, 'civic_prop');
      expect(p.solid, isFalse);
      // Props sit beside the smithy footprint.
      expect((p.x - smithy.x).abs() < 4, isTrue);
    }
  });

  test('streets: single main street early, cross street when grown', () {
    final small = gen.generate(spec(members: 2), home: null);
    expect(small.streets.length, 1);
    expect(small.streets.single.length, 13); // 13 sample points

    final big = gen.generate(spec(members: 12), home: null);
    expect(big.streets.length, 2);
  });

  test('every entity has a lot address or is exempt dressing', () {
    final t = gen.generate(spec(members: 8, guilds: 1), home: null);
    for (final e in t.entities) {
      if (e.kind == 'domicile' ||
          e.kind == 'civic' ||
          e.kind == 'npc_home' ||
          e.kind == 'cottage_site') {
        expect(e.lot, isNotNull, reason: '${e.id} missing lot');
        expect(e.lot, matches(RegExp(r'^-?\d+,-?\d+\.\d+\.\d+$')));
      }
    }
  });

  test('model JSON round-trips losslessly', () {
    const home = VillageSceneHomeState(
      cottageCount: 6,
      constructionLoaded: true,
      constructionProgress: {'cottage-1': 0.2},
      tentCount: 2,
    );
    final tiles = [
      gen.generate(spec(members: 9, guilds: 1, market: 2), home: home),
      gen.generate(spec(gx: 1, gy: 0, members: 3, self: false), home: null),
    ];
    final model = VillageSceneModel(tiles: tiles);
    final json = jsonEncode(model.toJson());
    final back = VillageSceneModel.fromJson(
        jsonDecode(json) as Map<String, dynamic>);
    expect(back.version, VillageSceneModel.current);
    expect(jsonEncode(back.toJson()), json);
  });
}
