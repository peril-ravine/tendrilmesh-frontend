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
import '../village/village_tavern_schedule.dart';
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
    this.customEntities = const [],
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

  /// Player-built / externally-authored structures merged into the
  /// self tile (kind `custom`). Appended after generated content so
  /// they overlay the settlement.
  final List<VillageSceneEntity> customEntities;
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
      if (spec.self && home != null) ...home.customEntities,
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
      // The ambient cast belongs to the home village — peer tiles
      // render empty countryside until their own roster exists.
      actors: spec.self ? _actorRoster() : const [],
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

  // ------------------------------------------------------------------
  // Ambient actor roster (formerly hard-coded in the renderer).
  // ------------------------------------------------------------------

  /// The home village's deterministic cast: patrolling villagers,
  /// explorer sweepers, forage birds, scripted squirrels and the two
  /// cross-tile peddlers. Economy crews (workers, traders, road hands,
  /// gatherers) stay runtime-derived — they depend on roads, resource
  /// nodes and vitals, not just the scene.
  List<VillageSceneActor> _actorRoster() => [
        VillageSceneActor(
          id: 'elder_oak',
          kind: 'npc',
          name: 'Elder Oak',
          speed: 0.7,
          loop: const [
            [-1, -7.9],
            [1, -7.9],
            [1, -8.4],
            [-1, -8.4],
          ],
        ),
        VillageSceneActor(
          id: 'pathfinder_june',
          kind: 'npc',
          name: 'Pathfinder June',
          speed: 1.0,
          waitScale: 0.02,
          params: const {
            'explorer': true,
            'explorerWest': true,
            'explorerSpiral': true,
          },
        ),
        VillageSceneActor(
          id: 'surveyor_kit',
          kind: 'npc',
          name: 'Surveyor Kit',
          speed: 0.8,
          waitScale: 0.02,
          params: const {'explorer': true, 'explorerWest': false},
        ),
        VillageSceneActor(
          id: 'bird_0',
          kind: 'bird',
          name: 'bird',
          speed: 1.4,
          waitScale: 2.2,
          phase: 5.0,
          loop: const [
            [-12, 10],
            [-8, 10],
            [-8, 13],
            [-12, 13],
          ],
        ),
        VillageSceneActor(
          id: 'bird_1',
          kind: 'bird',
          name: 'bird',
          speed: 1.2,
          waitScale: 2.6,
          phase: 17.0,
          loop: const [
            [10, -12],
            [14, -12],
            [14, -9],
            [10, -9],
          ],
        ),
        VillageSceneActor(
          id: 'bird_2',
          kind: 'bird',
          name: 'bird',
          speed: 1.5,
          waitScale: 2.0,
          phase: 29.0,
          loop: const [
            [-14, -11],
            [-11, -11],
            [-11, -8],
            [-14, -8],
          ],
        ),
        VillageSceneActor(
          id: 'squirrel_0',
          kind: 'squirrel',
          name: 'squirrel',
          params: const {
            'period': 64.0,
            'phase': 0.0,
            'treeX': -14.0,
            'treeZ': -6.0,
            'branch': [-13.2, 2.3, -5.2],
            'roofA': [-11.4, 3.0, 0.4],
            'roofB': [-8.6, 3.0, 1.6],
            'spot': [-10.0, 1.0],
            'spotY': 3.0,
            'spotLabel': 'The Commons',
            'descend': [-13.0, -5.0],
            'ground': [
              [-15.2, -4.8],
              [-12.8, -4.8],
              [-12.8, -7.2],
              [-15.2, -7.2],
            ],
          },
        ),
        VillageSceneActor(
          id: 'squirrel_1',
          kind: 'squirrel',
          name: 'squirrel',
          params: const {
            'period': 71.0,
            'phase': 0.37,
            'treeX': 5.0,
            'treeZ': -14.0,
            'branch': [4.2, 2.3, -13.2],
            'roofA': [-2.3, 3.4, -12.6],
            'roofB': [2.3, 3.4, -9.4],
            'spot': [0.0, -11.0],
            'spotY': 3.4,
            'spotLabel': 'The Hall',
            'descend': [4.0, -13.0],
            'ground': [
              [3.8, -15.2],
              [6.2, -15.2],
              [6.2, -12.8],
              [3.8, -12.8],
            ],
          },
        ),
        VillageSceneActor(
          id: 'squirrel_2',
          kind: 'squirrel',
          name: 'squirrel',
          params: const {
            'period': 58.0,
            'phase': 0.61,
            'treeX': -4.0,
            'treeZ': -14.0,
            'branch': [-3.2, 2.3, -13.2],
            'roofA': [-7.4, 2.5, -10.4],
            'roofB': [-4.6, 2.5, -9.6],
            'spot': [-6.0, -10.0],
            'spotY': 2.5,
            'spotLabel': 'the Bulletin Board',
            'descend': [-4.5, -12.0],
            'ground': [
              [-5.2, -13.2],
              [-2.8, -13.2],
              [-2.8, -10.8],
              [-5.2, -10.8],
            ],
          },
        ),
        VillageSceneActor(
          id: 'peddler_fern',
          kind: 'wanderer',
          name: 'Peddler Fern',
          speed: 1.0,
          phase: 0.0,
        ),
        VillageSceneActor(
          id: 'tinker_joss',
          kind: 'wanderer',
          name: 'Tinker Joss',
          speed: 0.9,
          phase: 400.0,
        ),
      ];

  // ------------------------------------------------------------------
  // Rural / wild tiles (formerly VillageFirstPerson._buildWild*).
  // ------------------------------------------------------------------

  /// Static description of one rural atlas cell.
  VillageSceneTile generateWild(VillageWildSpec spec) {
    final b = _WildBuild(spec);
    b.tracks();
    b.water();
    b.props();
    return VillageSceneTile(
      gx: spec.gx,
      gy: spec.gy,
      name: wildTileName(spec.biome),
      self: false,
      kind: 'wild',
      theme: 'meadow',
      biome: spec.biome,
      nodeKind: spec.nodeKind,
      members: 0,
      guilds: 0,
      market: 0,
      streets: const [],
      tracks: b.tracksOut,
      entities: b.entities,
      quads: b.quads,
      water: VillageSceneWater(pools: b.pools, channels: b.channels),
      obstacles: [for (final o in b.obstacles) VillageSceneObstacle(o.$1, o.$2, o.$3)],
    );
  }

  /// Convenience: generate every wild cell ringing [villageSpecs]
  /// plus any resource-node cells, matching the renderer's ring.
  List<VillageSceneTile> generateWildAtlas(
    List<VillageSceneTileSpec> villageSpecs, {
    required Map<String, String> terrain,
    required Map<String, String> nodeKinds,
    String Function(int gx, int gy)? biomeFallback,
  }) {
    final occupied = {for (final s in villageSpecs) '${s.gx},${s.gy}'};
    String? biomeFor(int gx, int gy) {
      final terr = terrain['$gx,$gy'];
      if (terr != null) {
        final mapped = terrainToBiomeLocal(terr);
        if (mapped != null) return mapped;
      }
      if (occupied.contains('$gx,$gy')) return null;
      return biomeFallback?.call(gx, gy) ??
          wildBiomesLocal[wildHash(gx, gy) % wildBiomesLocal.length];
    }

    final out = <VillageSceneTile>[];
    final seen = <String>{};
    void add(int gx, int gy) {
      final key = '$gx,$gy';
      if (occupied.contains(key) || !seen.add(key)) return;
      final bio = biomeFor(gx, gy);
      if (bio == null) return;
      out.add(generateWild(VillageWildSpec(
        gx: gx,
        gy: gy,
        biome: bio,
        nodeKind: nodeKinds[key],
        occupied: occupied,
      )));
    }

    for (final s in villageSpecs) {
      for (var dy = -1; dy <= 1; dy++) {
        for (var dx = -1; dx <= 1; dx++) {
          if (dx == 0 && dy == 0) continue;
          add(s.gx + dx, s.gy + dy);
        }
      }
    }
    for (final key in nodeKinds.keys) {
      final parts = key.split(',');
      add(int.tryParse(parts[0]) ?? 0, int.tryParse(parts[1]) ?? 0);
    }
    return out;
  }

  // ------------------------------------------------------------------
  // Interiors (formerly VillageInterior._furnish/_buildSolids).
  // ------------------------------------------------------------------

  /// Generate the furnishing layout for a first-person interior.
  /// [spec.wallColor]/[spec.floorColor] are resolved by the caller
  /// from the village theme so the domain stays palette-free.
  VillageSceneInterior generateInterior(VillageInteriorSpec spec) {
    final b = _InteriorBuild(spec);
    b.furnish();
    return VillageSceneInterior(
      kind: spec.kind,
      title: spec.title,
      roomW: 9.0,
      roomD: 7.0,
      wallH: 2.7,
      doorW: 1.4,
      wallColor: spec.wallColor,
      floorColor: spec.floorColor,
      workerName: spec.workerName,
      seed: spec.seed,
      boxes: b.boxes,
      polys: b.polys,
      npcs: b.npcs,
      solids: b.solids,
    );
  }

  // ------------------------------------------------------------------
  // The Gateway tavern (formerly VillageTavern's static tables).
  // ------------------------------------------------------------------

  /// The tavern's furniture layout + local roster. Architectural
  /// dressing (timber framing, wainscot, glow) stays renderer-side.
  VillageSceneTavern generateTavern() {
    var i = 0;
    VillageSceneEntity box(
            double x, double z, double w, double d, double y0, double h,
            int color) =>
        VillageSceneEntity(
          id: 'tv_${i++}',
          kind: 'prop',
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
          variant: 'tavern',
        );

    final boxes = <VillageSceneEntity>[
      box(0, 0, 14.4, 10.4, -0.2, 0.2, 0x6E6252), // stone floor slab
      box(-4.2, -4.9, 3.4, 0.5, 0, 2.6, 0x544A3E), // fireplace
      box(5.9, -4.6, 1.0, 0.6, 0, 1.1, 0x4C3D2C), // bar nook
      // Ceiling beams.
      for (var bi = -2; bi <= 2; bi++)
        box(bi * 2.6, 0, 0.35, 10.6, 2.9, 0.25, 0x4A3520),
      // Door threshold.
      box(0, -4.35, 1.5, 0.45, 0, 0.07, 0x5A5248),
      // Window sills (frames/mullions are renderer-side wall quads).
      for (final wcx in [-5.0, 5.5])
        box(wcx, -5.25, 1.1, 0.18, 1.05, 0.07, 0x8A6F4D),
      // Fireplace mantel + firebox + candles.
      box(-4.2, -5.02, 3.4, 0.5, 1.02, 0.13, 0x5F3F24),
      box(-4.2, -4.9, 2.4, 0.3, 0, 0.22, 0x3A2C1C),
      box(-5.2, -4.95, 0.09, 0.09, 1.15, 0.22, 0xE8E0C8),
      box(-3.2, -4.95, 0.09, 0.09, 1.15, 0.22, 0xE8E0C8),
      // Bar counter + top + bottles + shelf bottles.
      box(6.35, -3.4, 1.7, 2.4, 0, 1.02, 0x6B4A2F),
      box(6.35, -3.4, 1.85, 2.55, 1.02, 0.07, 0x8A5A33),
      for (var bi = 0; bi < 4; bi++)
        box(5.9 + (bi % 2) * 0.9, -4.2 + (bi ~/ 2) * 0.9, 0.16, 0.16,
            1.09, 0.26 + (bi % 3) * 0.05,
            [0x3F7D3A, 0x7A3A2E, 0x2E4A7A, 0xA8802E][bi]),
      for (var bi = 0; bi < 3; bi++)
        box(7.0, -4.3 + bi * 0.8, 0.14, 0.14, 1.52, 0.3,
            [0x7A3A2E, 0x2E4A7A, 0xA8802E][bi]),
      // Bar stools.
      box(5.4, -4.3, 0.5, 0.5, 0, 0.55, 0x4A3520),
      box(5.4, -2.5, 0.5, 0.5, 0, 0.55, 0x4A3520),
      // Chandelier — chain, hub, candle ring.
      box(0, 0, 0.06, 0.06, 2.35, 0.65, 0x3A2C1C),
      box(0, 0, 0.5, 0.5, 2.28, 0.1, 0x8A6F3A),
      for (var ci = 0; ci < 8; ci++)
        box(math.cos(ci * math.pi / 4) * 0.72,
            math.sin(ci * math.pi / 4) * 0.72, 0.07, 0.07, 2.32, 0.24,
            0xE8E0C8),
      // Tables: top + pedestal base.
      for (final tb in tavernTables) ...[
        box(tb[0], tb[1], tb[2], tb[3], 0.72, 0.08, 0x8A5A33),
        box(tb[0], tb[1], tb[2] * 0.7, tb[3] * 0.7, 0, 0.72, 0x5F3F24),
      ],
      // Barrels (square-bodied like the original addBox pass).
      for (final b in tavernBarrels)
        box(b[0], b[1], b[2] * 2, b[2] * 2, 0, 0.9, 0x7D5A36),
      // Tankards + plates on each table.
      for (final tb in tavernTables) ...[
        box(tb[0] + 0.55, tb[1] - 0.25, 0.15, 0.15, 0.8, 0.16, 0xC8A86A),
        box(tb[0] - 0.5, tb[1] + 0.3, 0.28, 0.28, 0.8, 0.03, 0xD8D0C0),
      ],
      // Wall benches.
      box(-4.5, 4.7, 3.4, 0.45, 0, 0.45, 0x6B4A2F),
      box(4.5, 4.7, 3.4, 0.45, 0, 0.45, 0x6B4A2F),
      box(-6.9, -1.5, 0.45, 2.6, 0, 0.45, 0x6B4A2F),
    ];

    return VillageSceneTavern(
      roomW: 14.4,
      roomD: 10.4,
      wallH: 3.0,
      tables: tavernTables,
      barrels: tavernBarrels,
      boxes: boxes,
      seatSpots: [
        for (final s in tavernSeatSpots) [s.$1, s.$2],
      ],
      standSpots: [
        for (final s in tavernStandSpots) [s.$1, s.$2],
      ],
      npcs: [
        for (final (i, n) in tavernLocals.indexed)
          VillageSceneActor(
            id: 'tavern_npc_$i',
            kind: 'tavern_npc',
            name: n.name,
            speed: n.speed,
            loop: [
              for (final p in n.loop) [p.$1, p.$2],
            ],
            params: {
              'role': n.role,
              if (n.seatIndex != null) 'seatIndex': n.seatIndex,
              'shifts': [
                for (final s in n.shifts) [s.$1, s.$2],
              ],
            },
          ),
      ],
      barSpot: const [5.2, -3.4],
      hearthSpot: const [-2.6, -3.3],
    );
  }
}

