/// Deterministic village scene generator (G.2).
///
/// Pure-Dart, DOM-free port of the layout logic that used to live
/// inside `VillageFirstPerson`: street plans, street-frontage slots,
/// member domiciles, civic tiers, NPC cottages, pending construction
/// sites, tent camps, and the shared plaza template (core buildings,
/// fences, signs, trees). Same inputs always produce the same
/// [VillageSceneTile] on every client and platform.
///
/// Renderer state that used to be implicit is now explicit:
/// [VillageSceneHomeState] carries the home village's vitals-derived
/// counts and construction progress; it only applies to the `self`
/// tile — peer tiles generate without it.
library;

import 'dart:math' as math;

import '../village/village_hash.dart';
import 'village_scene_model.dart';

/// Atlas metrics — a village occupies a tile of [tilePitch] world
/// units; content spans ±[tileHalf] so a 4-unit verge separates
/// neighboring villages.
const double villageTilePitch = 44.0;
const double villageTileHalf = 22.0;

/// Dirt lane half-width and wall setback — buildings front the street
/// with their face ~[villageFrontGap] off the lane edge.
const double villageLaneHalf = 1.6;
const double villageFrontGap = 0.3;

/// Static description of one atlas cell to generate a scene for.
class VillageSceneTileSpec {
  const VillageSceneTileSpec({
    required this.gx,
    required this.gy,
    required this.name,
    required this.self,
    required this.members,
    required this.guilds,
    required this.market,
    required this.theme,
    this.slug,
  });

  final int gx, gy;
  final String name;
  final bool self;
  final int members, guilds, market;
  final String theme;
  final String? slug;
}

/// Home-village dynamic state (from `/village/vitals` + the
/// construction map). Only consulted for the `self` tile.
class VillageSceneHomeState {
  const VillageSceneHomeState({
    this.cottageCount = 6,
    this.constructionLoaded = false,
    this.constructionProgress = const {},
    this.tentCount = 0,
  });

  /// Finished NPC cottages reported by vitals (founding roster +
  /// worker-raised). Pending sites ride the construction map.
  final int cottageCount;

  /// Whether construction progress has been fetched at all — pending
  /// cottage sites and the storehouse civic gate depend on it.
  final bool constructionLoaded;

  /// Building id → progress 0–1 (1.0 = finished).
  final Map<String, double> constructionProgress;

  /// Tent-camp size from vitals (0–12).
  final int tentCount;
}

/// A street-frontage slot: a point on the lane plus the unit normal
/// toward one side. [frontagePos] offsets it into a building centre.
typedef VillageFrontage = ({double sx, double sz, double nx, double nz});

/// Civic building tier: (minMembers, id, label, w, d, h, color, shape,
/// roofScale, workerName). The storehouse is not member-gated — it is
/// admitted via construction state instead.
typedef VillageCivicTier = ({
  int minMembers,
  String id,
  String label,
  double w,
  double d,
  double h,
  int color,
  String shape,
  double roofScale,
  String worker,
});

/// Civic buildings unlocked as a village grows — deterministic seeded
/// street-frontage slots so the settlement visibly develops.
const List<VillageCivicTier> villageCivicTiers = [
  // The tavern is the village's front door — always present, staffed
  // by the barkeep, even before the first member signs.
  (
    minMembers: 0,
    id: 'tavern',
    label: 'The Gilded Tankard',
    w: 3.6,
    d: 2.8,
    h: 2.6,
    color: 0xC87A4A,
    shape: 'gable',
    roofScale: 1.0,
    worker: 'Barkeep Mae'
  ),
  (
    minMembers: 2,
    id: 'smithy',
    label: 'Smithy',
    w: 2.6,
    d: 2.2,
    h: 2.0,
    color: 0x6B4A35,
    shape: 'gable',
    roofScale: 0.8,
    worker: 'Smith Bram'
  ),
  (
    minMembers: 3,
    id: 'mill',
    label: 'Windmill',
    w: 2.4,
    d: 2.4,
    h: 3.6,
    color: 0x9A8A6A,
    shape: 'spire',
    roofScale: 1.0,
    worker: 'Miller Tom'
  ),
  (
    minMembers: 4,
    id: 'school',
    label: 'Schoolhouse',
    w: 2.8,
    d: 2.4,
    h: 2.6,
    color: 0xE8D8A0,
    shape: 'gable',
    roofScale: 0.9,
    worker: 'Teacher Ivy'
  ),
  (
    minMembers: 5,
    id: 'market',
    label: 'Market',
    w: 3.4,
    d: 2.6,
    h: 2.3,
    color: 0x8A6F4D,
    shape: 'hip',
    roofScale: 0.7,
    worker: 'Grocer Fen'
  ),
  (
    minMembers: 6,
    id: 'shop',
    label: 'Shop',
    w: 2.6,
    d: 2.2,
    h: 2.4,
    color: 0x7A9AB8,
    shape: 'gable',
    roofScale: 0.9,
    worker: 'Shopkeeper Pell'
  ),
  (
    minMembers: 8,
    id: 'watchtower',
    label: 'Watchtower',
    w: 1.9,
    d: 1.9,
    h: 4.8,
    color: 0x7A6A55,
    shape: 'spire',
    roofScale: 1.2,
    worker: 'Watchman Holt'
  ),
  (
    minMembers: 10,
    id: 'chapel',
    label: 'Chapel',
    w: 3.0,
    d: 3.6,
    h: 3.4,
    color: 0xB8A88A,
    shape: 'gable',
    roofScale: 1.1,
    worker: 'Caretaker Sage'
  ),
  (
    minMembers: 999,
    id: 'storehouse',
    label: 'Storehouse',
    w: 3.0,
    d: 2.8,
    h: 2.7,
    color: 0x9A7B58,
    shape: 'gable',
    roofScale: 0.9,
    worker: 'Steward Oss'
  ),
];

