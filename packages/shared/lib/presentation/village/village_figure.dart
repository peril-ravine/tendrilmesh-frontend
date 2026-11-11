library trellis_shared.presentation.village.figure;

import 'dart:js_interop';
import 'dart:math' as math;

import 'package:web/web.dart';

/// Shared billboarded villager renderer — detailed humanoid figure with
/// walk cycle, idle motion, clothing, face, and hats. Used by the
/// first-person village renderer (avatars + NPCs) and the tavern
/// interior (patrons), so people look identical in both places.
///
/// Realism pass: limbs are tapered filled shapes with joint shading,
/// the torso carries a vertical light gradient plus a side sheen, the
/// head is a softly lit sphere with ears, brows, eyes (sclera/iris/
/// highlight), nose and mouth — and boots get soles. Species traits
/// and hats are unchanged.
void paintVillageFigure(
  CanvasRenderingContext2D ctx,
  double sx,
  double sy,
  double r, {
  required String coat,
  required String seed,
  required double bw,
  required double bh,
  required double phase,
  required bool moving,
  required bool faceCamera,
  String? skin,
  String? hair,
  String? hat,
  String? accent,

  /// Village species: 'fairy' gets wings, pointy ears and a glow;
  /// 'gnome' gets a beard and a red pointy hat. Null = plain human.
  String? species,
}) {
  final pants = _pick(_pantsColors, '$seed:pants');
  final skinTone =
      skin != null && skin.isNotEmpty ? skin : _pick(_skinTones, seed);
  final hairColor =
      hair != null && hair.isNotEmpty ? hair : _pick(_hairColors, seed);
  final swing = moving ? 1.0 : 0.0;
  final breathe = math.sin(phase * 0.5) * r * 0.015;
  final detail = r > 9;

  // Ground shadow — soft contact blob under the feet.
  _ellipse(ctx, sx, sy + r * 0.35, r * 1.0, r * 0.32, 'rgba(0,0,0,0.28)');

  // Secondary motion: body bob while walking, weight-shift sway idle.
  final bob = moving
      ? math.sin(phase * 2) * r * 0.045
      : math.sin(phase * 0.5) * r * 0.012;
  final sway = moving
      ? math.sin(phase) * r * 0.03
      : math.sin(phase * 0.4) * r * 0.05;

  final hipY = sy - r * 0.15 + bob * 0.4;
  final shoulderY = sy - r * 1.5 * bh + bob;
  final headY = shoulderY - r * 0.52 - breathe + bob * 0.6;
  final headR = r * 0.55;

  // Fairy wings — translucent ellipses behind the body, flapping.
  if (species == 'fairy') {
    final flap = 0.75 + 0.25 * math.sin(phase * 2.2);
    for (final side in [-1, 1]) {
      ctx.save();
      ctx.translate(sx + side * r * 0.5, shoulderY + r * 0.3);
      ctx.rotate(side * -0.5 - flap * 0.15 * side);
      _ellipse(ctx, side * r * 0.55, 0, r * 0.75, r * 0.32,
          'rgba(190,230,255,0.4)');
      _ellipse(ctx, side * r * 0.95, r * 0.1, r * 0.4, r * 0.18,
          'rgba(230,245,255,0.35)');
      ctx.restore();
    }
    // Soft ground glow.
    _ellipse(ctx, sx, sy + r * 0.3, r * 1.15, r * 0.42,
        'rgba(255,220,140,0.16)');
  }
  if (species == 'elf') {
    // Faint crystal glow — High Elves give off a soft inner light.
    _ellipse(ctx, sx, sy + r * 0.3, r * 1.05, r * 0.4,
        'rgba(200,180,255,0.12)');
  }

  // Legs — tapered two-segment limbs (thigh → shin) with a knee joint
  // and a heeled boot. Far leg shades darker for depth.
  for (var side = -1; side <= 1; side += 2) {
    final shadeF = side < 0 ? -0.3 : -0.12;
    final legCol = _hexShade(pants, shadeF);
    final sw = phase + (side < 0 ? math.pi : 0);
    final fx =
        sx + side * r * 0.24 * bw + math.sin(sw) * r * 0.26 * swing;
    final fy = sy + r * 1.02 -
        math.max(0.0, math.sin(sw)) * r * 0.18 * swing;
    final hx0 = sx + side * r * 0.2 * bw;
    final kneeX = (hx0 + fx) / 2 + side * r * 0.06;
    final kneeY = (hipY + fy) / 2 - r * 0.08;
    _limb(ctx, hx0, hipY, kneeX, kneeY, legCol,
        w0: r * 0.19, w1: r * 0.14);
    _limb(ctx, kneeX, kneeY, fx, fy - r * 0.05, legCol,
        w0: r * 0.14, w1: r * 0.11);
    _joint(ctx, kneeX, kneeY, r * 0.13, _hexShade(pants, shadeF - 0.15));
    // Boot — foot box with a darker sole.
    _ellipse(ctx, fx + r * 0.05, fy + r * 0.02, r * 0.2, r * 0.11,
        _hexShade('#2c2419', shadeF * 0.4));
    ctx.fillStyle = _hexShade('#2c2419', shadeF * 0.4).toJS;
    ctx.fillRect(fx - r * 0.14, fy + r * 0.06, r * 0.4, r * 0.05);
  }

  // Torso — tapered coat with a vertical light gradient (lit
  // shoulders → shaded hem), side sheen, and hem tails.
  final tx = sx + sway * 0.5;
  ctx.beginPath();
  ctx.moveTo(tx - r * 0.58 * bw, shoulderY);
  ctx.lineTo(tx + r * 0.58 * bw, shoulderY);
  ctx.lineTo(tx + r * 0.44 * bw, hipY + r * 0.15);
  ctx.lineTo(tx - r * 0.44 * bw, hipY + r * 0.15);
  ctx.closePath();
  ctx.fillStyle = coat.toJS;
  ctx.fill();
  // Vertical gradient — sun from above lights the shoulders.
  final vgrad = ctx.createLinearGradient(0, shoulderY - r * 0.2, 0,
      hipY + r * 0.3);
  vgrad.addColorStop(0, 'rgba(255,255,255,0.14)');
  vgrad.addColorStop(0.5, 'rgba(255,255,255,0)');
  vgrad.addColorStop(1, 'rgba(0,0,0,0.20)');
  ctx.fillStyle = vgrad;
  ctx.fill();
  // Side sheen — warm on the left, cool shade on the right.
  final shade = ctx.createLinearGradient(
      tx - r * bw, 0, tx + r * bw, 0);
  shade.addColorStop(0, 'rgba(255,244,220,0.12)');
  shade.addColorStop(0.55, 'rgba(0,0,0,0)');
  shade.addColorStop(1, 'rgba(10,14,24,0.26)');
  ctx.fillStyle = shade;
  ctx.fill();
  // Coat tails peeking below the belt.
  ctx.fillStyle = _hexShade(coat, -0.12).toJS;
  ctx.beginPath();
  ctx.moveTo(tx - r * 0.4 * bw, hipY + r * 0.1);
  ctx.lineTo(tx - r * 0.1 * bw, hipY + r * 0.1);
  ctx.lineTo(tx - r * 0.16 * bw, hipY + r * 0.42);
  ctx.lineTo(tx - r * 0.44 * bw, hipY + r * 0.4);
  ctx.closePath();
  ctx.fill();
  ctx.beginPath();
  ctx.moveTo(tx + r * 0.1 * bw, hipY + r * 0.1);
  ctx.lineTo(tx + r * 0.4 * bw, hipY + r * 0.1);
  ctx.lineTo(tx + r * 0.44 * bw, hipY + r * 0.4);
  ctx.lineTo(tx + r * 0.16 * bw, hipY + r * 0.42);
  ctx.closePath();
  ctx.fill();

  // Belt + buckle + buttons.
  ctx.fillStyle = '#3a2c1c'.toJS;
  ctx.fillRect(tx - r * 0.46 * bw, hipY + r * 0.02, r * 0.92 * bw,
      r * 0.13);
  if (accent != null && accent.isNotEmpty) {
    ctx.fillStyle = accent.toJS;
    ctx.fillRect(tx - r * 0.05, hipY + r * 0.04, r * 0.1, r * 0.09);
  }
  ctx.fillStyle = _hexShade(coat, -0.35).toJS;
  for (var i = 0; i < 3; i++) {
    ctx.beginPath();
    ctx.arc(tx, shoulderY + r * (0.35 + i * 0.32), r * 0.045, 0,
        math.pi * 2);
    ctx.fill();
  }
  // Collar V.
  ctx.strokeStyle = _hexShade(coat, -0.3).toJS;
  ctx.lineWidth = r * 0.07;
  ctx.beginPath();
  ctx.moveTo(tx - r * 0.16, shoulderY + r * 0.05);
  ctx.lineTo(tx, shoulderY + r * 0.3);
  ctx.lineTo(tx + r * 0.16, shoulderY + r * 0.05);
  ctx.stroke();

  // Arms — tapered two-segment limbs (upper arm + forearm) ending in
  // a hand. Far arm shades darker for depth.
  for (var side = -1; side <= 1; side += 2) {
    final shadeF = side < 0 ? -0.32 : -0.15;
    final armCol = _hexShade(coat, shadeF);
    final armPhase = phase + (side < 0 ? math.pi : 0);
    final swingAmt = math.sin(armPhase) * swing;
    // Shoulder → elbow (fixed outward bow).
    final shX = tx + side * r * 0.56 * bw;
    final shY = shoulderY + r * 0.18;
    final elX = tx + side * r * 0.72 * bw;
    final elY = shoulderY + r * 0.62;
    _limb(ctx, shX, shY, elX, elY, armCol, w0: r * 0.15, w1: r * 0.12);
    // Elbow → hand: swings forward/back with the stride.
    final hx = elX + side * r * 0.1 + swingAmt * r * 0.18;
    final hy = elY + r * 0.38 + swingAmt.abs() * r * 0.12;
    _limb(ctx, elX, elY, hx, hy, _hexShade(coat, shadeF - 0.06),
        w0: r * 0.12, w1: r * 0.09);
    _joint(ctx, elX, elY, r * 0.11, _hexShade(coat, shadeF - 0.2));
    // Cuffed sleeve end + hand.
    _ellipse(ctx, hx - side * r * 0.02, hy - r * 0.1, r * 0.11, r * 0.08,
        _hexShade(coat, shadeF - 0.1));
    _ellipse(ctx, hx, hy, r * 0.14, r * 0.13, skinTone);
  }

  // Neck scarf in the accent colour (falls back to a darker coat).
  final scarf = accent != null && accent.isNotEmpty
      ? accent
      : _hexShade(coat, -0.25);
  ctx.fillStyle = scarf.toJS;
  ctx.fillRect(tx - r * 0.2, headY + headR * 0.7, r * 0.4, r * 0.15);

  // Neck — a short column under the jaw so the head sits on shoulders.
  ctx.fillStyle = _hexShade(skinTone, -0.12).toJS;
  ctx.fillRect(tx - r * 0.14, headY + headR * 0.55, r * 0.28,
      headR * 0.55);

  // Head — softly lit sphere: hair cap behind, face in front.
  final hx0 = sx + sway;
  if (faceCamera) {
    // Ears peek from under the hair on both sides.
    for (final side in [-1, 1]) {
      _ellipse(ctx, hx0 + side * headR * 0.92, headY + r * 0.08,
          headR * 0.22, headR * 0.3, _hexShade(skinTone, -0.05));
    }
    // Face — radial gradient lit from the upper left.
    final faceGrad = ctx.createRadialGradient(
        hx0 - headR * 0.35, headY - headR * 0.4, headR * 0.15,
        hx0, headY + r * 0.1, headR * 1.15);
    faceGrad.addColorStop(0, _hexShade(skinTone, 0.14));
    faceGrad.addColorStop(0.65, skinTone);
    faceGrad.addColorStop(1, _hexShade(skinTone, -0.16));
    ctx.beginPath();
    ctx.ellipse(hx0, headY + r * 0.1, headR * 0.84, headR * 0.9, 0, 0,
        math.pi * 2);
    ctx.fillStyle = faceGrad;
    ctx.fill();
    // Hair cap — covers the crown and back of the skull, with a
    // hairline fringe across the forehead.
    _circle(ctx, hx0, headY - r * 0.08, headR * 1.04, hairColor);
    ctx.save();
    ctx.beginPath();
    ctx.ellipse(hx0, headY + r * 0.1, headR * 0.84, headR * 0.9, 0, 0,
        math.pi * 2);
    ctx.clip();
    // Fringe — scalloped hairline.
    ctx.fillStyle = hairColor.toJS;
    ctx.beginPath();
    ctx.moveTo(hx0 - headR * 0.9, headY - headR * 0.5);
    for (var i = 0; i <= 6; i++) {
      final fx = hx0 - headR * 0.9 + i * headR * 0.3;
      final fy = headY - headR * (0.5 - (i.isEven ? 0.16 : 0.02));
      ctx.lineTo(fx, fy);
    }
    ctx.lineTo(hx0 + headR * 0.9, headY - headR * 0.9);
    ctx.lineTo(hx0 - headR * 0.9, headY - headR * 0.9);
    ctx.closePath();
    ctx.fill();
    // Side hair falling past the ears.
    for (final side in [-1, 1]) {
      _ellipse(ctx, hx0 + side * headR * 0.88, headY + headR * 0.35,
          headR * 0.22, headR * 0.55, hairColor);
    }
    ctx.restore();
    // Brows.
    ctx.strokeStyle = _hexShade(hairColor, -0.25).toJS;
    ctx.lineWidth = r * 0.045;
    ctx.lineCap = 'round';
    ctx.beginPath();
    ctx.moveTo(hx0 - r * 0.3, headY - r * 0.14);
    ctx.quadraticCurveTo(hx0 - r * 0.2, headY - r * 0.19,
        hx0 - r * 0.1, headY - r * 0.13);
    ctx.moveTo(hx0 + r * 0.1, headY - r * 0.13);
    ctx.quadraticCurveTo(hx0 + r * 0.2, headY - r * 0.19,
        hx0 + r * 0.3, headY - r * 0.14);
    ctx.stroke();
    ctx.lineCap = 'butt';
    // Eyes — sclera, iris, pupil, catchlight. High Elves draw
    // blissful closed eyes — they are, famously, very stoned.
    if (species == 'elf') {
      ctx.strokeStyle = '#2a1c10'.toJS;
      ctx.lineWidth = r * 0.05;
      ctx.lineCap = 'round';
      for (final side in [-1, 1]) {
        ctx.beginPath();
        ctx.arc(hx0 + side * r * 0.2, headY + r * 0.08, r * 0.09,
            0.15 * math.pi, 0.85 * math.pi);
        ctx.stroke();
      }
      ctx.lineCap = 'butt';
    } else {
      for (final side in [-1, 1]) {
        final ex = hx0 + side * r * 0.2;
        final ey = headY + r * 0.02;
        _ellipse(ctx, ex, ey, r * 0.085, r * 0.075, '#f5ede0');
        _circle(ctx, ex, ey + r * 0.005, r * 0.05,
            _pick(_eyeColors, '$seed:eye$side'));
        _circle(ctx, ex, ey + r * 0.005, r * 0.026, '#1c1410');
        if (detail) {
          _circle(ctx, ex - r * 0.015, ey - r * 0.02, r * 0.014,
              '#ffffff');
        }
      }
    }
    if (detail) {
      // Nose — shaded bridge + tip shadow.
      ctx.fillStyle = _hexShade(skinTone, -0.1).toJS;
      ctx.beginPath();
      ctx.ellipse(hx0, headY + r * 0.2, r * 0.05, r * 0.075, 0, 0,
          math.pi * 2);
      ctx.fill();
      ctx.fillStyle = _hexShade(skinTone, -0.22).toJS;
      ctx.beginPath();
      ctx.arc(hx0, headY + r * 0.27, r * 0.045, 0, math.pi * 2);
      ctx.fill();
      // Mouth — soft smile with a lower-lip shadow.
      ctx.strokeStyle = '#7a4038'.toJS;
      ctx.lineWidth = r * 0.04;
      ctx.beginPath();
      ctx.arc(hx0, headY + r * 0.3, r * 0.14, 0.15 * math.pi,
          0.85 * math.pi);
      ctx.stroke();
      // Cheek warmth.
      for (final side in [-1, 1]) {
        _ellipse(ctx, hx0 + side * r * 0.34, headY + r * 0.22,
            r * 0.14, r * 0.08, 'rgba(220,120,110,0.18)');
      }
    }
  } else {
    // Facing away — full hair, no face.
    _circle(ctx, hx0, headY, headR * 1.04, hairColor);
    // Nape shadow where the hair meets the neck.
    _ellipse(ctx, hx0, headY + headR * 0.75, headR * 0.6, headR * 0.3,
        _hexShade(hairColor, -0.3));
  }

  // Species traits.
  if (species == 'fairy' && faceCamera) {
    // Pointy ears.
    for (final side in [-1, 1]) {
      ctx.beginPath();
      ctx.moveTo(hx0 + side * headR * 0.7, headY - r * 0.02);
      ctx.lineTo(hx0 + side * headR * 1.4, headY - r * 0.3);
      ctx.lineTo(hx0 + side * headR * 0.85, headY + r * 0.14);
      ctx.closePath();
      ctx.fillStyle = skinTone.toJS;
      ctx.fill();
    }
    // Antennae with glowing tips.
    for (final side in [-1, 1]) {
      ctx.strokeStyle = hairColor.toJS;
      ctx.lineWidth = r * 0.035;
      ctx.beginPath();
      ctx.moveTo(hx0 + side * r * 0.15, headY - headR * 1.0);
      ctx.quadraticCurveTo(hx0 + side * r * 0.35, headY - headR * 1.5,
          hx0 + side * r * 0.5, headY - headR * 1.55);
      ctx.stroke();
      _circle(ctx, hx0 + side * r * 0.5, headY - headR * 1.58, r * 0.09,
          '#ffe9a8');
    }
  }
  if (species == 'elf' && faceCamera) {
    // Long elegant ears — the High Elf silhouette.
    for (final side in [-1, 1]) {
      ctx.beginPath();
      ctx.moveTo(hx0 + side * headR * 0.75, headY - r * 0.02);
      ctx.lineTo(hx0 + side * headR * 1.75, headY - r * 0.3);
      ctx.lineTo(hx0 + side * headR * 0.95, headY + r * 0.2);
      ctx.closePath();
      ctx.fillStyle = _hexShade(skinTone, -0.05).toJS;
      ctx.fill();
    }
  }
  if (species == 'gnome') {
    if (faceCamera) {
      // Big white beard covering the chin.
      _ellipse(ctx, hx0, headY + headR * 1.15, headR * 0.85,
          headR * 1.05, '#efe9dc');
      _ellipse(ctx, hx0, headY + headR * 0.75, headR * 0.55,
          headR * 0.4, '#efe9dc');
      // Nose pokes through.
      ctx.fillStyle = _hexShade(skinTone, -0.12).toJS;
      ctx.beginPath();
      ctx.arc(hx0, headY + headR * 0.55, headR * 0.22, 0, math.pi * 2);
      ctx.fill();
    }
  }

  // Hats.
  switch (species == 'gnome' ? 'gnome' : hat) {
    case 'cap':
      _ellipse(ctx, sx, headY - r * 0.3, r * 0.6, r * 0.18,
          _hexShade(coat, -0.3));
      ctx.beginPath();
      ctx.arc(sx, headY - r * 0.18, r * 0.5, math.pi, math.pi * 2);
      ctx.closePath();
      ctx.fillStyle = _hexShade(coat, -0.3).toJS;
      ctx.fill();
      // Cap button + brim shade.
      _circle(ctx, sx, headY - r * 0.52, r * 0.07, _hexShade(coat, -0.45));
      _ellipse(ctx, sx + r * 0.28, headY - r * 0.26, r * 0.3, r * 0.07,
          _hexShade(coat, -0.45));
    case 'hood':
      ctx.beginPath();
      ctx.arc(sx, headY - r * 0.05, headR * 1.15, math.pi * 0.95,
          math.pi * 2.05);
      ctx.closePath();
      ctx.fillStyle = _hexShade(coat, -0.2).toJS;
      ctx.fill();
      // Hood opening shadow around the face.
      ctx.beginPath();
      ctx.ellipse(hx0, headY + r * 0.05, headR * 0.95, headR * 0.95, 0,
          math.pi * 0.6, math.pi * 1.4);
      ctx.strokeStyle = _hexShade(coat, -0.45).toJS;
      ctx.lineWidth = r * 0.1;
      ctx.stroke();
    case 'straw':
      _ellipse(ctx, sx, headY - r * 0.34, r * 0.85, r * 0.26, '#d8c58a');
      ctx.beginPath();
      ctx.arc(sx, headY - r * 0.34, r * 0.42, math.pi, math.pi * 2);
      ctx.closePath();
      ctx.fillStyle = '#c8b078'.toJS;
      ctx.fill();
      // Straw texture ribs + band.
      ctx.strokeStyle = 'rgba(120,95,50,0.4)'.toJS;
      ctx.lineWidth = r * 0.03;
      for (var i = -2; i <= 2; i++) {
        ctx.beginPath();
        ctx.moveTo(sx + i * r * 0.28, headY - r * 0.52);
        ctx.lineTo(sx + i * r * 0.24, headY - r * 0.16);
        ctx.stroke();
      }
      ctx.strokeStyle = '#8a6a3a'.toJS;
      ctx.lineWidth = r * 0.07;
      ctx.beginPath();
      ctx.moveTo(sx - r * 0.4, headY - r * 0.38);
      ctx.lineTo(sx + r * 0.4, headY - r * 0.38);
      ctx.stroke();
    case 'gnome':
      // Red pointy hat + brim + pompom.
      _ellipse(ctx, sx, headY - r * 0.3, r * 0.68, r * 0.17, '#a93226');
      ctx.beginPath();
      ctx.moveTo(sx - r * 0.52, headY - r * 0.32);
      ctx.lineTo(sx + r * 0.06, headY - r * 1.2);
      ctx.lineTo(sx + r * 0.52, headY - r * 0.32);
      ctx.closePath();
      ctx.fillStyle = '#c0392b'.toJS;
      ctx.fill();
      _circle(ctx, sx + r * 0.06, headY - r * 1.22, r * 0.13, '#f5f0e6');
  }
}

