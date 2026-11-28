library trellis_shared.presentation.village.tavern;

import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;

import 'package:web/web.dart' as web;
import 'package:web/web.dart';

import '../../domain/village_scene/village_scene_generator.dart';
import '../../domain/village_scene/village_scene_model.dart';
import '../../widgets/widget_lifecycle.dart';
import '../sections/client_portal_common.dart';
import '../village/village_first_person.dart'
    show VillageFpApi, VillageTheme;
import '../../widgets/village/village_prefs.dart';
import 'village_figure.dart';
import '../../domain/village/village_tavern_schedule.dart';

/// The Gateway tavern — a first-person interior scene where visitors land
/// from the public face. The node picks a connected village (weighted by
/// tavern population) and proxies its presence, so patrons from other
/// Trellis villages appear seated inside.
///
/// Backed by `/api/village/tavern` + `/api/village/tavern-presence`.
class VillageTavern {
  VillageTavern({
    required this.api,
    this.villageSlug,
    this.theme = VillageTheme.meadow,
    this.onLeave,
    this.atlasHref = '/map',
    this.showAuthControls = false,
    this.title = 'The Gilded Tankard',
    this.lot,
  });

  final VillageFpApi api;
  final String? villageSlug;
  final VillageTheme theme;

  /// Called when the visitor leaves the tavern (Q / Escape / button).
  final void Function()? onLeave;

  /// Where the "chart the atlas" link points — `/map` on village sites,
  /// an in-page anchor when the atlas is embedded alongside the tavern.
  final String atlasHref;

  /// Public surfaces offer session controls — Sign in for strangers,
  /// Log out for members. The dashboard widget leaves this off: its
  /// session is the Trellis account itself.
  final bool showAuthControls;

  /// Place chip label + lot address — interior entries pass the
  /// building spec through so the HUD cites where you are.
  final String title;
  final String? lot;

  // Camera state — spawn facing the fireplace/back wall (yaw π looks -z).
  double _x = 0, _z = 3.5, _yaw = math.pi, _pitch = 0;
  static const double _eye = 1.55;
  static const double _fov = 1.1;

  // Tavern pick + remote patrons.
  Map<String, dynamic>? _tavern;
  final List<Map<String, dynamic>> _patrons = [];
  Timer? _presenceTimer;
  Timer? _frameTimer;

  // In-world chat — speech rides world presence (space:'tavern'), so
  // bubbles show for outdoor viewers and fellow patrons alike.
  HTMLDivElement? _chatBox;
  HTMLInputElement? _chatInput;
  bool _chatOpen = false;
  // Input listeners removed on dispose — the scene host outlives the
  // interior, so zombie listeners would keep firing on a dead tavern.
  web.HTMLElement? _inputHost;
  JSFunction? _evHostDown, _evDocMove, _evDocUp, _evKeyDown;
  double _lastSayAt = 0;
  Timer? _vitalsTimer;

  /// Village hardship (0–1) from the vitals poll — dims the lamps and
  /// keeps patrons home on the worst nights.
  double _strain = 0;

  /// Tavern furniture + staff layout from the domain scene model
  /// (G.2b). Architectural dressing (timber framing, wainscot, glow
  /// quads, fire) stays renderer-side.
  static final VillageSceneTavern _layout =
      const VillageSceneGenerator().generateTavern();

  // Deterministic local patrons — each keeps a patrol loop for off
  // hours and holds a post (seat, bar, hearth) during their shift.
  // Roster comes from the scene model; posing/scheduling stays here.
  static final List<_TavernNpc> _locals = [
    for (final a in _layout.npcs) _npcFromScene(a),
  ];

  static _TavernNpc _npcFromScene(VillageSceneActor a) {
    final p = a.params;
    return _TavernNpc(
      a.name,
      p['role'] as String? ?? 'patron',
      a.speed,
      [
        for (final pt in a.loop)
          (pt[0].toDouble(), pt[1].toDouble()),
      ],
      seatIndex: p['seatIndex'] as int?,
      shifts: [
        for (final s in (p['shifts'] as List? ?? const []))
          ((s[0] as num).toDouble(), (s[1] as num).toDouble()),
      ],
    );
  }

  static final _barSpot = (_layout.barSpot[0], _layout.barSpot[1]);
  static final _hearthSpot = (_layout.hearthSpot[0], _layout.hearthSpot[1]);

  late HTMLCanvasElement _canvas;
  late HTMLDivElement _hint;
  late HTMLDivElement _panel;
  CanvasRenderingContext2D? _ctx;
  bool _dragging = false;
  double _dragX = 0, _dragY = 0;

  String get _qs => villageSlug == null || villageSlug!.isEmpty
      ? ''
      : '?village=${Uri.encodeQueryComponent(villageSlug!)}';

  /// Local wall-clock hour (fractional) — drives the tavern's daily
  /// rhythm: staff on shift, patrons seated, overflow waiting.
  double get _hourNow {
    final n = DateTime.now();
    return n.hour + n.minute / 60.0;
  }

  /// Whether [n] is on shift at the current wall-clock hour.
  bool _onShift(_TavernNpc n, double hour) {
    if (!tavernShiftActive(hour, n.shifts)) return false;
    // Hard times keep patrons home — a deterministic per-day roll so
    // the room thins out smoothly instead of flickering. Staff always
    // report: the kettle still boils even in a lean season.
    if (n.role == 'patron' && _strain > 0.15) {
      final day = DateTime.now().millisecondsSinceEpoch ~/ 86400000;
      final roll = n.name.codeUnits
              .fold<int>(day, (a, c) => a + c) %
          100 /
          100;
      if (roll < _strain * 0.7) return false;
    }
    return true;
  }

