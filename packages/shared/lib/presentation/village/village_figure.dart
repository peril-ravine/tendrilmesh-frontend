library trellis_shared.presentation.village.figure;

import 'dart:js_interop';
import 'dart:math' as math;

import 'package:web/web.dart';

/// Shared billboarded villager renderer — detailed humanoid figure with
/// walk cycle, idle motion, clothing, face, and hats. Used by the
/// first-person village renderer (avatars + NPCs) and the tavern
/// interior (patrons), so people look identical in both places.
///
/// Realism pass: [sy] is the GROUND CONTACT point — boot soles land on
/// it and the walk cycle lifts planted feet clear of the surface. The
/// figure uses near-human proportions (head ≈ 1/7 of height, legs ≈
/// 40%), tapered limbs with joint shading, a lit torso gradient, and a
/// softly shaded face. No cartoon outlines — shading does the work.
/// Species traits and hats are unchanged.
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

  /// Work-task animation while stationary at a job site:
  /// 'chop', 'carry', 'build', 'haul', 'tend' or 'serve'. Overrides
  /// the idle arm pose and can draw a simple tool/prop.
  /// [taskPhase] drives the cycle (seconds; defaults to [phase]).
  String? task,
  double? taskPhase,

  /// Work apron/bib colour drawn on the torso — labourers wear one.
  String? apron,
}) {
  final pants = _pick(_pantsColors, '$seed:pants');
  final skinTone =
      skin != null && skin.isNotEmpty ? skin : _pick(_skinTones, seed);
  final hairColor =
      hair != null && hair.isNotEmpty ? hair : _pick(_hairColors, seed);
  final swing = moving ? 1.0 : 0.0;
  final breathe = math.sin(phase * 0.5) * r * 0.012;
  final detail = r > 9;

  // Vertical layout — sy is where the soles touch the ground.
  //   sole ─ ankle ─ knee ─ hip ─ shoulder ─ neck ─ head
  final soleY = sy;
  final ankleY = soleY - r * 0.1;
  final hipY = soleY - r * 1.55;
  final shoulderY = hipY - r * 1.32 * bh;
  final headR = r * 0.46;
  final headY = shoulderY - r * 0.1 - headR * 0.95 + breathe;

  // Ground shadow — soft contact blob under the feet.
  _ellipse(ctx, sx, soleY + r * 0.06, r * 0.95, r * 0.2, 'rgba(0,0,0,0.30)');

  // Secondary motion: body bob while walking, weight-shift sway idle.
  final bob = moving
      ? math.sin(phase * 2) * r * 0.04
      : math.sin(phase * 0.5) * r * 0.01;
  final sway = moving
      ? math.sin(phase) * r * 0.025
      : math.sin(phase * 0.4) * r * 0.045;
  final hipYb = hipY + bob * 0.4;
  final shoulderYb = shoulderY + bob;
  final headYb = headY + bob * 0.6;

  // Fairy wings — translucent ellipses behind the body, flapping.
  if (species == 'fairy') {
    final flap = 0.75 + 0.25 * math.sin(phase * 2.2);
    for (final side in [-1, 1]) {
      ctx.save();
      ctx.translate(sx + side * r * 0.5, shoulderYb + r * 0.3);
      ctx.rotate(side * -0.5 - flap * 0.15 * side);
      _ellipse(ctx, side * r * 0.55, 0, r * 0.75, r * 0.32,
          'rgba(190,230,255,0.4)');
      _ellipse(ctx, side * r * 0.95, r * 0.1, r * 0.4, r * 0.18,
          'rgba(230,245,255,0.35)');
      ctx.restore();
    }
    // Soft ground glow.
    _ellipse(ctx, sx, soleY - r * 0.05, r * 1.15, r * 0.3,
        'rgba(255,220,140,0.16)');
  }
  if (species == 'elf') {
    // Faint crystal glow — High Elves give off a soft inner light.
    _ellipse(ctx, sx, soleY - r * 0.05, r * 1.05, r * 0.35,
        'rgba(200,180,255,0.12)');
  }

  // Legs — tapered two-segment limbs (thigh → shin) with a knee joint
  // and a heeled boot. The planted foot's sole lands on [soleY]; the
  // swinging foot lifts clear of the ground through the stride.
  for (var side = -1; side <= 1; side += 2) {
    final shadeF = side < 0 ? -0.3 : -0.12;
    final legCol = _hexShade(pants, shadeF);
    final sw = phase + (side < 0 ? math.pi : 0);
    final lift = math.max(0.0, math.sin(sw)) * r * 0.22 * swing;
    final fx =
        sx + side * r * 0.22 * bw + math.sin(sw) * r * 0.3 * swing;
    final fy = ankleY - lift;
    final hx0 = sx + side * r * 0.18 * bw;
    final kneeX = (hx0 + fx) / 2 + side * r * 0.05;
    final kneeY = (hipYb + fy) / 2 - r * 0.06;
    _limb(ctx, hx0, hipYb, kneeX, kneeY, legCol,
        w0: r * 0.17, w1: r * 0.125);
    _limb(ctx, kneeX, kneeY, fx, fy - r * 0.04, legCol,
        w0: r * 0.125, w1: r * 0.1);
    _joint(ctx, kneeX, kneeY, r * 0.11, _hexShade(pants, shadeF - 0.15));
    // Boot — foot box with a darker sole; sole bottom tracks fy so a
    // planted foot touches ground exactly.
    final bootCol = _hexShade('#2c2419', shadeF * 0.4);
    _ellipse(ctx, fx + r * 0.05, fy + r * 0.03, r * 0.19, r * 0.1,
        bootCol);
    ctx.fillStyle = bootCol.toJS;
    ctx.fillRect(fx - r * 0.13, fy + r * 0.07, r * 0.38, r * 0.05);
  }

  // Torso — tapered coat with a vertical light gradient (lit
  // shoulders → shaded hem), side sheen, and hem tails.
  final tx = sx + sway * 0.5;
  ctx.beginPath();
  ctx.moveTo(tx - r * 0.56 * bw, shoulderYb);
  ctx.lineTo(tx + r * 0.56 * bw, shoulderYb);
  ctx.lineTo(tx + r * 0.42 * bw, hipYb + r * 0.15);
  ctx.lineTo(tx - r * 0.42 * bw, hipYb + r * 0.15);
  ctx.closePath();
  ctx.fillStyle = coat.toJS;
  ctx.fill();
  // Vertical gradient — sun from above lights the shoulders.
  final vgrad = ctx.createLinearGradient(0, shoulderYb - r * 0.2, 0,
      hipYb + r * 0.3);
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
  // Cloth folds — two soft vertical shade lines break up the flat coat.
  if (detail) {
    ctx.strokeStyle = 'rgba(0,0,0,0.10)'.toJS;
    ctx.lineWidth = r * 0.03;
    for (final fx in [-0.22, 0.22]) {
      ctx.beginPath();
      ctx.moveTo(tx + fx * r * bw, shoulderYb + r * 0.25);
      ctx.quadraticCurveTo(
          tx + fx * r * bw + sway * 0.2, shoulderYb + r * 0.8,
          tx + fx * r * bw * 0.8, hipYb + r * 0.05);
      ctx.stroke();
    }
    ctx.strokeStyle = 'rgba(255,255,255,0.06)'.toJS;
    ctx.beginPath();
    ctx.moveTo(tx - r * 0.3 * bw, shoulderYb + r * 0.3);
    ctx.quadraticCurveTo(
        tx - r * 0.34 * bw, shoulderYb + r * 0.85,
        tx - r * 0.26 * bw, hipYb);
    ctx.stroke();
  }
  // Coat tails peeking below the belt.
  ctx.fillStyle = _hexShade(coat, -0.12).toJS;
  ctx.beginPath();
  ctx.moveTo(tx - r * 0.38 * bw, hipYb + r * 0.08);
  ctx.lineTo(tx - r * 0.08 * bw, hipYb + r * 0.08);
  ctx.lineTo(tx - r * 0.14 * bw, hipYb + r * 0.4);
  ctx.lineTo(tx - r * 0.42 * bw, hipYb + r * 0.38);
  ctx.closePath();
  ctx.fill();
  ctx.beginPath();
  ctx.moveTo(tx + r * 0.08 * bw, hipYb + r * 0.08);
  ctx.lineTo(tx + r * 0.38 * bw, hipYb + r * 0.08);
  ctx.lineTo(tx + r * 0.42 * bw, hipYb + r * 0.38);
  ctx.lineTo(tx + r * 0.14 * bw, hipYb + r * 0.4);
  ctx.closePath();
  ctx.fill();

  // Belt + buckle + buttons.
  ctx.fillStyle = '#3a2c1c'.toJS;
  ctx.fillRect(tx - r * 0.44 * bw, hipYb + r * 0.02, r * 0.88 * bw,
      r * 0.12);
  if (accent != null && accent.isNotEmpty) {
    ctx.fillStyle = accent.toJS;
    ctx.fillRect(tx - r * 0.05, hipYb + r * 0.04, r * 0.1, r * 0.08);
  }
  ctx.fillStyle = _hexShade(coat, -0.35).toJS;
  for (var i = 0; i < 3; i++) {
    ctx.beginPath();
    ctx.arc(tx, shoulderYb + r * (0.35 + i * 0.32), r * 0.04, 0,
        math.pi * 2);
    ctx.fill();
  }
  // Collar V.
  ctx.strokeStyle = _hexShade(coat, -0.3).toJS;
  ctx.lineWidth = r * 0.06;
  ctx.beginPath();
  ctx.moveTo(tx - r * 0.15, shoulderYb + r * 0.05);
  ctx.lineTo(tx, shoulderYb + r * 0.28);
  ctx.lineTo(tx + r * 0.15, shoulderYb + r * 0.05);
  ctx.stroke();

  // Work apron — bib + straps over the torso, drawn before the arms
  // so sleeves overlap the straps.
  if (apron != null && apron.isNotEmpty) {
    ctx.fillStyle = apron.toJS;
    ctx.fillRect(tx - r * 0.27, shoulderYb + r * 0.42, r * 0.54, r * 1.15);
    ctx.fillRect(tx - r * 0.21, shoulderYb - r * 0.04, r * 0.07, r * 0.5);
    ctx.fillRect(tx + r * 0.14, shoulderYb - r * 0.04, r * 0.07, r * 0.5);
    ctx.fillStyle = _hexShade(apron, -0.3).toJS;
    ctx.fillRect(tx - r * 0.27, shoulderYb + r * 1.42, r * 0.54, r * 0.07);
  }

  // Arms — tapered two-segment limbs (upper arm + forearm) with a real
  // elbow bend: the forearm swings through the stride and the hand
  // counter-swings, so arms pump opposite the same-side leg instead of
  // hanging stiff. Far arm shades darker for depth.
  //
  // Work tasks replace the pose wholesale while the worker stands at
  // their job: [_taskArm] returns elbow/hand offsets in units of r
  // from (tx, shoulderYb); a matching prop is drawn after the loop.
  final tasking = task != null && task.isNotEmpty && !moving;
  final taskT = taskPhase ?? phase;
  final handPos = <int, (double, double)>{};
  for (var side = -1; side <= 1; side += 2) {
    final shadeF = side < 0 ? -0.32 : -0.15;
    final armCol = _hexShade(coat, shadeF);
    final armPhase = phase + (side < 0 ? math.pi : 0);
    final swingAmt = math.sin(armPhase) * swing;
    // Shoulder → elbow: hangs slightly out, elbow bends forward.
    final shX = tx + side * r * 0.54 * bw;
    final shY = shoulderYb + r * 0.16;
    double elX, elY, hx, hy;
    if (tasking) {
      final p = _taskArm(task, side, taskT);
      elX = tx + p.$1 * r;
      elY = shoulderYb + p.$2 * r;
      hx = tx + p.$3 * r;
      hy = shoulderYb + p.$4 * r;
    } else {
      elX = tx + side * r * 0.68 * bw + swingAmt * r * 0.08;
      elY = shoulderYb + r * 0.68 - swingAmt.abs() * r * 0.1;
      // Elbow → hand: forearm angles forward with the stride; the hand
      // rises as the arm comes through.
      hx = elX + side * r * 0.08 + swingAmt * r * 0.24;
      hy = elY + r * 0.4 - swingAmt.abs() * r * 0.16 +
          (swing == 0 ? math.sin(phase * 0.5 + side) * r * 0.02 : 0);
    }
    handPos[side] = (hx, hy);
    _limb(ctx, shX, shY, elX, elY, armCol, w0: r * 0.14, w1: r * 0.11);
    _limb(ctx, elX, elY, hx, hy, _hexShade(coat, shadeF - 0.06),
        w0: r * 0.11, w1: r * 0.085);
    _joint(ctx, elX, elY, r * 0.1, _hexShade(coat, shadeF - 0.2));
    // Cuffed sleeve end + hand.
    _ellipse(ctx, hx - side * r * 0.02, hy - r * 0.09, r * 0.1, r * 0.075,
        _hexShade(coat, shadeF - 0.1));
    _ellipse(ctx, hx, hy, r * 0.12, r * 0.115, skinTone);
  }

  // Work props — simple silhouettes held at the posed hands.
  if (tasking) {
    final right = handPos[1];
    switch (task) {
      case 'chop':
        // Axe: haft gripped at the hand, head up-forward.
        if (right != null) {
          final ax = right.$1, ay = right.$2;
          ctx.strokeStyle = '#6b4a2a'.toJS;
          ctx.lineWidth = r * 0.07;
          ctx.beginPath();
          ctx.moveTo(ax - r * 0.05, ay + r * 0.5);
          ctx.lineTo(ax + r * 0.22, ay - r * 0.42);
          ctx.stroke();
          ctx.fillStyle = '#9aa0a8'.toJS;
          ctx.fillRect(ax + r * 0.12, ay - r * 0.62, r * 0.34, r * 0.24);
        }
      case 'build':
        // Hammer: short haft, blocky head.
        if (right != null) {
          final ax = right.$1, ay = right.$2;
          ctx.strokeStyle = '#7a5a34'.toJS;
          ctx.lineWidth = r * 0.06;
          ctx.beginPath();
          ctx.moveTo(ax - r * 0.18, ay + r * 0.28);
          ctx.lineTo(ax + r * 0.1, ay - r * 0.3);
          ctx.stroke();
          ctx.fillStyle = '#8a8f98'.toJS;
          ctx.fillRect(ax - r * 0.02, ay - r * 0.44, r * 0.3, r * 0.16);
        }
      case 'carry':
        // Crate/log hauled at belly height between both hands.
        ctx.fillStyle = '#7a5230'.toJS;
        ctx.fillRect(tx - r * 0.38, shoulderYb + r * 0.72, r * 0.76,
            r * 0.4);
        ctx.fillStyle = '#5f3f22'.toJS;
        ctx.fillRect(tx - r * 0.38, shoulderYb + r * 0.88, r * 0.76,
            r * 0.07);
      case 'serve':
        // Mug in the pouring hand.
        if (right != null) {
          ctx.fillStyle = '#d8cfc0'.toJS;
          ctx.fillRect(right.$1 - r * 0.07, right.$2 - r * 0.22,
              r * 0.15, r * 0.22);
        }
    }
  }

  // Neck scarf in the accent colour (falls back to a darker coat).
  final scarf = accent != null && accent.isNotEmpty
      ? accent
      : _hexShade(coat, -0.25);
  ctx.fillStyle = scarf.toJS;
  ctx.fillRect(tx - r * 0.18, headYb + headR * 0.65, r * 0.36, r * 0.14);

  // Neck — a column from under the jaw down to the shoulders so the
  // head sits on the body, with a soft shadow at the collar.
  final neckTop = headYb + headR * 0.5;
  final neckBottom = shoulderYb + r * 0.04;
  ctx.fillStyle = _hexShade(skinTone, -0.12).toJS;
  ctx.fillRect(tx - r * 0.13, neckTop, r * 0.26, neckBottom - neckTop);
  _ellipse(ctx, tx, neckBottom - r * 0.02, r * 0.2, r * 0.08,
      'rgba(0,0,0,0.18)');

  // Head — softly lit sphere: hair cap behind, face in front.
  final hx0 = sx + sway;
  if (faceCamera) {
    // Ears peek from under the hair on both sides.
    for (final side in [-1, 1]) {
      _ellipse(ctx, hx0 + side * headR * 0.92, headYb + r * 0.06,
          headR * 0.2, headR * 0.28, _hexShade(skinTone, -0.05));
    }
    // Face — radial gradient lit from the upper left.
    final faceGrad = ctx.createRadialGradient(
        hx0 - headR * 0.35, headYb - headR * 0.4, headR * 0.15,
        hx0, headYb + r * 0.08, headR * 1.15);
    faceGrad.addColorStop(0, _hexShade(skinTone, 0.14));
    faceGrad.addColorStop(0.65, skinTone);
    faceGrad.addColorStop(1, _hexShade(skinTone, -0.16));
    ctx.beginPath();
    ctx.ellipse(hx0, headYb + r * 0.08, headR * 0.82, headR * 0.88, 0, 0,
        math.pi * 2);
    ctx.fillStyle = faceGrad;
    ctx.fill();
    // Hair cap — covers the crown and back of the skull, with a
    // hairline fringe across the forehead. No outline: the cap edge
    // against the face shading is enough.
    _disc(ctx, hx0, headYb - r * 0.06, headR * 1.0, hairColor);
    ctx.save();
    ctx.beginPath();
    ctx.ellipse(hx0, headYb + r * 0.08, headR * 0.82, headR * 0.88, 0, 0,
        math.pi * 2);
    ctx.clip();
    // Fringe — scalloped hairline.
    ctx.fillStyle = hairColor.toJS;
    ctx.beginPath();
    ctx.moveTo(hx0 - headR * 0.9, headYb - headR * 0.45);
    for (var i = 0; i <= 6; i++) {
      final fx = hx0 - headR * 0.9 + i * headR * 0.3;
      final fy = headYb - headR * (0.45 - (i.isEven ? 0.15 : 0.02));
      ctx.lineTo(fx, fy);
    }
    ctx.lineTo(hx0 + headR * 0.9, headYb - headR * 0.85);
    ctx.lineTo(hx0 - headR * 0.9, headYb - headR * 0.85);
    ctx.closePath();
    ctx.fill();
    // Side hair falling past the ears.
    for (final side in [-1, 1]) {
      _ellipse(ctx, hx0 + side * headR * 0.86, headYb + headR * 0.32,
          headR * 0.2, headR * 0.5, hairColor);
    }
    ctx.restore();
    // Brows.
    ctx.strokeStyle = _hexShade(hairColor, -0.25).toJS;
    ctx.lineWidth = r * 0.04;
    ctx.lineCap = 'round';
    ctx.beginPath();
    ctx.moveTo(hx0 - r * 0.28, headYb - r * 0.12);
    ctx.quadraticCurveTo(hx0 - r * 0.19, headYb - r * 0.17,
        hx0 - r * 0.09, headYb - r * 0.11);
    ctx.moveTo(hx0 + r * 0.09, headYb - r * 0.11);
    ctx.quadraticCurveTo(hx0 + r * 0.19, headYb - r * 0.17,
        hx0 + r * 0.28, headYb - r * 0.12);
    ctx.stroke();
    ctx.lineCap = 'butt';
    // Eyes — sclera, iris, pupil, catchlight. High Elves draw
    // blissful closed eyes — they are, famously, very stoned.
    if (species == 'elf') {
      ctx.strokeStyle = '#2a1c10'.toJS;
      ctx.lineWidth = r * 0.045;
      ctx.lineCap = 'round';
      for (final side in [-1, 1]) {
        ctx.beginPath();
        ctx.arc(hx0 + side * r * 0.19, headYb + r * 0.06, r * 0.085,
            0.15 * math.pi, 0.85 * math.pi);
        ctx.stroke();
      }
      ctx.lineCap = 'butt';
    } else {
      for (final side in [-1, 1]) {
        final ex = hx0 + side * r * 0.19;
        final ey = headYb;
        _ellipse(ctx, ex, ey, r * 0.08, r * 0.07, '#f5ede0');
        _disc(ctx, ex, ey + r * 0.004, r * 0.046,
            _pick(_eyeColors, '$seed:eye$side'));
        _disc(ctx, ex, ey + r * 0.004, r * 0.024, '#1c1410');
        if (detail) {
          _disc(ctx, ex - r * 0.014, ey - r * 0.018, r * 0.012,
              '#ffffff');
        }
      }
    }
    if (detail) {
      // Nose — shaded bridge + tip shadow.
      ctx.fillStyle = _hexShade(skinTone, -0.1).toJS;
      ctx.beginPath();
      ctx.ellipse(hx0, headYb + r * 0.18, r * 0.045, r * 0.07, 0, 0,
          math.pi * 2);
      ctx.fill();
      ctx.fillStyle = _hexShade(skinTone, -0.22).toJS;
      ctx.beginPath();
      ctx.arc(hx0, headYb + r * 0.24, r * 0.04, 0, math.pi * 2);
      ctx.fill();
      // Mouth — soft smile with a lower-lip shadow.
      ctx.strokeStyle = '#7a4038'.toJS;
      ctx.lineWidth = r * 0.035;
      ctx.beginPath();
      ctx.arc(hx0, headYb + r * 0.27, r * 0.12, 0.15 * math.pi,
          0.85 * math.pi);
      ctx.stroke();
      // Cheek warmth.
      for (final side in [-1, 1]) {
        _ellipse(ctx, hx0 + side * r * 0.32, headYb + r * 0.2,
            r * 0.13, r * 0.075, 'rgba(220,120,110,0.16)');
      }
    }
    // Undercutting the jaw — soft shadow so the head doesn't look
    // pasted onto the neck.
    _ellipse(ctx, hx0, headYb + headR * 0.72, headR * 0.7, headR * 0.25,
        'rgba(0,0,0,0.12)');
  } else {
    // Facing away — full hair, no face.
    _disc(ctx, hx0, headYb - r * 0.04, headR * 1.02, hairColor);
    // Nape shadow where the hair meets the neck.
    _ellipse(ctx, hx0, headYb + headR * 0.72, headR * 0.58, headR * 0.28,
        _hexShade(hairColor, -0.3));
  }

  // Species traits.
  if (species == 'fairy' && faceCamera) {
    // Pointy ears.
    for (final side in [-1, 1]) {
      ctx.beginPath();
      ctx.moveTo(hx0 + side * headR * 0.68, headYb - r * 0.02);
      ctx.lineTo(hx0 + side * headR * 1.35, headYb - r * 0.28);
      ctx.lineTo(hx0 + side * headR * 0.82, headYb + r * 0.13);
      ctx.closePath();
      ctx.fillStyle = skinTone.toJS;
      ctx.fill();
    }
    // Antennae with glowing tips.
    for (final side in [-1, 1]) {
      ctx.strokeStyle = hairColor.toJS;
      ctx.lineWidth = r * 0.03;
      ctx.beginPath();
      ctx.moveTo(hx0 + side * r * 0.14, headYb - headR * 0.95);
      ctx.quadraticCurveTo(hx0 + side * r * 0.33, headYb - headR * 1.45,
          hx0 + side * r * 0.47, headYb - headR * 1.5);
      ctx.stroke();
      _disc(ctx, hx0 + side * r * 0.47, headYb - headR * 1.53, r * 0.085,
          '#ffe9a8');
    }
  }
  if (species == 'elf' && faceCamera) {
    // Long elegant ears — the High Elf silhouette.
    for (final side in [-1, 1]) {
      ctx.beginPath();
      ctx.moveTo(hx0 + side * headR * 0.72, headYb - r * 0.02);
      ctx.lineTo(hx0 + side * headR * 1.7, headYb - r * 0.28);
      ctx.lineTo(hx0 + side * headR * 0.92, headYb + r * 0.18);
      ctx.closePath();
      ctx.fillStyle = _hexShade(skinTone, -0.05).toJS;
      ctx.fill();
    }
  }
  if (species == 'gnome') {
    if (faceCamera) {
      // Big white beard covering the chin.
      _ellipse(ctx, hx0, headYb + headR * 1.1, headR * 0.8,
          headR * 1.0, '#efe9dc');
      _ellipse(ctx, hx0, headYb + headR * 0.7, headR * 0.5,
          headR * 0.38, '#efe9dc');
      // Nose pokes through.
      ctx.fillStyle = _hexShade(skinTone, -0.12).toJS;
      ctx.beginPath();
      ctx.arc(hx0, headYb + headR * 0.5, headR * 0.2, 0, math.pi * 2);
      ctx.fill();
    }
  }

  // Hats.
  switch (species == 'gnome' ? 'gnome' : hat) {
    case 'cap':
      _ellipse(ctx, sx, headYb - r * 0.28, r * 0.56, r * 0.16,
          _hexShade(coat, -0.3));
      ctx.beginPath();
      ctx.arc(sx, headYb - r * 0.17, r * 0.46, math.pi, math.pi * 2);
      ctx.closePath();
      ctx.fillStyle = _hexShade(coat, -0.3).toJS;
      ctx.fill();
      // Cap button + brim shade.
      _disc(ctx, sx, headYb - r * 0.48, r * 0.06, _hexShade(coat, -0.45));
      _ellipse(ctx, sx + r * 0.26, headYb - r * 0.24, r * 0.28, r * 0.06,
          _hexShade(coat, -0.45));
    case 'hood':
      ctx.beginPath();
      ctx.arc(sx, headYb - r * 0.05, headR * 1.12, math.pi * 0.95,
          math.pi * 2.05);
      ctx.closePath();
      ctx.fillStyle = _hexShade(coat, -0.2).toJS;
      ctx.fill();
      // Hood opening shadow around the face.
      ctx.beginPath();
      ctx.ellipse(hx0, headYb + r * 0.04, headR * 0.92, headR * 0.92, 0,
          math.pi * 0.6, math.pi * 1.4);
      ctx.strokeStyle = _hexShade(coat, -0.45).toJS;
      ctx.lineWidth = r * 0.09;
      ctx.stroke();
    case 'straw':
      _ellipse(ctx, sx, headYb - r * 0.32, r * 0.8, r * 0.24, '#d8c58a');
      ctx.beginPath();
      ctx.arc(sx, headYb - r * 0.32, r * 0.39, math.pi, math.pi * 2);
      ctx.closePath();
      ctx.fillStyle = '#c8b078'.toJS;
      ctx.fill();
      // Straw texture ribs + band.
      ctx.strokeStyle = 'rgba(120,95,50,0.4)'.toJS;
      ctx.lineWidth = r * 0.025;
      for (var i = -2; i <= 2; i++) {
        ctx.beginPath();
        ctx.moveTo(sx + i * r * 0.26, headYb - r * 0.48);
        ctx.lineTo(sx + i * r * 0.22, headYb - r * 0.15);
        ctx.stroke();
      }
      ctx.strokeStyle = '#8a6a3a'.toJS;
      ctx.lineWidth = r * 0.06;
      ctx.beginPath();
      ctx.moveTo(sx - r * 0.38, headYb - r * 0.35);
      ctx.lineTo(sx + r * 0.38, headYb - r * 0.35);
      ctx.stroke();
    case 'gnome':
      // Red pointy hat + brim + pompom.
      _ellipse(ctx, sx, headYb - r * 0.28, r * 0.62, r * 0.15, '#a93226');
      ctx.beginPath();
      ctx.moveTo(sx - r * 0.48, headYb - r * 0.3);
      ctx.lineTo(sx + r * 0.05, headYb - r * 1.1);
      ctx.lineTo(sx + r * 0.48, headYb - r * 0.3);
      ctx.closePath();
      ctx.fillStyle = '#c0392b'.toJS;
      ctx.fill();
      _disc(ctx, sx + r * 0.05, headYb - r * 1.12, r * 0.12, '#f5f0e6');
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

/// Filled disc with NO outline — shading replaces the cartoon stroke
/// that made figures look doll-like.
void _disc(
    CanvasRenderingContext2D ctx, double x, double y, double r, String color) {
  ctx.beginPath();
  ctx.arc(x, y, r, 0, math.pi * 2);
  ctx.fillStyle = color.toJS;
  ctx.fill();
}

/// Work-task arm pose — returns (elbowDX, elbowDY, handDX, handDY) in
/// units of `r` relative to (figure centre x, shoulderY). `side` is
/// -1 (left) or +1 (right); `t` is elapsed seconds. Unknown tasks
/// fall back to a relaxed hang.
(double, double, double, double) _taskArm(String task, int side, double t) {
  double lerp(double a, double b, double k) => a + (b - a) * k;
  switch (task) {
    case 'chop':
      if (side > 0) {
        // Raise the axe overhead, then chop down — ~1.25s cycle.
        final c = (t * 0.8) % 1.0;
        final lift = c < 0.4
            ? c / 0.4
            : c < 0.55
                ? 1 - (c - 0.4) / 0.15
                : 0.0;
        final hx = lerp(0.95, 0.5, lift);
        final hy = lerp(1.0, -1.0, lift);
        return (lerp(0.72, 0.55, lift), lerp(0.6, -0.2, lift), hx, hy);
      }
      // Off arm braces the swing.
      return (-0.55, 0.5, -0.4, 0.95);
    case 'carry':
      // Both arms cradle the load at belly height, slight heave.
      final heave = math.sin(t * 2.1) * 0.05;
      return (side * 0.55, 0.6 + heave * 0.4, side * 0.2, 0.85 + heave);
    case 'build':
      if (side > 0) {
        // Hammer taps — fast small strokes at work height.
        final tap = math.sin(t * 9.0) * 0.09;
        return (0.68, 0.55 + tap * 0.4, 0.62, 0.85 + tap);
      }
      // Off arm holds the workpiece steady.
      return (-0.6, 0.55, -0.35, 0.9);
    case 'haul':
      // Both arms low and forward, hauling in slow pulls.
      final pull = math.sin(t * 1.6 + side * 0.6) * 0.05;
      return (side * 0.62, 0.75 + pull * 0.5, side * 0.34, 1.05 + pull);
    case 'tend':
      // Both hands forward at machine height, adjusting.
      final adj = math.sin(t * 2.2 + side * 2.1) * 0.07;
      return (side * 0.6, 0.45 + adj * 0.4, side * 0.44, 0.62 + adj);
    case 'serve':
      if (side > 0) {
        // Pouring/scooping arc.
        final pour = math.sin(t * 3.0) * 0.06;
        return (0.62, 0.5 + pour * 0.4, 0.5, 0.75 + pour);
      }
      return (-0.6, 0.55, -0.5, 0.8);
    default:
      // Relaxed hang.
      return (side * 0.68, 0.68, side * 0.76, 1.08);
  }
}