const _skinTones = [
  '#f2c9a0', '#e0ac82', '#c98a5b', '#a06a42', '#7c4f2e'
];
const _hairColors = [
  '#3a2a1a', '#6b4a2f', '#8a6a3a', '#b5b0a5', '#4a3b5c', '#c96f4a'
];
const _pantsColors = [
  '#4a3b2a', '#3a3f4a', '#5a4a3a', '#44503f'
];
const _eyeColors = ['#3a5a3a', '#4a3a2a', '#5a6a7a', '#6a4a3a'];

int _hash(String key) {
  var hash = 0;
  for (final c in key.codeUnits) {
    hash = (hash * 31 + c) & 0x7fffffff;
  }
  return hash;
}

String _pick(List<String> list, String seed) =>
    list[_hash(seed) % list.length];

/// Lighten (f>0) or darken (f<0) a #rrggbb colour.
String _hexShade(String hex, double f) {
  var v = hex.replaceFirst('#', '');
  if (v.length == 3) {
    v = v.split('').map((c) => '$c$c').join();
  }
  if (v.length != 6) return hex;
  int ch(int i) => int.parse(v.substring(i, i + 2), radix: 16);
  String hx(num x) =>
      x.round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  return '#${hx(ch(0) + 255 * f)}${hx(ch(2) + 255 * f)}${hx(ch(4) + 255 * f)}';
}