/// Tables `[x, z, w, d]` — shared by the tavern layout and its
/// collision set (moved here from `VillageTavern._tables`).
const List<List<double>> tavernTables = [
  [-3.5, -1.5, 2.2, 1.4],
  [2.5, 0.5, 2.2, 1.4],
  [-0.5, 3.0, 2.0, 1.3],
];

/// Barrels `[x, z, radius]`.
const List<List<double>> tavernBarrels = [
  [5.8, -3.8, 0.45],
  [6.2, -2.9, 0.4],
  [-6.0, 4.0, 0.45],
];

/// Local tavern staff — (name, role, speed, loop, seatIndex, shifts).
typedef _TavernLocal = ({
  String name,
  String role,
  double speed,
  List<(double, double)> loop,
  int? seatIndex,
  List<(double, double)> shifts,
});

const List<_TavernLocal> tavernLocals = [
  (
    name: 'Marta',
    role: 'patron',
    speed: 0.5,
    loop: [(-4, -1), (3, -1), (3, 2), (-4, 2)],
    seatIndex: 0,
    shifts: [(17.0, 26.0)],
  ),
  (
    name: 'Oswin',
    role: 'server',
    speed: 0.4,
    loop: [(4, -2), (5.5, -2), (5.5, 1), (4, 1)],
    seatIndex: null,
    shifts: [(16.0, 25.0)],
  ),
  (
    name: 'Petra',
    role: 'patron',
    speed: 0.45,
    loop: [(-5, 3), (-1, 3), (-1, 4), (-5, 4)],
    seatIndex: 8,
    shifts: [(18.5, 27.5)],
  ),
  (
    name: 'Wren',
    role: 'bard',
    speed: 0.35,
    loop: [(-1.5, -3.0), (-0.5, -2.0), (0.8, -2.8)],
    seatIndex: null,
    shifts: [(17.0, 25.5)],
  ),
];

