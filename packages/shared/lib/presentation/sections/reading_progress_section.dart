library tendrilmesh_shared.presentation.sections.reading_progress;

import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../widgets/widget_lifecycle.dart';

/// Sticky reading-progress bar — Bloomberg-style article chrome.
///
/// Renders a thin fixed bar at the top of the viewport whose fill width
/// tracks page scroll. Content shape:
/// ```json
/// {"color":"#e5322d","height":3,"offset":0}
/// ```
/// `offset` (px) shrinks the trackable range — useful when a fixed header
/// already occupies the top of the page.
Element renderReadingProgressSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'read-progress';

  final content = section.content as Map<String, dynamic>? ?? {};
  final color = content['color'] as String? ??
      '${designTokens?.colors['primary'] ?? '#e5322d'}';
  final height = (content['height'] as num?)?.toInt() ?? 3;
  final offset = (content['offset'] as num?)?.toDouble() ?? 0;

  final track = document.createElement('div') as HTMLElement;
  track.className = 'read-progress-track';
  track.style.height = '${height}px';
  final fill = document.createElement('div') as HTMLElement;
  fill.className = 'read-progress-fill';
  fill.style.background = color;
  track.appendChild(fill);
  container.appendChild(track);

  void update() {
    final doc = document.documentElement;
    final scrollable =
        (doc?.scrollHeight ?? 0) - (window.innerHeight) - offset;
    final scrolled = (window.scrollY + offset).clamp(0.0, scrollable > 0 ? scrollable : 1.0);
    fill.style.width = '${scrollable <= 0 ? 100 : (scrolled / scrollable) * 100}%';
  }

  void onScroll(Event _) => update();
  window.addEventListener('scroll', onScroll.toJS);
  window.addEventListener('resize', onScroll.toJS);
  onWidgetRemoved(container as HTMLElement, () {
    window.removeEventListener('scroll', onScroll.toJS);
    window.removeEventListener('resize', onScroll.toJS);
  });
  update();

  return container;
}