/// Generates [VillageSceneTile]s — stateless and deterministic.
class VillageSceneGenerator {
  const VillageSceneGenerator();

  /// Generate the full static scene for [spec]. [home] only affects
  /// the `self` tile (NPC cottages, pending sites, tents, storehouse).
  VillageSceneTile generate(VillageSceneTileSpec spec,
      {VillageSceneHomeState? home}) {
    final streets = _streetPlan(spec, home);
    final entities = <VillageSceneEntity>[
      ..._coreEntities(spec),
      ..._treeEntities(),
      ..._domiciles(spec, streets, home),
      ..._civic(spec, streets, home),
      if (spec.self && home != null) ..._npcCottages(spec, streets, home),
      if (spec.self && home != null) ..._pendingCottageSites(spec, streets, home),
      if (spec.self && home != null) ..._tents(spec, home),
    ];
    // Civic props attach to their building — emit them right after
    // each civic entity so consumers can pair by [parentId] either way.
    final withProps = <VillageSceneEntity>[];
    for (final e in entities) {
      withProps.add(e);
      if (e.kind == 'civic') {
        withProps.addAll(_civicProps(e));
      }
    }
    return VillageSceneTile(
      gx: spec.gx,
      gy: spec.gy,
      name: spec.name,
      slug: spec.slug,
      self: spec.self,
      theme: spec.theme,
      members: spec.members,
      guilds: spec.guilds,
      market: spec.market,
      streets: [
        for (final line in streets)
          [for (final p in line) [p.$1, p.$2]],
      ],
      entities: withProps,
    );
  }

  /// Convenience: generate a whole atlas at once.
  List<VillageSceneTile> generateAtlas(
      List<VillageSceneTileSpec> specs,
      {VillageSceneHomeState? homeForSelf}) {
    return [
      for (final s in specs)
        generate(s, home: s.self ? homeForSelf : null),
    ];
  }

  // ------------------------------------------------------------------
  // Shared plaza template (formerly `VillageFirstPerson._boxes`).
  // ------------------------------------------------------------------

  /// Core plaza entities visible for [spec] — the Hall and its chimney
  /// need a second resident, the Guild Hall needs a guild.
  List<VillageSceneEntity> _coreEntities(VillageSceneTileSpec spec) {
    final hideHall = spec.members < 2;
    final hideGuild = spec.guilds <= 0;
    return [
      for (final e in villagePlazaEntities)
        if (!(hideHall &&
                (e.id == 'hall' ||
                    e.id == 'chimney' ||
                    e.id == 'chimney_cap')) &&
            !(hideGuild && e.id == 'guild_hall'))
          e,
    ];
  }

  /// Unfiltered solid obstacles for placement checks — the full plaza
  /// template (including buildings hidden by member/guild gating) plus
  /// tree trunks. Mirrors the original `_boxes` footprint set exactly:
  /// hidden buildings still reserve their lots.
  List<VillageSceneEntity> _obstacleBoxes() => [
        ...villagePlazaEntities,
        ..._treeEntities(),
      ];

  /// Foliage trees — species picks the silhouette at render time.
  List<VillageSceneEntity> _treeEntities() => [
        for (final (i, t) in villageTrees.indexed)
          VillageSceneEntity(
            id: 'tree_${i + 1}',
            kind: 'tree',
            label: '',
            x: t.$1,
            z: t.$2,
            w: 0.5,
            d: 0.5,
            h: villageTreeTrunkHeights[i],
            color: 0x6B4A2A,
            detailed: false,
            shape: 'cylinder',
            species: t.$3,
          ),
      ];

  // ------------------------------------------------------------------
  // Street plan (formerly _pathAngle/_streetPlan/_streetCurve).
  // ------------------------------------------------------------------

