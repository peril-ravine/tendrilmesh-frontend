library tendrilmesh_shared.presentation.sections.retro_desktop;

import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../widgets/widget_lifecycle.dart';

/// Retro windowed desktop — Poolsuite FM style.
///
/// Breaks the vertical-scroll paradigm: windows are absolutely positioned
/// inside a fixed-height desktop surface, draggable by their titlebars,
/// stacked by z-order, minimizable to a taskbar. Windows containing
/// audio/video can be marked `persistent: true` so closing/minimizing
/// never stops playback — the media node is reparented to a body-level
/// holder and restored when the window reopens.
///
/// Content shape:
/// ```json
/// {
///   "title": "Poolsuite FM",
///   "height": 560,
///   "wallpaper": "#0a3d62",
///   "windows": [
///     {"id":"player","title":"Poolsuite FM","icon":"♪",
///      "x":8,"y":8,"w":380,"h":240,"z":1,
///      "content":{"type":"audio","src":"https://…/stream",
///                 "label":"Now playing"}},
///     {"id":"cam","title":"Camera","x":400,"y":60,"w":320,"h":260,
///      "content":{"type":"html","html":"<img …>"}}
///   ]
/// }
/// ```
/// content.type: html | text | image | audio | video | iframe.
Element renderRetroDesktopSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'retro-desktop';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) return container;

  final title = content['title'] as String? ?? '';
  final height = (content['height'] as num?)?.toInt() ?? 560;
  final windows = (content['windows'] as List<dynamic>? ?? [])
      .whereType<Map>()
      .map((e) => e.cast<String, dynamic>())
      .toList();

  if (title.isNotEmpty) {
    final h = document.createElement('h2');
    h.className = 'retro-desktop-title';
    h.textContent = title;
    container.appendChild(h);
  }

  final surface = document.createElement('div') as HTMLElement;
  surface.className = 'retro-surface';
  surface.style.height = '${height}px';
  final wallpaper = content['wallpaper'] as String?;
  if (wallpaper != null && wallpaper.isNotEmpty) {
    surface.style.background = wallpaper;
  }
  container.appendChild(surface);

  // Taskbar for minimized windows.
  final taskbar = document.createElement('div') as HTMLElement;
  taskbar.className = 'retro-taskbar';
  surface.appendChild(taskbar);

  var zTop = 10;
  // Body-level holder survives window close AND section re-renders so
  // persistent audio/video keeps playing. Reused across instances.
  var mediaHolder = document.getElementById('retro-media-holder');
  if (mediaHolder == null) {
    mediaHolder = document.createElement('div') as HTMLElement;
    mediaHolder.id = 'retro-media-holder';
    mediaHolder.className = 'retro-media-holder';
    (document.body ?? document.documentElement)!
        .append(mediaHolder);
  }

  for (final w in windows) {
    final win = _retroWindow(w, surface, taskbar,
        mediaHolder as HTMLElement, () => ++zTop);
    surface.appendChild(win);
    final wz = int.tryParse(win.style.zIndex) ?? 0;
    if (wz > zTop) zTop = wz;
  }

  return container;
}