/// Static description of one rural atlas cell to generate.
class VillageWildSpec {
  const VillageWildSpec({
    required this.gx,
    required this.gy,
    required this.biome,
    this.nodeKind,
    this.occupied = const {},
  });

  final int gx, gy;
  final String biome;
  final String? nodeKind;

  /// Occupied village cells ('gx,gy') — dirt tracks connect to
  /// whichever neighbors are settlements.
  final Set<String> occupied;
}

/// Spec for [VillageSceneGenerator.generateInterior].
class VillageInteriorSpec {
  const VillageInteriorSpec({
    required this.kind,
    required this.title,
    required this.wallColor,
    required this.floorColor,
    this.workerName,
    this.seed = 0,
  });

  final String kind;
  final String title;
  final int wallColor, floorColor;
  final String? workerName;
  final int seed;
}

/// Mutable accumulator for wild-tile generation — mirrors the
/// renderer's `_Wild` but emits model records in tile-local coords.
class _WildBuild {
  _WildBuild(this.spec)
      : rnd = math.Random(wildHash(spec.gx, spec.gy, 7));

  final VillageWildSpec spec;
  final math.Random rnd;

  final List<VillageSceneEntity> entities = [];
  final List<VillageSceneQuad> quads = [];
  final List<List<double>> tracksOut = [];
  final List<List<double>> pools = [];
  final List<List<double>> channels = [];
  final List<(double, double, double)> obstacles = [];
  var _n = 0;

