library trellis_shared.presentation.sections.village_map;

import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;

import 'package:web/web.dart' as web;
import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import '../../widgets/widget_lifecycle.dart';
import '../village/village_biomes.dart';

/// The Village atlas map — a top-down view of the geospatial village
/// grid: each connected village is a tile, avatars appear as dots at
/// their absolute atlas coordinates.
Element renderVillageMapSection(
    Section section, DesignTokens? designTokens) {
  return _VillageMap(section).mount();
}

class _VillageMap {
  _VillageMap(this.section);

  final Section section;
  static const double _tilePitch = 44.0;

  /// Tile-local village layout — mirrors the world template rendered by
  /// village_first_person.dart (buildings, well, trees, plaza fence).
  static const _buildings = <(double, double, double, double, int, String)>[
    (-6, -10, 3.2, 2.4, 0xE8C86A, 'Board'),
    (0, -11, 5.0, 3.6, 0xC87A4A, 'Hall'),
    (-10, 1, 3.0, 3.0, 0x7AB86A, 'Commons'),
    (10, 1, 3.4, 3.0, 0x9A7AC8, 'Guild'),
  ];
  static const _well = (0.0, -2.0);
  static const _trees = <(double, double)>[
    (-14, -6), (-13, 7), (-4, -14), (5, -14),
    (14, -8), (15, 9), (-15, 11), (8, 13),
  ];

  late final ApiClient _client;
  Timer? _atlasTimer;
  Timer? _presenceTimer;
  List<Map<String, dynamic>> _villages = const [];

  /// Hub world-map terrain ('gx,gy' → terrain id); empty → local
  /// hash biomes.
  Map<String, String> _terrain = {};

  /// Avatar dots with dead-reckoning — each presence poll updates
  /// position + smoothed velocity so dots glide between polls.
  final Map<String, _MapDot> _dots = {};

  late final HTMLCanvasElement _canvas;
  late final HTMLDivElement _wrap;
  web.CanvasRenderingContext2D? _ctx;

  Element mount() {
    final apiMeta =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiMeta == null) return document.createElement('div');
    _client = ApiClient(baseUrl: apiMeta.content)..initializeFromStorage();

    _wrap = document.createElement('div') as HTMLDivElement
      ..className = 'village-map trellis-widget-content';
    _canvas = document.createElement('canvas') as HTMLCanvasElement
      ..className = 'village-map-canvas';
    _wrap.appendChild(_canvas);
    final rawCtx = _canvas.getContext('2d');
    _ctx = rawCtx is web.CanvasRenderingContext2D ? rawCtx : null;

