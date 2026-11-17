/// Versioned, serializable village scene model (G.2).
///
/// The scene model is the DOM-free description of the village world:
/// atlas tiles (village settlements AND rural/wild cells), their
/// street/track polylines, static entities (buildings, trees, props),
/// flat ground decals, water features, circle obstacles, interior
/// room layouts, and ambient actor spawn definitions. Renderers
/// (first-person, atlas/top-down, interiors, tavern, future editors)
/// consume the same model; `/api/village/scene` can serve it to
/// external tools.
///
/// Coordinates are tile-local; the atlas cell origin is `gx/gy` times
/// the tile pitch (44 world units — see `VillageSceneGenerator`).
/// Runtime-only state — avatar presence, A* routes, explorer sweep
/// loops, economy crews, inspection seeds — is deliberately NOT in the
/// model: it is derived from the scene plus live server state.
library;

/// One scene entity — a superset of the renderer's box record.
///
/// [kind] values:
/// - `core` — shared plaza template building/prop (hall, well, fences,
///   signs; tree trunks are `tree` instead)
/// - `tree` — foliage tree; [species] picks the silhouette, the box
///   fields describe the trunk
/// - `domicile` — member-grown cottage
/// - `civic` — tier-unlocked civic building (tavern, smithy, …)
/// - `civic_prop` — dressing attached to a civic building ([parentId])
/// - `npc_home` — NPC/resident cottage (home tile only)
/// - `cottage_site` — pending construction site (home tile only)
/// - `tent` — canvas shelter on the home tile's verge ([tint] = palette
///   index into the renderer's canvas colors)
/// - `custom` — player-built / externally-authored structure merged
///   from server state ([meta] may carry author/label extras)
/// - `prop` — rural/wild prop (rock, reed, snag, crop row, fence
///   post, debris…); [variant] picks renderer face hints
/// - `hill` — terrain mound; rendered as a cone, solid via [meta]
///   radius or the [obstacles] list
/// - `quad` — flat ground decal (field, stepping stone, pool visual,
///   stream segment); [solid] is always false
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
    this.variant,
    this.meta = const {},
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

  /// Prop subtype for `prop`/`hill`/`quad` entities ('rock', 'reed',
  /// 'snag', 'crop', 'fence', 'stump', 'log', 'headframe', 'adit',
  /// 'debris', 'stone', 'grass', 'flower', …) — lets renderers pick
  /// face detail without a kind explosion.
  final String? variant;

  /// Kind-specific extras that don't earn a typed field (hill snow
  /// cap, quad rotation, custom-building author…). Keys are strings;
  /// values must be JSON scalars.
  final Map<String, dynamic> meta;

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
        if (variant != null) 'variant': variant,
        if (meta.isNotEmpty) 'meta': meta,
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
        variant: j['variant'] as String?,
        meta: j['meta'] is Map
            ? Map<String, dynamic>.from(j['meta'] as Map)
            : const {},
      );
}

/// One ambient actor spawn definition — the deterministic cast that
/// used to be hard-coded in the first-person renderer. Runtime pathing
/// (A* legs, explorer sweeps, economy crews) is computed client-side
/// from the scene; only the *roster* lives here.
///
/// [kind] values:
/// - `npc` — waypoint-loop villager/bird; [loop] is tile-local
///   `[x, z]` nodes (empty for `explorer` params — the renderer
///   generates the sweep from the walkable grid)
/// - `squirrel` — scripted rodent; behavior params ride [params]
///   (period, phase, ground loop, tree/branch/roof anchors, spot)
/// - `wanderer` — cross-tile roamer (peddler); routes are world-space
///   A* computed at runtime, [params] may carry `phase`
class VillageSceneActor {
  const VillageSceneActor({
    required this.id,
    required this.kind,
    required this.name,
    this.speed = 1.0,
    this.waitScale = 1.0,
    this.phase,
    this.loop = const [],
    this.params = const {},
  });

  final String id;
  final String kind;
  final String name;
  final double speed;
  final double waitScale;

  /// Cycle offset in seconds; null → name-derived (renderer rule).
  final double? phase;

  /// Tile-local waypoint loop `[[x, z], …]` — closed (last → first).
  final List<List<double>> loop;

