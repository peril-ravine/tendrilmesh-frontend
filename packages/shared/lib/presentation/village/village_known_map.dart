import 'dart:js_interop';
import 'dart:math' as math;

import 'package:web/web.dart';

import 'village_biomes.dart';

/// Shared "known lands" mini-map: draws the avatar's explored atlas
/// cells plus known villages as a hex grid, with an optional marker
/// for the viewer's current cell. Used by the dashboard village
/// widget and the first-person scene HUD.
///
/// [explored] is the `VillagePrefs.explored` map ('v:gx,gy' /
/// 'w:gx,gy' → display label). [villages] are the atlas settlements
/// to mark. [current] is the viewer's geo cell, drawn as a ring.
///
/// Optional detail layers: [terrain] maps 'gx,gy' → hub terrain id
/// (tints every cell in view by biome, explored cells brighter);
/// [nodes] lists resource nodes ({x, y, kind}) drawn as glyphs;
/// [heading] is the viewer's yaw in radians — a compass rose is
/// drawn top-left and a heading arrow marks the current cell
/// (yaw 0 faces north, matching the scene's forward vector).
void drawKnownLandsMap(
  CanvasRenderingContext2D ctx, {
  required double width,
  required double height,
  required Map<dynamic, dynamic> explored,
  required List<({int gx, int gz, String name})> villages,
  (int, int)? current,
  List<Map<String, dynamic>> roads = const [],
  Map<String, String>? terrain,
  List<Map<String, dynamic>>? nodes,
  double? heading,
  bool exploredOnly = false,
}) {
  ctx.clearRect(0, 0, width, height);

  // Collect cells: explored ∪ villages, padded by one.
  final cells = <(int, int, String)>{}; // gx, gz, kind ('e'|'v')
  final labels = <(int, int), String>{};
  for (final e in explored.entries) {
    final s = '${e.key}';
    final xy = s.split(':').last.split(',');
    if (xy.length != 2) continue;
    final gx = int.tryParse(xy[0]), gz = int.tryParse(xy[1]);
    if (gx == null || gz == null) continue;
    cells.add((gx, gz, 'e'));
    final label = '${e.value}';
    if (label.isNotEmpty) labels[(gx, gz)] = label;
  }
  for (final v in villages) {
    cells.add((v.gx, v.gz, 'v'));
    if (v.name.isNotEmpty) labels[(v.gx, v.gz)] = v.name;
  }
  if (cells.isEmpty) {
    ctx.fillStyle = 'rgba(240,230,200,0.4)'.toJS;
    ctx.font = '11px sans-serif';
    ctx.textAlign = 'center';
    ctx.fillText('No lands explored yet', width / 2, height / 2);
    return;
  }
  var minX = cells.map((c) => c.$1).reduce(math.min) - 1;
  var maxX = cells.map((c) => c.$1).reduce(math.max) + 1;
  var minY = cells.map((c) => c.$2).reduce(math.min) - 1;
  var maxY = cells.map((c) => c.$2).reduce(math.max) + 1;
  // Cap the viewport — huge explored maps zoom out around the
  // current cell (or the explored centroid when there is none).
  final spanX = maxX - minX + 1, spanY = maxY - minY + 1;
  if (spanX > 15 || spanY > 15) {
    final double cx, cy;
    if (current != null) {
      cx = current.$1.toDouble();
      cy = current.$2.toDouble();
    } else {
      cx = cells.map((c) => c.$1).reduce((a, b) => a + b) / cells.length;
      cy = cells.map((c) => c.$2).reduce((a, b) => a + b) / cells.length;
    }
    minX = (cx - 7).floor();
    maxX = (cx + 7).ceil();
    minY = (cy - 5).floor();
    maxY = (cy + 5).ceil();
  }

  // Hex radius sized to the viewport — smaller canvases get tighter
  // cells so the grid stays readable.
  final hexR = math.min(12.0,
      math.min(width / (spanX * 1.9 + 2), height / (spanY * 1.6 + 2)));
  final midX = (minX + maxX) / 2, midZ = (minY + maxY) / 2;
  double px(int gx, int gz) =>
      width / 2 +
      math.sqrt(3) * hexR * ((gx - midX) + (gz - midZ) / 2);
  double pz(int gx, int gz) => height / 2 + 1.5 * hexR * (gz - midZ);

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

  String cssColor(int rgb, [double alpha = 1.0]) {
    final r = (rgb >> 16) & 0xFF, g = (rgb >> 8) & 0xFF, b = rgb & 0xFF;
    return alpha >= 1.0
        ? 'rgb($r,$g,$b)'
        : 'rgba($r,$g,$b,${alpha.toStringAsFixed(2)})';
  }

  final exploredSet = <(int, int)>{
    for (final c in cells)
      if (c.$3 == 'e') (c.$1, c.$2),
  };
  final villageSet = <(int, int)>{
    for (final c in cells)
      if (c.$3 == 'v') (c.$1, c.$2),
  };

  // Terrain wash — every cell in view gets its biome colour when the
  // scene can supply terrain ids; unexplored cells stay dim, explored
  // cells read at full strength. No grid lines are drawn.
  // [exploredOnly] (the big atlas overlay) skips unexplored cells
  // entirely so the map shows only lands the avatar has visited.
  if (terrain != null) {
    for (var gz = minY; gz <= maxY; gz++) {
      for (var gx = minX; gx <= maxX; gx++) {
        final isExplored = exploredSet.contains((gx, gz));
        if (exploredOnly && !isExplored) continue;
        final terr = terrain['$gx,$gz'];
        final biome =
            (terr == null ? null : terrainToBiome(terr)) ??
                wildBiomeAt(gx, gz, const <String>{}) ??
                'meadow';
        hexPath(px(gx, gz), pz(gx, gz), hexR * 0.98);
        ctx.fillStyle = cssColor(
            wildGroundColor(biome), isExplored ? 0.85 : 0.4).toJS;
        ctx.fill();
      }
    }
  }

  // Trade roads under the cell detail — dashed while crews work,
  // solid once the road is complete.
  for (final road in roads) {
    final a = (road['a'] as Map?)?.cast<String, dynamic>() ?? {};
    final b = (road['b'] as Map?)?.cast<String, dynamic>() ?? {};
    final ax = (a['x'] as num?)?.toInt(), az = (a['y'] as num?)?.toInt();
    final bx = (b['x'] as num?)?.toInt(), bz = (b['y'] as num?)?.toInt();
    if (ax == null || az == null || bx == null || bz == null) continue;
    final done = ((road['progress'] as num?)?.toDouble() ?? 1.0) >= 1.0;
    ctx.save();
    ctx.strokeStyle = (done
            ? 'rgba(140,100,60,0.9)'
            : 'rgba(150,110,70,0.55)')
        .toJS;
    ctx.lineWidth = math.max(1.0, hexR * 0.12);
    if (!done) {
      ctx.setLineDash([hexR * 0.45, hexR * 0.35].map((n) => n.toJS).toList().toJS);
    }
    ctx.beginPath();
    ctx.moveTo(px(ax, az), pz(ax, az));
    ctx.lineTo(px(bx, bz), pz(bx, bz));
    ctx.stroke();
    ctx.setLineDash(<JSNumber>[].toJS);
    ctx.restore();
  }

  // Explored cells get a soft green wash so known land reads over
  // the terrain tint; villages get a bright core.
  for (final c in exploredSet) {
    hexPath(px(c.$1, c.$2), pz(c.$1, c.$2), hexR * 0.9);
    ctx.fillStyle = cssColor(0x7CCB7C, terrain == null ? 0.5 : 0.22).toJS;
    ctx.fill();
  }
  for (final c in villageSet) {
    hexPath(px(c.$1, c.$2), pz(c.$1, c.$2), hexR * 0.72);
    ctx.fillStyle = 'rgba(255,220,140,0.9)'.toJS;
    ctx.fill();
    ctx.strokeStyle = 'rgba(120,80,20,0.8)'.toJS;
    ctx.lineWidth = 0.8;
    ctx.stroke();
  }

  // Resource-node glyphs centred on their atlas cell: woodlots as
  // green triangles, quarries grey squares, mines dark diamonds,
  // reedbeds teal triangles, fields gold squares.
  if (nodes != null) {
    for (final n in nodes) {
      final nx = (n['x'] as num?)?.toInt(), ny = (n['y'] as num?)?.toInt();
      if (nx == null || ny == null) continue;
      final cx = px(nx, ny), cy = pz(nx, ny);
      final s = math.max(2.0, hexR * 0.32);
      switch (n['kind']) {
        case 'stone':
          ctx.fillStyle = 'rgba(140,140,150,0.95)'.toJS;
          ctx.fillRect(cx - s / 2, cy - s / 2, s, s);
        case 'ore':
          ctx.beginPath();
          ctx.moveTo(cx, cy - s / 2);
          ctx.lineTo(cx + s / 2, cy);
          ctx.lineTo(cx, cy + s / 2);
          ctx.lineTo(cx - s / 2, cy);
          ctx.closePath();
          ctx.fillStyle = 'rgba(90,90,100,0.95)'.toJS;
          ctx.fill();
        case 'fiber':
          ctx.beginPath();
          ctx.moveTo(cx, cy - s / 2);
          ctx.lineTo(cx + s / 2, cy + s / 2);
          ctx.lineTo(cx - s / 2, cy + s / 2);
          ctx.closePath();
          ctx.fillStyle = 'rgba(90,140,90,0.95)'.toJS;
          ctx.fill();
        case 'grain':
          ctx.fillStyle = 'rgba(210,170,70,0.95)'.toJS;
          ctx.fillRect(cx - s / 2, cy - s / 2, s, s);
        default:
          ctx.beginPath();
          ctx.moveTo(cx, cy - s / 2);
          ctx.lineTo(cx + s / 2, cy + s / 2);
          ctx.lineTo(cx - s / 2, cy + s / 2);
          ctx.closePath();
          ctx.fillStyle = 'rgba(46,107,46,0.95)'.toJS;
          ctx.fill();
      }
    }
  }

  // Compass rose, top-left — cardinal letters plus a needle that
  // tracks the viewer's heading (yaw 0 = north = up on the map).
  if (heading != null) {
    final cx = 17.0, cy = 17.0, r = 14.0;
    ctx.save();
    ctx.beginPath();
    ctx.arc(cx, cy, r, 0, math.pi * 2);
    ctx.fillStyle = 'rgba(10,16,12,0.72)'.toJS;
    ctx.fill();
    ctx.strokeStyle = 'rgba(255,255,255,0.25)'.toJS;
    ctx.lineWidth = 1.0;
    ctx.stroke();
    ctx.font = '7px sans-serif';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    const cardinals = [('N', 0.0), ('E', 1), ('S', 2), ('W', 3)];
    for (final c in cardinals) {
      final a = c.$2 * math.pi / 2;
      ctx.fillStyle = 'rgba(240,235,215,0.85)'.toJS;
      ctx.fillText(c.$1, cx + (r - 5) * math.sin(a),
          cy - (r - 5) * math.cos(a));
    }
    // Needle: bearing measured clockwise from north.
    final na = heading;
    final nx = cx + (r - 3) * math.sin(na);
    final ny = cy - (r - 3) * math.cos(na);
    ctx.beginPath();
    ctx.moveTo(cx, cy);
    ctx.lineTo(nx, ny);
    ctx.strokeStyle = '#ff6b5e'.toJS;
    ctx.lineWidth = 1.6;
    ctx.stroke();
    ctx.beginPath();
    ctx.arc(cx, cy, 1.6, 0, math.pi * 2);
    ctx.fillStyle = '#ff6b5e'.toJS;
    ctx.fill();
    ctx.restore();
  }

  // Current cell ring + heading arrow.
  if (current != null) {
    final cx = px(current.$1, current.$2), cy = pz(current.$1, current.$2);
    hexPath(cx, cy, hexR * 0.98);
    ctx.strokeStyle = 'rgba(255,255,255,0.9)'.toJS;
    ctx.lineWidth = 1.4;
    ctx.stroke();
    ctx.beginPath();
    ctx.arc(cx, cy, math.max(1.5, hexR * 0.18), 0, math.pi * 2);
    ctx.fillStyle = '#ffffff'.toJS;
    ctx.fill();
    if (heading != null) {
      // Small triangle ahead of the dot, pointing where you face.
      // Screen forward is (sin h, -cos h); perpendicular is its
      // 90° rotation.
      final na = heading;
      final fx = math.sin(na), fy = -math.cos(na);
      final bx = math.cos(na), by = math.sin(na);
      final tipX = cx + fx * (hexR * 0.75 + 3);
      final tipY = cy + fy * (hexR * 0.75 + 3);
      final baseX = cx + fx * (hexR * 0.75 - 2);
      final baseY = cy + fy * (hexR * 0.75 - 2);
      ctx.beginPath();
      ctx.moveTo(tipX, tipY);
      ctx.lineTo(baseX + bx * 3, baseY + by * 3);
      ctx.lineTo(baseX - bx * 3, baseY - by * 3);
      ctx.closePath();
      ctx.fillStyle = 'rgba(255,255,255,0.95)'.toJS;
      ctx.fill();
    }
  }

  // Labels for named cells when the grid is sparse enough to read.
  if (hexR >= 9 && cells.length <= 24) {
    ctx.font = '${(hexR * 0.55).round()}px sans-serif';
    ctx.textAlign = 'center';
    for (final e in labels.entries) {
      final pxx = px(e.key.$1, e.key.$2);
      final pzz = pz(e.key.$1, e.key.$2) + hexR * 0.55;
      ctx.fillStyle = 'rgba(0,0,0,0.55)'.toJS;
      ctx.fillText(e.value, pxx + 0.5, pzz + 0.5);
      ctx.fillStyle = 'rgba(240,235,215,0.9)'.toJS;
      ctx.fillText(e.value, pxx, pzz);
    }
  }

  // Explored count, bottom-left.
  ctx.font = '10px sans-serif';
  ctx.textAlign = 'left';
  ctx.fillStyle = 'rgba(240,230,200,0.75)'.toJS;
  ctx.fillText('Known lands: ${exploredSet.length}', 6, height - 6);
}