  String get _id => 'w_${_n++}';

  void quad(double x, double z, double w, double d, int color,
      {double y = 0.03, double angle = 0.0}) {
    quads.add(VillageSceneQuad(
        x: x, z: z, w: w, d: d, y: y, color: color, angle: angle));
  }

  void prop(double x, double z, double w, double d, double h, int color,
      {double y0 = 0.0,
      bool solid = true,
      bool detailed = false,
      String shape = 'gable',
      String? variant,
      Map<String, dynamic> meta = const {}}) {
    entities.add(VillageSceneEntity(
      id: _id,
      kind: 'prop',
      label: '',
      x: x,
      z: z,
      w: w,
      d: d,
      h: h,
      color: color,
      y0: y0,
      solid: solid,
      detailed: detailed,
      shape: shape,
      variant: variant,
      meta: meta,
    ));
  }

  void tree(double x, double z, String kind) {
    final shrub = kind == 'fern' || kind == 'spiral';
    entities.add(VillageSceneEntity(
      id: _id,
      kind: 'tree',
      label: '',
      x: x,
      z: z,
      w: 0.5,
      d: 0.5,
      h: shrub ? 1.0 : 2.3,
      color: 0x6B4A2A,
      detailed: false,
      shape: 'cylinder',
      species: kind,
    ));
  }

  void rock(double x, double z, double s) {
    prop(x, z, s, s * 0.8, s * 0.55, 0x8A8A92, variant: 'rock');
  }

  void hill(double x, double z, double r, double h, int color,
      {bool snow = false}) {
    entities.add(VillageSceneEntity(
      id: _id,
      kind: 'hill',
      label: '',
      x: x,
      z: z,
      w: r * 2,
      d: r * 2,
      h: h,
      color: color,
      detailed: false,
      shape: 'cone',
      variant: 'hill',
      meta: {if (snow) 'snow': true},
    ));
    obstacles.add((x, z, r * 0.85));
  }

  // -- placement helpers (tile-local; mirrors _wildProps' spot) ------

  (int, int) subIndex(double x, double z) {
    int c(double v) => (((v + 22) / 44) * 3).floor().clamp(0, 2);
    return (c(x), c(z));
  }

  int subRoll(int sx, int sz) =>
      wildHash(spec.gx, spec.gy, 700 + sx * 3 + sz);

  double segDist(double x1, double z1, double x2, double z2,
      double px, double pz) {
    final dx = x2 - x1, dz = z2 - z1;
    final l2 = dx * dx + dz * dz;
    if (l2 < 0.0001) return math.sqrt(math.pow(px - x1, 2) + math.pow(pz - z1, 2));
    var t = ((px - x1) * dx + (pz - z1) * dz) / l2;
    t = t.clamp(0.0, 1.0);
    final cx = x1 + t * dx, cz = z1 + t * dz;
    return math.sqrt(math.pow(px - cx, 2) + math.pow(pz - cz, 2));
  }

  bool onTrack(double x, double z) {
    for (final p in tracksOut) {
      if (segDist(p[0], p[1], p[2], p[3], x, z) < 1.7) return true;
    }
    return false;
  }

  bool waterAt(double x, double z) {
    for (final p in pools) {
      final dx = x - p[0], dz = z - p[1];
      final r = p[2] + 0.3;
      if (dx * dx + dz * dz < r * r) return true;
    }
    for (final c in channels) {
      if (segDist(c[0], c[1], c[2], c[3], x, z) < c[4] + 0.3) {
        return true;
      }
    }
    return false;
  }

  void spot(void Function(double, double) place) {
    for (var tries = 0; tries < 24; tries++) {
      final x = (rnd.nextDouble() - 0.5) * 38;
      final z = (rnd.nextDouble() - 0.5) * 38;
      if (x.abs() > 19 || z.abs() > 19) continue;
      if (onTrack(x, z)) continue;
      if (waterAt(x, z)) continue;
      final (sx, sz) = subIndex(x, z);
      if (subRoll(sx, sz) % 5 == 0 && rnd.nextInt(10) < 7) continue;
      place(x, z);
      return;
    }
  }

  (double, double)? pathSide() {
    if (tracksOut.isEmpty) return null;
    final p = tracksOut[rnd.nextInt(tracksOut.length)];
    final dx = p[2] - p[0], dz = p[3] - p[1];
    final l = math.sqrt(dx * dx + dz * dz);
    if (l < 0.01) return null;
    final f = 0.25 + rnd.nextDouble() * 0.5;
    final side = rnd.nextBool() ? 1.0 : -1.0;
    final off = 3.6 + rnd.nextDouble() * 2.4;
    return (
      p[0] + dx * f + (-dz / l) * off * side,
      p[1] + dz * f + (dx / l) * off * side,
    );
  }

  // -- dirt tracks ----------------------------------------------------

  void _trackSeg(double x1, double z1, double x2, double z2) {
    tracksOut.add([x1, z1, x2, z2]);
  }