  /// Kind-specific extras (explorer flags, squirrel script anchors…).
  final Map<String, dynamic> params;

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind,
        'name': name,
        'speed': speed,
        'waitScale': waitScale,
        if (phase != null) 'phase': phase,
        if (loop.isNotEmpty) 'loop': loop,
        if (params.isNotEmpty) 'params': params,
      };

  static VillageSceneActor fromJson(Map<String, dynamic> j) =>
      VillageSceneActor(
        id: '${j['id']}',
        kind: '${j['kind']}',
        name: '${j['name']}',
        speed: (j['speed'] as num?)?.toDouble() ?? 1.0,
        waitScale: (j['waitScale'] as num?)?.toDouble() ?? 1.0,
        phase: (j['phase'] as num?)?.toDouble(),
        loop: [
          for (final p in (j['loop'] as List? ?? const []))
            [(p[0] as num).toDouble(), (p[1] as num).toDouble()],
        ],
        params: j['params'] is Map
            ? Map<String, dynamic>.from(j['params'] as Map)
            : const {},
      );
}

/// A flat ground decal on a wild tile — field soil, crop rows are
/// entities but pool surfaces, stepping stones and stream segments
/// are pure ground paint. [angle] rotates the rect (radians, stream
/// segments run perpendicular to flow); [y] is height above ground.
class VillageSceneQuad {
  const VillageSceneQuad({
    required this.x,
    required this.z,
    required this.w,
    required this.d,
    required this.y,
    required this.color,
    this.angle = 0.0,
  });

  final double x, z, w, d, y;
  final int color;
  final double angle;

  Map<String, dynamic> toJson() => {
        'x': x,
        'z': z,
        'w': w,
        'd': d,
        'y': y,
        'color': color,
        if (angle != 0.0) 'angle': angle,
      };

  static VillageSceneQuad fromJson(Map<String, dynamic> j) =>
      VillageSceneQuad(
        x: (j['x'] as num).toDouble(),
        z: (j['z'] as num).toDouble(),
        w: (j['w'] as num).toDouble(),
        d: (j['d'] as num).toDouble(),
        y: (j['y'] as num?)?.toDouble() ?? 0.03,
        color: (j['color'] as num).toInt(),
        angle: (j['angle'] as num?)?.toDouble() ?? 0.0,
      );
}

/// Recorded water on a wild tile — [pools] are `(x, z, radius)`
/// circles, [channels] are `(x1, z1, x2, z2, halfWidth)` segments.
/// Used for unwalkable checks; the matching ground paint is a
/// [VillageSceneQuad].
class VillageSceneWater {
  const VillageSceneWater({this.pools = const [], this.channels = const []});

  final List<List<double>> pools;
  final List<List<double>> channels;

  bool get isEmpty => pools.isEmpty && channels.isEmpty;

  Map<String, dynamic> toJson() => {
        if (pools.isNotEmpty) 'pools': pools,
        if (channels.isNotEmpty) 'channels': channels,
      };

  static VillageSceneWater fromJson(Map<String, dynamic> j) =>
      VillageSceneWater(
        pools: [
          for (final p in (j['pools'] as List? ?? const []))
            [for (final v in (p as List)) (v as num).toDouble()],
        ],
        channels: [
          for (final c in (j['channels'] as List? ?? const []))
            [for (final v in (c as List)) (v as num).toDouble()],
        ],
      );
}

/// Circle obstacle (x, z, radius) — hills, mountain cones and other
/// terrain that blocks walking without a box footprint.
class VillageSceneObstacle {
  const VillageSceneObstacle(this.x, this.z, this.r);
  final double x, z, r;

  Map<String, dynamic> toJson() => {'x': x, 'z': z, 'r': r};

  static VillageSceneObstacle fromJson(Map<String, dynamic> j) =>
      VillageSceneObstacle(
        (j['x'] as num).toDouble(),
        (j['z'] as num).toDouble(),
        (j['r'] as num).toDouble(),
      );
}