/// Tapered limb: a filled quad strip from (x0,y0)→(x1,y1) whose width
/// eases [w0]→[w1], plus a soft joint circle at the far end.
void _limb(CanvasRenderingContext2D ctx, double x0, double y0, double x1,
    double y1, String color,
    {required double w0, required double w1}) {
  final dx = x1 - x0, dy = y1 - y0;
  final len = math.sqrt(dx * dx + dy * dy);
  if (len < 0.001) return;
  final px = -dy / len, py = dx / len;
  ctx.beginPath();
  ctx.moveTo(x0 + px * w0, y0 + py * w0);
  ctx.lineTo(x1 + px * w1, y1 + py * w1);
  ctx.lineTo(x1 - px * w1, y1 - py * w1);
  ctx.lineTo(x0 - px * w0, y0 - py * w0);
  ctx.closePath();
  ctx.fillStyle = color.toJS;
  ctx.fill();
}

/// Soft round joint (elbow/knee) that smooths limb junctions.
void _joint(CanvasRenderingContext2D ctx, double x, double y, double r,
    String color) {
  _ellipse(ctx, x, y, r, r, color);
}

void _ellipse(CanvasRenderingContext2D ctx, double x, double y, double rx,
    double ry, String color) {
  ctx.beginPath();
  ctx.ellipse(x, y, rx, ry, 0, 0, math.pi * 2);
  ctx.fillStyle = color.toJS;
  ctx.fill();
}

void _circle(
    CanvasRenderingContext2D ctx, double x, double y, double r, String color) {
  ctx.beginPath();
  ctx.arc(x, y, r, 0, math.pi * 2);
  ctx.fillStyle = color.toJS;
  ctx.fill();
  ctx.strokeStyle = 'rgba(0,0,0,0.5)'.toJS;
  ctx.lineWidth = 1.5;
  ctx.stroke();
}
