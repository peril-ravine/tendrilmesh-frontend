import 'dart:convert';

import 'package:test/test.dart';
import 'package:tendrilmesh_shared/domain/village_scene/village_scene_editor.dart';
import 'package:tendrilmesh_shared/domain/village_scene/village_scene_generator.dart';
import 'package:tendrilmesh_shared/domain/village_scene/village_scene_model.dart';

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

  // -- G.2b: wild tiles, actors, interiors, tavern --------------------

  test('wild tiles: deterministic per cell + biome props', () {
    const wspec = VillageWildSpec(gx: 2, gy: -1, biome: 'forest');
    final a = gen.generateWild(wspec);
    final b = gen.generateWild(wspec);
    expect(jsonEncode(a.toJson()), jsonEncode(b.toJson()));
    expect(a.kind, 'wild');
    expect(a.biome, 'forest');
    expect(a.entities.where((e) => e.kind == 'tree').length, greaterThan(5));
    expect(a.tracks, isNotEmpty);
  });

  test('wild tiles: water + node dressing per biome/kind', () {
    final river = gen.generateWild(
        const VillageWildSpec(gx: 0, gy: 0, biome: 'river'));
    expect(river.water.channels, isNotEmpty);

    final farmNode = gen.generateWild(const VillageWildSpec(
        gx: 1, gy: 1, biome: 'farm', nodeKind: 'grain'));
    expect(farmNode.entities.where((e) => e.variant == 'crop'),
        isNotEmpty);
    expect(farmNode.entities.where((e) => e.variant == 'fence'),
        isNotEmpty);

    final quarry = gen.generateWild(const VillageWildSpec(
        gx: 2, gy: 2, biome: 'mountain', nodeKind: 'ore'));
    expect(quarry.entities.where((e) => e.variant == 'headframe'),
        isNotEmpty);
    expect(quarry.entities.where((e) => e.variant == 'adit'),
        hasLength(2));
  });

  test('wild tile JSON round-trips', () {
    final t = gen.generateWild(const VillageWildSpec(
        gx: -3, gy: 4, biome: 'swamp', nodeKind: 'lumber'));
    final back = VillageSceneTile.fromJson(
        jsonDecode(jsonEncode(t.toJson())) as Map<String, dynamic>);
    expect(jsonEncode(back.toJson()), jsonEncode(t.toJson()));
  });

  test('actors: self tile carries the roster, peers do not', () {
    final self = gen.generate(spec(members: 3), home: null);
    final kinds = self.actors.map((a) => a.kind).toSet();
    expect(kinds, containsAll(['npc', 'squirrel', 'wanderer']));
    expect(self.actors.where((a) => a.kind == 'squirrel'), hasLength(3));

    final peer = gen.generate(spec(members: 3, self: false), home: null);
    expect(peer.actors, isEmpty);
  });

  test('custom entities merge into the self tile only', () {
    const home = VillageSceneHomeState(customEntities: [
      VillageSceneEntity(
          id: 'player_shed',
          kind: 'custom',
          label: 'Shed',
          x: 5,
          z: 5,
          w: 2,
          d: 2,
          h: 2,
          color: 0xAA7744),
    ]);
    final self = gen.generate(spec(members: 2), home: home);
    expect(self.entities.map((e) => e.id), contains('player_shed'));
    final peer = gen.generate(spec(members: 2, self: false), home: home);
    expect(peer.entities.map((e) => e.id), isNot(contains('player_shed')));
  });

  test('interior: per-kind furniture + solids + worker spot', () {
    const ispec = VillageInteriorSpec(
        kind: 'smithy',
        title: 'Smithy',
        wallColor: 0xE0D4B8,
        floorColor: 0x9A7A52,
        workerName: 'Smith Bram');
    final a = gen.generateInterior(ispec);
    final b = gen.generateInterior(ispec);
    expect(jsonEncode(a.toJson()), jsonEncode(b.toJson()));
    expect(a.boxes, isNotEmpty);
    expect(a.solids, isNotEmpty);
    expect(a.npcs.single[2], 'Smith Bram');
    expect(a.polys, hasLength(1)); // forge glow

    final chapel = gen.generateInterior(const VillageInteriorSpec(
        kind: 'chapel',
        title: 'Chapel',
        wallColor: 0xE0D4B8,
        floorColor: 0x9A7A52));
    expect(chapel.boxes.length, greaterThan(a.boxes.length));
  });

  test('tavern layout: tables, barrels, staff, spots', () {
    final tv = gen.generateTavern();
    expect(tv.tables, hasLength(3));
    expect(tv.barrels, hasLength(3));
    expect(tv.boxes.length, greaterThan(20));
    expect(tv.npcs, hasLength(4));
    expect(tv.seatSpots, isNotEmpty);
    expect(tv.standSpots, isNotEmpty);
    // Deterministic.
    expect(jsonEncode(tv.toJson()),
        jsonEncode(gen.generateTavern().toJson()));
  });

  test('v2 model JSON round-trips with wild/interior/actor fields', () {
    final wild = gen.generateWild(const VillageWildSpec(
        gx: 5, gy: -2, biome: 'meadow'));
    final model = VillageSceneModel(tiles: [
      gen.generate(spec(members: 4, guilds: 1), home: null),
      wild,
    ]);
    final json = jsonEncode(model.toJson());
    final back = VillageSceneModel.fromJson(
        jsonDecode(json) as Map<String, dynamic>);
    expect(back.version, VillageSceneModel.current);
    expect(jsonEncode(back.toJson()), json);
    expect(back.tiles[1].actors, isEmpty);
    expect(back.tiles[0].actors, isNotEmpty);
  });

  // -- G.2b: manipulation surface ------------------------------------

  const shed = VillageSceneEntity(
      id: 'shed_1',
      kind: 'custom',
      label: 'Shed',
      x: 3,
      z: 4,
      w: 2,
      d: 2,
      h: 2,
      color: 0xAA7744);

  test('editor: upsert adds, replaces by id, synthesizes missing tile', () {
    final model = VillageSceneModel(tiles: [
      gen.generate(spec(members: 2), home: null),
    ]);
    final withShed = upsertSceneEntity(model, 0, 0, shed);
    expect(withShed.tiles.single.entities.map((e) => e.id),
        contains('shed_1'));

    const shed2 = VillageSceneEntity(
        id: 'shed_1',
        kind: 'custom',
        label: 'Big Shed',
        x: 5,
        z: 5,
        w: 3,
        d: 3,
        h: 3,
        color: 0xAA7744);
    final replaced = upsertSceneEntity(withShed, 0, 0, shed2);
    final sheds = replaced.tiles.single.entities
        .where((e) => e.id == 'shed_1')
        .toList();
    expect(sheds, hasLength(1));
    expect(sheds.single.label, 'Big Shed');

    final other = upsertSceneEntity(model, 7, -3, shed);
    expect(other.tiles.last.gx, 7);
    expect(other.tiles.last.kind, 'custom');
    // Original model untouched (immutable ops).
    expect(model.tiles.single.entities.map((e) => e.id),
        isNot(contains('shed_1')));
  });

  test('editor: remove deletes by id, no-ops when absent', () {
    var model = VillageSceneModel(tiles: [
      gen.generate(spec(members: 2), home: null),
    ]);
    model = upsertSceneEntity(model, 0, 0, shed);
    final removed = removeSceneEntity(model, 0, 0, 'shed_1');
    expect(removed.tiles.single.entities.map((e) => e.id),
        isNot(contains('shed_1')));
    expect(identical(removeSceneEntity(removed, 0, 0, 'shed_1'),
        removed), isTrue);
    expect(identical(removeSceneEntity(model, 9, 9, 'shed_1'), model),
        isTrue);
  });

  test('editor: custom overlay round-trips through JSON', () {
    var model = VillageSceneModel(tiles: [
      gen.generate(spec(members: 2), home: null),
    ]);
    model = setSceneCustom(model, 0, 0, const [shed]);
    model = setSceneCustom(model, 1, 1, const [shed]);
    model = setSceneCustom(model, 1, 1, const []);
    expect(model.custom.keys, ['0,0']);
    final json = jsonEncode(model.toJson());
    final back = VillageSceneModel.fromJson(
        jsonDecode(json) as Map<String, dynamic>);
    expect(jsonEncode(back.toJson()), json);
    expect(back.custom['0,0']!.single.id, 'shed_1');
  });
}
