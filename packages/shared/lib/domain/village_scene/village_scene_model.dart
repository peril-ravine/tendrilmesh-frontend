/// Versioned, serializable village scene model (G.2).
///
/// The scene model is the DOM-free description of a village atlas
/// tile's static layout: street polylines plus a flat entity list
/// (core plaza buildings, trees, grown domiciles/civic buildings,
/// NPC cottages, construction sites, civic props, tents). Renderers
/// (first-person, atlas/top-down, future editors) consume the same
/// model; `/api/village/scene` can serve it to external tools.
///
/// Coordinates are tile-local; the atlas cell origin is `gx/gy` times
/// the tile pitch (44 world units — see `VillageSceneGenerator`).
library;

/// One scene entity — a superset of the renderer's box record.
///
/// [kind] values:
/// - `core` — shared plaza template building/prop (hall, well, fences,
///   signs, tree trunks are `tree` instead)
/// - `tree` — foliage tree; [species] picks the silhouette, the box
///   fields describe the trunk
/// - `domicile` — member-grown cottage
/// - `civic` — tier-unlocked civic building (tavern, smithy, …)
/// - `civic_prop` — dressing attached to a civic building ([parentId])
/// - `npc_home` — NPC/resident cottage (home tile only)
/// - `cottage_site` — pending construction site (home tile only)
/// - `tent` — canvas shelter on the home tile's verge ([tint] = palette
///   index into the renderer's canvas colors)
class VillageSceneEntity {
  const VillageSceneEntity({
    required this.id,
    required this.kind,
    required this.label,
    required this.x,
    required this.z,
    required this.w,
    required this.d,
    required this.h,
    required this.color,
    this.y0 = 0.0,
    this.solid = true,
    this.detailed = true,
    this.shape = 'gable',
    this.roofScale = 1.0,
    this.lot,
    this.species,
    this.tint,
    this.parentId,
  });

  final String id;
  final String kind;
  final String label;
  final double x, z, w, d, h;
  final int color;
  final double y0;
  final bool solid;
  final bool detailed;
  final String shape;
  final double roofScale;

  /// House-level address 'gx,gy.sx.sz' on the 8×8 sub-cell grid.
  final String? lot;

  /// Tree species id ('pine', 'spruce', 'maple', 'oak', 'fern',
  /// 'spiral') — only on `tree` entities.
  final String? species;

  /// Canvas palette index — only on `tent` entities.
  final int? tint;

  /// Owning civic building id — only on `civic_prop` entities.
  final String? parentId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind,
        'label': label,
        'x': x,
        'z': z,
        'w': w,
        'd': d,
        'h': h,
        'y0': y0,
        'color': color,
        'solid': solid,
        'detailed': detailed,
        'shape': shape,
        'roofScale': roofScale,
        if (lot != null) 'lot': lot,
        if (species != null) 'species': species,
        if (tint != null) 'tint': tint,
        if (parentId != null) 'parentId': parentId,
      };

  static VillageSceneEntity fromJson(Map<String, dynamic> j) =>
      VillageSceneEntity(
        id: '${j['id']}',
        kind: '${j['kind']}',
        label: '${j['label'] ?? ''}',
        x: (j['x'] as num).toDouble(),
        z: (j['z'] as num).toDouble(),
        w: (j['w'] as num).toDouble(),
        d: (j['d'] as num).toDouble(),
        h: (j['h'] as num).toDouble(),
        color: (j['color'] as num).toInt(),
        y0: (j['y0'] as num?)?.toDouble() ?? 0.0,
        solid: j['solid'] != false,
        detailed: j['detailed'] != false,
        shape: '${j['shape'] ?? 'gable'}',
        roofScale: (j['roofScale'] as num?)?.toDouble() ?? 1.0,
        lot: j['lot'] as String?,
        species: j['species'] as String?,
        tint: (j['tint'] as num?)?.toInt(),
        parentId: j['parentId'] as String?,
      );
}

/// One atlas cell's static scene: metadata, street polylines (tile-local
/// `[x, z]` point lists), and the effective entity list for this tile's
/// member/guild/market/construction state.
class VillageSceneTile {
  const VillageSceneTile({
    required this.gx,
    required this.gy,
    required this.name,
    required this.self,
    required this.members,
    required this.guilds,
    required this.market,
    required this.theme,
    required this.streets,
    required this.entities,
    this.slug,
  });

  final int gx, gy;
  final String name;
  final bool self;
  final String? slug;
  final String theme;
  final int members, guilds, market;

  /// Street polylines in tile-local coordinates; each street is a list
  /// of `[x, z]` points.
  final List<List<List<double>>> streets;

  /// Effective entities for this tile (core gated by members/guilds,
  /// grown content by population/construction state).
  final List<VillageSceneEntity> entities;

  Map<String, dynamic> toJson() => {
        'gx': gx,
        'gy': gy,
        'name': name,
        if (slug != null) 'slug': slug,
        'self': self,
        'theme': theme,
        'members': members,
        'guilds': guilds,
        'market': market,
        'streets': streets,
        'entities': entities.map((e) => e.toJson()).toList(),
      };

  static VillageSceneTile fromJson(Map<String, dynamic> j) =>
      VillageSceneTile(
        gx: (j['gx'] as num).toInt(),
        gy: (j['gy'] as num).toInt(),
        name: '${j['name']}',
        slug: j['slug'] as String?,
        self: j['self'] == true,
        theme: '${j['theme'] ?? 'meadow'}',
        members: (j['members'] as num?)?.toInt() ?? 0,
        guilds: (j['guilds'] as num?)?.toInt() ?? 0,
        market: (j['market'] as num?)?.toInt() ?? 0,
        streets: [
          for (final s in (j['streets'] as List? ?? const []))
            [
              for (final p in (s as List))
                [(p[0] as num).toDouble(), (p[1] as num).toDouble()],
            ],
        ],
        entities: [
          for (final e in (j['entities'] as List? ?? const []))
            VillageSceneEntity.fromJson(
                Map<String, dynamic>.from(e as Map)),
        ],
      );
}

/// Versioned scene document — the unit served by `/api/village/scene`
/// and stored for external manipulation.
class VillageSceneModel {
  const VillageSceneModel({required this.tiles, this.version = current});

  /// Schema version — bump on breaking shape changes.
  static const int current = 1;

  final int version;
  final List<VillageSceneTile> tiles;

  Map<String, dynamic> toJson() => {
        'version': version,
        'tiles': tiles.map((t) => t.toJson()).toList(),
      };

  static VillageSceneModel fromJson(Map<String, dynamic> j) =>
      VillageSceneModel(
        version: (j['version'] as num?)?.toInt() ?? current,
        tiles: [
          for (final t in (j['tiles'] as List? ?? const []))
            VillageSceneTile.fromJson(Map<String, dynamic>.from(t as Map)),
        ],
      );
}
