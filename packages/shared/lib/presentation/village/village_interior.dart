library trellis_shared.presentation.village.interior;

import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;

import 'package:web/web.dart' as web;
import 'package:web/web.dart';

import '../../domain/village_scene/village_scene_generator.dart';
import '../../domain/village_scene/village_scene_model.dart';
import 'village_figure.dart';
import 'village_first_person.dart' show VillageFpApi, VillageTheme;
import '../../widgets/village/village_prefs.dart';

/// First-person interior for civic buildings and domiciles — a small
/// room you can walk around in, furnished per building kind, with the
/// worker NPC inside. Painter's-algorithm quads like the outdoor
/// renderer; deterministic layout from [kind] + [seed].
///
/// Exit via the Leave button, `Q`, or `Escape` → [onLeave].
class VillageInterior {
  VillageInterior({
    required this.title,
    required this.kind,
    this.theme = VillageTheme.meadow,
    this.workerName,
    this.seed = 0,
    this.species = 'fairy',
    this.api,
    this.villageSlug,
    this.spaceId,
    this.lot,
    required this.onLeave,
  });

  final String title;

  /// 'cottage' | 'smithy' | 'mill' | 'school' | 'shop' | 'market' |
  /// 'chapel' | 'generic'
  final String kind;
  final VillageTheme theme;
  final String? workerName;
  final int seed;

  /// 'fairy' | 'gnome' — figure species for the worker inside.
  final String species;

  /// Presence heartbeat plumbing — without it the avatar's world
  /// presence entry expires ~45s after stepping inside and remote
  /// players see them vanish. Coordinates carry over server-side.
  final VillageFpApi? api;
  final String? villageSlug;
  final String? spaceId;
  final String? lot;
  final void Function() onLeave;

  // Camera — spawn just inside the door (south wall), facing the room.
  double _x = 0, _z = 2.4, _yaw = math.pi, _pitch = 0;
  static const double _eye = 1.5;
  static const double _fov = 1.05;
  static const double _roomW = 9.0, _roomD = 7.0, _wallH = 2.7;
  static const double _doorW = 1.4;

  late HTMLCanvasElement _canvas;
  late HTMLDivElement _hint;
  late HTMLButtonElement _leave;
  CanvasRenderingContext2D? _ctx;
  bool _dragging = false;
  double _dragX = 0, _dragY = 0;
  final Set<String> _keys = {};
  Timer? _frameTimer;
  Timer? _beatTimer;
  // Input listeners removed on dispose — see village_tavern.
  HTMLDivElement? _inputHost;
  JSFunction? _evKeyDown, _evKeyUp, _evCanvasDown, _evMouseMove, _evMouseUp;
  double _t = 0;

  String get _qs => villageSlug == null || villageSlug!.isEmpty
      ? ''
      : '?village=${Uri.encodeQueryComponent(villageSlug!)}';

  // Precomputed faces: (verts, color, shade).
  late final List<({List<List<double>> verts, int color, double shade})>
      _faces;
  late final List<({double x, double z, String name})> _npcSpots;

  /// Furniture/worker/solid layout from the domain scene model (G.2b)
  /// — the room shell (floor, walls, door, window, hearth) stays
  /// renderer-side since it's architectural, not authored content.
  static const _sceneGen = VillageSceneGenerator();
  late final VillageSceneInterior _layout = _sceneGen.generateInterior(
        VillageInteriorSpec(
          kind: kind,
          title: title,
          wallColor: _wallColor,
          floorColor: _floorColor,
          workerName: workerName,
          seed: seed,
        ),
      );

