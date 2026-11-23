library trellis_shared.presentation.sections.village_map;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:math' as math;

import 'package:web/web.dart' as web;
import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/village_scene/village_scene_generator.dart';
import '../../domain/village_scene/village_scene_model.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import '../../widgets/widget_lifecycle.dart';
import '../village/village_biomes.dart';
import 'client_portal_common.dart';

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
  Timer? _atlasTimer;
  Timer? _presenceTimer;
  Timer? _posTimer;
  List<Map<String, dynamic>> _villages = const [];
  List<Map<String, dynamic>> _roads = const [];
  List<Map<String, dynamic>> _nodes = const [];

  /// G.2 scene model cache — village hex glyphs consume the same
  /// deterministic layout the first-person renderer uses.
  static const _sceneGen = VillageSceneGenerator();
  final Map<String, VillageSceneTile> _sceneCache = {};

  /// Hub world-map terrain ('gx,gy' → terrain id); empty → local
  /// hash biomes.
  Map<String, String> _terrain = {};

  /// Geo-map cell bounds for the full hex grid.
  int _bMinX = -4, _bMaxX = 4, _bMinY = -4, _bMaxY = 4;

  /// Hub-consolidated avatar position reports.
  List<Map<String, dynamic>> _positions = const [];

  /// Public village-world digest (`/village/overview`) for the
  /// visitor-facing card — no auth required server-side.
  Map<String, dynamic>? _overview;
  late final HTMLDivElement _overviewCard;
  bool _overviewOpen = true;
  String? _overviewSig;

  /// Set when the atlas poll fails — the overview card switches from
  /// "asking…" to an offline note until the hub answers again.
  bool _atlasFailed = false;
  String _enterText = 'Enter the village →';
  String _enterLink = '/';
  String _offlineText = 'The Village is offline right now.';

  /// Camera: zoom multiplier over the cover-fit, and pan offset in
  /// map-world units added to the fitted centre.
  double _zoom = 1.0;
  double _panX = 0, _panZ = 0;
  // Last computed view transform (for zoom-to-cursor + drag pan).
  double _fit = 1, _midX = 0, _midZ = 0, _viewW = 0, _viewH = 0;

  /// Avatar dots with dead-reckoning — each presence poll updates
  /// position + smoothed velocity so dots glide between polls.
  final Map<String, _MapDot> _dots = {};

  late final HTMLCanvasElement _canvas;
  late final HTMLDivElement _wrap;
  web.CanvasRenderingContext2D? _ctx;

  Element mount() {
    final client = nodeApiClient();
    if (client == null) return document.createElement('div');
    _client = client;

    final content = section.content is Map
        ? (section.content as Map).cast<String, dynamic>()
        : <String, dynamic>{};
    final anchorId = content['anchorId']?.toString();
    final height = content['height']?.toString();
    _enterText = content['enterText']?.toString() ?? _enterText;
    _enterLink = content['enterLink']?.toString() ?? _enterLink;
    _offlineText = content['offlineText']?.toString() ?? _offlineText;

    _wrap = document.createElement('div') as HTMLDivElement
      ..className = 'village-map trellis-widget-content'
      ..style.position = 'relative';
    if (anchorId != null && anchorId.isNotEmpty) {
      _wrap.id = anchorId;
    }
    if (height != null && height.isNotEmpty) {
      _wrap.style.height = height;
      _wrap.style.minHeight = '0px';
    }
    _canvas = document.createElement('canvas') as HTMLCanvasElement
      ..className = 'village-map-canvas';
    if (height != null && height.isNotEmpty) {
      _canvas.style.height = '100%';
    }
    _wrap.appendChild(_canvas);
    _addMapControls();
    _overviewCard = _buildOverviewCard();
    _renderOverview();
    _wrap.appendChild(_overviewCard);
    _bindCamera();
    final rawCtx = _canvas.getContext('2d');
    _ctx = rawCtx is web.CanvasRenderingContext2D ? rawCtx : null;

    unawaited(_refreshAtlas());
    unawaited(_refreshPresence());
    unawaited(_refreshPositions());
    _atlasTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!web.document.hidden) unawaited(_refreshAtlas());
    });
    _presenceTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!web.document.hidden) unawaited(_refreshPresence());
    });
    _posTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!web.document.hidden) unawaited(_refreshPositions());
    });
    _frameTimer();
    onWidgetRemoved(_wrap, () {
      _atlasTimer?.cancel();
      _presenceTimer?.cancel();
      _posTimer?.cancel();
    });
    return _wrap;
  }

  /// Visitor-facing "village world" card — the public face of the
  /// mesh: who's out there, the roads, and what's being built.
  HTMLDivElement _buildOverviewCard() {
    final card = document.createElement('div') as HTMLDivElement
      ..className = 'village-map-overview'
      ..style.cssText =
          'position:absolute;top:8px;left:8px;z-index:2;max-width:230px;'
          'background:rgba(18,26,20,0.88);border:1px solid rgba(240,230,200,0.18);'
          'border-radius:8px;color:#efe6cc;font-size:11px;line-height:1.45;'
          'padding:8px 10px;backdrop-filter:blur(3px)';
    return card;
  }

  void _renderOverview() {
    final card = _overviewCard;
    final o = _overview;
    // Skip the rebuild when nothing the card displays has changed —
    // the atlas poll fires every 30s and most ticks are identical.
    final sig = '${_overviewOpen}|$_atlasFailed|${jsonEncode(o)}';
    if (sig == _overviewSig) return;
    _overviewSig = sig;
    card.textContent = '';

    final head = document.createElement('div') as HTMLDivElement
      ..style.cssText = 'display:flex;justify-content:space-between;'
          'align-items:center;cursor:pointer;user-select:none';
    head.appendChild(document.createElement('span') as HTMLSpanElement
      ..textContent = 'The village world'
      ..style.fontWeight = '600');
    final toggle = document.createElement('span') as HTMLSpanElement
      ..textContent = _overviewOpen ? '–' : '+';
    head.appendChild(toggle);
    head.onClick.listen((_) {
      _overviewOpen = !_overviewOpen;
      _renderOverview();
    });
    card.appendChild(head);
    if (!_overviewOpen) return;

    if (o == null) {
      card.appendChild((document.createElement('div') as HTMLDivElement)
        ..textContent = _atlasFailed ? _offlineText : 'Asking the villages…'
        ..style.opacity = '0.6');
      return;
    }

    final totals = (o['totals'] as Map?)?.cast<String, dynamic>() ?? {};
    final stats = document.createElement('div') as HTMLDivElement
      ..textContent =
          '${totals['villages'] ?? 0} villages · ${totals['members'] ?? 0} members · '
          '${totals['people_now'] ?? 0} about now · '
          '${o['roads_completed'] ?? 0}/${(o['roads'] as List? ?? const []).length} roads'
      ..style.cssText = 'opacity:0.85;margin:2px 0 6px';
    card.appendChild(stats);

    final list = document.createElement('div') as HTMLDivElement
      ..style.cssText = 'max-height:120px;overflow-y:auto';
    for (final v in (o['villages'] as List? ?? const [])) {
      if (v is! Map) continue;
      final m = v.cast<String, dynamic>();
      final construction = (m['construction'] as List? ?? const [])
          .map((c) => c.toString())
          .join(', ');
      final pop = m['population'];
      final out = m['out'];
      final row = document.createElement('div') as HTMLDivElement
        ..textContent =
            '${m['name']} · ${m['theme']} · '
            '${pop is num ? '$pop' : m['member_count']} residents'
            '${out is num ? ' · ~$out out' : ''}'
            '${construction.isNotEmpty ? ' · raising: $construction' : ''}'
        ..style.cssText = 'padding:1px 0;white-space:nowrap;overflow:hidden;'
            'text-overflow:ellipsis';
      list.appendChild(row);
    }
    card.appendChild(list);

    final a = document.createElement('a') as HTMLAnchorElement
      ..href = _enterLink
      ..textContent = _enterText
      ..style.cssText = 'display:inline-block;margin-top:6px;color:#e8c86a;'
          'text-decoration:none';
    card.appendChild(a);
  }

  /// Zoom / pan / reset controls overlaid on the map.
  void _addMapControls() {
    final ctl = document.createElement('div') as HTMLDivElement
      ..style.cssText =
          'position:absolute;top:8px;right:8px;display:flex;gap:4px;z-index:2';
    for (final (label, action) in [
      ('+', () => _zoomBy(1.4)),
      ('−', () => _zoomBy(1 / 1.4)),
      ('⌂', () {
        _zoom = 1;
        _panX = 0;
        _panZ = 0;
      }),
    ]) {
      final b = document.createElement('button') as HTMLButtonElement
        ..textContent = label
        ..style.cssText =
            'width:26px;height:26px;border-radius:6px;border:1px solid rgba(255,255,255,0.25);'
            'background:rgba(20,30,22,0.85);color:#f0e6c8;font-size:14px;cursor:pointer';
      b.onClick.listen((_) => action());
      ctl.appendChild(b);
    }
    _wrap.appendChild(ctl);
    final hint = document.createElement('div') as HTMLDivElement
      ..textContent = 'scroll to zoom · drag to pan'
      ..style.cssText =
          'position:absolute;left:10px;bottom:6px;font-size:10px;color:rgba(240,230,200,0.5);pointer-events:none';
    _wrap.appendChild(hint);
  }

  void _zoomBy(double factor) {
    _zoom = (_zoom * factor).clamp(0.4, 16.0);
  }

  /// Wheel zoom-to-cursor + drag pan on the canvas.
  void _bindCamera() {
    _canvas.onwheel = ((WheelEvent e) {
      e.preventDefault();
      final rect = _canvas.getBoundingClientRect();
      final cx = e.clientX - rect.left;
      final cy = e.clientY - rect.top;
      final s = _fit * _zoom;
      if (s <= 0) return;
      // World point under the cursor stays put across the zoom.
      final wx = _midX + _panX + (cx - _viewW / 2) / s;
      final wz = _midZ + _panZ + (cy - _viewH / 2) / s;
      _zoom = (_zoom * math.exp(-e.deltaY * 0.0012)).clamp(0.4, 16.0);
      final s2 = _fit * _zoom;
      _panX = wx - _midX - (cx - _viewW / 2) / s2;
      _panZ = wz - _midZ - (cy - _viewH / 2) / s2;
    }).toJS;

    double lastX = 0, lastY = 0;
    _canvas.onpointerdown = ((PointerEvent e) {
      _canvas.setPointerCapture(e.pointerId);
      lastX = e.clientX.toDouble();
      lastY = e.clientY.toDouble();
    }).toJS;
    _canvas.onpointermove = ((PointerEvent e) {
      if (!_canvas.hasPointerCapture(e.pointerId)) return;
      final dx = e.clientX.toDouble() - lastX;
      final dy = e.clientY.toDouble() - lastY;
      lastX = e.clientX.toDouble();
      lastY = e.clientY.toDouble();
      final s = _fit * _zoom;
      if (s <= 0) return;
      _panX -= dx / s;
      _panZ -= dy / s;
    }).toJS;
  }

  Future<void> _refreshPositions() async {
    try {
      final data = await _client.getJson('/village/positions');
      _positions = (data['positions'] as List? ?? const [])
          .whereType<Map>()
          .map((p) => p.cast<String, dynamic>())
          .toList();
    } catch (_) {}
  }

  Timer? _frame;
  void _frameTimer() {
    _frame = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (_wrap.isConnected && !web.document.hidden) _draw();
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
        // Authoritative terrain bounds — every hex cell in range gets
        // a boundary on the map.
        int b(String k, int d) => (wd[k] as num?)?.toInt() ?? d;
        _bMinX = b('min_x', _bMinX);
        _bMaxX = b('max_x', _bMaxX);
        _bMinY = b('min_y', _bMinY);
        _bMaxY = b('max_y', _bMaxY);
      } catch (_) {}
      // Permanent trade roads recorded on the hub geo map.
      try {
        final rd = await _client.getJson('/village/roads');
        _roads = (rd['roads'] as List? ?? const [])
            .whereType<Map>()
            .map((r) => r.cast<String, dynamic>())
            .toList();
      } catch (_) {}
      // Resource nodes the home village can work — woodlots and
      // quarries with hub-tracked stock.
      try {
        final nd = await _client.getJson('/village/nodes');
        _nodes = (nd['nodes'] as List? ?? const [])
            .whereType<Map>()
            .map((n) => n.cast<String, dynamic>())
            .toList();
      } catch (_) {}
      // Public world digest for the visitor card.
      try {
        _overview = (await _client.getJson('/village/overview'))
            .cast<String, dynamic>();
        _renderOverview();
      } catch (_) {}
      // Fallback: atlas village bounds + margin.
      if (_terrain.isEmpty) {
        final wb = (atlas['world'] as Map?)?.cast<String, dynamic>() ?? {};
        if (wb.isNotEmpty) {
          _bMinX = (wb['min_x'] as num?)?.toInt() ?? _bMinX;
          _bMaxX = (wb['max_x'] as num?)?.toInt() ?? _bMaxX;
          _bMinY = (wb['min_y'] as num?)?.toInt() ?? _bMinY;
          _bMaxY = (wb['max_y'] as num?)?.toInt() ?? _bMaxY;
        }
      }
      _atlasFailed = false;
      _wrap.classList.remove('village-map-offline');
    } catch (e) {
      _atlasFailed = true;
      _wrap.classList.add('village-map-offline');
      _renderOverview();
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
  /// Generated scene for atlas village record [v] — same inputs the
  /// first-person renderer uses, so map glyphs sit where the 3D world
  /// actually places buildings.
  VillageSceneTile _sceneForVillage(Map<String, dynamic> v) {
    final geo = (v['geo'] as Map?)?.cast<String, dynamic>() ?? {};
    final gx = (geo['x'] as num?)?.toInt() ?? 0;
    final gz = (geo['y'] as num?)?.toInt() ?? 0;
    final self = v['self'] == true;
    final cons = (v['construction'] as List? ?? const [])
        .map((e) => e.toString())
        .toSet();
    final key = '$gx,$gz:${v['member_count']}:${v['market']}:'
        '${v['guild_count']}:${self ? cons.join(',') : ''}';
    return _sceneCache.putIfAbsent(
        key,
        () => _sceneGen.generate(
              VillageSceneTileSpec(
                gx: gx,
                gy: gz,
                name: v['name']?.toString() ?? 'Village',
                self: self,
                members: (v['member_count'] as num?)?.toInt() ?? 0,
                guilds: (v['guild_count'] as num?)?.toInt() ?? 0,
                market: (v['market'] as num?)?.toInt() ?? 0,
                theme: v['theme']?.toString() ?? 'meadow',
                slug: v['slug']?.toString(),
              ),
              home: self
                  ? VillageSceneHomeState(
                      cottageCount: 0,
                      constructionLoaded: true,
                      constructionProgress: {
                        for (final id in cons) id: 0.5,
                      },
                      tentCount: 0,
                    )
                  : null,
            ));
  }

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
        'atlantis' => (
            '#3a3468',
            '#b8a8d8',
            const ['#6ab8d8', '#8ac8e8', '#b8a8e0', '#c8b8f0']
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
    // The surveyed world may extend well past the villages — include
    // every terrain cell so the default view really is the whole map.
    for (var gx = _bMinX; gx <= _bMaxX; gx++) {
      for (var gz = _bMinY; gz <= _bMaxY; gz++) {
        final wx = math.sqrt(3) * hexR * (gx + gz / 2);
        final wz = 1.5 * hexR * gz;
        minX = math.min(minX, wx - hexR);
        maxX = math.max(maxX, wx + hexR);
        minZ = math.min(minZ, wz - hexR);
        maxZ = math.max(maxZ, wz + hexR);
      }
    }
    // Contain-fit: the whole surveyed world stays visible by default —
    // users zoom in for detail rather than out to find edges.
    final spanX = maxX - minX + 8, spanZ = maxZ - minZ + 8;
    _fit = math.min((w - 8) / spanX, (h - 8) / spanZ);
    _midX = (minX + maxX) / 2;
    _midZ = (minZ + maxZ) / 2;
    _viewW = w;
    _viewH = h;
    final s = _fit * _zoom;
    double px(double x) => w / 2 + (x - (_midX + _panX)) * s;
    double pz(double z) => h / 2 + (z - (_midZ + _panZ)) * s;
    final rh = hexR * s; // hex circumradius in px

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

    int hexToInt(String css) => int.parse(css.substring(1), radix: 16);

    /// Map-realism grade: pull a colour toward its luminance and lift
    /// it slightly so terrain reads like paper-map fills rather than
    /// saturated game colours.
    int grade(int rgb, [double desat = 0.38, double lift = 0.10]) {
      final r = (rgb >> 16) & 0xff, g = (rgb >> 8) & 0xff, b = rgb & 0xff;
      final lum = (0.299 * r + 0.587 * g + 0.114 * b).round();
      int ch(int c) =>
          ((c + (lum - c) * desat) * (1 + lift)).round().clamp(0, 255);
      return (ch(r) << 16) | (ch(g) << 8) | ch(b);
    }

    int mix(int a, int b, double wa) {
      final wb = 1 - wa;
      int ch(int shift) =>
          (((a >> shift) & 0xff) * wa + ((b >> shift) & 0xff) * wb)
              .round();
      return (ch(16) << 16) | (ch(8) << 8) | ch(0);
    }

    String rgbaOf(int rgb, double alpha) {
      final a = alpha.clamp(0.0, 1.0);
      return 'rgba(${(rgb >> 16) & 0xff},${(rgb >> 8) & 0xff},'
          '${rgb & 0xff},${a.toStringAsFixed(3)})';
    }

    // Ocean backdrop beyond the surveyed grid.
    ctx.fillStyle = '#cfdde4'.toJS;
    ctx.fillRect(0, 0, w, h);

    // Full geo-map grid: every atlas cell in the world bounds gets a
    // hex boundary; hub terrain fills it (local hash biomes only when
    // the hub map is unavailable).
    final occupied = <String>{
      for (final v in _villages)
        '${(v['geo'] as Map?)?['x']},${(v['geo'] as Map?)?['y']}',
    };
    final selfCells = <String>{
      for (final v in _villages)
        if (v['self'] == true)
          '${(v['geo'] as Map?)?['x']},${(v['geo'] as Map?)?['y']}',
    };
    for (var gx = _bMinX; gx <= _bMaxX; gx++) {
      for (var gz = _bMinY; gz <= _bMaxY; gz++) {
        final cwx = math.sqrt(3) * hexR * (gx + gz / 2);
        final cwz = 1.5 * hexR * gz;
        final cx = px(cwx), cy = pz(cwz);
        if (cx < -rh || cy < -rh || cx > w + rh || cy > h + rh) continue;
        final isVillage = occupied.contains('$gx,$gz');
        final terr = _terrain['$gx,$gz'];
        String? bio;
        if (isVillage) {
          bio = villageTerrainBiome(terr, gx, gz);
        } else if (terr != null) {
          bio = terrainToBiome(terr) ?? wildBiomeAt(gx, gz, occupied);
        } else if (_terrain.isEmpty) {
          bio = wildBiomeAt(gx, gz, occupied);
        }
        hexPath(cx, cy, rh * 0.96);
        if (bio != null) {
          ctx.fillStyle = hexOf(grade(wildGroundColor(bio))).toJS;
        } else {
          ctx.fillStyle = 'rgba(10,16,12,0.55)'.toJS;
        }
        ctx.fill();
        final isSelfCell = selfCells.contains('$gx,$gz');
        ctx.strokeStyle =
            (isSelfCell ? '#8a97a3' : 'rgba(120,130,138,0.55)').toJS;
        ctx.lineWidth = isSelfCell ? 2.2 : 1;
        ctx.stroke();

        // Top-down terrain detail, clipped to the hex — reads like an
        // ordnance map rather than tiled colour blocks. Village cells
        // paint their own edge detail in the village pass below.
        if (bio == null || isVillage) continue;
        ctx.save();
        hexPath(cx, cy, rh * 0.96);
        ctx.clip();
        _drawTerrainDetail(ctx, cx, cy, rh, bio, gx, gz);
        ctx.restore();
        if (rh > 26) {
          ctx.fillStyle = 'rgba(240,230,200,0.5)'.toJS;
          ctx.font = '8px sans-serif';
          ctx.textAlign = 'center';
          ctx.fillText(wildLabel(bio), cx, cy + rh * 0.75);
        }
      }
    }

    // Trade roads: dashed earth track while workers build it, solid
    // once complete. Drawn under the village hexes.
    (double, double) geoWorld(num gx, num gz) => (
          math.sqrt(3) * hexR * (gx.toDouble() + gz.toDouble() / 2),
          1.5 * hexR * gz.toDouble(),
        );
    for (final road in _roads) {
      final a = (road['a'] as Map?)?.cast<String, dynamic>() ?? {};
      final b = (road['b'] as Map?)?.cast<String, dynamic>() ?? {};
      final ax = (a['x'] as num?)?.toDouble(),
          az = (a['y'] as num?)?.toDouble();
      final bx = (b['x'] as num?)?.toDouble(),
          bz = (b['y'] as num?)?.toDouble();
      if (ax == null || az == null || bx == null || bz == null) continue;
      final wa = geoWorld(ax, az), wb = geoWorld(bx, bz);
      final progress = (road['progress'] as num?)?.toDouble() ?? 1.0;
      final done = progress >= 1.0;
      ctx.save();
      ctx.strokeStyle = (done
              ? 'rgba(122,84,48,0.9)'
              : 'rgba(150,110,70,0.65)')
          .toJS;
      ctx.lineWidth = math.max(1.5, rh * (done ? 0.10 : 0.07));
      if (!done) {
        ctx.setLineDash(
            [rh * 0.5, rh * 0.4].map((n) => n.toJS).toList().toJS);
      }
      ctx.beginPath();
      ctx.moveTo(px(wa.$1), pz(wa.$2));
      ctx.lineTo(px(wb.$1), pz(wb.$2));
      ctx.stroke();
      ctx.setLineDash(<JSNumber>[].toJS);
      // Road crew: a small marker partway along the unfinished track.
      if (!done) {
        final t = 0.5 + 0.3 * math.sin(progress * math.pi * 4);
        final mx = wa.$1 + (wb.$1 - wa.$1) * t;
        final mz = wa.$2 + (wb.$2 - wa.$2) * t;
        ctx.fillStyle = 'rgba(90,60,30,0.95)'.toJS;
        ctx.beginPath();
        ctx.arc(px(mx), pz(mz), math.max(2.0, rh * 0.12), 0, math.pi * 2);
        ctx.fill();
        ctx.strokeStyle = 'rgba(255,240,210,0.9)'.toJS;
        ctx.lineWidth = math.max(0.8, rh * 0.03);
        ctx.stroke();
      }
      // Traders walk every established road — gold dot drifting
      // along the track, out of phase with the crew marker.
      {
        final t = 0.5 + 0.35 * math.sin(progress * math.pi * 6 + 2.1);
        final mx = wa.$1 + (wb.$1 - wa.$1) * t;
        final mz = wa.$2 + (wb.$2 - wa.$2) * t;
        ctx.fillStyle = 'rgba(214,164,60,0.95)'.toJS;
        ctx.beginPath();
        ctx.arc(px(mx), pz(mz), math.max(1.6, rh * 0.09), 0, math.pi * 2);
        ctx.fill();
        ctx.strokeStyle = 'rgba(60,40,10,0.8)'.toJS;
        ctx.lineWidth = math.max(0.6, rh * 0.025);
        ctx.stroke();
      }
      ctx.restore();
    }

    // Resource nodes the home village can work — a pine glyph for
    // woodlots, a rock for quarries, faded as hub-tracked stock runs
    // down. Unexplored far nodes stay hidden until charted.
    for (final n in _nodes) {
      if (n['eligible'] != true) continue;
      final nx = (n['x'] as num?)?.toDouble(),
          nz = (n['y'] as num?)?.toDouble();
      if (nx == null || nz == null) continue;
      final wn = geoWorld(nx, nz);
      final mx = px(wn.$1), my = pz(wn.$2);
      if (mx < -rh || my < -rh || mx > w + rh || my > h + rh) continue;
      final stock =
          (((n['stock'] as num?)?.toDouble() ?? 100) / 100).clamp(0.0, 1.0);
      final alpha = 0.35 + 0.65 * stock;
      final s = math.max(2.5, rh * 0.17);
      if (n['kind'] == 'lumber') {
        ctx.fillStyle = 'rgba(46,107,46,${alpha.toStringAsFixed(2)})'.toJS;
        ctx.beginPath();
        ctx.moveTo(mx, my - s);
        ctx.lineTo(mx - s * 0.62, my + s * 0.55);
        ctx.lineTo(mx + s * 0.62, my + s * 0.55);
        ctx.closePath();
        ctx.fill();
        ctx.strokeStyle = 'rgba(20,50,20,${alpha.toStringAsFixed(2)})'.toJS;
        ctx.lineWidth = math.max(0.6, rh * 0.03);
        ctx.stroke();
      } else {
        ctx.fillStyle = 'rgba(140,145,152,${alpha.toStringAsFixed(2)})'.toJS;
        ctx.beginPath();
        ctx.moveTo(mx, my - s * 0.7);
        ctx.lineTo(mx + s * 0.7, my);
        ctx.lineTo(mx, my + s * 0.7);
        ctx.lineTo(mx - s * 0.7, my);
        ctx.closePath();
        ctx.fill();
        ctx.strokeStyle = 'rgba(60,64,70,${alpha.toStringAsFixed(2)})'.toJS;
        ctx.lineWidth = math.max(0.6, rh * 0.03);
        ctx.stroke();
      }
    }

    // Village hexes.
    for (final c in centers) {
      final v = c.$3;
      final geo = (v['geo'] as Map?)?.cast<String, dynamic>() ?? {};
      final gx = (geo['x'] as num?)?.toInt() ?? 0;
      final gz = (geo['y'] as num?)?.toInt() ?? 0;
      final tilePal = _tilePalette(v['theme']?.toString() ?? 'meadow');
      final cx = px(c.$1), cy = pz(c.$2);
      final r = rh;
      final u = r / 22; // px per world unit inside the tile
      tileXf['$gx,$gz'] = (cx, cy, u);

      // Seamless landscape: terrain detail continues under the village,
      // then the theme tint feathers out to the cell edge so settlements
      // read as part of the terrain rather than flat patches.
      final terr = _terrain['$gx,$gz'];
      final edgeBio = villageTerrainBiome(terr, gx, gz);
      final edgeColor = grade(wildGroundColor(edgeBio));
      final themeInt = hexToInt(tilePal.$1);
      final centerColor = mix(edgeColor, themeInt, 0.42);

      // Clip details to the hex.
      ctx.save();
      hexPath(cx, cy, r);
      ctx.clip();
      double lx(double v_) => cx + v_ * u;
      double lz(double v_) => cy + v_ * u;

      _drawTerrainDetail(ctx, cx, cy, r, edgeBio, gx, gz);
      final featherHash = wildHash(gx, gz, 61);
      final gradCx = cx +
          ((((featherHash % 200) / 100.0) - 1.0) * r * 0.025);
      final gradCz = cy +
          ((((featherHash >> 8) % 200) / 100.0) - 1.0) * r * 0.025;
      final gradR =
          math.max(1.0, r * (0.94 + ((featherHash >> 16) % 60) / 1000.0));
      final grad = ctx.createRadialGradient(
          gradCx, gradCz, 0, gradCx, gradCz, gradR);
      grad.addColorStop(0, rgbaOf(centerColor, 1));
      grad.addColorStop(0.56, rgbaOf(centerColor, 1));
      grad.addColorStop(0.78, rgbaOf(mix(centerColor, edgeColor, 0.45), 0.55));
      grad.addColorStop(1, rgbaOf(edgeColor, 0));
      hexPath(cx, cy, r);
      ctx.fillStyle = grad;
      ctx.fill();

      // Grass sheen.
      ctx.fillStyle = 'rgba(255,255,255,0.03)'.toJS;
      for (var i = 0; i < 3; i++) {
        ctx.fillRect(cx - r, cy - r + (2 * r * i) / 3, 2 * r, r / 3);
      }

      // Dirt path cross — rotated per village with the same seed the
      // 3D renderer uses, so the map's streets match the world.
      final pathTh = (wildHash(gx, gz, 53) % 6283) / 1000.0;
      final pux = math.cos(pathTh), puz = math.sin(pathTh);
      final pvx = -puz, pvz = pux;
      ctx.strokeStyle = tilePal.$2.toJS;
      ctx.lineWidth = math.max(1.5, u * 3);
      ctx.beginPath();
      ctx.moveTo(lx(-pux * 22), lz(-puz * 22));
      ctx.lineTo(lx(pux * 22), lz(puz * 22));
      ctx.moveTo(lx(-pvx * 22), lz(-pvz * 22));
      ctx.lineTo(lx(pvx * 22), lz(pvz * 22));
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

      // Scene model (G.2): village glyphs consume the same
      // deterministic layout the first-person renderer uses —
      // gating (members/guilds) is already applied by the generator.
      final sceneEntities = _sceneForVillage(v).entities;
      const civicGlyphs = {
        'tavern': 'T',
        'smithy': 'S',
        'mill': 'W',
        'school': 'H',
        'market': 'M',
        'shop': 'P',
        'watchtower': 'T',
        'chapel': 'C',
        'storehouse': 'H',
      };
      const shortLabels = {
        'bulletin_board': 'Board',
        'hall': 'Hall',
        'commons': 'Commons',
        'guild_hall': 'Guild',
      };
      final cons = (v['construction'] as List?)
              ?.map((e) => e.toString())
              .toSet() ??
          const <String>{};

      // Labeled core plaza buildings.
      for (final b in sceneEntities.where((e) => e.kind == 'core')) {
        final tag = shortLabels[b.id];
        if (tag == null) continue;
        final bx = lx(b.x - b.w / 2), bz = lz(b.z - b.d / 2);
        final bw = b.w * u, bh = b.d * u;
        ctx.fillStyle = hexOf(b.color).toJS;
        ctx.fillRect(bx, bz, bw, bh);
        ctx.strokeStyle = 'rgba(0,0,0,0.35)'.toJS;
        ctx.lineWidth = 1;
        ctx.strokeRect(bx, bz, bw, bh);
        if (bw > 18) {
          ctx.fillStyle = 'rgba(255,255,255,0.85)'.toJS;
          ctx.font = '8px sans-serif';
          ctx.textAlign = 'center';
          ctx.fillText(tag, bx + bw / 2, bz + bh / 2 + 3);
        }
      }

      // Well.
      for (final b in sceneEntities.where((e) => e.id == 'well')) {
        ctx.fillStyle = '#8A8A96'.toJS;
        ctx.beginPath();
        ctx.arc(lx(b.x), lz(b.z), math.max(2.0, u * 0.8), 0,
            math.pi * 2);
        ctx.fill();
        ctx.strokeStyle = '#6B4A2A'.toJS;
        ctx.lineWidth = 1;
        ctx.stroke();
      }

      // Trees.
      var ti = 0;
      for (final b in sceneEntities.where((e) => e.kind == 'tree')) {
        ctx.fillStyle =
            tilePal.$3[ti % tilePal.$3.length].toJS;
        ti++;
        ctx.beginPath();
        ctx.arc(lx(b.x), lz(b.z), math.max(1.5, u * 0.55), 0,
            math.pi * 2);
        ctx.fill();
      }

      // Civic buildings + pending cottage sites at their real
      // street-frontage positions; unfinished ids draw dashed.
      void siteMarker(double wx, double wz, double w, double d,
          int color, String? glyph, bool building) {
        final bx = lx(wx - w / 2), bz = lz(wz - d / 2);
        final bw = math.max(3.0, w * u), bh = math.max(3.0, d * u);
        if (building) {
          ctx.fillStyle = 'rgba(140,130,115,0.5)'.toJS;
          ctx.fillRect(bx, bz, bw, bh);
          ctx.strokeStyle = 'rgba(90,80,65,0.8)'.toJS;
          ctx.setLineDash([3.0.toJS, 2.0.toJS].toJS);
          ctx.strokeRect(bx, bz, bw, bh);
          ctx.setLineDash(<JSNumber>[].toJS);
          if (r > 34) {
            ctx.fillStyle = 'rgba(60,50,40,0.9)'.toJS;
            ctx.font = '${math.max(6.0, bw * 0.7).round()}px sans-serif';
            ctx.textAlign = 'center';
            ctx.fillText('…', bx + bw / 2, bz + bh * 0.3);
          }
        } else {
          ctx.fillStyle = hexOf(color).toJS;
          ctx.fillRect(bx, bz, bw, bh);
          ctx.strokeStyle = 'rgba(0,0,0,0.4)'.toJS;
          ctx.strokeRect(bx, bz, bw, bh);
          if (glyph != null && r > 34) {
            ctx.fillStyle = 'rgba(255,248,230,0.9)'.toJS;
            ctx.font = '${math.max(6.0, bw * 0.7).round()}px sans-serif';
            ctx.textAlign = 'center';
            ctx.fillText(glyph, bx + bw / 2, bz + bh * 0.3);
          }
        }
      }

      for (final e in sceneEntities) {
        if (e.kind == 'civic') {
          siteMarker(e.x, e.z, e.w, e.d, e.color,
              civicGlyphs[e.id], cons.contains(e.id));
        } else if (e.kind == 'cottage_site') {
          siteMarker(e.x, e.z, e.w, e.d, e.color, null, true);
        }
      }

      // Domicile house lots at their real frontage positions — each
      // gets its plated sub-tile with a gabled house glyph.
      for (final e in sceneEntities.where((e) => e.kind == 'domicile')) {
        final bx = lx(e.x), bz = lz(e.z);
        final hs = math.max(2.6, u * 0.85);
        // Lot plate.
        ctx.fillStyle = 'rgba(226,205,160,0.35)'.toJS;
        ctx.fillRect(bx - hs * 1.2, bz - hs * 1.2, hs * 2.4, hs * 2.4);
        ctx.strokeStyle = 'rgba(120,100,70,0.45)'.toJS;
        ctx.lineWidth = 0.8;
        ctx.strokeRect(bx - hs * 1.2, bz - hs * 1.2, hs * 2.4, hs * 2.4);
        // House body + roof (scene palette matches the domicile palette).
        ctx.fillStyle = hexOf(e.color).toJS;
        ctx.fillRect(bx - hs * 0.8, bz - hs * 0.55, hs * 1.6, hs * 1.3);
        ctx.fillStyle = 'rgba(74,52,34,0.85)'.toJS;
        ctx.fillRect(bx - hs * 0.5, bz - hs * 0.85, hs, hs * 0.4);
      }
      ctx.restore();

      // Label.
      ctx.fillStyle = '#f0e6c8'.toJS;
      ctx.font = '${math.max(10.0, r * 0.11).round()}px sans-serif';
      ctx.textAlign = 'center';
      ctx.fillText('${v['name']}', cx, cy + r * 0.18);
      final mc = (v['member_count'] as num?)?.toInt() ?? 0;
      if (mc > 0) {
        ctx.fillStyle = 'rgba(240,230,200,0.75)'.toJS;
        ctx.font = '${math.max(8.0, r * 0.08).round()}px sans-serif';
        ctx.fillText('$mc', cx + r * 0.32, cy + r * 0.18);
      }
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
        ctx.strokeStyle = 'rgba(120,130,138,0.4)'.toJS;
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

    // Hub position reports — last-known spots for avatars whose live
    // presence has lapsed (or who haven't posted presence recently).
    // Hollow diamonds so they read differently from live dots.
    final liveNames = <String>{
      for (final d in _dots.values) d.name,
    };
    final nowSec = DateTime.now().millisecondsSinceEpoch / 1000.0;
    for (final p in _positions) {
      final name = p['name']?.toString() ?? '';
      if (name.isEmpty || liveNames.contains(name)) continue;
      final ts = (p['ts'] as num?)?.toDouble() ?? 0;
      if (nowSec - ts > 180) continue;
      final tile = p['tile']?.toString() ?? '';
      final xy = tile.split(',');
      if (xy.length != 2) continue;
      final gx = int.tryParse(xy[0]), gz = int.tryParse(xy[1]);
      if (gx == null || gz == null) continue;
      final ax = (p['x'] as num?)?.toDouble() ?? gx * _tilePitch;
      final az = (p['z'] as num?)?.toDouble() ?? gz * _tilePitch;
      final cwx = math.sqrt(3) * hexR * (gx + gz / 2);
      final cwz = 1.5 * hexR * gz;
      final u = rh / 22;
      // Local offset inside the tile, scaled like village interiors.
      final lx = (ax - gx * _tilePitch) * u;
      final lz = (az - gz * _tilePitch) * u;
      final mx = px(cwx) + lx, my = pz(cwz) + lz;
      ctx.strokeStyle = 'rgba(126,200,255,0.6)'.toJS;
      ctx.lineWidth = 1.2;
      ctx.beginPath();
      ctx.moveTo(mx, my - 4);
      ctx.lineTo(mx + 4, my);
      ctx.lineTo(mx, my + 4);
      ctx.lineTo(mx - 4, my);
      ctx.closePath();
      ctx.stroke();
      if (rh > 20 && name.isNotEmpty) {
        ctx.fillStyle = 'rgba(126,200,255,0.7)'.toJS;
        ctx.font = '8px sans-serif';
        ctx.textAlign = 'center';
        ctx.fillText(name, mx, my - 7);
      }
    }
  }

  /// Top-down terrain detail for one atlas cell. The caller owns the
  /// hex clip; village cells reuse this for their feathered outskirts.
  void _drawTerrainDetail(web.CanvasRenderingContext2D ctx, double cx,
      double cy, double rh, String bio, int gx, int gz) {
    final det = wildHash(gx, gz, 7);
    double jx(int i, double range) =>
        ((det >> (i * 5)) % 1000) / 1000.0 * 2 * range - range;

    if (bio == 'forest') {
      // Clustered canopy dots with highlight/shade pairs.
      for (var i = 0; i < 7; i++) {
        final tx = cx + jx(i, rh * 0.62);
        final ty = cy + jx(i + 11, rh * 0.55);
        final tr = rh * (0.10 + ((det >> (i * 3)) % 40) / 220.0);
        ctx.fillStyle = 'rgba(20,50,24,0.55)'.toJS;
        ctx.beginPath();
        ctx.arc(tx + tr * 0.15, ty + tr * 0.2, tr, 0, math.pi * 2);
        ctx.fill();
        ctx.fillStyle = 'rgba(52,102,48,0.8)'.toJS;
        ctx.beginPath();
        ctx.arc(tx, ty, tr * 0.82, 0, math.pi * 2);
        ctx.fill();
      }
    } else if (bio == 'farm') {
      // Field strips: two rotated plot bands with crop rows.
      ctx.save();
      ctx.translate(cx, cy);
      ctx.rotate(0.5);
      for (var f = 0; f < 2; f++) {
        final fy = -rh * 0.4 + f * rh * 0.42;
        ctx.fillStyle = (f == 0
                ? 'rgba(214,178,92,0.5)'
                : 'rgba(110,140,70,0.45)')
            .toJS;
        ctx.fillRect(-rh * 0.75, fy, rh * 1.5, rh * 0.3);
        ctx.strokeStyle = 'rgba(90,70,40,0.5)'.toJS;
        ctx.lineWidth = 1;
        for (var row = 1; row < 4; row++) {
          ctx.beginPath();
          ctx.moveTo(-rh * 0.75, fy + row * rh * 0.075);
          ctx.lineTo(rh * 0.75, fy + row * rh * 0.075);
          ctx.stroke();
        }
      }
      ctx.restore();
      // Farmstead dot.
      ctx.fillStyle = 'rgba(120,80,50,0.8)'.toJS;
      ctx.fillRect(cx - rh * 0.12, cy - rh * 0.1, rh * 0.24, rh * 0.2);
    } else if (bio == 'swamp') {
      // Irregular pools + reed strokes.
      for (var i = 0; i < 4; i++) {
        ctx.fillStyle = 'rgba(38,66,72,0.6)'.toJS;
        ctx.beginPath();
        ctx.ellipse(cx + jx(i, rh * 0.55), cy + jx(i + 5, rh * 0.5),
            rh * (0.16 + i * 0.02), rh * 0.1, jx(i + 9, 0.6), 0,
            math.pi * 2);
        ctx.fill();
      }
      ctx.strokeStyle = 'rgba(140,160,90,0.55)'.toJS;
      for (var i = 0; i < 6; i++) {
        final rx = cx + jx(i + 20, rh * 0.6);
        final ry = cy + jx(i + 30, rh * 0.55);
        ctx.beginPath();
        ctx.moveTo(rx, ry);
        ctx.lineTo(rx + rh * 0.02, ry - rh * 0.09);
        ctx.stroke();
      }
    } else if (bio == 'mountain' || bio == 'hill') {
      // Ridgeline: shaded triangle range with snow on the highlands.
      final peaks = 2 + (det % 2);
      for (var i = 0; i < peaks; i++) {
        final px0 = cx - rh * 0.55 + i * rh * 0.55 + jx(i, rh * 0.1);
        final baseY = cy + rh * (0.35 + jx(i + 3, 0.1));
        final pkH = rh * (0.55 + ((det >> (i * 7)) % 30) / 100.0);
        ctx.fillStyle = 'rgba(70,80,60,0.5)'.toJS;
        ctx.beginPath();
        ctx.moveTo(px0 - rh * 0.34, baseY);
        ctx.lineTo(px0, baseY - pkH);
        ctx.lineTo(px0 + rh * 0.34, baseY);
        ctx.closePath();
        ctx.fill();
        if (bio == 'mountain') {
          ctx.fillStyle = 'rgba(240,244,248,0.75)'.toJS;
          ctx.beginPath();
          ctx.moveTo(px0 - rh * 0.1, baseY - pkH * 0.72);
          ctx.lineTo(px0, baseY - pkH);
          ctx.lineTo(px0 + rh * 0.1, baseY - pkH * 0.72);
          ctx.lineTo(px0 + rh * 0.04, baseY - pkH * 0.6);
          ctx.lineTo(px0 - rh * 0.05, baseY - pkH * 0.66);
          ctx.closePath();
          ctx.fill();
        }
      }
    } else if (bio == 'desert') {
      // Dune ridges: soft arcs.
      for (var i = 0; i < 3; i++) {
        ctx.strokeStyle = 'rgba(160,130,80,0.5)'.toJS;
        ctx.lineWidth = math.max(1.0, rh * 0.04);
        ctx.beginPath();
        ctx.moveTo(cx - rh * 0.6, cy - rh * 0.3 + i * rh * 0.28);
        ctx.quadraticCurveTo(
            cx + jx(i, rh * 0.15),
            cy - rh * 0.5 + i * rh * 0.28,
            cx + rh * 0.6,
            cy - rh * 0.28 + i * rh * 0.28);
        ctx.stroke();
      }
    } else if (bio == 'river') {
      // Meandering channel across the cell.
      ctx.strokeStyle = 'rgba(90,140,180,0.85)'.toJS;
      ctx.lineWidth = math.max(2.0, rh * 0.14);
      ctx.lineCap = 'round';
      ctx.beginPath();
      ctx.moveTo(cx - rh * 0.85, cy - rh * 0.15 + jx(1, rh * 0.1));
      ctx.bezierCurveTo(
          cx - rh * 0.3, cy - rh * 0.5,
          cx + rh * 0.1, cy + rh * 0.05,
          cx + rh * 0.4, cy - rh * 0.2 + jx(2, rh * 0.1));
      ctx.bezierCurveTo(
          cx + rh * 0.6, cy - rh * 0.4,
          cx + rh * 0.75, cy + rh * 0.15,
          cx + rh * 0.85, cy + rh * 0.3);
      ctx.stroke();
      ctx.lineCap = 'butt';
    } else {
      // Meadow: soft mottled patches.
      for (var i = 0; i < 5; i++) {
        ctx.fillStyle = (i % 2 == 0
                ? 'rgba(255,255,240,0.06)'
                : 'rgba(30,70,30,0.07)')
            .toJS;
        ctx.beginPath();
        ctx.ellipse(cx + jx(i, rh * 0.6), cy + jx(i + 8, rh * 0.55),
            rh * 0.22, rh * 0.13, jx(i + 4, 1.0), 0, math.pi * 2);
        ctx.fill();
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