/// One atlas cell's scene. [kind]:
/// - `village` — settlement tile (streets + grown entities + actors)
/// - `wild` — rural tile (biome, tracks, water, props, quads)
/// - `interior` — building interior room (entities = furniture,
///   [interior] carries room spec; not an atlas tile)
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
    this.kind = 'village',
    this.slug,
    this.biome,
    this.nodeKind,
    this.tracks = const [],
    this.quads = const [],
    this.water = const VillageSceneWater(),
    this.obstacles = const [],
    this.actors = const [],
    this.interior,
  });

  final int gx, gy;
  final String name;
  final bool self;
  final String? slug;
  final String theme;
  final String kind;
  final int members, guilds, market;

  /// Rural biome id ('meadow', 'forest', 'farm', 'swamp', 'mountain',
  /// 'desert', 'hill', 'river') — wild tiles only.
  final String? biome;

  /// Harvest-eligible resource node kind ('grain', 'fiber', 'stone',
  /// 'ore', 'lumber') when this wild cell hosts one.
  final String? nodeKind;

  /// Street polylines in tile-local coordinates; each street is a
  /// list of `[x, z]` points. (Village tiles.)
  final List<List<List<double>>> streets;

  /// Dirt-track segments on wild tiles — `[x1, z1, x2, z2]`.
  final List<List<double>> tracks;

  /// Effective entities for this tile.
  final List<VillageSceneEntity> entities;

  /// Flat ground decals (wild tiles).
  final List<VillageSceneQuad> quads;

  /// Water features (wild tiles).
  final VillageSceneWater water;

  /// Circle obstacles (wild tiles).
  final List<VillageSceneObstacle> obstacles;

  /// Ambient actor spawn definitions (home/self tile carries the
  /// village cast; wanderer defs ride it too with kind `wanderer`).
  final List<VillageSceneActor> actors;

  /// Interior room spec — set when [kind] is `interior`.
  final VillageSceneInterior? interior;

  Map<String, dynamic> toJson() => {
        'gx': gx,
        'gy': gy,
        'name': name,
        if (slug != null) 'slug': slug,
        'self': self,
        'kind': kind,
        'theme': theme,
        if (biome != null) 'biome': biome,
        if (nodeKind != null) 'nodeKind': nodeKind,
        'members': members,
        'guilds': guilds,
        'market': market,
        'streets': streets,
        if (tracks.isNotEmpty) 'tracks': tracks,
        'entities': entities.map((e) => e.toJson()).toList(),
        if (quads.isNotEmpty) 'quads': quads.map((q) => q.toJson()).toList(),
        if (!water.isEmpty) 'water': water.toJson(),
        if (obstacles.isNotEmpty)
          'obstacles': [for (final o in obstacles) o.toJson()],
        if (actors.isNotEmpty) 'actors': actors.map((a) => a.toJson()).toList(),
        if (interior != null) 'interior': interior!.toJson(),
      };

  static VillageSceneTile fromJson(Map<String, dynamic> j) =>
      VillageSceneTile(
        gx: (j['gx'] as num).toInt(),
        gy: (j['gy'] as num).toInt(),
        name: '${j['name']}',
        slug: j['slug'] as String?,
        self: j['self'] == true,
        kind: '${j['kind'] ?? 'village'}',
        theme: '${j['theme'] ?? 'meadow'}',
        biome: j['biome'] as String?,
        nodeKind: j['nodeKind'] as String?,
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
        tracks: [
          for (final s in (j['tracks'] as List? ?? const []))
            [for (final v in (s as List)) (v as num).toDouble()],
        ],
        entities: [
          for (final e in (j['entities'] as List? ?? const []))
            VillageSceneEntity.fromJson(
                Map<String, dynamic>.from(e as Map)),
        ],
        quads: [
          for (final q in (j['quads'] as List? ?? const []))
            VillageSceneQuad.fromJson(Map<String, dynamic>.from(q as Map)),
        ],
        water: j['water'] is Map
            ? VillageSceneWater.fromJson(
                Map<String, dynamic>.from(j['water'] as Map))
            : const VillageSceneWater(),
        obstacles: [
          for (final o in (j['obstacles'] as List? ?? const []))
            VillageSceneObstacle.fromJson(
                Map<String, dynamic>.from(o as Map)),
        ],
        actors: [
          for (final a in (j['actors'] as List? ?? const []))
            VillageSceneActor.fromJson(
                Map<String, dynamic>.from(a as Map)),
        ],
        interior: j['interior'] is Map
            ? VillageSceneInterior.fromJson(
                Map<String, dynamic>.from(j['interior'] as Map))
            : null,
      );
}

/// Interior room layout — the deterministic furnishing of a
/// first-person interior (cottage, smithy, market, chapel…). The room
/// *shell* (floor planks, walls, door, window, hearth) is common and
/// stays renderer-side; this carries the per-kind furniture, glow
/// decals, worker spots and solid footprints.
class VillageSceneInterior {
  const VillageSceneInterior({
    required this.kind,
    required this.title,
    required this.roomW,
    required this.roomD,
    required this.wallH,
    required this.doorW,
    required this.wallColor,
    required this.floorColor,
    this.workerName,
    this.seed = 0,
    this.boxes = const [],
    this.polys = const [],
    this.npcs = const [],
    this.solids = const [],
  });