  void mount(HTMLDivElement host) {
    host.classList.add('village-fp');
    host.tabIndex = 0;

    _canvas = web.document.createElement('canvas') as HTMLCanvasElement
      ..className = 'village-fp-canvas';
    _hint = web.document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-hint'
      ..textContent = 'Drag to look · WASD to walk · Q leave';
    // Place chip — the building's name and lot address, so interiors
    // cite where in the village you actually are.
    final place = web.document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-place'
      ..textContent = lot == null || lot!.isEmpty
          ? title
          : '$title · lot $lot';
    _leave = web.document.createElement('button') as HTMLButtonElement
      ..className = 'village-leave-btn'
      ..textContent = '← Leave';
    _leave.addEventListener('click', ((MouseEvent _) => onLeave()).toJS);
    host.appendChild(_canvas);
    host.appendChild(place);
    host.appendChild(_hint);
    host.appendChild(_leave);

    final rawCtx = _canvas.getContext('2d');
    _ctx = rawCtx is web.CanvasRenderingContext2D ? rawCtx : null;

    _buildRoom();
    _bindInput(host);
    _frameTimer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (!document.hidden) _frame();
    });
    if (api != null && spaceId != null) {
      _beatTimer = Timer.periodic(const Duration(seconds: 5), (_) {
        if (!document.hidden) unawaited(_postPresence());
      });
      unawaited(_postPresence());
    }
  }

  void dispose() {
    _frameTimer?.cancel();
    _frameTimer = null;
    _beatTimer?.cancel();
    _beatTimer = null;
    final host = _inputHost;
    if (host != null) {
      if (_evKeyDown != null) host.removeEventListener('keydown', _evKeyDown);
      if (_evKeyUp != null) host.removeEventListener('keyup', _evKeyUp);
    }
    if (_evCanvasDown != null) {
      _canvas.removeEventListener('mousedown', _evCanvasDown);
    }
    if (_evMouseMove != null) {
      document.removeEventListener('mousemove', _evMouseMove);
    }
    if (_evMouseUp != null) {
      document.removeEventListener('mouseup', _evMouseUp);
    }
  }

  Future<void> _postPresence() async {
    try {
      await api!.post('/village/presence$_qs', body: {
        'name': VillagePrefs.avatarName(theme.id),
        'theme': theme.id,
        'guest_id': VillagePrefs.guestId(),
        'space': spaceId,
        'lot': lot,
      });
    } catch (_) {}
  }

  // ------------------------------------------------------------------
  // Room construction — deterministic quads + furniture per kind.
  // ------------------------------------------------------------------

  void _quad(List<List<double>> v, int color, double shade) {
    _faces.add((verts: v, color: color, shade: shade));
  }

  /// Axis-aligned box → 6 faces (only +z/-z/+x/-x/+y/-y quads).
  void _box(double cx, double cz, double w, double d, double y0,
      double h, int color, {double shade = 1.0}) {
    final x0 = cx - w / 2, x1 = cx + w / 2;
    final z0 = cz - d / 2, z1 = cz + d / 2;
    final y1 = y0 + h;
    _quad([
      [x0, y0, z1],
      [x1, y0, z1],
      [x1, y1, z1],
      [x0, y1, z1],
    ], color, shade);
    _quad([
      [x1, y0, z0],
      [x0, y0, z0],
      [x0, y1, z0],
      [x1, y1, z0],
    ], color, shade * 0.8);
    _quad([
      [x1, y0, z1],
      [x1, y0, z0],
      [x1, y1, z0],
      [x1, y1, z1],
    ], color, shade * 0.9);
    _quad([
      [x0, y0, z0],
      [x0, y0, z1],
      [x0, y1, z1],
      [x0, y1, z0],
    ], color, shade * 0.7);
    _quad([
      [x0, y1, z1],
      [x1, y1, z1],
      [x1, y1, z0],
      [x0, y1, z0],
    ], color, shade);
    _quad([
      [x0, y0, z0],
      [x1, y0, z0],
      [x1, y0, z1],
      [x0, y0, z1],
    ], color, shade * 0.5);
  }

  void _buildRoom() {
    _faces = [];
    _npcSpots = [];
    final hw = _roomW / 2, hd = _roomD / 2;
    final wall = _wallColor;
    final floorWood = _floorColor;

    // Floor — wood planks (stripes via alternating quads).
    for (var i = 0; i < 9; i++) {
      final x0 = -hw + i * (_roomW / 9);
      _quad([
        [x0, 0, hd],
        [x0 + _roomW / 9, 0, hd],
        [x0 + _roomW / 9, 0, -hd],
        [x0, 0, -hd],
      ], i.isEven ? floorWood : _shadeInt(floorWood, 0.9), 1.0);
    }
    // Ceiling.
    _quad([
      [-hw, _wallH, -hd],
      [hw, _wallH, -hd],
      [hw, _wallH, hd],
      [-hw, _wallH, hd],
    ], _shadeInt(wall, 0.75), 0.9);

    // Walls — north full, east/west full, south split around the door.
    _quad([
      [-hw, 0, -hd],
      [hw, 0, -hd],
      [hw, _wallH, -hd],
      [-hw, _wallH, -hd],
    ], wall, 0.95);
    _quad([
      [hw, 0, -hd],
      [hw, 0, hd],
      [hw, _wallH, hd],
      [hw, _wallH, -hd],
    ], _shadeInt(wall, 0.85), 0.85);
    _quad([
      [-hw, 0, hd],
      [-hw, 0, -hd],
      [-hw, _wallH, -hd],
      [-hw, _wallH, hd],
    ], _shadeInt(wall, 0.8), 0.8);
    // South wall with door gap at x∈[-doorW/2, doorW/2].
    _quad([
      [-hw, 0, hd],
      [-_doorW / 2, 0, hd],
      [-_doorW / 2, _wallH, hd],
      [-hw, _wallH, hd],
    ], _shadeInt(wall, 0.9), 0.9);
    _quad([
      [_doorW / 2, 0, hd],
      [hw, 0, hd],
      [hw, _wallH, hd],
      [_doorW / 2, _wallH, hd],
    ], _shadeInt(wall, 0.9), 0.9);
    _quad([
      [-_doorW / 2, 2.15, hd],
      [_doorW / 2, 2.15, hd],
      [_doorW / 2, _wallH, hd],
      [-_doorW / 2, _wallH, hd],
    ], _shadeInt(wall, 0.9), 0.9);
    // Door leaf, swung open.
    _box(-_doorW / 2 - 0.05, hd - 0.55, 0.08, 1.1, 0, 2.1,
        _shadeInt(floorWood, 0.7));

    // Window on the north wall (emissive sky quad + frame).
    _quad([
      [-1.2, 1.2, -hd + 0.02],
      [1.2, 1.2, -hd + 0.02],
      [1.2, 2.1, -hd + 0.02],
      [-1.2, 2.1, -hd + 0.02],
    ], 0xBFE3FF, 1.6);
    _box(0, -hd + 0.03, 2.7, 0.1, 1.1, 0.12, 0x6B4A2A);
    _box(0, -hd + 0.03, 0.12, 0.1, 1.1, 1.15, 0x6B4A2A);

    // Hearth on the west wall — fire glow quad.
    _box(-hw + 0.4, -1.5, 0.8, 1.4, 0, 1.5, 0x7A5A48);
    _quad([
      [-hw + 0.82, 0.25, -0.9],
      [-hw + 0.82, 0.25, -2.1],
      [-hw + 0.82, 1.1, -2.1],
      [-hw + 0.82, 1.1, -0.9],
    ], 0xFF9A3C, 1.8);

    // Furnish from the scene model — furniture boxes, glow polys,
    // worker spot and collision footprints.
    for (final e in _layout.boxes) {
      _box(e.x, e.z, e.w, e.d, e.y0, e.h, e.color);
    }
    for (final p in _layout.polys) {
      _faces.add((verts: p.verts, color: p.color, shade: p.shade));
    }
    for (final n in _layout.npcs) {
      _npcSpots.add((x: n[0] as double, z: n[1] as double, name: n[2] as String));
    }
  }

  /// Interior palette per theme — plaster walls, themed floorboards.
  int get _wallColor => switch (theme.id) {
        'fairy' => 0xE8D8F0,
        'frost' => 0xD8E4F0,
        'dusk' => 0xD8C0B0,
        _ => 0xE0D4B8,
      };

  int get _floorColor => switch (theme.id) {
        'fairy' => 0xB89AD0,
        'frost' => 0xA8B8C8,
        'dusk' => 0xA88868,
        _ => 0x9A7A52,
      };

  static int _shadeInt(int rgb, double f) {
    int ch(int c) => ((c * f).round()).clamp(0, 255);
    return (ch((rgb >> 16) & 0xff) << 16) |
        (ch((rgb >> 8) & 0xff) << 8) |
        ch(rgb & 0xff);
  }

  // ------------------------------------------------------------------
  // Input + frame
  // ------------------------------------------------------------------

  void _bindInput(HTMLDivElement host) {
    _inputHost = host;
    _evKeyDown = ((KeyboardEvent e) {
      _keys.add(e.code);
      if (e.code == 'KeyQ' || e.code == 'Escape') onLeave();
    }).toJS;
    host.addEventListener('keydown', _evKeyDown);
    _evKeyUp =
        ((KeyboardEvent e) => _keys.remove(e.code)).toJS;
    host.addEventListener('keyup', _evKeyUp);

    _evCanvasDown = ((MouseEvent e) {
      _dragging = true;
      _dragX = e.clientX.toDouble();
      _dragY = e.clientY.toDouble();
    }).toJS;
    _canvas.addEventListener('mousedown', _evCanvasDown);
    _evMouseMove = ((MouseEvent e) {
      if (!_dragging) return;
      _yaw -= (e.clientX.toDouble() - _dragX) * 0.008;
      _pitch = (_pitch - (e.clientY.toDouble() - _dragY) * 0.008)
          .clamp(-1.2, 1.2);
      _dragX = e.clientX.toDouble();
      _dragY = e.clientY.toDouble();
    }).toJS;
    document.addEventListener('mousemove', _evMouseMove);
    _evMouseUp = ((MouseEvent e) => _dragging = false).toJS;
    document.addEventListener('mouseup', _evMouseUp);
  }

  void _move(double dt) {
    final speed = 3.0 * dt;
    final fx = math.sin(_yaw), fz = math.cos(_yaw);
    final rx = math.cos(_yaw), rz = -math.sin(_yaw);
    var mx = 0.0, mz = 0.0;
    if (_keys.contains('KeyW') || _keys.contains('ArrowUp')) {
      mx += fx;
      mz += fz;
    }
    if (_keys.contains('KeyS') || _keys.contains('ArrowDown')) {
      mx -= fx;
      mz -= fz;
    }
    if (_keys.contains('KeyA') || _keys.contains('ArrowLeft')) {
      mx -= rx;
      mz -= rz;
    }
    if (_keys.contains('KeyD') || _keys.contains('ArrowRight')) {
      mx += rx;
      mz += rz;
    }
    if (mx != 0 || mz != 0) {
      final l = math.sqrt(mx * mx + mz * mz);
      _x += mx / l * speed;
      _z += mz / l * speed;
    }
    // Clamp inside the room, keep out of the doorway gap unless leaving.
    final hw = _roomW / 2 - 0.35, hd = _roomD / 2 - 0.35;
    _x = _x.clamp(-hw, hw);
    _z = _z.clamp(-hd, hd);
    // Simple prop collision (AABB vs room props approximated by kind).
    for (final p in _solidSpots) {
      if ((_x - p.$1).abs() < p.$3 + 0.3 &&
          (_z - p.$2).abs() < p.$4 + 0.3) {
        // push out along smallest axis
        final dx = _x - p.$1, dz = _z - p.$2;
        if (dx.abs() / (p.$3 + 0.3) > dz.abs() / (p.$4 + 0.3)) {
          _x = p.$1 + (dx >= 0 ? 1 : -1) * (p.$3 + 0.3);
        } else {
          _z = p.$2 + (dz >= 0 ? 1 : -1) * (p.$4 + 0.3);
        }
      }
    }
  }

  /// Solid prop footprints (cx, cz, hw, hd) — from the scene model.
  late final List<(double, double, double, double)> _solidSpots = [
        for (final s in _layout.solids)
          (s[0], s[1], s[2], s[3]),
      ];

  (double, double)? _project(List<double> p, double w, double h) {
    final cp = math.cos(_pitch), sp = math.sin(_pitch);
    final dx = p[0] - _x, dy = p[1] - _eye, dz = p[2] - _z;
    // Camera basis matching _move: forward=(sin yaw, cos yaw) in xz,
    // right=(cos yaw, -sin yaw).
    final fX = math.sin(_yaw), fZ = math.cos(_yaw);
    final rX = math.cos(_yaw), rZ = -math.sin(_yaw);
    final depth = dx * fX + dz * fZ;
    if (depth < 0.15) return null;
    final lat = dx * rX + dz * rZ;
    final vert = dy * cp - depth * sp;
    final dep2 = dy * sp + depth * cp;
    if (dep2 < 0.15) return null;
    final s = h / _fov / dep2;
    return (w / 2 + lat * s, h / 2 - vert * s);
  }

  void _frame() {
    final ctx = _ctx;
    if (ctx == null) return;
    final w = _canvas.clientWidth.toDouble();
    final h = _canvas.clientHeight.toDouble();
    if (w < 10 || h < 10) return;
    final dt = 0.033;
    _t += dt;
    _move(dt);
    _draw(ctx, w, h);
  }

  void _draw(CanvasRenderingContext2D ctx, double w, double h) {
    // Sky through the window already drawn as emissive quad; clear with
    // wall-ish backdrop then faces.
    ctx.fillStyle = '#1a1410'.toJS;
    ctx.fillRect(0, 0, w, h);

    final items = <(double, _FaceItem)>[];
    for (final f in _faces) {
      final pts = <(double, double)>[];
      var ok = true;
      var depthSum = 0.0;
      for (final v in f.verts) {
        final p = _project(v, w, h);
        if (p == null) {
          ok = false;
          break;
        }
        pts.add(p);
        // depth approx: average view depth of verts
        depthSum += (v[0] - _x) * math.sin(_yaw) +
            (v[2] - _z) * math.cos(_yaw);
      }
      if (!ok || pts.length < 3) continue;
      items.add((depthSum / f.verts.length, _FaceItem(pts, f.color, f.shade)));
    }
    items.sort((a, b) => b.$1.compareTo(a.$1)); // far → near

    for (final it in items) {
      final f = it.$2;
      ctx.beginPath();
      ctx.moveTo(it.$2.pts.first.$1, it.$2.pts.first.$2);
      for (final p in it.$2.pts.skip(1)) {
        ctx.lineTo(p.$1, p.$2);
      }
      ctx.closePath();
      final c = f.color;
      final rC = ((c >> 16) & 0xff) * f.shade;
      final gC = ((c >> 8) & 0xff) * f.shade;
      final bC = (c & 0xff) * f.shade;
      ctx.fillStyle =
          'rgb(${rC.round()},${gC.round()},${bC.round()})'.toJS;
      ctx.fill();
    }

    // Worker NPC inside, billboarded at their spot.
    for (final npc in _npcSpots) {
      final p = _project([npc.x, 0, npc.z], w, h);
      if (p == null) continue;
      final dx = npc.x - _x, dz = npc.z - _z;
      final depth = math.sqrt(dx * dx + dz * dz);
      final r = (0.32 / depth.clamp(0.4, 30)) * (h / _fov);
      paintVillageFigure(ctx, p.$1, p.$2, r,
          coat: '#7a6a8a',
          seed: 'worker:${npc.name}',
          bw: 1.0,
          bh: 1.0,
          phase: _t * 2,
          moving: false,
          faceCamera: true,
          species: species);
      ctx.fillStyle = 'rgba(240,230,200,0.85)'.toJS;
      ctx.font = '${(r * 0.5).clamp(9.0, 14.0)}px sans-serif';
      ctx.textAlign = 'center';
      ctx.fillText(npc.name, p.$1, p.$2 - r * 4.7);
    }

    // Warm hearth light + vignette.
    final flick = 0.05 * math.sin(_t * 9) + 0.03 * math.sin(_t * 23);
    final glow = ctx.createRadialGradient(
        w * 0.3, h * 0.75, 10, w * 0.3, h * 0.75, w * 0.7);
    glow.addColorStop(
        0, 'rgba(255,170,80,${(0.16 + flick).clamp(0.0, 0.3)})');
    glow.addColorStop(1, 'rgba(0,0,0,0)');
    ctx.fillStyle = glow;
    ctx.fillRect(0, 0, w, h);
  }
}

class _FaceItem {
  _FaceItem(this.pts, this.color, this.shade);
  final List<(double, double)> pts;
  final int color;
  final double shade;
}