  /// Per-village street-grid direction — seeded so each settlement's
  /// main street runs a different bearing.
  double _pathAngle(VillageSceneTileSpec t) =>
      (wildHash(t.gx, t.gy, 53) % 6283) / 1000.0;

  /// Estimated building count used to decide whether the cross street
  /// has been warranted yet — domiciles + unlocked civic tiers + NPC
  /// cottages/sites. Deliberately does NOT place anything (the street
  /// plan feeds slot generation, so counting must stay side-effect
  /// free).
  int _estBuildingCount(
      VillageSceneTileSpec t, VillageSceneHomeState? home) {
    var n = math.min(t.members, 10); // domiciles
    for (final tier in villageCivicTiers) {
      if (t.members >= tier.minMembers ||
          (tier.id == 'market' && t.market > 0) ||
          (tier.id == 'storehouse' &&
              t.self &&
              (home?.constructionProgress['storehouse'] ?? 0.0) > 0.0)) {
        n++;
      }
    }
    if (t.self && home != null) {
      n += home.cottageCount;
      for (final id in home.constructionProgress.keys) {
        if (id.replaceAll(RegExp(r'-\d+$'), '') == 'cottage' &&
            (home.constructionProgress[id] ?? 1.0) < 1.0) {
          n++;
        }
      }
    }
    return n;
  }

  /// A village's street plan as tile-local polylines. Every village
  /// starts with a single main street — a seeded curve that winds
  /// through the plaza (and the well beside it) edge to edge. Once the
  /// settlement has more than eight buildings a second street joins,
  /// roughly perpendicular, so the lane network grows with the town.
  List<List<(double, double)>> _streetPlan(
      VillageSceneTileSpec t, VillageSceneHomeState? home) {
    final streets = <List<(double, double)>>[
      _streetCurve(t.gx, t.gy, 61, _pathAngle(t)),
    ];
    if (_estBuildingCount(t, home) > 8) {
      // Cross street — perpendicular bearing with a seeded skew so
      // it crosses the main lane at the plaza at a village-specific
      // angle rather than always a perfect grid.
      final skew = _pathAngle(t) +
          math.pi / 2 +
          ((wildHash(t.gx, t.gy, 67) % 628) / 1000.0 - 0.314);
      streets.add(_streetCurve(t.gx, t.gy, 67, skew));
    }
    return streets;
  }

  /// One curving street: a smooth harmonic bow along bearing [ang],
  /// sampled edge to edge. All bows vanish at the tile center so the
  /// lane always crosses the town square instead of missing it.
  List<(double, double)> _streetCurve(
      int gx, int gy, int salt, double ang) {
    final ux = math.cos(ang), uz = math.sin(ang);
    final vx = -uz, vz = ux;
    final b1 = ((wildHash(gx, gy, salt) % 2000) / 1000.0 - 1.0) * 4.6;
    final b2 = ((wildHash(gx, gy, salt + 1) % 2000) / 1000.0 - 1.0) * 2.2;
    final b3 = ((wildHash(gx, gy, salt + 2) % 2000) / 1000.0 - 1.0) * 1.1;
    const l = 30.0;
    final pts = <(double, double)>[];
    for (var i = 0; i <= 12; i++) {
      final f = -1.0 + 2.0 * i / 12; // -1..1 along the street
      final off = b1 * math.sin(f * math.pi) +
          b2 * math.sin(f * 2 * math.pi) +
          b3 * math.sin(f * 3 * math.pi);
      pts.add((ux * f * l + vx * off, uz * f * l + vz * off));
    }
    return pts;
  }

  /// Deterministic street-frontage slots sampled along the village's
  /// street plan — stations every ~3 units on both sides of each lane.
  /// Ordered shuffled — callers take the first slots that fit.
  List<VillageFrontage> _streetSlots(
      VillageSceneTileSpec t, VillageSceneHomeState? home,
      math.Random rnd) {
    final out = <VillageFrontage>[];
    for (final line in _streetPlan(t, home)) {
      var dist = 0.0;
      var px = line.first.$1, pz = line.first.$2;
      var side = 1.0;
      for (var i = 1; i < line.length; i++) {
        final q = line[i];
        final dx = q.$1 - px, dz = q.$2 - pz;
        final l = math.sqrt(dx * dx + dz * dz);
        if (l < 0.01) {
          px = q.$1;
          pz = q.$2;
          continue;
        }
        final tx = dx / l, tz = dz / l;
        final nx = -tz, nz = tx;
        var d = 3.0 - (dist % 3.0);
        while (d <= l) {
          final sx = px + tx * d, sz = pz + tz * d;
          // Station bound keeps the frontage offset inside the tile.
          if (sx.abs() <= 16.5 && sz.abs() <= 16.5) {
            for (final s in [side, -side]) {
              out.add((sx: sx, sz: sz, nx: nx * s, nz: nz * s));
            }
          }
          side = -side;
          d += 3.0;
        }
        dist += l;
        px = q.$1;
        pz = q.$2;
      }
    }
    out.shuffle(rnd);
    return out;
  }

