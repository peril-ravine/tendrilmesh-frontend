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
    final spanX = (maxX - minX + 8), spanZ = (maxZ - minZ + 8);
    final scale = math.min(w / spanX, h / spanZ);
    double px(double x) => (x - minX) * scale + (w - spanX * scale) / 2;
    double pz(double z) => (z - minZ) * scale + (h - spanZ * scale) / 2;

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

    // Village tiles.
    for (final v in _villages) {
      final geo = (v['geo'] as Map?)?.cast<String, dynamic>() ?? {};
      final gx = ((geo['x'] as num?)?.toDouble() ?? 0) * _tilePitch;
      final gz = ((geo['y'] as num?)?.toDouble() ?? 0) * _tilePitch;
      final isSelf = v['self'] == true;
      final theme = v['theme']?.toString() ?? 'meadow';
      final tileColor = theme == 'fairy' ? '#3d2f52' : '#2c4028';
      final x = px(gx - _tilePitch / 2), z = pz(gz - _tilePitch / 2);
      final tw = _tilePitch * scale, th = _tilePitch * scale;
      ctx.fillStyle = (isSelf ? '#4a5d3a' : tileColor).toJS;
      ctx.fillRect(x, z, tw, th);
      ctx.strokeStyle = (isSelf ? '#ffd166' : 'rgba(255,255,255,0.15)').toJS;
      ctx.lineWidth = isSelf ? 2.5 : 1;
      ctx.strokeRect(x, z, tw, th);
      // Label.
      ctx.fillStyle = '#f0e6c8'.toJS;
      ctx.font = '${math.max(10.0, tw * 0.09).round()}px sans-serif';
      ctx.textAlign = 'center';
      ctx.fillText('${v['name']}', x + tw / 2, z + th / 2 - 2);
      ctx.font = '${math.max(8.0, tw * 0.06).round()}px monospace';
      ctx.fillStyle = 'rgba(240,230,200,0.6)'.toJS;
      ctx.fillText('(${geo['x'] ?? 0}, ${geo['y'] ?? 0})',
          x + tw / 2, z + th / 2 + math.max(10.0, tw * 0.08));
      // Center plaza dot.
      ctx.fillStyle = 'rgba(255,255,255,0.25)'.toJS;
      ctx.beginPath();
      ctx.arc(x + tw / 2, z + th / 2 + math.max(14.0, tw * 0.1), 3, 0,
          math.pi * 2);
      ctx.fill();
    }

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