  /// 'cottage' | 'smithy' | 'mill' | 'school' | 'shop' | 'market' |
  /// 'chapel' | 'generic'
  final String kind;
  final String title;

  /// Room dimensions and palette (resolved from the village theme by
  /// the caller — the domain layer stays theme-agnostic).
  final double roomW, roomD, wallH, doorW;
  final int wallColor, floorColor;
  final String? workerName;
  final int seed;

  /// Furniture pieces — each maps to the renderer's `_box` (six
  /// shaded quads). Coordinates are room-local.
  final List<VillageSceneEntity> boxes;

  /// Glow/detail decals — arbitrary quads `[x, y, z]` verts with a
  /// shade multiplier (forge fire, window glow…).
  final List<VillageSceneInteriorPoly> polys;

  /// Worker/NPC spots — `[x, z, name]`.
  final List<List<dynamic>> npcs;

  /// Solid prop footprints — `[cx, cz, halfW, halfD]`.
  final List<List<double>> solids;

  Map<String, dynamic> toJson() => {
        'kind': kind,
        'title': title,
        'roomW': roomW,
        'roomD': roomD,
        'wallH': wallH,
        'doorW': doorW,
        'wallColor': wallColor,
        'floorColor': floorColor,
        if (workerName != null) 'worker': workerName,
        'seed': seed,
        'boxes': [for (final b in boxes) b.toJson()],
        'polys': [for (final p in polys) p.toJson()],
        'npcs': npcs,
        'solids': solids,
      };

  static VillageSceneInterior fromJson(Map<String, dynamic> j) =>
      VillageSceneInterior(
        kind: '${j['kind']}',
        title: '${j['title'] ?? ''}',
        roomW: (j['roomW'] as num?)?.toDouble() ?? 9.0,
        roomD: (j['roomD'] as num?)?.toDouble() ?? 7.0,
        wallH: (j['wallH'] as num?)?.toDouble() ?? 2.7,
        doorW: (j['doorW'] as num?)?.toDouble() ?? 1.4,
        wallColor: (j['wallColor'] as num?)?.toInt() ?? 0xE0D4B8,
        floorColor: (j['floorColor'] as num?)?.toInt() ?? 0x9A7A52,
        workerName: j['worker'] as String?,
        seed: (j['seed'] as num?)?.toInt() ?? 0,
        boxes: [
          for (final b in (j['boxes'] as List? ?? const []))
            VillageSceneEntity.fromJson(
                Map<String, dynamic>.from(b as Map)),
        ],
        polys: [
          for (final p in (j['polys'] as List? ?? const []))
            VillageSceneInteriorPoly.fromJson(
                Map<String, dynamic>.from(p as Map)),
        ],
        npcs: [
          for (final n in (j['npcs'] as List? ?? const []))
            [
              (n[0] as num).toDouble(),
              (n[1] as num).toDouble(),
              '${n[2]}',
            ],
        ],
        solids: [
          for (final s in (j['solids'] as List? ?? const []))
            [for (final v in (s as List)) (v as num).toDouble()],
        ],
      );
}

/// One interior glow/detail quad — 4 verts `[x, y, z]`, a color and a
/// brightness multiplier (the interior renderer's `shade`).
class VillageSceneInteriorPoly {
  const VillageSceneInteriorPoly({
    required this.verts,
    required this.color,
    required this.shade,
  });

  final List<List<double>> verts;
  final int color;
  final double shade;

  Map<String, dynamic> toJson() => {
        'verts': verts,
        'color': color,
        'shade': shade,
      };

  static VillageSceneInteriorPoly fromJson(Map<String, dynamic> j) =>
      VillageSceneInteriorPoly(
        verts: [
          for (final v in (j['verts'] as List? ?? const []))
            [for (final c in (v as List)) (c as num).toDouble()],
        ],
        color: (j['color'] as num).toInt(),
        shade: (j['shade'] as num?)?.toDouble() ?? 1.0,
      );
}

/// The Gateway tavern interior — furniture layout, patron spots and
/// the local staff roster. Architectural dressing (half-timbering,
/// wainscot, window glow, fire) stays renderer-side; this carries
/// everything an editor or alternate engine needs to rebuild the room.
class VillageSceneTavern {
  const VillageSceneTavern({
    required this.roomW,
    required this.roomD,
    required this.wallH,
    required this.tables,
    required this.barrels,
    required this.boxes,
    required this.seatSpots,
    required this.standSpots,
    required this.npcs,
    required this.barSpot,
    required this.hearthSpot,
  });