  /// Tile-local centre for a building of depth [d] on frontage record
  /// [s]: the street face lands just off the lane edge, with a little
  /// along-street jitter so rows don't form a ruler edge.
  (double, double) _frontagePos(
      VillageFrontage s, double d, math.Random rnd) {
    final dist = villageLaneHalf +
        villageFrontGap +
        d / 2 +
        (rnd.nextDouble() - 0.5) * 0.3;
    // Tangent along the street = the frontage normal rotated -90°.
    final tx = s.nz, tz = -s.nx;
    final j = (rnd.nextDouble() - 0.5) * 1.1;
    return (s.sx + s.nx * dist + tx * j, s.sz + s.nz * dist + tz * j);
  }

  /// House-level address — 'gx,gy.sx.sz' on an 8×8 sub-cell grid
  /// inside the atlas cell. Deterministic from position.
  static String lotId(int gx, int gy, double x, double z) {
    int lot(double v) => (((v + 22) / 5.5).floor()).clamp(0, 7);
    return '$gx,$gy.${lot(x)}.${lot(z)}';
  }

  // ------------------------------------------------------------------
  // Grown buildings.
  // ------------------------------------------------------------------

  /// Domicile cottages grown per village member — deterministic
  /// street-frontage slots so cottages line the lanes.
  List<VillageSceneEntity> _domiciles(
      VillageSceneTileSpec t,
      List<List<(double, double)>> streets,
      VillageSceneHomeState? home) {
    if (t.members <= 0) return const [];
    final rnd = math.Random(wildHash(t.gx, t.gy, 29));
    const palette = [
      0xC8A06A, 0xB8895A, 0xA8B088, 0xC8B090, 0x9A8AB8, 0xB08A6A,
    ];
    final out = <VillageSceneEntity>[];
    final obstacles = _obstacleBoxes();
    final trees = _treeEntities();
    for (final s in _streetSlots(t, home, rnd)) {
      if (out.length >= math.min(t.members, 10)) break;
      final w = 1.9 + rnd.nextDouble() * 0.7;
      final d = 1.7 + rnd.nextDouble() * 0.5;
      final h = 1.6 + rnd.nextDouble() * 0.5;
      final (x, z) = _frontagePos(s, d, rnd);
      var bad = false;
      for (final b in obstacles) {
        if (b.solid &&
            b.y0 <= 1.2 &&
            (x - b.x).abs() < b.w / 2 + 1.1 &&
            (z - b.z).abs() < b.d / 2 + 1.1) {
          bad = true;
          break;
        }
      }
      if (bad) continue;
      for (final tr in trees) {
        final dx = x - tr.x, dz = z - tr.z;
        if (dx * dx + dz * dz < 5.5) {
          bad = true;
          break;
        }
      }
      if (bad) continue;
      for (final d in out) {
        if ((x - d.x).abs() < 3.4 && (z - d.z).abs() < 3.4) {
          bad = true;
          break;
        }
      }
      if (bad) continue;
      final i = out.length;
      out.add(VillageSceneEntity(
        id: 'domicile_$i',
        kind: 'domicile',
        label: 'Cottage',
        x: x,
        z: z,
        w: w,
        d: d,
        h: h,
        color: palette[i % palette.length],
        shape: 'gable',
        roofScale: 0.7,
        lot: lotId(t.gx, t.gy, x, z),
      ));
    }
    return out;
  }