  void track(double x1, double z1, double x2, double z2) {
    final dx = x2 - x1, dz = z2 - z1;
    final l = math.sqrt(dx * dx + dz * dz);
    if (l < 1) {
      _trackSeg(x1, z1, x2, z2);
      return;
    }
    final nx = -dz / l, nz = dx / l;
    var px = x1, pz = z1;
    for (var i = 1; i <= 3; i++) {
      final f = i / 3;
      final j = i == 3 ? 0.0 : (rnd.nextDouble() - 0.5) * l * 0.3;
      final mx = x1 + dx * f + nx * j, mz = z1 + dz * f + nz * j;
      _trackSeg(px, pz, mx, mz);
      px = mx;
      pz = mz;
    }
  }

  /// Dirt tracks from every village-adjacent edge to a wandering
  /// center point, plus one onward lane to a random outer edge.
  void tracks() {
    final center = ((rnd.nextDouble() - 0.5) * 7,
        (rnd.nextDouble() - 0.5) * 7);
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        if (dx == 0 && dy == 0) continue;
        if (!spec.occupied.contains('${spec.gx + dx},${spec.gy + dy}')) {
          continue;
        }
        final ex = dx != 0 ? dx * 21.0 : 0.0;
        final ez = dy != 0 ? dy * 21.0 : 0.0;
        track(ex, ez, center.$1, center.$2);
      }
    }
    final side = rnd.nextInt(4);
    final (ox2, oz2) = switch (side) {
      0 => (21.0, (rnd.nextDouble() - 0.5) * 40),
      1 => (-21.0, (rnd.nextDouble() - 0.5) * 40),
      2 => ((rnd.nextDouble() - 0.5) * 40, 21.0),
      _ => ((rnd.nextDouble() - 0.5) * 40, -21.0),
    };
    track(center.$1, center.$2, ox2, oz2);
  }

  // -- water -----------------------------------------------------------

  void streamSeg(double x1, double z1, double x2, double z2,
      {double width = 1.3}) {
    final dx = x2 - x1, dz = z2 - z1;
    final l = math.sqrt(dx * dx + dz * dz);
    if (l < 0.01) return;
    quad((x1 + x2) / 2, (z1 + z2) / 2, l, width, 0x6FA8C8,
        y: 0.045, angle: math.atan2(dz, dx));
  }

  void water() {
    switch (spec.biome) {
      case 'river':
        quad(0, 0, 40, 3.2, 0x7FB4CC, y: 0.04);
        channels.add([-20, 0, 20, 0, 1.7]);
        return;
      case 'swamp':
        for (var i = 0; i < 3; i++) {
          final px = (rnd.nextDouble() - 0.5) * 26;
          final pz = (rnd.nextDouble() - 0.5) * 26;
          final pw = 5 + rnd.nextDouble() * 4;
          final pd = 3.5 + rnd.nextDouble() * 3;
          quad(px, pz, pw, pd, 0x4E7E8E);
          pools.add([px, pz, 0.5 * math.sqrt(pw * pw + pd * pd)]);
        }
        return;
    }
    if (spec.biome != 'meadow' &&
        spec.biome != 'forest' &&
        spec.biome != 'farm') {
      return;
    }
    if (rnd.nextDouble() > 0.45) return;
    final horizontal = rnd.nextBool();
    final sx = (rnd.nextDouble() - 0.5) * 30;
    final sz = (rnd.nextDouble() - 0.5) * 30;
    final ex = horizontal
        ? (rnd.nextBool() ? 21.0 : -21.0)
        : (rnd.nextDouble() - 0.5) * 20;
    final ez = horizontal
        ? (rnd.nextDouble() - 0.5) * 20
        : (rnd.nextBool() ? 21.0 : -21.0);
    (double, double)? prev;
    for (var i = 1; i <= 8; i++) {
      final f = i / 8;
      final nx = sx + (ex - sx) * f + (rnd.nextDouble() - 0.5) * 5;
      final nz = sz + (ez - sz) * f + (rnd.nextDouble() - 0.5) * 5;
      if (prev != null) {
        streamSeg(prev.$1, prev.$2, nx, nz);
        channels.add([prev.$1, prev.$2, nx, nz, 0.85]);
      }
      prev = (nx, nz);
    }
    final last = prev ?? (sx, sz);
    streamSeg(last.$1, last.$2, ex, ez);
    channels.add([last.$1, last.$2, ex, ez, 0.85]);
  }

  // -- biome props -----------------------------------------------------

  static const _kinds = ['pine', 'spruce', 'maple', 'oak', 'fern', 'spiral'];

  void props() {
    switch (spec.biome) {
      case 'forest':
        for (var i = 0; i < 13; i++) {
          spot((x, z) => tree(x, z, _kinds[rnd.nextInt(_kinds.length)]));
        }
        spot((x, z) => hill(x, z, 6 + rnd.nextDouble() * 3,
            1.1 + rnd.nextDouble() * 0.8, 0x3E7C3A));
        spot((x, z) => hill(x, z, 5 + rnd.nextDouble() * 2,
            0.9 + rnd.nextDouble() * 0.6, 0x4E8F43));
      case 'farm':
        (double, double)? barnPos;
        for (var tries = 0; tries < 20 && barnPos == null; tries++) {
          final p = pathSide();
          if (p == null) break;
          if (p.$1.abs() > 16 || p.$2.abs() > 16) continue;
          if (waterAt(p.$1, p.$2)) continue;
          barnPos = p;
        }
        barnPos ??= ((rnd.nextDouble() - 0.5) * 10,
            (rnd.nextDouble() - 0.5) * 10);
        entities.add(VillageSceneEntity(
          id: 'barn',
          kind: 'prop',
          label: 'Barn',
          x: barnPos.$1,
          z: barnPos.$2,
          w: 4.2,
          d: 3.2,
          h: 2.6,
          color: 0x9A4A3A,
          shape: 'gable',
          roofScale: 0.8,
          detailed: true,
          variant: 'barn',
        ));
        for (var f = 0; f < 3; f++) {
          final fx = -14 + f * 9.0 + rnd.nextDouble() * 2;
          final fz = 6 + rnd.nextDouble() * 8;
          final fw = 6.5 + rnd.nextDouble() * 2;
          final fd = 4.0 + rnd.nextDouble();
          quad(fx, fz, fw, fd, 0x8AB84E);
          for (var r = 0; r < 4; r++) {
            quad(fx - fw / 2 + 0.5, fz - fd / 2 + 0.6 + r * (fd - 1.2) / 3,
                fw - 1.0, 0.35, 0x7AA03E);
          }
        }
        spot((x, z) => tree(x, z, 'oak'));
        spot((x, z) => tree(x, z, 'pine'));
      case 'swamp':
        for (var i = 0; i < 3; i++) {
          spot((x, z) => prop(x, z, 0.4, 0.4, 2.6, 0x5E4632,
              shape: 'cylinder', variant: 'snag'));
        }
        for (var i = 0; i < 14; i++) {
          spot((x, z) => prop(x, z, 0.09, 0.09,
              1.1 + rnd.nextDouble(), 0x4E7A3E,
              solid: false, variant: 'reed'));
        }
      case 'mountain':
        for (var i = 0; i < 7; i++) {
          spot((x, z) => rock(x, z, 0.9 + rnd.nextDouble() * 1.4));
        }
        for (var i = 0; i < 5; i++) {
          spot((x, z) => tree(x, z, 'pine'));
        }
        spot((x, z) => hill(x, z, 7 + rnd.nextDouble() * 3,
            2.2 + rnd.nextDouble() * 1.2, 0x6E7E62, snow: true));
        spot((x, z) => hill(x, z, 5 + rnd.nextDouble() * 2,
            1.6 + rnd.nextDouble(), 0x7A8B6A, snow: true));
      case 'hill':
        for (var i = 0; i < 3; i++) {
          spot((x, z) => tree(x, z, _kinds[rnd.nextInt(_kinds.length)]));
        }
        for (var i = 0; i < 3; i++) {
          spot((x, z) => hill(x, z, 5 + rnd.nextDouble() * 3,
              1.2 + rnd.nextDouble() * 1.0, 0x5E9A50));
        }
        spot((x, z) => rock(x, z, 0.7 + rnd.nextDouble() * 0.8));
      case 'river':
        for (var i = 0; i < 5; i++) {
          final sx = -12 + i * 6.0;
          final sz = (rnd.nextDouble() - 0.5) * 8;
          quad(sx, sz, 1.4, 1.0, 0x9A958A, y: 0.06);
        }
        for (var i = 0; i < 10; i++) {
          spot((x, z) => prop(x, z, 0.09, 0.09,
              0.9 + rnd.nextDouble() * 0.5, 0x4E7A3E,
              solid: false, variant: 'reed'));
        }
      case 'desert':
        for (var i = 0; i < 5; i++) {
          spot((x, z) {
            prop(x, z, 0.55, 0.55, 1.6 + rnd.nextDouble() * 0.9,
                0x3E8E4E,
                variant: 'desert_plant');
            prop(x + 0.5, z, 0.4, 0.4, 0.9, 0x3E8E4E,
                variant: 'desert_plant');
          });
        }
        for (var i = 0; i < 6; i++) {
          spot((x, z) => hill(x, z, 3.5 + rnd.nextDouble() * 2.5,
              0.5 + rnd.nextDouble() * 0.4, 0xE8CC8A));
        }
        spot((x, z) => rock(x, z, 0.8 + rnd.nextDouble()));
      default: // meadow
        for (var i = 0; i < 6; i++) {
          spot((x, z) => tree(x, z, _kinds[rnd.nextInt(_kinds.length)]));
        }
        spot((x, z) => hill(x, z, 5 + rnd.nextDouble() * 3,
            0.9 + rnd.nextDouble() * 0.7, 0x4E8F43));
    }

    // Resource-node dressing.
    if (spec.nodeKind != null) {
      switch (spec.nodeKind) {
        case 'grain':
          farmScene();
        case 'fiber':
          fiberScene();
        case 'stone':
          quarryScene(adit: false);
        case 'ore':
          quarryScene(adit: true);
        default: // lumber and unknown kinds
          woodlotScene();
      }
    }
  }

  /// Bounded field scene: tilled soil, crop rows, post-and-rail
  /// fence, scarecrow and haystack (grain nodes).
  void farmScene() {
    const fx = 15.0, fz = 13.0;
    final cx = (rnd.nextDouble() - 0.5) * 4;
    final cz = (rnd.nextDouble() - 0.5) * 4;
    quad(cx, cz, fx * 2, fz * 2, 0x4E3B28, y: 0.06);
    for (var r = -5; r <= 5; r++) {
      prop(cx, cz + r * (fz * 2 - 4) / 10, fx * 2 - 2, 0.9, 0.55,
          r.isEven ? 0xC8A83A : 0x7A9A3A,
          solid: false, variant: 'crop');
    }
    for (var x = -fx; x <= fx; x += 3.75) {
      for (final sz in [-fz, fz]) {
        prop(cx + x, cz + sz, 0.16, 0.16, 1.0, 0x6B4A2A,
            solid: false, variant: 'fence');
      }
    }
    for (var z = -fz + 3.75; z < fz; z += 3.75) {
      for (final sx in [-fx, fx]) {
        prop(cx + sx, cz + z, 0.16, 0.16, 1.0, 0x6B4A2A,
            solid: false, variant: 'fence');
      }
    }
    prop(cx - fx + 2, cz - fz + 3, 0.14, 0.14, 2.1, 0x6B4A2A,
        solid: false, variant: 'scarecrow');
    prop(cx - fx + 2, cz - fz + 3, 1.6, 0.12, 0.12, 0x6B4A2A,
        y0: 1.7, solid: false, variant: 'scarecrow');
    prop(cx - fx + 2, cz - fz + 3, 0.3, 0.3, 0.3, 0xD8B84A,
        y0: 2.0, solid: false, variant: 'scarecrow');
    hill(cx + fx - 2, cz + fz - 3, 1.5, 1.7, 0xD8B84A);
  }

  /// Fibre field — tilled plot with tall flax/reed rows.
  void fiberScene() {
    const fx = 14.0, fz = 12.0;
    final cx = (rnd.nextDouble() - 0.5) * 4;
    final cz = (rnd.nextDouble() - 0.5) * 4;
    quad(cx, cz, fx * 2, fz * 2, 0x46543A, y: 0.06);
    for (var r = -5; r <= 5; r++) {
      prop(cx, cz + r * (fz * 2 - 4) / 10, fx * 2 - 2, 0.5,
          2.2 + (r % 3).abs() * 0.3, 0x6A8A9A,
          solid: false, variant: 'fiber');
    }
  }

  /// Worked stone/ore cut: terraced walls, pit floor, spoil heap,
  /// rubble; [adit] adds headframe, cart and dark shaft mouths.
  void quarryScene({required bool adit}) {
    const tones = [0x7A7E86, 0x8A8E96, 0x6E727A];
    for (var i = 0; i < 3; i++) {
      final wx = -14 + i * 5 + rnd.nextDouble() * 2;
      final wz = -14.0 + i * 5;
      prop(wx, wz, 30 - i * 4, 2.4 + i * 0.5, 1.5, tones[i],
          variant: 'quarry');
    }
    quad(0, 8, 26, 12, 0x6E6250, y: 0.06);
    hill(12, 12, 3.2, 2.2, 0x7A7E86);
    for (var i = 0; i < 7; i++) {
      spot((x, z) => rock(x, z, 0.4 + rnd.nextDouble() * 0.7));
    }
    if (adit) {
      const hx = -4.0, hz = -12.0;
      for (final (dx, dz) in [
        (-1.2, -1.2),
        (1.2, -1.2),
        (-1.2, 1.2),
        (1.2, 1.2),
      ]) {
        prop(hx + dx, hz + dz, 0.28, 0.28, 4.2, 0x5A4632,
            variant: 'headframe');
      }
      prop(hx, hz, 3.4, 0.4, 3.4, 0x6E5238,
          y0: 4.2, variant: 'headframe');
      prop(hx + 3, hz + 1, 1.4, 0.9, 0.8, 0x4E5258, variant: 'ore_cart');
      prop(hx + 3, hz + 1.6, 1.4, 0.15, 0.15, 0x2E3238,
          y0: 0.4, variant: 'ore_cart');
      for (final ax in [-8.0, 2.0]) {
        prop(ax, -15, 1.3, 0.5, 1.6, 0x2E3238, variant: 'adit');
      }
    }
  }

  /// Woodlot: stumps, log piles, felled trunks.
  void woodlotScene() {
    for (var i = 0; i < 6; i++) {
      spot((x, z) {
        prop(x, z, 0.85, 0.85, 0.55, 0x6B4A2A, variant: 'stump');
        quad(x, z, 0.9, 0.9, 0xC8A068, y: 0.57);
      });
    }
    for (var p = 0; p < 2; p++) {
      spot((x, z) {
        prop(x, z, 3.4, 0.7, 0.55, 0x8A6238, variant: 'log_pile');
        for (var l = 0; l < 3; l++) {
          prop(x, z - 0.7 + l * 0.7, 3.0, 0.55, 0.4, 0xA8793F,
              y0: 0.35 + (l % 2) * 0.25, variant: 'log');
        }
      });
    }
    for (var i = 0; i < 2; i++) {
      spot((x, z) {
        prop(x, z, 4.2, 0.55, 0.55, 0x7A5230,
            y0: 0.28, variant: 'felled_trunk');
        prop(x + 1.2, z, 0.5, 0.4, 1.4, 0x6B4A2A,
            variant: 'felled_trunk');
      });
    }
  }
}

