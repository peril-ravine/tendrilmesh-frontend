library tendrilmesh_shared.presentation.sections.masonry_gallery;

import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderMasonryGallerySection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'masonry-gallery';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  final items = content['items'] as List<dynamic>? ?? [];
  final lightboxEnabled = content['lightbox'] != false;

  if (title.isNotEmpty) {
    final heading = document.createElement('h2');
    heading.className = 'gallery-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final grid = document.createElement('div');
  grid.className = 'masonry-grid';

  // Ordered image list for lightbox navigation.
  final lightboxImages = <({String url, String alt})>[];

  for (var item in items) {
    final itemData = item as Map<String, dynamic>?;
    if (itemData == null) continue;

    final imageUrl = itemData['imageUrl'] as String? ?? '';
    final aspectRatio = itemData['aspectRatio'] as String? ?? '16:9';
    final metadata = itemData['metadata'] as Map<String, dynamic>? ?? {};

    final card = document.createElement('div') as HTMLElement;
    card.className = 'gallery-item';
    card.setAttribute('data-aspect-ratio', aspectRatio);

    final slug = itemData['slug'] as String? ?? '';
    final alt = metadata['title'] as String? ?? '';

    if (imageUrl.isNotEmpty) {
      final img = document.createElement('img') as HTMLImageElement;
      img.src = imageUrl;
      img.alt = alt;
      img.loading = 'lazy';

      // Slugged items navigate to their detail page; slugless images
      // open the lightbox (mirrors the original gallery UX).
      if (lightboxEnabled && slug.isEmpty) {
        img.classList.add('lightbox-trigger');
        img.addEventListener('click', ((Event e) {
          GalleryLightbox.open(lightboxImages, imageUrl);
        }).toJS);
        lightboxImages.add((url: imageUrl, alt: alt));
      }

      if (slug.isNotEmpty) {
        final link = document.createElement('a') as HTMLAnchorElement
          ..href = '/gallery/$slug'
          ..className = 'gallery-item-link';
        link.appendChild(img);
        card.appendChild(link);
      } else {
        card.appendChild(img);
      }
    }

    grid.appendChild(card);
  }

  container.appendChild(grid);

  return container;
}

/// Lightbox overlay — port of PublicGalleryDetail.vue's lightbox:
/// click image to open, ←/→ navigate, Esc/click-backdrop closes.
class GalleryLightbox {
  GalleryLightbox._(this._images, this._startUrl);

  final List<({String url, String alt})> _images;
  final String _startUrl;

  late int _index;
  late HTMLElement _overlay;

  static void open(List<({String url, String alt})> images, String startUrl) {
    if (images.isEmpty) return;
    GalleryLightbox._(images, startUrl)._mount();
  }

  void _mount() {
    _index = _images.indexWhere((i) => i.url == _startUrl);
    if (_index < 0) _index = 0;

    _overlay = document.createElement('div') as HTMLElement
      ..className = 'gallery-lightbox';

    _show(_index);
    document.body?.appendChild(_overlay);
    document.addEventListener('keydown', _onKeyJs);
  }

  void _close() {
    _overlay.remove();
    document.removeEventListener('keydown', _onKeyJs);
  }

  late final JSFunction _onKeyJs = ((Event e) => _onKey(e)).toJS;

  void _onKey(Event e) {
    if (!e.isA<KeyboardEvent>()) return;
    final ke = e as KeyboardEvent;
    if (ke.key == 'Escape') {
      _close();
    } else if (ke.key == 'ArrowLeft') {
      _show(_index - 1);
    } else if (ke.key == 'ArrowRight') {
      _show(_index + 1);
    }
  }

  void _show(int i) {
    _index = (i + _images.length) % _images.length;
    _overlay.textContent = '';

    final backdrop = document.createElement('div') as HTMLElement
      ..className = 'lightbox-backdrop';
    backdrop.addEventListener('click', ((Event e) => _close()).toJS);

    final figure = document.createElement('figure') as HTMLElement
      ..className = 'lightbox-figure';

    final img = document.createElement('img') as HTMLImageElement
      ..src = _images[_index].url
      ..alt = _images[_index].alt
      ..loading = 'lazy';
    figure.appendChild(img);

    if (_images[_index].alt.isNotEmpty) {
      final caption = document.createElement('figcaption') as HTMLElement
        ..className = 'lightbox-caption'
        ..textContent = _images[_index].alt;
      figure.appendChild(caption);
    }

    final counter = document.createElement('div') as HTMLElement
      ..className = 'lightbox-counter'
      ..textContent = '${_index + 1} / ${_images.length}';

    void nav(int delta) => _show(_index + delta);

    final prev = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'lightbox-nav lightbox-prev'
      ..textContent = '‹'
      ..setAttribute('aria-label', 'Previous image');
    prev.addEventListener('click', ((Event e) => nav(-1)).toJS);

    final next = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'lightbox-nav lightbox-next'
      ..textContent = '›'
      ..setAttribute('aria-label', 'Next image');
    next.addEventListener('click', ((Event e) => nav(1)).toJS);

    final closeBtn = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'lightbox-close'
      ..textContent = '✕'
      ..setAttribute('aria-label', 'Close');
    closeBtn.addEventListener('click', ((Event e) => _close()).toJS);

    _overlay.appendChild(backdrop);
    _overlay.appendChild(figure);
    _overlay.appendChild(counter);
    _overlay.appendChild(prev);
    _overlay.appendChild(next);
    _overlay.appendChild(closeBtn);
  }
}
