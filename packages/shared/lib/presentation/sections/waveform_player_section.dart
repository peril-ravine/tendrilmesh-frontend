library tendrilmesh_shared.presentation.sections.waveform_player;

import 'dart:js_interop';
import 'dart:math' as math;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../widgets/widget_lifecycle.dart';

/// Waveform audio player — port of PerilRavine's WaveformPlayer.vue,
/// adapted to the node: amplitude peaks come from `content.peaks`
/// (e.g. song_tracks.waveform_data) instead of client-side decode.
/// Falls back to a flat progress bar when no peaks are provided.
///
/// Content options:
///   src / url / file_path — audio source (required)
///   label                 — caption under the player
///   peaks                 — list of 0..1 amplitudes
Element renderWaveformPlayerSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'waveform-player';

  final content = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  final src = (content['src'] ?? content['url'] ?? content['file_path'] ?? '')
      .toString();
  if (src.isEmpty) return container;

  final label = (content['label'] ?? content['title'] ?? '').toString();
  final peaks = _peaksOf(content['peaks'] ?? content['waveform_data']);

  final audio = document.createElement('audio') as HTMLAudioElement
    ..src = src
    ..preload = 'metadata';

  // --- Controls row ---
  final controls = document.createElement('div') as HTMLElement
    ..className = 'waveform-controls';

  final playBtn = document.createElement('button') as HTMLButtonElement
    ..type = 'button'
    ..className = 'waveform-play'
    ..textContent = '▶'
    ..setAttribute('aria-label', 'Play');
  controls.appendChild(playBtn);

  final timeEl = document.createElement('span') as HTMLElement
    ..className = 'waveform-time'
    ..textContent = '0:00 / 0:00';
  controls.appendChild(timeEl);

  container.appendChild(controls);

  // --- Waveform canvas ---
  final canvas = document.createElement('canvas') as HTMLCanvasElement
    ..className = 'waveform-canvas'
    ..height = 64;
  canvas.style.width = '100%';
  container.appendChild(canvas);

  if (label.isNotEmpty) {
    final labelEl = document.createElement('div') as HTMLElement
      ..className = 'waveform-label'
      ..textContent = label;
    container.appendChild(labelEl);
  }

  // Hidden fallback: native controls if WebAudio/canvas fails.
  final fallback = document.createElement('audio') as HTMLAudioElement
    ..controls = true
    ..src = src
    ..style.display = 'none';
  container.appendChild(fallback);

  String fmt(num seconds) {
    if (!seconds.isFinite) return '0:00';
    final m = (seconds / 60).floor();
    final s = (seconds % 60).floor().toString().padLeft(2, '0');
    return '$m:$s';
  }

  void drawWaveform() {
    final context = canvas.getContext('2d');
    if (context is! CanvasRenderingContext2D) return;
    final ctx = context;
    final w = canvas.clientWidth.toDouble();
    final h = canvas.clientHeight.toDouble();
    if (w <= 0 || h <= 0) return;
    final dpr = window.devicePixelRatio;
    canvas.width = (w * dpr).round();
    canvas.height = (h * dpr).round();
    ctx.scale(dpr, dpr);

    final progress = audio.duration.isFinite && audio.duration > 0
        ? audio.currentTime / audio.duration
        : 0.0;

    final barCount = peaks.isNotEmpty ? peaks.length : 120;
    final gap = 2.0;
    final barWidth = math.max(1.0, (w - gap * (barCount - 1)) / barCount);
    final playedUntil = progress * w;

    for (var i = 0; i < barCount; i++) {
      final amp = peaks.isNotEmpty
          ? peaks[i].clamp(0.0, 1.0)
          : 0.35 + 0.3 * math.sin(i * 0.7); // flat decorative fallback
      final barHeight = math.max(2.0, amp * h * 0.9);
      final x = i * (barWidth + gap);
      final y = (h - barHeight) / 2;
      // Canvas can't resolve CSS vars — read the computed token instead.
      String token(String name, String fallback) {
        final v = window.getComputedStyle(document.documentElement!)
            .getPropertyValue(name)
            .trim();
        return v.isEmpty ? fallback : v;
      }

      final playedColor =
          x < playedUntil ? token('--color-accent', '#f5a623') : token('--color-textLight', '#8e8e9f');
      ctx.fillStyle = playedColor.toJS;
      ctx.fillRect(x, y, barWidth, barHeight);
    }
  }

  void syncState() {
    playBtn.textContent = audio.paused ? '▶' : '❚❚';
    timeEl.textContent = '${fmt(audio.currentTime)} / ${fmt(audio.duration)}';
    drawWaveform();
  }

  playBtn.addEventListener('click', ((Event e) {
    if (audio.paused) {
      audio.play();
    } else {
      audio.pause();
    }
  }).toJS);

  canvas.addEventListener('click', ((Event e) {
    if (!audio.duration.isFinite || audio.duration <= 0) return;
    final rect = canvas.getBoundingClientRect();
    final ratio = ((e as MouseEvent).clientX - rect.left) / rect.width;
    audio.currentTime = (ratio.clamp(0.0, 1.0)) * audio.duration;
    drawWaveform();
  }).toJS);

  audio.addEventListener('timeupdate', ((Event e) => syncState()).toJS);
  audio.addEventListener('loadedmetadata', ((Event e) => syncState()).toJS);
  audio.addEventListener('ended', ((Event e) => syncState()).toJS);
  audio.addEventListener('error', ((Event e) {
    fallback.style.display = '';
    canvas.style.display = 'none';
    controls.style.display = 'none';
    fallback.play();
  }).toJS);

  // Redraw when the container is resized.
  void onResize(Event _) => drawWaveform();
  window.addEventListener('resize', onResize.toJS);
  onWidgetRemoved(container as HTMLElement, () {
    window.removeEventListener('resize', onResize.toJS);
    audio.pause();
  });

  return container;
}

/// Extract a list of 0..1 amplitudes from content — accepts a plain
/// list or `{peaks: [...]}` / `{data: [...]}` shapes (waveform_data).
List<double> _peaksOf(dynamic raw) {
  List<dynamic>? list;
  if (raw is List) {
    list = raw;
  } else if (raw is Map) {
    final inner = raw['peaks'] ?? raw['data'] ?? raw['values'];
    if (inner is List) list = inner;
  }
  if (list == null) return const [];
  return list
      .map((e) => e is num ? e.toDouble() : double.tryParse('$e') ?? 0.0)
      .toList();
}