  final double roomW, roomD, wallH;

  /// Tables `[x, z, w, d]` and barrels `[x, z, radius]` — also the
  /// collision set.
  final List<List<double>> tables;
  final List<List<double>> barrels;

  /// Furniture/dressing boxes (fireplace, bar, benches, chandelier,
  /// tankards…) as scene entities — room-local coords.
  final List<VillageSceneEntity> boxes;

  /// Patron seat spots `[x, z]` and standing spots `[x, z]`.
  final List<List<double>> seatSpots;
  final List<List<double>> standSpots;

  /// Local staff/patrons — `tavern_npc` actors with role/seat/shifts
  /// in params.
  final List<VillageSceneActor> npcs;

  /// Server post and bard post `[x, z]`.
  final List<double> barSpot;
  final List<double> hearthSpot;

  Map<String, dynamic> toJson() => {
        'roomW': roomW,
        'roomD': roomD,
        'wallH': wallH,
        'tables': tables,
        'barrels': barrels,
        'boxes': [for (final b in boxes) b.toJson()],
        'seatSpots': seatSpots,
        'standSpots': standSpots,
        'npcs': [for (final n in npcs) n.toJson()],
        'barSpot': barSpot,
        'hearthSpot': hearthSpot,
      };

  static VillageSceneTavern fromJson(Map<String, dynamic> j) =>
      VillageSceneTavern(
        roomW: (j['roomW'] as num?)?.toDouble() ?? 14.4,
        roomD: (j['roomD'] as num?)?.toDouble() ?? 10.4,
        wallH: (j['wallH'] as num?)?.toDouble() ?? 3.0,
        tables: [
          for (final t in (j['tables'] as List? ?? const []))
            [for (final v in (t as List)) (v as num).toDouble()],
        ],
        barrels: [
          for (final b in (j['barrels'] as List? ?? const []))
            [for (final v in (b as List)) (v as num).toDouble()],
        ],
        boxes: [
          for (final b in (j['boxes'] as List? ?? const []))
            VillageSceneEntity.fromJson(
                Map<String, dynamic>.from(b as Map)),
        ],
        seatSpots: [
          for (final s in (j['seatSpots'] as List? ?? const []))
            [for (final v in (s as List)) (v as num).toDouble()],
        ],
        standSpots: [
          for (final s in (j['standSpots'] as List? ?? const []))
            [for (final v in (s as List)) (v as num).toDouble()],
        ],
        npcs: [
          for (final n in (j['npcs'] as List? ?? const []))
            VillageSceneActor.fromJson(
                Map<String, dynamic>.from(n as Map)),
        ],
        barSpot: [
          for (final v in (j['barSpot'] as List? ?? const [5.2, -3.4]))
            (v as num).toDouble(),
        ],
        hearthSpot: [
          for (final v in (j['hearthSpot'] as List? ?? const [-2.6, -3.3]))
            (v as num).toDouble(),
        ],
      );
}

/// Versioned scene document — the unit served by `/api/village/scene`
/// and stored for external manipulation.
class VillageSceneModel {
  const VillageSceneModel({
    required this.tiles,
    this.version = current,
    this.custom = const {},
  });

  /// Schema version — bump on breaking shape changes.
  static const int current = 2;

  final int version;
  final List<VillageSceneTile> tiles;

  /// Editor/player-built overlay, keyed `'gx,gy'` → entities merged
  /// into the generated tile at render time. This is the manipulation
  /// surface: published docs carry custom structures here without
  /// touching procedural generation.
  final Map<String, List<VillageSceneEntity>> custom;

  Map<String, dynamic> toJson() => {
        'version': version,
        'tiles': tiles.map((t) => t.toJson()).toList(),
        if (custom.isNotEmpty)
          'custom': {
            for (final e in custom.entries)
              e.key: e.value.map((v) => v.toJson()).toList(),
          },
      };

  static VillageSceneModel fromJson(Map<String, dynamic> j) =>
      VillageSceneModel(
        version: (j['version'] as num?)?.toInt() ?? current,
        tiles: [
          for (final t in (j['tiles'] as List? ?? const []))
            VillageSceneTile.fromJson(Map<String, dynamic>.from(t as Map)),
        ],
        custom: {
          for (final e in ((j['custom'] as Map?) ?? const {}).entries)
            e.key.toString(): [
              for (final v in (e.value as List? ?? const []))
                VillageSceneEntity.fromJson(
                    Map<String, dynamic>.from(v as Map)),
            ],
        },
      );
}