/// Mutable accumulator for interior furnishing — mirrors
/// `VillageInterior._furnish`/`_buildSolids`.
class _InteriorBuild {
  _InteriorBuild(this.spec);

  final VillageInteriorSpec spec;
  final List<VillageSceneEntity> boxes = [];
  final List<VillageSceneInteriorPoly> polys = [];
  final List<List<dynamic>> npcs = [];
  final List<List<double>> solids = [];
  var _n = 0;

  static int _shade(int rgb, double f) {
    int ch(int c) => ((c * f).round()).clamp(0, 255);
    return (ch((rgb >> 16) & 0xff) << 16) |
        (ch((rgb >> 8) & 0xff) << 8) |
        ch(rgb & 0xff);
  }

  void box(double cx, double cz, double w, double d, double y0,
      double h, int color) {
    boxes.add(VillageSceneEntity(
      id: 'f_${_n++}',
      kind: 'prop',
      label: '',
      x: cx,
      z: cz,
      w: w,
      d: d,
      h: h,
      color: color,
      y0: y0,
      solid: false,
      detailed: false,
      variant: 'furniture',
    ));
  }

  void quad(List<List<double>> v, int color, double shade) {
    polys.add(VillageSceneInteriorPoly(verts: v, color: color, shade: shade));
  }