  /// Table-seat indices claimed by local patrons currently on shift.
  Set<int> get _claimedSeats {
    final hour = _hourNow;
    return {
      for (final n in _locals)
        if (n.role == 'patron' &&
            n.seatIndex != null &&
            _onShift(n, hour))
          n.seatIndex!,
    };
  }

  void mount(HTMLDivElement host) {
    host.classList.add('village-fp');
    host.tabIndex = 0;

    _canvas = web.document.createElement('canvas') as HTMLCanvasElement
      ..className = 'village-fp-canvas';
    _hint = web.document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-hint'
      ..textContent = onLeave == null
          ? 'Drag to look · WASD to walk · T chat'
          : 'Drag to look · WASD to walk · T chat · Q leave';
    _panel = web.document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-hint village-tavern-panel';
    final place = web.document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-place'
      ..textContent = lot == null || lot!.isEmpty ? title : '$title · lot $lot';
    host.appendChild(_canvas);
    host.appendChild(place);
    host.appendChild(_hint);
    host.appendChild(_panel);
    if (onLeave != null) {
      final leave = web.document.createElement('button') as HTMLButtonElement
        ..className = 'village-leave-btn'
        ..textContent = '← Leave';
      leave.addEventListener(
          'click', ((web.MouseEvent _) => onLeave?.call()).toJS);
      host.appendChild(leave);
    }
    // Strangers spawn here on the public face — give them the same
    // sign-in path the outdoor HUD offers, or joining requires
    // leaving before they can even make an account.
    if (!api.isAuthenticated) {
      final signIn = web.document.createElement('button')
          as HTMLButtonElement
        ..className = 'village-leave-btn village-signin-btn'
        ..textContent = 'Sign in';
      signIn.addEventListener('click',
          ((web.MouseEvent _) => showPortalSignIn()).toJS);
      host.appendChild(signIn);
    } else if (showAuthControls && api.logout != null) {
      final out = web.document.createElement('button')
          as HTMLButtonElement
        ..className = 'village-leave-btn village-signout-btn'
        ..textContent = 'Log out';
      out.addEventListener('click',
          ((web.MouseEvent _) => api.logout?.call()).toJS);
      host.appendChild(out);
    }
    _chatBox = web.document.createElement('div') as HTMLDivElement
      ..className = 'village-fp-chat';
    _chatInput = web.document.createElement('input') as HTMLInputElement
      ..type = 'text'
      ..maxLength = 140
      ..placeholder = 'Say something to the tavern…'
      ..autocomplete = 'off';
    final chatSend = web.document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'village-chat-send'
      ..textContent = 'Say';
    chatSend.onClick.listen((_) => _submitChat());
    _chatInput!.onKeyDown.listen((KeyboardEvent e) {
      if (e.key == 'Enter') {
        e.preventDefault();
        _submitChat();
      } else if (e.key == 'Escape') {
        _closeChat();
      }
    });
    _chatBox!.appendChild(_chatInput!);
    _chatBox!.appendChild(chatSend);
    host.appendChild(_chatBox!);

    final rawCtx = _canvas.getContext('2d');
    _ctx = rawCtx is web.CanvasRenderingContext2D ? rawCtx : null;

    unawaited(_load());
    _bindInput(host);
    _presenceTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!document.hidden) {
        unawaited(_pollPresence());
        unawaited(_postPresence());
      }
    });
    _vitalsTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (!document.hidden) unawaited(_pollVitals());
    });
    _frameTimer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      if (!document.hidden) _frame();
    });
    onWidgetRemoved(host, dispose);
  }

  Map<String, dynamic>? _overview;

  Future<void> _load() async {
    try {
      final data = await api.getJson('/village/tavern$_qs');
      _tavern = (data['tavern'] as Map?)?.cast<String, dynamic>();
      _renderPanel();
      await _pollVitals();
      await _pollPresence();
      // Public world digest — the "server-less" face of the mesh.
      try {
        _overview = (await api.getJson('/village/overview$_qs'))
            .cast<String, dynamic>();
        _renderPanel();
      } catch (_) {}
    } catch (_) {
      _tavern = null;
      _renderPanel();
    }
  }

  /// Vitals → ambience: food, water and morale below 40 each add to
  /// the strain that dims lamps and empties stools.
  Future<void> _pollVitals() async {
    try {
      final v = await api.getJson('/village/vitals$_qs');
      var s = 0.0;
      for (final k in ['food', 'water', 'morale']) {
        final val = (v[k] as num?)?.toDouble() ?? 60;
        s += ((40 - val) / 40).clamp(0.0, 1.0);
      }
      _strain = s / 3;
      _renderPanel();
    } catch (_) {}
  }

  Future<void> _pollPresence() async {
    final tavern = _tavern;
    if (tavern == null) return;
    try {
      final data = await api.getJson('/village/tavern-presence$_qs');
      final list = (data['presence'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
      // Seat remote patrons deterministically — tavern seats are local
      // to the interior, independent of their plaza coordinates.
      _patrons
        ..clear()
        ..addAll(list);
      _renderPanel();
    } catch (_) {}
  }

  void _renderPanel() {
    final t = _tavern;
    if (t == null) {
      _panel.textContent = 'The tavern is quiet tonight…';
      return;
    }
    final name = t['name']?.toString() ?? 'a neighboring village';
    final pop = t['population'] ?? 0;
    final self = t['self'] == true;
    final address = t['address']?.toString() ?? '';
    final hour = _hourNow;
    final crowd = _patrons.length +
        _locals
            .where((n) => n.role == 'patron' && _onShift(n, hour))
            .length;
    final filled = crowd < tavernCapacity ? crowd : tavernCapacity;
    _panel.textContent = '';
    _panel.append(web.document.createTextNode(
        'The tavern of $name — $pop patrons inside, '
        '$filled/$tavernCapacity spots filled. '
        '${_strain > 0.4 ? 'Hard times — the lamps burn low and the regulars keep close to home. ' : ''}'));
    if (self) {
      // Petitioning moved to the HUD village widget.
      _panel.append(web.document.createTextNode(
          'Petition the elders from the village widget on your dashboard. '));
    } else if (address.isNotEmpty) {
      final a = web.document.createElement('a') as web.HTMLAnchorElement
        ..className = 'village-journal-go'
        ..href = '$address/village'
        ..textContent = 'Travel to $name →';
      _panel.append(a);
    }

    // The wider world beyond this taproom — public digest for
    // visitors who haven't joined a village yet.
    final o = _overview;
    if (o != null) {
      final totals = (o['totals'] as Map?)?.cast<String, dynamic>() ?? {};
      final mapLink = web.document.createElement('a') as web.HTMLAnchorElement
        ..className = 'village-journal-go'
        ..href = atlasHref
        ..textContent = 'The village world: '
            '${totals['villages'] ?? 0} villages · '
            '${totals['members'] ?? 0} members · '
            '${o['roads_completed'] ?? 0}/${(o['roads'] as List? ?? const []).length} roads — chart the atlas →';
      _panel.append(web.document.createTextNode(' '));
      _panel.append(mapLink);
    }
  }

  void _bindInput(HTMLDivElement host) {
    _inputHost = host;
    _evHostDown = ((web.MouseEvent e) {
      _dragging = true;
      _dragX = e.clientX.toDouble();
      _dragY = e.clientY.toDouble();
    }).toJS;
    host.addEventListener('mousedown', _evHostDown);
    _evDocMove = ((web.MouseEvent e) {
      if (!_dragging) return;
      _yaw += (e.clientX.toDouble() - _dragX) * 0.01;
      _pitch = (_pitch + (e.clientY.toDouble() - _dragY) * 0.01)
          .clamp(-1.2, 1.2);
      _dragX = e.clientX.toDouble();
      _dragY = e.clientY.toDouble();
    }).toJS;
    web.document.addEventListener('mousemove', _evDocMove);
    _evDocUp = ((web.MouseEvent e) {
      _dragging = false;
    }).toJS;
    web.document.addEventListener('mouseup', _evDocUp);
    _evKeyDown = ((web.KeyboardEvent e) {
      // Chat owns the keyboard while open; text fields never trigger
      // movement or the leave hotkey.
      // e.target arrives untyped — `is` can't discriminate package:web
      // types on WASM, so isA() (real instanceof) + tagName instead.
      final tgt = e.target;
      final tag = tgt.isA<Element>() ? (tgt as Element).tagName : '';
      if (tag == 'INPUT' || tag == 'TEXTAREA') return;
      final k = e.key.toLowerCase();
      if (_chatOpen) {
        if (k == 'escape') _closeChat();
        return;
      }
      if (k == 't') {
        _openChat();
        return;
      }
      const speed = 0.14;
      var dx = 0.0, dz = 0.0;
      if (k == 'q' || k == 'escape') {
        onLeave?.call();
        return;
      }
      final s = k == 'shift' ? 2.0 : 1.0;
      if (k == 'w' || k == 'arrowup') dz -= speed * s;
      if (k == 's' || k == 'arrowdown') dz += speed * s;
      if (k == 'a' || k == 'arrowleft') dx -= speed * s;
      if (k == 'd' || k == 'arrowright') dx += speed * s;
      if (dx == 0 && dz == 0) return;
      e.preventDefault();
      // Move in facing direction: camera forward on the ground plane
      // is (sin yaw, cos yaw), right is (cos yaw, -sin yaw); local
      // input has -z as forward.
      final len = math.sqrt(dx * dx + dz * dz);
      final f = -dz / len, r = dx / len;
      final mx = math.sin(_yaw) * f + math.cos(_yaw) * r;
      final mz = math.cos(_yaw) * f - math.sin(_yaw) * r;
      final nx = (_x + mx).clamp(-6.4, 6.4);
      final nz = (_z + mz).clamp(-4.4, 4.4);
      if (!_tavernCollides(nx, _z)) _x = nx;
      if (!_tavernCollides(_x, nz)) _z = nz;
    }).toJS;
    host.addEventListener('keydown', _evKeyDown);
  }

  /// Simple AABB collision vs tables/barrels inside the tavern room
  /// (room interior spans x ±7, z ±5; walls handled by clamp).
  bool _tavernCollides(double x, double z) {
    for (final t in _tables) {
      if ((x - t.$1).abs() < t.$3 / 2 + 0.3 &&
          (z - t.$2).abs() < t.$4 / 2 + 0.3) {
        return true;
      }
    }
    for (final b in _barrels) {
      if (math.sqrt(math.pow(x - b.$1, 2) + math.pow(z - b.$2, 2)) <
          b.$3 + 0.3) {
        return true;
      }
    }
    return false;
  }

  static List<(double, double, double, double)> get _tables => [
        for (final t in _layout.tables)
          (t[0], t[1], t[2], t[3]),
      ];
  static List<(double, double, double)> get _barrels => [
        for (final b in _layout.barrels)
          (b[0], b[1], b[2]),
      ];

  void dispose() {
    _presenceTimer?.cancel();
    _vitalsTimer?.cancel();
    _frameTimer?.cancel();
    final host = _inputHost;
    if (host != null) {
      if (_evHostDown != null) host.removeEventListener('mousedown', _evHostDown);
      if (_evKeyDown != null) host.removeEventListener('keydown', _evKeyDown);
    }
    if (_evDocMove != null) {
      web.document.removeEventListener('mousemove', _evDocMove);
    }
    if (_evDocUp != null) {
      web.document.removeEventListener('mouseup', _evDocUp);
    }
  }

  // ------------------------------------------------------------------
  // Presence heartbeat + chat — world-presence entries expire after
  // ~45s without a post, so patrons must keep theirs alive while
  // inside; coordinates carry over server-side (space:'tavern').
  // ------------------------------------------------------------------

  Future<void> _postPresence() async {
    try {
      await api.post('/village/presence$_qs', body: {
        'name': VillagePrefs.avatarName(theme.id),
        'theme': theme.id,
        'guest_id': VillagePrefs.guestId(),
        'space': 'tavern',
      });
    } catch (_) {}
  }

  void _openChat() {
    final box = _chatBox, input = _chatInput;
    if (box == null || input == null) return;
    _chatOpen = true;
    box.classList.add('open');
    input.value = '';
    input.focus();
  }

  void _closeChat() {
    _chatOpen = false;
    _chatBox?.classList.remove('open');
    _chatInput?.value = '';
  }

  void _submitChat() {
    final input = _chatInput;
    if (input == null) return;
    final text = input.value.trim();
    _closeChat();
    if (text.isEmpty) return;
    final now = DateTime.now().millisecondsSinceEpoch / 1000.0;
    if (now - _lastSayAt < 2.0) return;
    _lastSayAt = now;
    unawaited(api.post('/village/presence$_qs', body: {
      'name': VillagePrefs.avatarName(theme.id),
      'theme': theme.id,
      'guest_id': VillagePrefs.guestId(),
      'space': 'tavern',
      'say': text,
    }));
  }

  // ------------------------------------------------------------------
  // Render
  // ------------------------------------------------------------------

  void _frame() {
    final ctx = _ctx;
    if (ctx == null || !_canvas.isConnected) return;
    final t = web.window.performance.now() / 1000;
    _poseLocals(t);

    final w = _canvas.clientWidth.toDouble();
    final h = _canvas.clientHeight.toDouble();
    if (w < 10 || h < 10) return;
    final dpr = web.window.devicePixelRatio;
    if (_canvas.width != (w * dpr).round()) {
      _canvas.width = (w * dpr).round();
      _canvas.height = (h * dpr).round();
    }
    ctx.setTransform(dpr.toJS, 0, 0, dpr, 0, 0);

    // Sky isn't visible indoors — warm dark ceiling gradient.
    final sky = ctx.createLinearGradient(0, 0, 0, h);
    sky.addColorStop(0, '#2a1f16');
    sky.addColorStop(0.55, '#3a2c1e');
    sky.addColorStop(1, '#241a12');
    ctx.fillStyle = sky;
    ctx.fillRect(0, 0, w, h);

    // Camera basis.
    final sy = math.sin(_yaw), cy = math.cos(_yaw);
    final sp = math.sin(_pitch), cp = math.cos(_pitch);
    final fx = sy * cp, fy = sp, fz = cy * cp;
    final rx = cy, rz = -sy;
    final ux = -sy * sp, uy = cp, uz = -cy * sp;

    (double, double, double)? project(
        double px, double py, double pz) {
      final dx = px - _x, dy = py - _eye, dz = pz - _z;
      final depth = dx * fx + dy * fy + dz * fz;
      if (depth < 0.15) return null;
      final sx = w / 2 + (dx * rx + dz * rz) / depth * (h / _fov);
      final sy2 = h / 2 - (dx * ux + dy * uy + dz * uz) / depth * (h / _fov);
      return (sx, sy2, depth);
    }

    void poly(List<List<double>> pts, String color) {
      if (pts.length < 3) return;
      ctx.beginPath();
      ctx.moveTo(pts.first[0], pts.first[1]);
      for (final p in pts.skip(1)) {
        ctx.lineTo(p[0], p[1]);
      }
      ctx.closePath();
      ctx.fillStyle = color.toJS;
      ctx.fill();
    }

    // Faces: walls (4), ceiling, floor, beams, tables, barrels, fireplace.
    final faces = <({double depth, List<List<double>> pts, String color})>[];
    void addBox(double bx, double bz, double bw, double bd, double y0,
        double bh, String color, {double y1 = -1}) {
      final top = y1 >= 0 ? y1 : y0 + bh;
      final x0 = bx - bw / 2, x1 = bx + bw / 2;
      final z0 = bz - bd / 2, z1 = bz + bd / 2;
      // four walls of the box
      for (final wall in [
        ([x0, z0], [x1, z0]),
        ([x1, z0], [x1, z1]),
        ([x1, z1], [x0, z1]),
        ([x0, z1], [x0, z0]),
      ]) {
        final a = project(wall.$1[0], y0, wall.$1[1]);
        final b = project(wall.$1[0], top, wall.$1[1]);
        final c = project(wall.$2[0], top, wall.$2[1]);
        final d = project(wall.$2[0], y0, wall.$2[1]);
        if (a == null || b == null || c == null || d == null) continue;
        faces.add((
          depth: a.$3,
          pts: [
            [a.$1, a.$2],
            [b.$1, b.$2],
            [c.$1, c.$2],
            [d.$1, d.$2],
          ],
          color: color,
        ));
      }
      // top
      final t1 = project(x0, top, z0), t2 = project(x1, top, z0);
      final t3 = project(x1, top, z1), t4 = project(x0, top, z1);
      if (t1!= null && t2!= null && t3!= null && t4!= null) {
        faces.add((
          depth: t1.$3,
          pts: [
            [t1.$1, t1.$2],
            [t2.$1, t2.$2],
            [t3.$1, t3.$2],
            [t4.$1, t4.$2],
          ],
          color: color,
        ));
      }
    }

    // Furniture from the scene model (G.2b) — floor slab, fireplace,
    // bar nook, tables, barrels, beams, threshold, sills, mantel,
    // bar fittings, chandelier, tankards, benches.
    for (final e in _layout.boxes) {
      addBox(e.x, e.z, e.w, e.d, e.y0, e.h,
          '#${e.color.toRadixString(16).padLeft(6, '0')}');
    }

    // Walls as quads (back wall has door + windows cut by drawing frames).
    void wallQuad(
        double x1, double z1, double x2, double z2, double y0, double y1,
        String color) {
      final a = project(x1, y0, z1), b = project(x1, y1, z1);
      final c = project(x2, y1, z2), d = project(x2, y0, z2);
      if (a == null || b == null || c == null || d == null) return;
      faces.add((
        depth: a.$3,
        pts: [
          [a.$1, a.$2],
          [b.$1, b.$2],
          [c.$1, c.$2],
          [d.$1, d.$2],
        ],
        color: color,
      ));
    }

    void hQuad(double x1, double z1, double x2, double z2, double y,
        String color) {
      final a = project(x1, y, z1), b = project(x2, y, z1);
      final c = project(x2, y, z2), d = project(x1, y, z2);
      if (a == null || b == null || c == null || d == null) return;
      faces.add((
        depth: a.$3,
        pts: [
          [a.$1, a.$2],
          [b.$1, b.$2],
          [c.$1, c.$2],
          [d.$1, d.$2],
        ],
        color: color,
      ));
    }

    const wallC = '#d9c8a4';
    const beamC = '#6b4a2f';
    // back wall (z=-5) with a door gap drawn as dark inset
    wallQuad(-7.2, -5.2, -0.9, -5.2, 0, 3.0, wallC);
    wallQuad(0.9, -5.2, 7.2, -5.2, 0, 3.0, wallC);
    wallQuad(-0.9, -5.2, 0.9, -5.2, 2.1, 3.0, wallC); // above door
    wallQuad(-7.2, -5.2, -5.4, -5.2, 1.1, 2.3, '#3a2a1a'); // window L
    wallQuad(4.6, -5.2, 6.4, -5.2, 1.1, 2.3, '#3a2a1a'); // window R
    // side walls
    wallQuad(-7.2, -5.2, -7.2, 5.2, 0, 3.0, wallC);
    wallQuad(7.2, 5.2, 7.2, -5.2, 0, 3.0, wallC);
    // front wall behind spawn (mostly behind camera, still drawn)
    wallQuad(-7.2, 5.2, 7.2, 5.2, 0, 3.0, wallC);
    // ceiling (horizontal quad at y=3)
    hQuad(-7.2, -5.2, 7.2, 5.2, 3.0, beamC);
    // timber rails along wall tops + vertical posts for half-timbering
    wallQuad(-7.2, -5.15, 7.2, -5.15, 2.7, 3.0, beamC);
    wallQuad(-7.15, -5.2, -7.15, 5.2, 2.7, 3.0, beamC);
    wallQuad(7.15, -5.2, 7.15, 5.2, 2.7, 3.0, beamC);
    wallQuad(-7.15, -5.2, -7.15, -5.15, 0, 3.0, beamC);
    wallQuad(7.15, -5.2, 7.15, -5.15, 0, 3.0, beamC);
    wallQuad(-3.6, -5.15, -3.55, -5.15, 0, 2.7, beamC);
    wallQuad(3.55, -5.15, 3.6, -5.15, 0, 2.7, beamC);
    // woven rug on the flagstones
    hQuad(-2.2, -1.4, 2.2, 1.4, 0.03, '#8a3b3b');
    hQuad(-1.8, -1.0, 1.8, 1.0, 0.035, '#a85548');
    // hanging banners on the back wall
    wallQuad(-5.9, -5.1, -5.2, -5.1, 1.5, 2.6, '#7a2e3a');
    wallQuad(5.2, -5.1, 5.9, -5.1, 1.5, 2.6, '#2e4a7a');
    // warm window glow quads
    wallQuad(-5.4, -5.14, -4.6, -5.14, 1.15, 2.25, 'rgba(255,214,140,0.28)');
    wallQuad(4.7, -5.14, 5.7, -5.14, 1.15, 2.25, 'rgba(255,214,140,0.28)');

    // --- Detail pass -------------------------------------------------
    // Wainscot panelling + chair rail on all four walls.
    const wainC = '#b09a72';
    wallQuad(-7.15, -5.15, 7.15, -5.15, 0, 0.95, wainC);
    wallQuad(-7.15, 5.15, 7.15, 5.15, 0, 0.95, wainC);
    wallQuad(-7.15, -5.15, -7.15, 5.15, 0, 0.95, wainC);
    wallQuad(7.15, -5.15, 7.15, 5.15, 0, 0.95, wainC);
    wallQuad(-7.15, -5.12, 7.15, -5.12, 0.95, 1.12, beamC);
    wallQuad(-7.12, -5.15, -7.12, 5.15, 0.95, 1.12, beamC);
    wallQuad(7.12, -5.15, 7.12, 5.15, 0.95, 1.12, beamC);
    wallQuad(-7.12, 5.12, 7.12, 5.12, 0.95, 1.12, beamC);

    // Open door leaf (angled quad) + threshold step.
    wallQuad(-0.9, -5.0, -0.1, -4.1, 0, 2.1, '#6b4a2f');
    wallQuad(-0.9, -5.0, -0.1, -4.1, 1.9, 2.1, '#5a3d28');

    // Window frames — mullions, sill, and a slightly larger glow.
    for (final wcx in [-5.0, 5.5]) {
      wallQuad(wcx - 0.05, -5.16, wcx + 0.05, -5.16, 1.1, 2.3, beamC);
      wallQuad(wcx - 0.45, -5.16, wcx + 0.45, -5.16, 1.68, 1.76, beamC);
    }

    wallQuad(7.14, -4.7, 7.14, -1.9, 1.45, 1.52, '#5f3f24');
    // Stone floor grid lines.
    for (var gx = -6.0; gx <= 6.0; gx += 2.4) {
      hQuad(gx, -5.1, gx + 0.07, 5.1, 0.008, 'rgba(0,0,0,0.10)');
      hQuad(-7.1, gx, 7.1, gx + 0.07, 0.008, 'rgba(0,0,0,0.10)');
    }

    // Sort + paint.
    faces.sort((a, b) => b.depth.compareTo(a.depth));
    for (final f in faces) {
      if (f.depth < 0.15) continue;
      poly(f.pts, f.color);
    }

    _drawFire(ctx, w, h, t, project);
    _drawPatrons(ctx, w, h, t, project);
    _drawLighting(ctx, w, h, t, project);
    _drawPlayerMarker(ctx, w, h, project);
  }

  /// Candle flames — mantel pair + chandelier ring, same flicker
  /// treatment as the fireplace.
  void _drawFlames(
      web.CanvasRenderingContext2D ctx, double w, double h, double t,
      (double, double, double)? Function(
              double, double, double)
          project) {
    final spots = <(double, double, double)>[
      (-5.2, 1.42, -4.95), (-3.2, 1.42, -4.95), // mantel candles
      for (var i = 0; i < 4; i++)
        (math.cos(i * math.pi / 2) * 0.72,
            2.56, math.sin(i * math.pi / 2) * 0.72), // chandelier N/E/S/W
    ];
    for (var i = 0; i < spots.length; i++) {
      final s = spots[i];
      final p = project(s.$1, s.$2, s.$3);
      if (p == null) continue;
      final dx = s.$1 - _x, dz = s.$3 - _z;
      final depth = math.sqrt(dx * dx + dz * dz).clamp(0.5, 60);
      final r = (0.05 / depth) * (h / _fov);
      if (r < 0.8) continue;
      final flick = 0.6 + 0.4 * math.sin(t * 8 + i * 2.1);
      final dim = 1.0 - 0.45 * _strain;
      _ellipse(ctx, p.$1, p.$2, r * 0.6, r * 1.5,
          'rgba(255,190,80,${((0.55 + flick * 0.3) * dim).toStringAsFixed(2)})');
      _ellipse(ctx, p.$1, p.$2 + r * 0.5, r * 0.35, r * 0.7,
          'rgba(255,120,30,${((0.4 + flick * 0.2) * dim).toStringAsFixed(2)})');
    }
  }

  /// Interior lighting: warm radial glow from the fireplace (flickers),
  /// cool moonlight spill from the windows, and a soft vignette.
  void _drawLighting(
      web.CanvasRenderingContext2D ctx, double w, double h, double t,
      (double, double, double)? Function(
              double, double, double)
          project) {
    _drawFlames(ctx, w, h, t, project);
    final fireP = project(-4.2, 1.1, -4.7);
    if (fireP != null) {
      final rad = math.max(w, h) * 0.85;
      final flick =
          0.85 + 0.15 * math.sin(t * 11.0) * math.sin(t * 5.3);
      final dim = 1.0 - 0.4 * _strain;
      final g = ctx.createRadialGradient(
          fireP.$1, fireP.$2, 0, fireP.$1, fireP.$2, rad);
      g.addColorStop(0, 'rgba(255,150,60,${(0.20 * flick * dim).toStringAsFixed(3)})');
      g.addColorStop(
          0.45, 'rgba(255,120,40,${(0.08 * flick * dim).toStringAsFixed(3)})');
      g.addColorStop(1, 'rgba(255,120,40,0)');
      ctx.fillStyle = g;
      ctx.fillRect(0, 0, w, h);
    }
    // Cool window spill.
    final winP = project(0.2, 1.7, -5.0);
    if (winP != null) {
      final rad = math.max(w, h) * 0.7;
      final g = ctx.createRadialGradient(
          winP.$1, winP.$2, 0, winP.$1, winP.$2, rad);
      g.addColorStop(0, 'rgba(150,180,255,0.07)');
      g.addColorStop(1, 'rgba(150,180,255,0)');
      ctx.fillStyle = g;
      ctx.fillRect(0, 0, w, h);
    }
    // Vignette.
    final vg = ctx.createRadialGradient(w / 2, h / 2,
        math.min(w, h) * 0.35, w / 2, h / 2, math.max(w, h) * 0.75);
    vg.addColorStop(0, 'rgba(0,0,0,0)');
    vg.addColorStop(1,
        'rgba(0,0,0,${(0.38 + 0.25 * _strain).toStringAsFixed(3)})');
    ctx.fillStyle = vg;
    ctx.fillRect(0, 0, w, h);
  }

  void _poseLocals(double t) {
    final hour = _hourNow;
    for (final n in _locals) {
      if (!_onShift(n, hour)) {
        _poseLoop(n, t);
        continue;
      }
      // On shift: staff hold their posts, patrons take their seats.
      // Ease toward the post so shift changes read as walking over,
      // not teleporting.
      final (tx, tz) = switch (n.role) {
        'server' => _barSpot,
        'bard' => _hearthSpot,
        'patron' when n.seatIndex != null => tavernSeatSpots[n.seatIndex!],
        _ => n.loop.first,
      };
      final dx = tx - n.x, dz = tz - n.z;
      final dist = math.sqrt(dx * dx + dz * dz);
      if (dist > 0.03) {
        final step = math.min(dist, n.speed * 0.09);
        n.x += dx / dist * step;
        n.z += dz / dist * step;
        n.moving = true;
        n.bob = t * n.speed * 7;
      } else {
        n.moving = false;
      }
    }
  }

  /// Off-shift patrol: deterministic waypoint loop with dwell pauses.
  void _poseLoop(_TavernNpc n, double t) {
    final count = n.loop.length;
    var total = 0.0;
    for (var i = 0; i < count; i++) {
      total += n.waits[i];
      final a = n.loop[i], b = n.loop[(i + 1) % count];
      total += math.sqrt(math.pow(b.$1 - a.$1, 2) + math.pow(b.$2 - a.$2, 2)) /
          n.speed;
    }
    var tt = (t + n.phase) % total;
    var placed = false;
    for (var i = 0; i < count && !placed; i++) {
      if (tt < n.waits[i]) {
        n.x = n.loop[i].$1;
        n.z = n.loop[i].$2;
        n.moving = false;
        placed = true;
        break;
      }
      tt -= n.waits[i];
      final a = n.loop[i], b = n.loop[(i + 1) % count];
      final leg = math.sqrt(math.pow(b.$1 - a.$1, 2) + math.pow(b.$2 - a.$2, 2)) /
          n.speed;
      if (tt < leg) {
        final f = tt / leg;
        n.x = a.$1 + (b.$1 - a.$1) * f;
        n.z = a.$2 + (b.$2 - a.$2) * f;
        n.moving = true;
        n.bob = tt * n.speed * 7;
        placed = true;
        break;
      }
      tt -= leg;
    }
  }

  void _drawFire(
      web.CanvasRenderingContext2D ctx, double w, double h, double t,
      (double, double, double)? Function(
              double, double, double)
          project) {
    // Fireplace on the back wall — flickering billboard flames.
    final fx = -4.2, fz = -4.85;
    for (var i = 0; i < 6; i++) {
      final ph = (t * 1.4 + i * 0.37) % 1.0;
      final px = fx + math.sin(t * 3 + i * 1.7) * 0.12;
      final py = 0.35 + ph * 0.75;
      final p = project(px, py, fz);
      if (p == null) continue;
      final dx = px - _x, dz = fz - _z;
      final depth = math.sqrt(dx * dx + dz * dz).clamp(0.5, 60);
      final r = (0.16 / depth) * (h / _fov) * (1 - ph * 0.4);
      final flick = 0.5 + 0.5 * math.sin(t * 9 + i * 2.4);
      _ellipse(ctx, p.$1, p.$2, r * (0.7 + flick * 0.5), r * 1.4,
          'rgba(255,${140 + (flick * 80).round()},40,${(0.75 - ph * 0.5).toStringAsFixed(2)})');
    }
    // Glow wash on the wall.
    final glow = project(fx, 1.2, fz);
    if (glow!= null) {
      final dx = fx - _x, dz = fz - _z;
      final depth = math.sqrt(dx * dx + dz * dz).clamp(0.5, 60);
      final r = (1.4 / depth) * (h / _fov);
      _ellipse(ctx, glow.$1, glow.$2, r * 2.4, r * 3.2,
          'rgba(255,140,50,0.10)');
    }
  }

  /// Spots for [count] remote patrons — free table seats in order,
  /// overflow waiting at the standing spots.
  List<(double, double)> _patronSpots(int count) =>
      tavernPatronSpots(count, _claimedSeats);

  void _drawPatrons(
      web.CanvasRenderingContext2D ctx, double w, double h, double t,
      (double, double, double)? Function(
              double, double, double)
          project) {
    void drawPerson(double px, double pz, String name, String coat,
        {bool moving = false, String? seed, String? species, String? say}) {
      final p = project(px, 0.0, pz);
      if (p == null) return;
      final dx = px - _x, dz = pz - _z;
      final depth = math.sqrt(dx * dx + dz * dz).clamp(0.5, 60);
      final r = (0.32 / depth) * (h / _fov);
      if (r < 1.5) return;
      final s = seed ?? name;
      var bw = 0.9 + (_tHash('$s:w') % 30) / 100.0;
      var bh = 0.9 + (_tHash('$s:h') % 35) / 100.0;
      if (species == 'gnome') {
        bw *= 1.2;
        bh *= 0.85;
      }
      paintVillageFigure(ctx, p.$1, p.$2, r,
          coat: coat,
          seed: s,
          bw: bw,
          bh: bh,
          phase: t * (moving ? 3.4 : 0.9) + (_tHash(s) % 628) / 100.0,
          moving: moving,
          faceCamera: true,
          species: species);
      if (name.isNotEmpty) _text(ctx, name, p.$1, p.$2 - r * 4.7);
      if (say != null && say.isNotEmpty) {
        _drawSay(ctx, p.$1, p.$2 - r * 5.5, say);
      }
    }

    // Species: the tavern's own theme for locals; each remote patron's
    // posted home-village theme (fallback: the tavern's).
    final tavernTheme = _tavern?['theme']?.toString() ?? 'meadow';
    final tavernSpecies = tavernTheme == 'fairy' ? 'fairy' : 'gnome';
    for (var i = 0; i < _locals.length; i++) {
      final n = _locals[i];
      drawPerson(n.x, n.z, n.name, _localCoats[i % _localCoats.length],
          moving: n.moving, seed: 'local$i', species: tavernSpecies);
    }
    final patronSpots = _patronSpots(_patrons.length);
    for (var i = 0; i < _patrons.length; i++) {
      final p = _patrons[i];
      final seat = patronSpots[i];
      // Gentle idle sway while seated.
      final sway = math.sin(t * 0.8 + i * 1.3) * 0.08;
      final appearance =
          (p['appearance'] as Map?)?.cast<String, dynamic>();
      final coat = appearance?['coat']?.toString().isNotEmpty == true
          ? appearance!['coat'].toString()
          : _patronCoats[i % _patronCoats.length];
      final origin = p['origin']?.toString();
      final name = (p['name'] ?? 'Patron').toString() +
          (origin != null ? ' · $origin' : '');
      final pTheme = p['theme']?.toString() ?? tavernTheme;
      // Speech bubble — 'say' rides world presence; fresh for ~12s.
      final say = p['say']?.toString() ?? '';
      final sayTs = (p['say_ts'] as num?)?.toDouble() ?? 0;
      final sayAge =
          DateTime.now().millisecondsSinceEpoch / 1000.0 - sayTs;
      drawPerson(seat.$1 + sway, seat.$2, name, coat,
          seed: p['key']?.toString() ?? name,
          species: pTheme == 'fairy' ? 'fairy' : 'gnome',
          say: say.isNotEmpty && sayAge >= -2 && sayAge < 13 ? say : null);
    }
  }

  static int _tHash(String key) {
    var hash = 0;
    for (final c in key.codeUnits) {
      hash = (hash * 31 + c) & 0x7fffffff;
    }
    return hash;
  }

  static const _localCoats = ['#8a5a3b', '#5a7a4a', '#7a4a6a'];
  static const _patronCoats =
      ['#b55a4a', '#4a6ab5', '#5ab55a', '#b5a54a', '#8a5ab5', '#4ab5b5'];

  void _drawPlayerMarker(
      web.CanvasRenderingContext2D ctx, double w, double h,
      (double, double, double)? Function(
              double, double, double)
          project) {
    // Subtle "you are here" glow at the door.
    final p = project(0, 0.05, 4.6);
    if (p == null) return;
    _ellipse(ctx, p.$1, p.$2, 14, 5, 'rgba(255,220,150,0.12)');
  }

  void _ellipse(web.CanvasRenderingContext2D ctx, double cx, double cy,
      double rx, double ry, String color) {
    ctx.beginPath();
    ctx.ellipse(cx, cy, rx, ry, 0, 0, math.pi * 2);
    ctx.fillStyle = color.toJS;
    ctx.fill();
  }

  void _text(web.CanvasRenderingContext2D ctx, String text, double x,
      double y) {
    ctx.font = '11px sans-serif';
    ctx.fillStyle = 'rgba(255,240,200,0.9)'.toJS;
    ctx.textAlign = 'center';
    ctx.fillText(text, x, y);
  }

  /// Single-line speech bubble above a patron — truncated to fit,
  /// centered on [cx].
  void _drawSay(web.CanvasRenderingContext2D ctx, double cx, double cy,
      String say) {
    ctx.font = '11px sans-serif';
    var text = say;
    while (text.length > 4 &&
        ctx.measureText('$text…').width > 170) {
      text = text.substring(0, text.length - 1);
    }
    if (text.length < say.length) text = '$text…';
    final w = ctx.measureText(text).width + 14;
    final h = 18.0;
    final x = cx - w / 2;
    final y = cy - h;
    ctx.fillStyle = 'rgba(12,14,18,0.88)'.toJS;
    ctx.beginPath();
    ctx.roundRect(x, y, w, h, 7.toJS);
    ctx.fill();
    ctx.strokeStyle = 'rgba(255,255,255,0.22)'.toJS;
    ctx.lineWidth = 1;
    ctx.stroke();
    ctx.fillStyle = '#f2ead8'.toJS;
    ctx.textAlign = 'center';
    ctx.fillText(text, cx, y + 13);
  }
}

class _TavernNpc {
  _TavernNpc(this.name, this.role, this.speed, this.loop,
      {this.seatIndex, this.shifts = const [(0.0, 24.0)]})
      : waits = List.generate(
            loop.length,
            (i) => 2.0 + ((name.hashCode + i * 31).abs() % 30) / 10.0),
        phase = (name.hashCode.abs() % 97) * 0.37;
  final String name;

  /// 'patron' sits at [seatIndex] on shift, 'server'/'bard' hold posts.
  final String role;
  final double speed;
  final List<(double, double)> loop;
  final int? seatIndex;

  /// On-shift windows as (startHour, endHour); end > 24 wraps midnight.
  final List<(double, double)> shifts;
  final List<double> waits;
  final double phase;
  double x = 0, z = 0, bob = 0;
  bool moving = false;
}
