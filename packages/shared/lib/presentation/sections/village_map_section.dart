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
    (-6, -9, 3.2, 2.4, 0xE8C86A, 'Board'),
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
  Timer? _timer;
  List<Map<String, dynamic>> _villages = const [];
  List<Map<String, dynamic>> _presence = const [];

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

    unawaited(_refresh());
    _timer = Timer.periodic(const Duration(seconds: 8), (_) => _refresh());
    _frameTimer();
    onWidgetRemoved(_wrap, () => _timer?.cancel());
    return _wrap;
  }

  Timer? _frame;
  void _frameTimer() {
    _frame = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (_wrap.isConnected) _draw();
    });
    onWidgetRemoved(_wrap, () => _frame?.cancel());
  }

  Future<void> _refresh() async {
    try {
      final atlas = await _client.getJson('/village/atlas');
      _villages = (atlas['villages'] as List? ?? const [])
          .whereType<Map>()
          .map((v) => v.cast<String, dynamic>())
          .toList();
    } catch (e) {
      TrellisLogger.debug('Village map atlas failed: $e');
    }
    try {
      final data = await _client.getJson('/village/presence');
      _presence = (data['presence'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
    } catch (_) {}
  }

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

    // Village hexes.
    for (final c in centers) {
      final v = c.$3;
      final geo = (v['geo'] as Map?)?.cast<String, dynamic>() ?? {};
      final gx = (geo['x'] as num?)?.toInt() ?? 0;
      final gz = (geo['y'] as num?)?.toInt() ?? 0;
      final isSelf = v['self'] == true;
      final fairy = v['theme']?.toString() == 'fairy';
      final cx = px(c.$1), cy = pz(c.$2);
      final r = hexR * fit;
      final u = r / 22; // px per world unit inside the tile
      tileXf['$gx,$gz'] = (cx, cy, u);

      // Hex base.
      hexPath(cx, cy, r);
      ctx.fillStyle = (isSelf ? '#4a5d3a' : (fairy ? '#3d2f52' : '#2c4028')).toJS;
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
      ctx.strokeStyle = (fairy ? '#b08d6a' : '#8a6f4d').toJS;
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
        ctx.fillStyle = (fairy
                ? ['#e8a0c0', '#a0d8b0', '#c0a0e0', '#f0d080'][i % 4]
                : '#3f7d3a')
            .toJS;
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

    // Presence dots — world coords → owning hex tile → pixel.
    for (final p in _presence) {
      final ax = (p['x'] as num?)?.toDouble();
      final az = (p['z'] as num?)?.toDouble();
      if (ax == null || az == null) continue;
      final gxp = ((ax + 22) / _tilePitch).floor();
      final gzp = ((az + 22) / _tilePitch).floor();
      final xf = tileXf['$gxp,$gzp'];
      if (xf == null) continue;
      final lx = ax - gxp * _tilePitch, lz = az - gzp * _tilePitch;
      if (lx.abs() > 22 || lz.abs() > 22) continue;
      final origin = p['origin']?.toString();
      final self = origin == null;
      ctx.fillStyle = (self ? '#ffd166' : '#7ec8ff').toJS;
      ctx.beginPath();
      ctx.arc(xf.$1 + lx * xf.$3, xf.$2 + lz * xf.$3,
          self ? 4 : 3, 0, math.pi * 2);
      ctx.fill();
    }
  }
}