  void npc(double x, double z, String name) {
    npcs.add([x, z, name]);
  }

  void solid(double cx, double cz, double hw, double hd) {
    solids.add([cx, cz, hw, hd]);
  }

  void furnish() {
    final wood = spec.floorColor;
    switch (spec.kind) {
      case 'cottage':
        box(1.8, -1.2, 1.8, 1.0, 0, 0.75, wood);
        box(1.8, -2.0, 0.4, 0.4, 0, 0.45, _shade(wood, 0.7));
        box(1.8, -0.4, 0.4, 0.4, 0, 0.45, _shade(wood, 0.7));
        box(-2.6, -2.4, 1.4, 2.0, 0, 0.6, _shade(wood, 0.75));
        box(3.4, 2.2, 0.9, 0.9, 0, 1.1, 0x8A5A3A);
        npc(0.6, -1.4, spec.workerName ?? 'Resident');
        solids.addAll(const [
          [1.8, -1.2, 0.9, 0.5],
          [-2.6, -2.4, 0.7, 1.0],
          [3.4, 2.2, 0.45, 0.45],
        ]);
      case 'smithy':
        box(-2.2, -1.8, 1.0, 0.6, 0, 0.9, 0x4A4A52);
        box(-1.4, -2.2, 0.5, 0.5, 0, 0.5, 0x33333A);
        quad([
          [-1.65, 0.3, -1.95],
          [-1.15, 0.3, -1.95],
          [-1.15, 0.8, -1.95],
          [-1.65, 0.8, -1.95],
        ], 0xFF8A2A, 1.9);
        box(2.4, -2.3, 1.6, 0.8, 0, 0.9, wood);
        npc(-1.8, -1.2, spec.workerName ?? 'Smith');
        solids.addAll(const [
          [-2.2, -1.8, 0.5, 0.3],
          [-1.4, -2.2, 0.25, 0.25],
          [2.4, -2.3, 0.8, 0.4],
        ]);
      case 'mill':
        box(-2.4, -1.6, 1.2, 1.2, 0, 0.5, 0x9A8A6A);
        box(2.2, -1.8, 1.4, 0.9, 0, 1.0, wood);
        box(0.4, -2.4, 0.8, 0.8, 0, 0.7, 0xC8B080);
        npc(-1.6, -0.8, spec.workerName ?? 'Miller');
        solids.addAll(const [
          [-2.4, -1.6, 0.6, 0.6],
          [2.2, -1.8, 0.7, 0.45],
        ]);
      case 'school':
        box(-1.6, -1.8, 1.6, 0.8, 0, 0.7, wood);
        box(1.8, -1.8, 1.6, 0.8, 0, 0.7, wood);
        box(0, -2.9, 2.4, 0.5, 0, 1.1, 0x8A6A45);
        box(-3.2, 1.8, 0.8, 0.8, 0, 0.5, 0x6B5A8A);
        npc(0, -2.2, spec.workerName ?? 'Teacher');
        solids.addAll(const [
          [-1.6, -1.8, 0.8, 0.4],
          [1.8, -1.8, 0.8, 0.4],
          [0, -2.9, 1.2, 0.25],
        ]);
      case 'shop':
        box(0, -2.2, 2.6, 0.7, 0, 1.0, 0x7A5A3A);
        box(-2.6, -1.4, 0.8, 0.6, 0, 0.5, 0x8A9AB8);
        box(2.6, -1.4, 0.8, 0.6, 0, 0.5, 0xA87848);
        box(-2.8, 1.6, 0.9, 0.9, 0, 1.0, wood);
        npc(0.8, -1.6, spec.workerName ?? 'Shopkeeper');
        solids.addAll(const [
          [0, -2.2, 1.3, 0.35],
          [-2.8, 1.6, 0.45, 0.45],
        ]);
      case 'market':
        box(-2.0, -1.6, 1.4, 0.8, 0, 0.75, wood);
        box(2.0, -1.6, 1.4, 0.8, 0, 0.75, wood);
        box(0, -0.6, 1.2, 0.7, 0, 0.6, 0x8A6F4D);
        box(-3.0, 1.4, 0.7, 0.7, 0, 0.55, 0x6FA84F);
        npc(0, -1.2, spec.workerName ?? 'Grocer');
        solids.addAll(const [
          [-2.0, -1.6, 0.7, 0.4],
          [2.0, -1.6, 0.7, 0.4],
          [0, -0.6, 0.6, 0.35],
        ]);
      case 'chapel':
        box(0, -2.6, 0.8, 1.6, 0, 0.9, 0xD8C890);
        box(-2.2, -1.8, 0.5, 1.4, 0, 0.45, 0x8A6A45);
        box(2.2, -1.8, 0.5, 1.4, 0, 0.45, 0x8A6A45);
        box(-2.2, 0.4, 0.5, 1.4, 0, 0.45, 0x8A6A45);
        box(2.2, 0.4, 0.5, 1.4, 0, 0.45, 0x8A6A45);
        npc(0, -1.4, spec.workerName ?? 'Caretaker');
        solids.addAll(const [
          [0, -2.6, 0.4, 0.8],
          [-2.2, -1.8, 0.25, 0.7],
          [2.2, -1.8, 0.25, 0.7],
          [-2.2, 0.4, 0.25, 0.7],
          [2.2, 0.4, 0.25, 0.7],
        ]);
      default:
        box(0, -1.8, 1.6, 0.9, 0, 0.75, wood);
        npc(1.5, -1.0, spec.workerName ?? 'Resident');
        solids.add(const [0, -1.8, 0.8, 0.45]);
    }
  }
}

/// Biome ids in hash-priority order (mirrors `wildBiomes` in
/// `village_biomes.dart` — duplicated so the domain layer stays
/// presentation-free).
const wildBiomesLocal = [
  'meadow',
  'forest',
  'farm',
  'swamp',
  'mountain',
  'desert',
];

/// Hub terrain id → biome (mirrors `terrainToBiome`).
String? terrainToBiomeLocal(String terrain) => switch (terrain) {
      'meadow' || 'forest' || 'hill' || 'mountain' || 'desert' ||
      'river' =>
        terrain,
      'marsh' || 'swamp' => 'swamp',
      _ => null,
    };

/// Display name for a wild tile.
String wildTileName(String biome) => switch (biome) {
      'forest' => 'Forest',
      'farm' => 'Farmland',
      'swamp' => 'Marsh',
      'mountain' => 'Highlands',
      'desert' => 'Wastes',
      'hill' => 'Uplands',
      'river' => 'River',
      _ => 'Meadow',
    };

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
