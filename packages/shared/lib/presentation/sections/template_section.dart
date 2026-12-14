library tendrilmesh_shared.presentation.sections.template_section;

import 'dart:js_interop';

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../widgets/templates/template_widget.dart';

/// Generic server-driven section (G.1, public pages).
///
/// Any page section of `type: "template"` renders a mustache template
/// fetched from `/api/templates/{key}` (site-def override → node file →
/// trusted peer → WASM bundle) with JSON data from the endpoints in
/// `config.data`/`config.dataUrl`, polled every `config.interval`
/// seconds. Interactive hooks (`data-post`, `data-collect`, `data-var`,
/// `data-detail`, …) work exactly like dashboard template widgets, so
/// public interactive surfaces — floorplan selectors, dispatch boards,
/// intake forms — ship as site-def + template with zero new code.
///
/// Section config contract (same keys as the dashboard template widget):
///   template   string  template key (falls back to content.template,
///                      then 'section')
///   title      string  header label
///   data       map     template-var → API path (GET → JSON)
///   dataUrl    string  single endpoint merged into the root context
///   interval   number  poll seconds (default 30)
///   vars       map     seed values for {{var}} endpoint tokens
///   height     number  card height in px (default 420)
Element renderTemplateSection(Section section, DesignTokens? designTokens) {
  final wrap = document.createElement('div') as HTMLDivElement;
  wrap.className = 'template-section';

  final cfg = <String, dynamic>{
    ...section.config,
    if (section.content is Map)
      ...(section.content as Map).cast<String, dynamic>(),
  };
  cfg['template'] ??= 'section';
  // Public sections size to their container, not the dashboard grid.
  cfg['width'] = 1200;
  cfg['height'] ??= 480;
  cfg['_widgetId'] = 'section-${section.id}';

  try {
    final card = initializeTemplateWidget(cfg);
    card.style.width = '100%';
    wrap.append(card);
  } catch (_) {
    wrap.innerHTML =
        '<p style="opacity:0.6;">Template section unavailable.</p>'.toJS;
  }

  return wrap;
}
