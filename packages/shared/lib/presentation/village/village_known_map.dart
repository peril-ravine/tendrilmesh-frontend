import 'dart:js_interop';
import 'dart:math' as math;

import 'package:web/web.dart';

/// Shared "known lands" mini-map: draws the avatar's explored atlas
/// cells plus known villages as a hex grid, with an optional marker
/// for the viewer's current cell. Used by the dashboard village
/// widget and the first-person scene HUD.
///
/// [explored] is the `VillagePrefs.explored` map ('v:gx,gy' /
/// 'w:gx,gy' → display label). [villages] are the atlas settlements
/// to mark. [current] is the viewer's geo cell, drawn as a ring.
void drawKnownLandsMap(
  CanvasRenderingContext2D ctx, {
  required double width,
  required double height,
  required Map<dynamic, dynamic> explored,
  required List<({int gx, int gz, String name})> villages,
  (int, int)? current,
  List<Map<String, dynamic>> roads = const [],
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

  final exploredSet = <(int, int)>{
    for (final c in cells)
      if (c.$3 == 'e') (c.$1, c.$2),
  };
  final villageSet = <(int, int)>{
    for (final c in cells)
      if (c.$3 == 'v') (c.$1, c.$2),
  };

  // Trade roads under everything — dashed while crews work, solid
  // once the road is complete.
  for (final road in roads) {
    final a = (road['a'] as Map?)?.cast<String, dynamic>() ?? {};
    final b = (road['b'] as Map?)?.cast<String, dynamic>() ?? {};
    final ax = (a['x'] as num?)?.toInt(), az = (a['y'] as num?)?.toInt();
    final bx = (b['x'] as num?)?.toInt(), bz = (b['y'] as num?)?.toInt();
    if (ax == null || az == null || bx == null || bz == null) continue;
    final done = ((road['progress'] as num?)?.toDouble() ?? 1.0) >= 1.0;
    ctx.save();
    ctx.strokeStyle = (done
            ? 'rgba(140,100,60,0.85)'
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

  // Faint boundary for every cell in the viewport.
  for (var gz = minY; gz <= maxY; gz++) {
    for (var gx = minX; gx <= maxX; gx++) {
      final inRow = (gx + gz) % 2 == 0 ? 0 : hexR * 0.0;
      hexPath(px(gx, gz) + inRow, pz(gx, gz), hexR * 0.96);
      ctx.fillStyle = 'rgba(255,255,255,0.03)'.toJS;
      ctx.fill();
      ctx.strokeStyle = 'rgba(255,255,255,0.07)'.toJS;
      ctx.lineWidth = 0.6;
      ctx.stroke();
    }
  }

  // Explored cells fill accent; villages get a brighter core.
  for (final c in exploredSet) {
    hexPath(px(c.$1, c.$2), pz(c.$1, c.$2), hexR * 0.9);
    ctx.fillStyle = 'rgba(120,200,120,0.5)'.toJS;
    ctx.fill();
  }
  for (final c in villageSet) {
    hexPath(px(c.$1, c.$2), pz(c.$1, c.$2), hexR * 0.72);
    ctx.fillStyle = 'rgba(255,220,140,0.85)'.toJS;
    ctx.fill();
    ctx.strokeStyle = 'rgba(120,80,20,0.8)'.toJS;
    ctx.lineWidth = 0.8;
    ctx.stroke();
  }

  // Current cell ring.
  if (current != null) {
    hexPath(px(current.$1, current.$2), pz(current.$1, current.$2),
        hexR * 0.98);
    ctx.strokeStyle = 'rgba(255,255,255,0.9)'.toJS;
    ctx.lineWidth = 1.4;
    ctx.stroke();
    ctx.beginPath();
    ctx.arc(px(current.$1, current.$2), pz(current.$1, current.$2),
        math.max(1.5, hexR * 0.18), 0, math.pi * 2);
    ctx.fillStyle = '#ffffff'.toJS;
    ctx.fill();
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
