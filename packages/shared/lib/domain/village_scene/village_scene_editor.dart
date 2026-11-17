/// Pure manipulation helpers for [VillageSceneModel] documents —
/// the editor/admin surface (G.2b). Every op returns a new model;
/// inputs are never mutated. Published docs flow through
/// `PUT /api/village/scene`; clients merge `custom` overlays into
/// locally generated scenes.
library;

import 'village_scene_model.dart';

VillageSceneTile _copyTile(VillageSceneTile t,
        {List<VillageSceneEntity>? entities}) =>
    VillageSceneTile(
      gx: t.gx,
      gy: t.gy,
      name: t.name,
      self: t.self,
      kind: t.kind,
      theme: t.theme,
      biome: t.biome,
      nodeKind: t.nodeKind,
      members: t.members,
      guilds: t.guilds,
      market: t.market,
      slug: t.slug,
      streets: t.streets,
      tracks: t.tracks,
      entities: entities ?? t.entities,
      quads: t.quads,
      water: t.water,
      obstacles: t.obstacles,
      actors: t.actors,
      interior: t.interior,
    );

/// Upsert [entity] into tile (`gx`,`gy`) of [model]. Replaces any
/// entity with the same id; appends otherwise. When the tile isn't
/// in the document a minimal custom tile is synthesized so the
/// entity has somewhere to live.
VillageSceneModel upsertSceneEntity(
  VillageSceneModel model,
  int gx,
  int gy,
  VillageSceneEntity entity,
) {
  VillageSceneTile? target;
  for (final t in model.tiles) {
    if (t.gx == gx && t.gy == gy) {
      target = t;
      break;
    }
  }
  final tiles = <VillageSceneTile>[
    for (final t in model.tiles)
      if (identical(t, target))
        _copyTile(t, entities: [
          for (final e in t.entities)
            if (e.id != entity.id) e,
          entity,
        ])
      else
        t,
  ];
  if (target == null) {
    tiles.add(VillageSceneTile(
      gx: gx,
      gy: gy,
      name: '$gx,$gy',
      self: false,
      kind: 'custom',
      theme: 'meadow',
      members: 0,
      guilds: 0,
      market: 0,
      streets: const [],
      entities: [entity],
    ));
  }
  return VillageSceneModel(
      version: model.version, tiles: tiles, custom: model.custom);
}

/// Remove the entity [id] from tile (`gx`,`gy`). Returns the model
/// unchanged when the tile or entity doesn't exist.
VillageSceneModel removeSceneEntity(
  VillageSceneModel model,
  int gx,
  int gy,
  String id,
) {
  VillageSceneTile? target;
  for (final t in model.tiles) {
    if (t.gx == gx && t.gy == gy) {
      target = t;
      break;
    }
  }
  if (target == null ||
      !target.entities.any((e) => e.id == id)) {
    return model;
  }
  final tiles = [
    for (final t in model.tiles)
      if (identical(t, target))
        _copyTile(t, entities: [
          for (final e in t.entities)
            if (e.id != id) e,
        ])
      else
        t,
  ];
  return VillageSceneModel(
      version: model.version, tiles: tiles, custom: model.custom);
}

/// Replace the custom overlay for cell (`gx`,`gy`) — pass an empty
/// list to clear it. Other cells are untouched.
VillageSceneModel setSceneCustom(
  VillageSceneModel model,
  int gx,
  int gy,
  List<VillageSceneEntity> entities,
) {
  final custom = Map<String, List<VillageSceneEntity>>.from(model.custom);
  final key = '$gx,$gy';
  if (entities.isEmpty) {
    custom.remove(key);
  } else {
    custom[key] = entities;
  }
  return VillageSceneModel(
      version: model.version, tiles: model.tiles, custom: custom);
}