  /// Civic buildings unlocked as a village grows.
  List<VillageSceneEntity> _civic(
      VillageSceneTileSpec t,
      List<List<(double, double)>> streets,
      VillageSceneHomeState? home) {
    final out = <VillageSceneEntity>[];
    final doms = _domiciles(t, streets, home);
    final rnd = math.Random(wildHash(t.gx, t.gy, 41));
    final slots = _streetSlots(t, home, rnd);
    final obstacles = _obstacleBoxes();
    final trees = _treeEntities();
    for (final tier in villageCivicTiers) {
      if (t.members < tier.minMembers &&
          !(tier.id == 'market' && t.market > 0) &&
          !(tier.id == 'storehouse' &&
              t.self &&
              (home?.constructionProgress['storehouse'] ?? 0.0) > 0.0)) {
        continue;
      }
      var placed = false;
      for (final s in slots) {
        if (placed) break;
        final (x, z) = _frontagePos(s, tier.d, rnd);
        var bad = false;
        bool near(double bx, double bz, double bw, double bd,
            double pad) {
          return (x - bx).abs() < bw / 2 + pad &&
              (z - bz).abs() < bd / 2 + pad;
        }

        for (final b in obstacles) {
          if (b.solid && near(b.x, b.z, b.w, b.d, 1.2)) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        for (final tr in trees) {
          final dx = x - tr.x, dz = z - tr.z;
          if (dx * dx + dz * dz < 6.0) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        for (final d in doms) {
          if (near(d.x, d.z, d.w, d.d, 1.4)) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        for (final c in out) {
          if (near(c.x, c.z, c.w, c.d, 1.6)) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        out.add(VillageSceneEntity(
          id: tier.id,
          kind: 'civic',
          label: tier.label,
          x: x,
          z: z,
          w: tier.w,
          d: tier.d,
          h: tier.h,
          color: tier.color,
          shape: tier.shape,
          roofScale: tier.roofScale,
          lot: lotId(t.gx, t.gy, x, z),
        ));
        placed = true;
      }
    }
    return out;
  }

  /// Workplace accessory props rendered at each civic building —
  /// forge, mill sails, bell, awning, stall, etc. Non-solid dressing.
  List<VillageSceneEntity> _civicProps(VillageSceneEntity b) {
    VillageSceneEntity p(
            double x, double z, double w, double d, double h, int color,
            {double y0 = 0.0}) =>
        VillageSceneEntity(
          id: '',
          kind: 'civic_prop',
          label: '',
          x: x,
          z: z,
          w: w,
          d: d,
          h: h,
          color: color,
          y0: y0,
          solid: false,
          detailed: false,
          parentId: b.id,
        );
    return switch (b.id) {
      'tavern' => [
          p(b.x + b.w / 2 + 0.5, b.z - b.d / 4, 0.55, 0.55, 0.7,
              0x8A6A45),
          p(b.x - b.w / 2 - 0.35, b.z + b.d / 4, 0.12, 0.12, 1.5,
              0x6B4A2A),
          p(b.x - b.w / 2 - 0.35, b.z + b.d / 4, 1.0, 0.07, 0.34,
              0xE8C86A,
              y0: 1.05),
        ],
      'smithy' => [
          p(b.x + b.w / 2 + 0.45, b.z + b.d / 2 - 0.3, 0.6, 0.45, 0.5,
              0x4A4A52),
          p(b.x, b.z, 0.6, 0.6, 1.1, 0xA0522D, y0: b.h),
        ],
      'mill' => [
          p(b.x + b.w / 2 + 0.15, b.z, 0.1, 0.1, 1.6, 0x6B4A2A,
              y0: b.h * 0.55),
          p(b.x + b.w / 2 + 0.15, b.z, 1.5, 0.08, 0.28, 0xE8D8A0,
              y0: b.h * 0.62),
          p(b.x + b.w / 2 + 0.15, b.z, 0.28, 0.08, 1.5, 0xE8D8A0,
              y0: b.h * 0.62),
        ],
      'school' => [
          p(b.x - b.w / 2 - 0.3, b.z - b.d / 4, 0.12, 0.12, 1.6,
              0x6B4A2A),
          p(b.x - b.w / 2 - 0.3, b.z - b.d / 4, 0.8, 0.06, 0.4,
              0xC84A4A,
              y0: 1.35),
        ],
      'shop' => [
          p(b.x + b.w / 4, b.z + b.d / 2 + 0.3, 0.8, 0.5, 0.55,
              0xA87848),
          p(b.x - b.w / 4, b.z + b.d / 2 + 0.3, 0.8, 0.5, 0.55,
              0x8A9AB8),
        ],
      'market' => [
          p(b.x - b.w / 4, b.z + b.d / 2 + 0.35, 1.4, 0.6, 0.6,
              0x8A6F4D),
          p(b.x + b.w / 4, b.z + b.d / 2 + 0.35, 1.4, 0.6, 0.6,
              0x8A6F4D),
        ],
      'watchtower' => [
          p(b.x + b.w / 2 + 0.3, b.z, 0.1, b.d * 0.8, 0.08, 0x6B4A2A,
              y0: b.h * 0.8),
          p(b.x - b.w / 2 - 0.3, b.z, 0.1, b.d * 0.8, 0.08, 0x6B4A2A,
              y0: b.h * 0.8),
        ],
      'chapel' => [
          p(b.x - b.w / 2 - 0.3, b.z + b.d / 4, 0.4, 0.4, 0.9,
              0xD8C890),
          p(b.x + b.w / 2 + 0.3, b.z - b.d / 4, 0.4, 0.4, 0.9,
              0xD8C890),
        ],
      'storehouse' => [
          // Supply crates and barrels stacked by the door.
          p(b.x + b.w / 2 + 0.45, b.z + b.d / 4, 0.7, 0.7, 0.7,
              0x8A6238),
          p(b.x + b.w / 2 + 0.5, b.z + b.d / 4 + 0.75, 0.55, 0.55,
              0.55, 0xA8793F),
          p(b.x - b.w / 2 - 0.4, b.z - b.d / 4, 0.45, 0.45, 0.8,
              0x6B4A2A),
          p(b.x - b.w / 2 - 0.4, b.z - b.d / 4 + 0.6, 0.45, 0.45,
              0.8, 0x7A5230),
        ],
      _ => const [],
    };
  }

  /// NPC cottages — homes for the founding roster (tavern pair,
  /// workers, explorer) plus worker-raised cottages for newcomers.
  /// Home tile only.
  List<VillageSceneEntity> _npcCottages(
      VillageSceneTileSpec t,
      List<List<(double, double)>> streets,
      VillageSceneHomeState home) {
    final n = home.cottageCount.clamp(0, 40);
    final rnd = math.Random(wildHash(t.gx, t.gy, 53));
    const palette = [
      0xB08A5A, 0xA89070, 0xC0A080, 0x98886A, 0xB89A68, 0xA89878,
    ];
    final out = <VillageSceneEntity>[];
    final obstacles = _obstacleBoxes();
    final trees = _treeEntities();
    final doms = _domiciles(t, streets, home);
    final civics = _civic(t, streets, home);
    final avoid = [...civics, ...doms];
    for (final s in _streetSlots(t, home, rnd)) {
      // (domiciles/civics recomputed with [home] so the street plan
      // matches the self tile's full state.)
      if (out.length >= n) break;
      final w = 1.8 + rnd.nextDouble() * 0.6;
      final d = 1.6 + rnd.nextDouble() * 0.5;
      final h = 1.5 + rnd.nextDouble() * 0.4;
      final (x, z) = _frontagePos(s, d, rnd);
      var bad = false;
      for (final b in obstacles) {
        if (b.solid &&
            b.y0 <= 1.2 &&
            (x - b.x).abs() < b.w / 2 + 1.1 &&
            (z - b.z).abs() < b.d / 2 + 1.1) {
          bad = true;
          break;
        }
      }
      if (bad) continue;
      for (final tr in trees) {
        final dx = x - tr.x, dz = z - tr.z;
        if (dx * dx + dz * dz < 5.5) {
          bad = true;
          break;
        }
      }
      if (bad) continue;
      for (final d in avoid) {
        if ((x - d.x).abs() < d.w / 2 + 1.2 &&
            (z - d.z).abs() < d.d / 2 + 1.2) {
          bad = true;
          break;
        }
      }
      if (bad) continue;
      for (final d in out) {
        if ((x - d.x).abs() < 3.4 && (z - d.z).abs() < 3.4) {
          bad = true;
          break;
        }
      }
      if (bad) continue;
      final i = out.length;
      out.add(VillageSceneEntity(
        id: 'npc_home_$i',
        kind: 'npc_home',
        label: 'Cottage',
        x: x,
        z: z,
        w: w,
        d: d,
        h: h,
        color: palette[i % palette.length],
        shape: 'gable',
        roofScale: 0.65,
        lot: lotId(t.gx, t.gy, x, z),
      ));
    }
    return out;
  }

  /// Cottage sites the worker crew is raising — construction-map
  /// entries whose id is a cottage variant and not yet done. They
  /// keep their backend ids so progress lookups line up.
  List<VillageSceneEntity> _pendingCottageSites(
      VillageSceneTileSpec t,
      List<List<(double, double)>> streets,
      VillageSceneHomeState home) {
    if (!home.constructionLoaded) return const [];
    final ids = home.constructionProgress.keys
        .where((id) =>
            id.replaceAll(RegExp(r'-\d+$'), '') == 'cottage' &&
            (home.constructionProgress[id] ?? 1.0) < 1.0)
        .toList()
      ..sort();
    if (ids.isEmpty) return const [];
    final rnd = math.Random(wildHash(t.gx, t.gy, 59));
    final slots = _streetSlots(t, home, rnd);
    final out = <VillageSceneEntity>[];
    final obstacles = _obstacleBoxes();
    final doms = _domiciles(t, streets, home);
    final civics = _civic(t, streets, home);
    final npcHomes = _npcCottages(t, streets, home);
    final avoid = [...doms, ...civics, ...npcHomes];
    var si = 0;
    for (final id in ids) {
      var placed = false;
      while (si < slots.length && !placed) {
        final s = slots[si++];
        final (x, z) = _frontagePos(s, 1.8, rnd);
        var bad = false;
        for (final b in obstacles) {
          if (b.solid &&
              (x - b.x).abs() < b.w / 2 + 1.2 &&
              (z - b.z).abs() < b.d / 2 + 1.2) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        for (final d in avoid) {
          if ((x - d.x).abs() < d.w / 2 + 1.3 &&
              (z - d.z).abs() < d.d / 2 + 1.3) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        for (final d in out) {
          if ((x - d.x).abs() < 3.4 && (z - d.z).abs() < 3.4) {
            bad = true;
            break;
          }
        }
        if (bad) continue;
        out.add(VillageSceneEntity(
          id: id,
          kind: 'cottage_site',
          label: 'Cottage',
          x: x,
          z: z,
          w: 2.0,
          d: 1.8,
          h: 1.5,
          color: 0x9A7B58,
          shape: 'gable',
          roofScale: 0.65,
          lot: lotId(t.gx, t.gy, x, z),
        ));
        placed = true;
      }
      if (!placed) break;
    }
    return out;
  }

  /// Tent-camp positions for the home tile — a seeded cluster on the
  /// south-east verge in loose rows, like a real canvas town.
  List<VillageSceneEntity> _tents(
      VillageSceneTileSpec t, VillageSceneHomeState home) {
    final n = home.tentCount.clamp(0, 12);
    if (n <= 0) return const [];
    final rnd = math.Random(wildHash(t.gx, t.gy, 77));
    final cx = 13.0 + rnd.nextDouble() * 5 - 2.5;
    final cz = 13.0 + rnd.nextDouble() * 5 - 2.5;
    final out = <VillageSceneEntity>[];
    var i = 0;
    for (var r = 0; r < 3; r++) {
      for (var c = 0; c < 4; c++) {
        if (i >= n) break;
        out.add(VillageSceneEntity(
          id: 'tent_$i',
          kind: 'tent',
          label: '',
          x: cx + (c - 1.5) * 2.6 + (rnd.nextDouble() - 0.5),
          z: cz + (r - 1) * 2.4 + (rnd.nextDouble() - 0.5),
          w: 0,
          d: 0,
          h: 0,
          color: 0,
          solid: false,
          detailed: false,
          tint: i,
        ));
        i++;
      }
    }
    return out;
  }
}

/// Shared plaza template entities (formerly `VillageFirstPerson._boxes`
/// minus the tree trunks, which are emitted as `tree` entities by the
/// generator). Local tile coordinates.
const List<VillageSceneEntity> villagePlazaEntities = [
  VillageSceneEntity(
      id: 'bulletin_board',
      kind: 'core',
      label: 'Bulletin Board',
      x: -6,
      z: -10,
      w: 3.2,
      d: 2.4,
      h: 2.6,
      color: 0xE8C86A,
      shape: 'hip'),
  VillageSceneEntity(
      id: 'hall',
      kind: 'core',
      label: 'The Hall',
      x: 0,
      z: -11,
      w: 5.0,
      d: 3.6,
      h: 3.4,
      color: 0xC87A4A,
      roofScale: 1.35),
  VillageSceneEntity(
      id: 'commons',
      kind: 'core',
      label: 'The Commons',
      x: -10,
      z: 1,
      w: 3.0,
      d: 3.0,
      h: 2.2,
      color: 0x7AB86A,
      shape: 'hip'),
  VillageSceneEntity(
      id: 'guild_hall',
      kind: 'core',
      label: 'Guild Hall',
      x: 10,
      z: 1,
      w: 3.4,
      d: 3.0,
      h: 2.8,
      color: 0x9A7AC8,
      shape: 'spire'),
  VillageSceneEntity(
      id: 'well',
      kind: 'core',
      label: 'The Well',
      x: 0,
      z: -2,
      w: 1.6,
      d: 1.6,
      h: 1.0,
      color: 0x8A8A96,
      detailed: false),
  VillageSceneEntity(
      id: 'well_post1',
      kind: 'core',
      label: '',
      x: -0.55,
      z: -2,
      w: 0.14,
      d: 0.14,
      h: 1.15,
      color: 0x6B4A2A,
      detailed: false),
  VillageSceneEntity(
      id: 'well_post2',
      kind: 'core',
      label: '',
      x: 0.55,
      z: -2,
      w: 0.14,
      d: 0.14,
      h: 1.15,
      color: 0x6B4A2A,
      detailed: false),
  VillageSceneEntity(
      id: 'chimney_cap',
      kind: 'core',
      label: '',
      x: 1.6,
      z: -11.7,
      w: 0.8,
      d: 0.8,
      h: 0.18,
      color: 0x7A4A2A,
      detailed: false,
      y0: 4.55),
  // Plaza fence: posts + rails on all four sides, gaps at the paths.
  VillageSceneEntity(
      id: 'fence_n1',
      kind: 'core',
      label: '',
      x: -5,
      z: -7,
      w: 6,
      d: 0.14,
      h: 0.85,
      color: 0x8B6F4A,
      detailed: false),
  VillageSceneEntity(
      id: 'fence_n2',
      kind: 'core',
      label: '',
      x: 5,
      z: -7,
      w: 6,
      d: 0.14,
      h: 0.85,
      color: 0x8B6F4A,
      detailed: false),
  VillageSceneEntity(
      id: 'fence_s1',
      kind: 'core',
      label: '',
      x: -5,
      z: 7,
      w: 6,
      d: 0.14,
      h: 0.85,
      color: 0x8B6F4A,
      detailed: false),
  VillageSceneEntity(
      id: 'fence_s2',
      kind: 'core',
      label: '',
      x: 5,
      z: 7,
      w: 6,
      d: 0.14,
      h: 0.85,
      color: 0x8B6F4A,
      detailed: false),
  VillageSceneEntity(
      id: 'fence_w1',
      kind: 'core',
      label: '',
      x: -7,
      z: -5,
      w: 0.14,
      d: 6,
      h: 0.85,
      color: 0x8B6F4A,
      detailed: false),
  VillageSceneEntity(
      id: 'fence_w2',
      kind: 'core',
      label: '',
      x: -7,
      z: 5,
      w: 0.14,
      d: 6,
      h: 0.85,
      color: 0x8B6F4A,
      detailed: false),
  VillageSceneEntity(
      id: 'fence_e1',
      kind: 'core',
      label: '',
      x: 7,
      z: -5,
      w: 0.14,
      d: 6,
      h: 0.85,
      color: 0x8B6F4A,
      detailed: false),
  VillageSceneEntity(
      id: 'fence_e2',
      kind: 'core',
      label: '',
      x: 7,
      z: 5,
      w: 0.14,
      d: 6,
      h: 0.85,
      color: 0x8B6F4A,
      detailed: false),
  // Hall chimney poking through the north roof slope.
  VillageSceneEntity(
      id: 'chimney',
      kind: 'core',
      label: '',
      x: 1.6,
      z: -11.7,
      w: 0.55,
      d: 0.55,
      h: 1.5,
      color: 0xA0522D,
      detailed: false,
      y0: 3.1),
  // Signposts beside each plaza gate: wooden post + painted board.
  VillageSceneEntity(
      id: 'sign_n',
      kind: 'core',
      label: '',
      x: 1.9,
      z: -6.9,
      w: 0.12,
      d: 0.12,
      h: 1.3,
      color: 0x6B4A2A,
      detailed: false),
  VillageSceneEntity(
      id: 'sign_n_b',
      kind: 'core',
      label: '',
      x: 1.9,
      z: -6.9,
      w: 1.1,
      d: 0.08,
      h: 0.32,
      color: 0xC87A4A,
      detailed: false,
      y0: 1.02,
      solid: false),
  VillageSceneEntity(
      id: 'sign_s',
      kind: 'core',
      label: '',
      x: -1.9,
      z: 6.9,
      w: 0.12,
      d: 0.12,
      h: 1.3,
      color: 0x6B4A2A,
      detailed: false),
  VillageSceneEntity(
      id: 'sign_s_b',
      kind: 'core',
      label: '',
      x: -1.9,
      z: 6.9,
      w: 1.1,
      d: 0.08,
      h: 0.32,
      color: 0x7AB86A,
      detailed: false,
      y0: 1.02,
      solid: false),
  VillageSceneEntity(
      id: 'sign_w',
      kind: 'core',
      label: '',
      x: -6.9,
      z: -1.9,
      w: 0.12,
      d: 0.12,
      h: 1.3,
      color: 0x6B4A2A,
      detailed: false),
  VillageSceneEntity(
      id: 'sign_w_b',
      kind: 'core',
      label: '',
      x: -6.9,
      z: -1.9,
      w: 0.08,
      d: 1.1,
      h: 0.32,
      color: 0x9A7AC8,
      detailed: false,
      y0: 1.02,
      solid: false),
  VillageSceneEntity(
      id: 'sign_e',
      kind: 'core',
      label: '',
      x: 6.9,
      z: 1.9,
      w: 0.12,
      d: 0.12,
      h: 1.3,
      color: 0x6B4A2A,
      detailed: false),
  VillageSceneEntity(
      id: 'sign_e_b',
      kind: 'core',
      label: '',
      x: 6.9,
      z: 1.9,
      w: 0.08,
      d: 1.1,
      h: 0.32,
      color: 0xE8C86A,
      detailed: false,
      y0: 1.02,
      solid: false),
];

/// Foliage trees: position + fairy species — (x, z, species). Trunk
/// heights live in [villageTreeTrunkHeights] (same order).
const List<(double, double, String)> villageTrees = [
  (-14, -6, 'pine'),
  (-13, 7, 'spruce'),
  (-4, -14, 'maple'),
  (5, -14, 'oak'),
  (14, -8, 'fern'),
  (15, 9, 'spiral'),
  (-15, 11, 'pine'),
  (8, 13, 'fern'),
];

/// Trunk heights matching [villageTrees] order.
const List<double> villageTreeTrunkHeights = [2.4, 2.4, 2.4, 2.4, 1.0, 1.2, 2.4, 1.0];