    unawaited(_refreshAtlas());
    unawaited(_refreshPresence());
    _atlasTimer =
        Timer.periodic(const Duration(seconds: 30), (_) => _refreshAtlas());
    _presenceTimer = Timer.periodic(
        const Duration(seconds: 4), (_) => _refreshPresence());
    _frameTimer();
    onWidgetRemoved(_wrap, () {
      _atlasTimer?.cancel();
      _presenceTimer?.cancel();
    });
    return _wrap;
  }

  Timer? _frame;
  void _frameTimer() {
    _frame = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (_wrap.isConnected) _draw();
    });
    onWidgetRemoved(_wrap, () => _frame?.cancel());
  }

  Future<void> _refreshAtlas() async {
    try {
      final atlas = await _client.getJson('/village/atlas');
      _villages = (atlas['villages'] as List? ?? const [])
          .whereType<Map>()
          .map((v) => v.cast<String, dynamic>())
          .toList();
      try {
        final wd = await _client.getJson('/village/world');
        final cells = wd['cells'];
        if (cells is Map) {
          _terrain = {
            for (final e in cells.entries)
              '${e.key}': e.value?.toString() ?? '',
          };
        }
      } catch (_) {}
    } catch (e) {
      TrellisLogger.debug('Village map atlas failed: $e');
    }
  }

  Future<void> _refreshPresence() async {
    try {
      final data = await _client.getJson('/village/presence');
      final list = data['presence'] as List? ?? const [];
      final now = DateTime.now().millisecondsSinceEpoch / 1000.0;
      final seen = <String>{};
      for (final p in list) {
        if (p is! Map) continue;
        final m = p.cast<String, dynamic>();
        final key = m['key']?.toString() ?? '';
        if (key.isEmpty) continue;
        seen.add(key);
        final x = (m['x'] as num?)?.toDouble();
        final z = (m['z'] as num?)?.toDouble();
        if (x == null || z == null) continue;
        final d = _dots.putIfAbsent(key, _MapDot.new);
        if (!d.seen) {
          d.x = x;
          d.z = z;
          d.tCur = now;
          d.seen = true;
        } else {
          final dt = now - d.tCur;
          final dist =
              math.sqrt(math.pow(x - d.x, 2) + math.pow(z - d.z, 2));
          if (dist > 0.05 && dt > 0.1) {
            final ivx = (x - d.x) / dt, ivz = (z - d.z) / dt;
            d.vx = d.vx * 0.5 + ivx * 0.5;
            d.vz = d.vz * 0.5 + ivz * 0.5;
            d.x = x;
            d.z = z;
            d.tCur = now;
          } else {
            d.vx *= 0.4;
            d.vz *= 0.4;
            d.x = x;
            d.z = z;
            d.tCur = now;
          }
        }
        d.lastSeen = now;
        d.self = m['origin'] == null;
        d.name = m['name']?.toString() ?? '';
        d.origin = m['origin']?.toString() ?? '';
      }
      for (final e in _dots.entries) {
        if (!seen.contains(e.key) && e.value.seen) {
          e.value.vx *= 0.3;
          e.value.vz *= 0.3;
        }
      }
      _dots.removeWhere((k, d) => now - d.lastSeen > 20);
    } catch (_) {}
  }

  /// Per-theme atlas colors: (hex base, path, tree dots).
  static (String, String, List<String>) _tilePalette(String theme) =>
      switch (theme) {
        'fairy' => (
            '#3d2f52',
            '#b08d6a',
            const ['#e8a0c0', '#a0d8b0', '#c0a0e0', '#f0d080']
          ),
        'frost' => (
            '#4a5f7d',
            '#9aa8b8',
            const ['#d8e8f8', '#a8d0e8', '#e8f4ff', '#b8d0e4']
          ),
        'dusk' => (
            '#332a44',
            '#8a6a50',
            const ['#c98a5a', '#4a7a4e', '#b0684e', '#5e8a58']
          ),
        _ => (
            '#2c4028',
            '#8a6f4d',
            const ['#3f7d3a', '#4a8a42', '#35703a', '#559a48']
          ),
      };

  void _draw() {
    final ctx = _ctx;
    if (ctx == null || !_canvas.isConnected) return;
    final w = _canvas.clientWidth.toDouble();
    final h = _canvas.clientHeight.toDouble();
    if (w < 10 || h < 10 || _villages.isEmpty) return;
    final dpr = web.window.devicePixelRatio;
    if (_canvas.width != (w * dpr).round()) {
      _canvas.width = (w * dpr).round();
      _canvas.height = (h * dpr).round();
    }
    ctx.setTransform(dpr.toJS, 0, 0, dpr, 0, 0);

    // Hex atlas: geo (x,y) maps to axial (q,r) on a pointy-top hex
    // grid. Hex circumradius ~24 world units so neighbours nearly tile.
    const hexR = 24.0;
    final centers = <(double, double, Map<String, dynamic>)>[];
    for (final v in _villages) {
      final geo = (v['geo'] as Map?)?.cast<String, dynamic>() ?? {};
      final q = (geo['x'] as num?)?.toDouble() ?? 0;
      final r = (geo['y'] as num?)?.toDouble() ?? 0;
      centers.add((
        math.sqrt(3) * hexR * (q + r / 2),
        1.5 * hexR * r,
        v,
      ));
    }
    // Uniform fit — hexagons stay regular.
    var minX = double.infinity, maxX = double.negativeInfinity;
    var minZ = double.infinity, maxZ = double.negativeInfinity;
    for (final c in centers) {
      minX = math.min(minX, c.$1 - hexR);
      maxX = math.max(maxX, c.$1 + hexR);
      minZ = math.min(minZ, c.$2 - hexR);
      maxZ = math.max(maxZ, c.$2 + hexR);
    }
    // Cover-fit: scale until the atlas fills the whole div — with few
    // villages the hexes enlarge right up to the edges (overflow crops
    // evenly on both sides rather than letterboxing).
    final spanX = maxX - minX + 8, spanZ = maxZ - minZ + 8;
    final fit = math.max((w - 8) / spanX, (h - 8) / spanZ);
    final midX = (minX + maxX) / 2, midZ = (minZ + maxZ) / 2;
    double px(double x) => w / 2 + (x - midX) * fit;
    double pz(double z) => h / 2 + (z - midZ) * fit;

    // world→pixel transform per geo tile, for presence dots.
    final tileXf = <String, (double, double, double)>{};

    // Background.
    ctx.fillStyle = '#1c2b1e'.toJS;
    ctx.fillRect(0, 0, w, h);

    void hexPath(double cx, double cy, double r) {
      ctx.beginPath();
      for (var i = 0; i < 6; i++) {
        final a = math.pi / 6 + i * math.pi / 3;
        final vx = cx + r * math.cos(a), vy = cy + r * math.sin(a);
        if (i == 0) {
          ctx.moveTo(vx, vy);
        } else {
          ctx.lineTo(vx, vy);
        }
      }
      ctx.closePath();
    }

    String hexOf(int rgb) =>
        '#${rgb.toRadixString(16).padLeft(6, '0')}';

    // Rural surround: biome-colored cells ringing each village — the
    // same deterministic generation the first-person renderer walks.
    final occupied = <String>{
      for (final v in _villages)
        '${(v['geo'] as Map?)?['x']},${(v['geo'] as Map?)?['y']}',
    };
    final wildCells = <(double, double, String)>[];
    for (final c in centers) {
      final geo = (c.$3['geo'] as Map?)?.cast<String, dynamic>() ?? {};
      final q = (geo['x'] as num?)?.toInt() ?? 0;
      final r = (geo['y'] as num?)?.toInt() ?? 0;
      for (var dq = -1; dq <= 1; dq++) {
        for (var dr = -1; dr <= 1; dr++) {
          if (dq == 0 && dr == 0) continue;
          final terr = _terrain['${q + dq},${r + dr}'];
          final bio = terr != null
              ? (terrainToBiome(terr) ??
                  wildBiomeAt(q + dq, r + dr, occupied))
              : wildBiomeAt(q + dq, r + dr, occupied);
          if (bio == null) continue;
          wildCells.add((
            math.sqrt(3) * hexR * ((q + dq) + (r + dr) / 2),
            1.5 * hexR * (r + dr),
            bio,
          ));
        }
      }
    }
    final seenWild = <String>{};
    for (final wc in wildCells) {
      // Deduplicate cells shared by two villages.
      final key = '${wc.$1.toStringAsFixed(3)},${wc.$2.toStringAsFixed(3)}';
      if (!seenWild.add(key)) continue;
      final side = hexR * 1.55;
      final cx = px(wc.$1) - side / 2, cy = pz(wc.$2) - side / 2;
      ctx.fillStyle = hexOf(wildGroundColor(wc.$3)).toJS;
      ctx.fillRect(cx, cy, side, side);
      ctx.strokeStyle = 'rgba(0,0,0,0.3)'.toJS;
      ctx.lineWidth = 1;
      ctx.strokeRect(cx, cy, side, side);
      // Sparse detail marks per biome.
      ctx.fillStyle = 'rgba(0,0,0,0.18)'.toJS;
      if (wc.$3 == 'forest' || wc.$3 == 'mountain') {
        for (var i = 0; i < 4; i++) {
          ctx.beginPath();
          ctx.arc(cx + side * (0.2 + i * 0.2), cy + side * 0.5,
              side * 0.07, 0, math.pi * 2);
          ctx.fill();
        }
      } else if (wc.$3 == 'desert') {
        ctx.beginPath();
        ctx.ellipse(cx + side / 2, cy + side / 2, side * 0.3, side * 0.12,
            0, 0, math.pi * 2);
        ctx.fill();
      } else if (wc.$3 == 'swamp') {
        ctx.fillStyle = 'rgba(70,110,120,0.7)'.toJS;
        ctx.beginPath();
        ctx.ellipse(cx + side / 2, cy + side / 2, side * 0.28, side * 0.18,
            0, 0, math.pi * 2);
        ctx.fill();
      } else if (wc.$3 == 'farm') {
        ctx.strokeStyle = 'rgba(60,90,40,0.5)'.toJS;
        for (var i = 1; i < 4; i++) {
          ctx.beginPath();
          ctx.moveTo(cx + side * i / 4, cy + side * 0.15);
          ctx.lineTo(cx + side * i / 4, cy + side * 0.85);
          ctx.stroke();
        }
      }
      if (side > 26) {
        ctx.fillStyle = 'rgba(240,230,200,0.55)'.toJS;
        ctx.font = '8px sans-serif';
        ctx.textAlign = 'center';
        ctx.fillText(wildLabel(wc.$3), cx + side / 2, cy + side - 3);
      }
    }

    // Village hexes.
    for (final c in centers) {
      final v = c.$3;
      final geo = (v['geo'] as Map?)?.cast<String, dynamic>() ?? {};
      final gx = (geo['x'] as num?)?.toInt() ?? 0;
      final gz = (geo['y'] as num?)?.toInt() ?? 0;
      final isSelf = v['self'] == true;
      final tilePal = _tilePalette(v['theme']?.toString() ?? 'meadow');
      final cx = px(c.$1), cy = pz(c.$2);
      final r = hexR * fit;
      final u = r / 22; // px per world unit inside the tile
      tileXf['$gx,$gz'] = (cx, cy, u);

      // Hex base.
      hexPath(cx, cy, r);
      ctx.fillStyle = (isSelf ? '#4a5d3a' : tilePal.$1).toJS;
      ctx.fill();

      // Clip details to the hex.
      ctx.save();
      hexPath(cx, cy, r);
      ctx.clip();
      double lx(double v_) => cx + v_ * u;
      double lz(double v_) => cy + v_ * u;

      // Grass sheen.
      ctx.fillStyle = 'rgba(255,255,255,0.03)'.toJS;
      for (var i = 0; i < 3; i++) {
        ctx.fillRect(cx - r, cy - r + (2 * r * i) / 3, 2 * r, r / 3);
      }

      // Dirt path cross.
      ctx.strokeStyle = tilePal.$2.toJS;
      ctx.lineWidth = math.max(1.5, u * 3);
      ctx.beginPath();
      ctx.moveTo(lx(-20), lz(0));
      ctx.lineTo(lx(20), lz(0));
      ctx.moveTo(lx(0), lz(-20));
      ctx.lineTo(lx(0), lz(20));
      ctx.stroke();

      // Plaza fence at ±7 with gate gaps.
      ctx.strokeStyle = '#8B6F4A'.toJS;
      ctx.lineWidth = math.max(1.0, u * 0.35);
      void fenceSeg(double ax, double az, double bx, double bz) {
        ctx.beginPath();
        ctx.moveTo(lx(ax), lz(az));
        ctx.lineTo(lx(bx), lz(bz));
        ctx.stroke();
      }
      fenceSeg(-7, -7, -2, -7); fenceSeg(2, -7, 7, -7);
      fenceSeg(-7, 7, -2, 7); fenceSeg(2, 7, 7, 7);
      fenceSeg(-7, -7, -7, -2); fenceSeg(-7, 2, -7, 7);
      fenceSeg(7, -7, 7, -2); fenceSeg(7, 2, 7, 7);

      // Buildings.
      for (final b in _buildings) {
        final bx = lx(b.$1 - b.$3 / 2), bz = lz(b.$2 - b.$4 / 2);
        final bw = b.$3 * u, bh = b.$4 * u;
        ctx.fillStyle = hexOf(b.$5).toJS;
        ctx.fillRect(bx, bz, bw, bh);
        ctx.strokeStyle = 'rgba(0,0,0,0.35)'.toJS;
        ctx.lineWidth = 1;
        ctx.strokeRect(bx, bz, bw, bh);
        if (bw > 18) {
          ctx.fillStyle = 'rgba(255,255,255,0.85)'.toJS;
          ctx.font = '8px sans-serif';
          ctx.textAlign = 'center';
          ctx.fillText(b.$6, bx + bw / 2, bz + bh / 2 + 3);
        }
      }

      // Well.
      ctx.fillStyle = '#8A8A96'.toJS;
      ctx.beginPath();
      ctx.arc(lx(_well.$1), lz(_well.$2), math.max(2.0, u * 0.8), 0,
          math.pi * 2);
      ctx.fill();
      ctx.strokeStyle = '#6B4A2A'.toJS;
      ctx.lineWidth = 1;
      ctx.stroke();

      // Trees.
      for (var i = 0; i < _trees.length; i++) {
        final tr = _trees[i];
        ctx.fillStyle = tilePal.$3[i % tilePal.$3.length].toJS;
        ctx.beginPath();
        ctx.arc(lx(tr.$1), lz(tr.$2), math.max(1.5, u * 0.55), 0,
            math.pi * 2);
        ctx.fill();
      }
      ctx.restore();

      // Hex border.
      hexPath(cx, cy, r);
      ctx.strokeStyle = (isSelf ? '#ffd166' : 'rgba(255,255,255,0.18)').toJS;
      ctx.lineWidth = isSelf ? 2.5 : 1.2;
      ctx.stroke();

      // Label.
      ctx.fillStyle = '#f0e6c8'.toJS;
      ctx.font = '${math.max(10.0, r * 0.11).round()}px sans-serif';
      ctx.textAlign = 'center';
      ctx.fillText('${v['name']}', cx, cy + r * 0.18);
      ctx.font = '${math.max(8.0, r * 0.08).round()}px monospace';
      ctx.fillStyle = 'rgba(240,230,200,0.6)'.toJS;
      ctx.fillText('($gx, $gz)', cx, cy + r * 0.34);
    }

    // Links between hex-adjacent villages (axial neighbours).
    const nbrs = [(1, 0), (0, 1), (-1, 1), (-1, 0), (0, -1), (1, -1)];
    final byGeo = <String, (double, double)>{};
    for (final c in centers) {
      final geo = (c.$3['geo'] as Map?)?.cast<String, dynamic>() ?? {};
      byGeo['${geo['x']},${geo['y']}'] = (c.$1, c.$2);
    }
    for (final c in centers) {
      final geo = (c.$3['geo'] as Map?)?.cast<String, dynamic>() ?? {};
      final q = (geo['x'] as num?)?.toInt() ?? 0;
      final r = (geo['y'] as num?)?.toInt() ?? 0;
      for (final n in nbrs) {
        final other = byGeo['${q + n.$1},${r + n.$2}'];
        if (other == null) continue;
        ctx.strokeStyle = 'rgba(255,255,255,0.12)'.toJS;
        ctx.lineWidth = 1.5;
        ctx.beginPath();
        ctx.moveTo(px(c.$1), pz(c.$2));
        ctx.lineTo(px(other.$1), pz(other.$2));
        ctx.stroke();
      }
    }

    // Compass.
    ctx.fillStyle = 'rgba(240,230,200,0.7)'.toJS;
    ctx.font = 'bold 13px sans-serif';
    ctx.textAlign = 'left';
    ctx.fillText('N ↑', 12, 24);

    // Legend.
    ctx.font = '10px sans-serif';
    ctx.fillStyle = '#ffd166'.toJS;
    ctx.beginPath();
    ctx.arc(w - 108, h - 34, 3, 0, math.pi * 2);
    ctx.fill();
    ctx.fillStyle = 'rgba(240,230,200,0.75)'.toJS;
    ctx.fillText('you / home', w - 100, h - 30);
    ctx.fillStyle = '#7ec8ff'.toJS;
    ctx.beginPath();
    ctx.arc(w - 108, h - 16, 3, 0, math.pi * 2);
    ctx.fill();
    ctx.fillStyle = 'rgba(240,230,200,0.75)'.toJS;
    ctx.fillText('visitors', w - 100, h - 12);

    // Ambient villager dots — deterministic wanderers per tile so the
    // map shows village life even when nobody is visiting. Position is
    // a pure function of time + seed: identical on every client.
    final now = DateTime.now().millisecondsSinceEpoch / 1000.0;
    for (final c in centers) {
      final geo = (c.$3['geo'] as Map?)?.cast<String, dynamic>() ?? {};
      final gx = (geo['x'] as num?)?.toInt() ?? 0;
      final gz = (geo['y'] as num?)?.toInt() ?? 0;
      final xf = tileXf['$gx,$gz'];
      if (xf == null) continue;
      for (var i = 0; i < 6; i++) {
        final seed = (gx * 73856093) ^ (gz * 19349663) ^ (i * 83492791);
        final ph = (seed % 628) / 100.0;
        final sp = 0.045 + (seed % 5) * 0.012;
        var dx = 11 * math.sin(now * sp + ph) +
            4 * math.sin(now * sp * 2.7 + ph * 1.3);
        var dz = 11 * math.cos(now * sp * 0.83 + ph * 0.7) +
            4 * math.sin(now * sp * 2.1 + ph * 1.9);
        final rr = math.sqrt(dx * dx + dz * dz);
        if (rr > 15) {
          dx *= 15 / rr;
          dz *= 15 / rr;
        }
        ctx.fillStyle = 'rgba(160,190,160,0.5)'.toJS;
        ctx.beginPath();
        ctx.arc(xf.$1 + dx * xf.$3, xf.$2 + dz * xf.$3, 2, 0,
            math.pi * 2);
        ctx.fill();
      }
    }

    // Avatar dots — dead-reckoned positions glide between polls.
    for (final e in _dots.entries) {
      final d = e.value;
      if (!d.seen || now - d.lastSeen > 12) continue;
      var ex = now - d.tCur;
      if (ex < 0) ex = 0;
      if (ex > 8) ex = 8;
      final ax = d.x + d.vx * ex, az = d.z + d.vz * ex;
      final gxp = ((ax + 22) / _tilePitch).floor();
      final gzp = ((az + 22) / _tilePitch).floor();
      final xf = tileXf['$gxp,$gzp'];
      if (xf == null) continue;
      final lx = ax - gxp * _tilePitch, lz = az - gzp * _tilePitch;
      if (lx.abs() > 22 || lz.abs() > 22) continue;
      final px = xf.$1 + lx * xf.$3, py = xf.$2 + lz * xf.$3;
      ctx.fillStyle = (d.self ? '#ffd166' : '#7ec8ff').toJS;
      ctx.beginPath();
      ctx.arc(px, py, d.self ? 4 : 3, 0, math.pi * 2);
      ctx.fill();
      // Name label once tiles are large enough to read it.
      if (xf.$3 > 1.4 && d.name.isNotEmpty) {
        final label = d.origin.isEmpty ? d.name : '${d.name} · ${d.origin}';
        ctx.font = '9px sans-serif';
        ctx.textAlign = 'center';
        ctx.fillStyle = 'rgba(0,0,0,0.55)'.toJS;
        ctx.fillText(label, px + 1, py - 6);
        ctx.fillStyle = (d.self ? '#ffd166' : '#7ec8ff').toJS;
        ctx.fillText(label, px, py - 7);
        ctx.textAlign = 'start';
      }
    }
  }
}

/// Dead-reckoning state for one avatar dot on the atlas.
class _MapDot {
  double x = 0, z = 0;
  double vx = 0, vz = 0;
  bool seen = false;
  bool self = true;
  String name = '';
  String origin = '';
  double tCur = 0;
  double lastSeen = 0;
}