HTMLElement _retroWindow(
  Map<String, dynamic> w,
  HTMLElement surface,
  HTMLElement taskbar,
  HTMLElement mediaHolder,
  int Function() nextZ,
) {
  final id = w['id'] as String? ?? 'win';
  final winTitle = w['title'] as String? ?? id;
  final icon = w['icon'] as String? ?? '';
  final wc = w['content'] as Map<String, dynamic>? ?? {};
  final persistent = w['persistent'] == true ||
      wc['type'] == 'audio' ||
      wc['type'] == 'video';

  final win = document.createElement('div') as HTMLElement;
  win.className = 'retro-window';
  win.setAttribute('data-win-id', id);
  final x = (w['x'] as num?)?.toDouble() ?? 12;
  final y = (w['y'] as num?)?.toDouble() ?? 12;
  final ww = (w['w'] as num?)?.toDouble() ?? 360;
  final wh = (w['h'] as num?)?.toDouble() ?? 240;
  win.style.left = '${x}px';
  win.style.top = '${y}px';
  win.style.width = '${ww}px';
  win.style.height = '${wh}px';
  win.style.zIndex = '${w['z'] ?? 1}';

  // Titlebar = drag handle.
  final bar = document.createElement('div') as HTMLElement;
  bar.className = 'retro-titlebar';
  final titleLabel = document.createElement('span') as HTMLElement;
  titleLabel.className = 'retro-title';
  titleLabel.textContent = '$icon $winTitle'.trim();
  bar.appendChild(titleLabel);
  final controls = document.createElement('span') as HTMLElement;
  controls.className = 'retro-controls';
  bar.appendChild(controls);
  win.appendChild(bar);

  final body = document.createElement('div') as HTMLElement;
  body.className = 'retro-body';
  _fillRetroBody(body, wc, mediaHolder);
  win.appendChild(body);

  // Minimize / close buttons.
  void minimize() {
    win.style.display = 'none';
    final btn = document.createElement('button') as HTMLButtonElement;
    btn.type = 'button';
    btn.className = 'retro-taskbtn';
    btn.textContent = '$icon $winTitle'.trim();
    btn.addEventListener('click', ((Event _) {
      btn.remove();
      win.style.display = '';
      win.style.zIndex = '${nextZ()}';
    }).toJS);
    taskbar.appendChild(btn);
  }

  void closeWin() {
    if (persistent) {
      // Never kill playback: park media nodes in the holder and hide.
      final media = body.querySelectorAll('audio,video');
      for (var i = 0; i < media.length; i++) {
        final node = media.item(i);
        if (node != null) mediaHolder.appendChild(node);
      }
      win.style.display = 'none';
      return;
    }
    win.remove();
  }

  void addCtrl(String label, String cls, void Function() fn) {
    final b = document.createElement('button') as HTMLButtonElement;
    b.type = 'button';
    b.className = 'retro-ctrl $cls';
    b.textContent = label;
    b.addEventListener('click', ((Event e) {
      e.stopPropagation();
      fn();
    }).toJS);
    controls.appendChild(b);
  }

  addCtrl('–', 'retro-ctrl--min', minimize);
  addCtrl('×', 'retro-ctrl--close', closeWin);

  // Drag.
  var dragging = false;
  double offX = 0, offY = 0;
  bar.addEventListener('mousedown', ((MouseEvent e) {
    dragging = true;
    final rect = win.getBoundingClientRect();
    offX = e.clientX - rect.left;
    offY = e.clientY - rect.top;
    win.style.zIndex = '${nextZ()}';
    e.preventDefault();
  }).toJS);
  void onWinMouseMove(MouseEvent e) {
    if (!dragging) return;
    final srect = surface.getBoundingClientRect();
    var nx = e.clientX - srect.left - offX;
    var ny = e.clientY - srect.top - offY;
    nx = nx.clamp(0.0, (srect.width - win.offsetWidth).clamp(0.0, 1e9));
    ny = ny.clamp(0.0, (srect.height - 30).clamp(0.0, 1e9));
    win.style.left = '${nx}px';
    win.style.top = '${ny}px';
  }

  void onWinMouseUp(Event _) => dragging = false;

  void onWinTouchMove(TouchEvent e) {
    if (!dragging || e.touches.length == 0) return;
    final t = e.touches.item(0)!;
    final srect = surface.getBoundingClientRect();
    var nx = t.clientX - srect.left - offX;
    var ny = t.clientY - srect.top - offY;
    nx = nx.clamp(0.0, (srect.width - win.offsetWidth).clamp(0.0, 1e9));
    ny = ny.clamp(0.0, (srect.height - 30).clamp(0.0, 1e9));
    win.style.left = '${nx}px';
    win.style.top = '${ny}px';
  }

  void onWinTouchEnd(Event _) => dragging = false;

  window.addEventListener('mousemove', onWinMouseMove.toJS);
  window.addEventListener('mouseup', onWinMouseUp.toJS);

  // Touch drag.
  bar.addEventListener('touchstart', ((TouchEvent e) {
    if (e.touches.length == 0) return;
    dragging = true;
    final t = e.touches.item(0)!;
    final rect = win.getBoundingClientRect();
    offX = t.clientX - rect.left;
    offY = t.clientY - rect.top;
    win.style.zIndex = '${nextZ()}';
  }).toJS);
  window.addEventListener('touchmove', onWinTouchMove.toJS);
  window.addEventListener('touchend', onWinTouchEnd.toJS);

  // Window-level drag listeners detach when the window leaves the DOM.
  onWidgetRemoved(win, () {
    window.removeEventListener('mousemove', onWinMouseMove.toJS);
    window.removeEventListener('mouseup', onWinMouseUp.toJS);
    window.removeEventListener('touchmove', onWinTouchMove.toJS);
    window.removeEventListener('touchend', onWinTouchEnd.toJS);
  });

  return win;
}

void _fillRetroBody(
    HTMLElement body, Map<String, dynamic> wc, HTMLElement mediaHolder) {
  switch (wc['type'] as String? ?? 'html') {
    case 'text':
      body.textContent = wc['text'] as String? ?? wc['html'] as String? ?? '';
    case 'image':
      final src = wc['src'] as String? ?? '';
      if (src.isNotEmpty) {
        final img = document.createElement('img') as HTMLImageElement;
        img.className = 'retro-img';
        img.src = src;
        img.alt = wc['alt'] as String? ?? '';
        img.loading = 'lazy';
        body.appendChild(img);
      }
    case 'audio':
      final src = wc['src'] as String? ?? '';
      if (src.isNotEmpty) {
        final wrap = document.createElement('div') as HTMLElement;
        wrap.className = 'retro-audio';
        final label = wc['label'] as String?;
        if (label != null && label.isNotEmpty) {
          final l = document.createElement('div') as HTMLElement;
          l.className = 'retro-audio-label';
          l.textContent = label;
          wrap.appendChild(l);
        }
        final audio = document.createElement('audio') as HTMLAudioElement;
        audio.controls = true;
        audio.preload = 'none';
        if (wc['autoplay'] == true) {
          audio.autoplay = true;
          audio.load();
        }
        final source = document.createElement('source') as HTMLSourceElement;
        source.src = src;
        audio.appendChild(source);
        wrap.appendChild(audio);
        body.appendChild(wrap);
      }
    case 'video':
      final src = wc['src'] as String? ?? '';
      if (src.isNotEmpty) {
        final video = document.createElement('video') as HTMLVideoElement;
        video.className = 'retro-video';
        video.controls = true;
        video.preload = 'none';
        final source = document.createElement('source') as HTMLSourceElement;
        source.src = src;
        video.appendChild(source);
        body.appendChild(video);
      }
    case 'iframe':
      final src = wc['src'] as String? ?? '';
      if (src.isNotEmpty) {
        final frame = document.createElement('iframe') as HTMLIFrameElement;
        frame.className = 'retro-iframe';
        frame.src = src;
        body.appendChild(frame);
      }
    default: // html
      final tpl = document.createElement('template') as HTMLTemplateElement;
      tpl.innerHTML = (wc['html'] as String? ?? '').toJS;
      body.append(tpl.content);
  }
}
