import 'dart:js_interop';

import 'package:web/web.dart';

import '../widget_lifecycle.dart';

/// `zoom_viewer` dashboard widget (H.3 primitive 11): high-res
/// zoomable image for specimen plates, maps, artwork. Click toggles
/// zoom; drag pans while zoomed; scroll wheel zooms.
HTMLDivElement initializeZoomViewerRenderer(Map<String, dynamic> config) {
  final width = config['width'] != null ? '${config['width']}px' : '100%';
  final height = config['height'] != null ? '${config['height']}px' : '320px';
  final src = config['src']?.toString() ?? '';
  final alt = config['alt']?.toString() ?? 'image';

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card zoom-viewer-card';
  card.style.width = width;
  card.style.height = height;
  card.style.position = 'relative';
  card.style.overflow = 'hidden';
  card.style.cursor = 'zoom-in';
  card.style.background = '#111';

  if (src.isEmpty) {
    card.textContent = 'No image configured.';

    return card;
  }

  final img = HTMLImageElement();
  img.src = src;
  img.alt = alt;
  img.style.position = 'absolute';
  img.style.inset = '0';
  img.style.width = '100%';
  img.style.height = '100%';
  img.style.objectFit = 'contain';
  img.style.transformOrigin = '0 0';
  img.style.transition = 'transform 120ms ease-out';
  img.style.userSelect = 'none';
  card.appendChild(img);

  var zoom = 1.0;
  var panX = 0.0;
  var panY = 0.0;
  var dragging = false;
  var lastX = 0.0;
  var lastY = 0.0;

  void apply() {
    img.style.transform = 'translate($panX px, $panY px) scale($zoom)';
    card.style.cursor = zoom > 1 ? 'grab' : 'zoom-in';
  }

  void clampPan() {
    if (zoom <= 1) {
      panX = 0;
      panY = 0;

      return;
    }
    final maxX = (img.clientWidth * (zoom - 1)) / 2;
    final maxY = (img.clientHeight * (zoom - 1)) / 2;
    panX = panX.clamp(-maxX, maxX);
    panY = panY.clamp(-maxY, maxY);
  }

  card.addEventListener('click', ((MouseEvent _) {
    zoom = zoom > 1 ? 1.0 : 3.0;
    if (zoom == 1.0) {
      panX = 0;
      panY = 0;
    } else {
      // Center zoom on click point
      final rect = card.getBoundingClientRect();
      final cx = (_.clientX - rect.left) - card.clientWidth / 2;
      final cy = (_.clientY - rect.top) - card.clientHeight / 2;
      panX = -cx * (zoom - 1);
      panY = -cy * (zoom - 1);
      clampPan();
    }
    apply();
  }).toJS);

  card.addEventListener('wheel', ((WheelEvent e) {
    e.preventDefault();
    zoom = (zoom * (e.deltaY < 0 ? 1.15 : 1 / 1.15)).clamp(1.0, 8.0);
    clampPan();
    apply();
  }).toJS);

  card.addEventListener('mousedown', ((MouseEvent e) {
    if (zoom <= 1) return;
    dragging = true;
    lastX = e.clientX.toDouble();
    lastY = e.clientY.toDouble();
    card.style.cursor = 'grabbing';
  }).toJS);

  void onDocMouseMove(MouseEvent e) {
    if (!dragging) return;
    panX += e.clientX.toDouble() - lastX;
    panY += e.clientY.toDouble() - lastY;
    lastX = e.clientX.toDouble();
    lastY = e.clientY.toDouble();
    clampPan();
    apply();
  }

  void onDocMouseUp(MouseEvent _) {
    dragging = false;
    apply();
  }

  document.addEventListener('mousemove', onDocMouseMove.toJS);
  document.addEventListener('mouseup', onDocMouseUp.toJS);
  onWidgetRemoved(card, () {
    document.removeEventListener('mousemove', onDocMouseMove.toJS);
    document.removeEventListener('mouseup', onDocMouseUp.toJS);
  });

  return card;
}
