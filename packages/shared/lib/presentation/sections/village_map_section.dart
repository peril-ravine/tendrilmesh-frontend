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

    // Fit all tiles with margin.
    var minX = double.infinity, maxX = double.negativeInfinity;
    var minZ = double.infinity, maxZ = double.negativeInfinity;
    for (final v in _villages) {
      final geo = (v['geo'] as Map?)?.cast<String, dynamic>() ?? {};
      final gx = ((geo['x'] as num?)?.toDouble() ?? 0) * _tilePitch;
      final gz = ((geo['y'] as num?)?.toDouble() ?? 0) * _tilePitch;
      minX = math.min(minX, gx - _tilePitch / 2);
      maxX = math.max(maxX, gx + _tilePitch / 2);
      minZ = math.min(minZ, gz - _tilePitch / 2);
      maxZ = math.max(maxZ, gz + _tilePitch / 2);
    }
    // Anisotropic fit — tiles stretch to fill the whole canvas so a
    // two-village atlas doesn't letterbox. Radial marks are drawn as
    // ellipses to compensate.
    final spanX = maxX - minX + 4, spanZ = maxZ - minZ + 4;
    final scaleX = w / spanX, scaleZ = h / spanZ;
    double px(double x) => (x - minX) * scaleX;
    double pz(double z) => (z - minZ) * scaleZ;

    // Background.
    ctx.fillStyle = '#1c2b1e'.toJS;
    ctx.fillRect(0, 0, w, h);

    // Grid lines every tile pitch.
    ctx.strokeStyle = 'rgba(255,255,255,0.06)'.toJS;
    ctx.lineWidth = 1;
    for (var gx = minX; gx <= maxX + 0.1; gx += _tilePitch) {
      ctx.beginPath();
      ctx.moveTo(px(gx), 0);
      ctx.lineTo(px(gx), h);
      ctx.stroke();
    }
    for (var gz = minZ; gz <= maxZ + 0.1; gz += _tilePitch) {
      ctx.beginPath();
      ctx.moveTo(0, pz(gz));
      ctx.lineTo(w, pz(gz));
      ctx.stroke();
    }

    // Village tiles — detailed top-down layout per village.
    String hexOf(int rgb) =>
        '#${rgb.toRadixString(16).padLeft(6, '0')}';
    for (final v in _villages) {
      final geo = (v['geo'] as Map?)?.cast<String, dynamic>() ?? {};
      final gx = ((geo['x'] as num?)?.toDouble() ?? 0) * _tilePitch;
      final gz = ((geo['y'] as num?)?.toDouble() ?? 0) * _tilePitch;
      final isSelf = v['self'] == true;
      final theme = v['theme']?.toString() ?? 'meadow';
      final fairy = theme == 'fairy';
      final x = px(gx - _tilePitch / 2), z = pz(gz - _tilePitch / 2);
      final tw = _tilePitch * scaleX, th = _tilePitch * scaleZ;
      // Local tile coords (-22..22) → pixels inside this tile rect.
      double lx(double v_) => x + (v_ + 22) / 44 * tw;
      double lz(double v_) => z + (v_ + 22) / 44 * th;
      final ux = tw / 44, uz = th / 44; // px per world unit

      // Grass base + subtle mow stripes.
      ctx.fillStyle = (isSelf ? '#4a5d3a' : (fairy ? '#3d2f52' : '#2c4028')).toJS;
      ctx.fillRect(x, z, tw, th);
      ctx.fillStyle = 'rgba(255,255,255,0.03)'.toJS;
      for (var i = 0; i < 4; i++) {
        ctx.fillRect(x, z + th * i / 4, tw, th / 8);
      }

      // Dirt paths — the cross through each plaza.
      ctx.strokeStyle = (fairy ? '#b08d6a' : '#8a6f4d').toJS;
      ctx.lineWidth = math.max(1.5, ux * 3);
      ctx.beginPath();
      ctx.moveTo(lx(-20), lz(0));
      ctx.lineTo(lx(20), lz(0));
      ctx.moveTo(lx(0), lz(-20));
      ctx.lineTo(lx(0), lz(20));
      ctx.stroke();

      // Plaza fence at ±7 with gate gaps (|x|<2 on N/S, |z|<2 on E/W).
      ctx.strokeStyle = '#8B6F4A'.toJS;
      ctx.lineWidth = math.max(1.0, ux * 0.35);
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
        final bw = b.$3 * ux, bh = b.$4 * uz;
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
      ctx.ellipse(lx(_well.$1), lz(_well.$2), math.max(2.0, ux * 0.8),
          math.max(2.0, uz * 0.8), 0, 0, math.pi * 2);
      ctx.fill();
      ctx.strokeStyle = '#6B4A2A'.toJS;
      ctx.lineWidth = 1;
      ctx.stroke();

      // Trees — species-tinted dots.
      for (final tr in _trees) {
        ctx.fillStyle = (fairy
                ? ['#e8a0c0', '#a0d8b0', '#c0a0e0', '#f0d080'][(_trees.indexOf(tr)) % 4]
                : '#3f7d3a')
            .toJS;
        ctx.beginPath();
        ctx.ellipse(lx(tr.$1), lz(tr.$2), math.max(1.5, ux * 0.55),
            math.max(1.5, uz * 0.55), 0, 0, math.pi * 2);
        ctx.fill();
      }

      // Tile border + label.
      ctx.strokeStyle = (isSelf ? '#ffd166' : 'rgba(255,255,255,0.15)').toJS;
      ctx.lineWidth = isSelf ? 2.5 : 1;
      ctx.strokeRect(x, z, tw, th);
      ctx.fillStyle = '#f0e6c8'.toJS;
      ctx.font = '${math.max(10.0, tw * 0.09).round()}px sans-serif';
      ctx.textAlign = 'center';
      ctx.fillText('${v['name']}', x + tw / 2, z + th / 2 - 2);
      ctx.font = '${math.max(8.0, tw * 0.06).round()}px monospace';
      ctx.fillStyle = 'rgba(240,230,200,0.6)'.toJS;
      ctx.fillText('(${geo['x'] ?? 0}, ${geo['y'] ?? 0})',
          x + tw / 2, z + th / 2 + math.max(10.0, tw * 0.08));
    }

    // Faint links between geo-adjacent tiles.
    for (var i = 0; i < _villages.length; i++) {
      for (var j = i + 1; j < _villages.length; j++) {
        final a = (_villages[i]['geo'] as Map?)?.cast<String, dynamic>() ?? {};
        final b = (_villages[j]['geo'] as Map?)?.cast<String, dynamic>() ?? {};
        final dx = ((a['x'] as num?)?.toInt() ?? 0) -
            ((b['x'] as num?)?.toInt() ?? 0);
        final dy = ((a['y'] as num?)?.toInt() ?? 0) -
            ((b['y'] as num?)?.toInt() ?? 0);
        if (dx.abs() + dy.abs() != 1) continue;
        final ax = px((((a['x'] as num?)?.toDouble() ?? 0)) * _tilePitch);
        final az = pz((((a['y'] as num?)?.toDouble() ?? 0)) * _tilePitch);
        final bx = px((((b['x'] as num?)?.toDouble() ?? 0)) * _tilePitch);
        final bz = pz((((b['y'] as num?)?.toDouble() ?? 0)) * _tilePitch);
        // Hand-dashed connector (setLineDash interop is awkward).
        ctx.strokeStyle = 'rgba(255,255,255,0.10)'.toJS;
        ctx.lineWidth = 1;
        final segs = 8;
        for (var k = 0; k < segs; k += 2) {
          final f0 = k / segs, f1 = (k + 1) / segs;
          ctx.beginPath();
          ctx.moveTo(ax + (bx - ax) * f0, az + (bz - az) * f0);
          ctx.lineTo(ax + (bx - ax) * f1, az + (bz - az) * f1);
          ctx.stroke();
        }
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

    // Presence dots (absolute atlas coords).
    for (final p in _presence) {
      final ax = (p['x'] as num?)?.toDouble();
      final az = (p['z'] as num?)?.toDouble();
      if (ax == null || az == null) continue;
      final origin = p['origin']?.toString();
      final self = origin == null;
      ctx.fillStyle =
          (self ? '#ffd166' : '#7ec8ff').toJS;
      ctx.beginPath();
      ctx.arc(px(ax), pz(az), self ? 4 : 3, 0, math.pi * 2);
      ctx.fill();
    }
  }
}
