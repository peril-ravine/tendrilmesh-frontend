library tendrilmesh_shared.presentation.sections.bio_page;

import 'dart:js_interop';

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

/// Bio page section — port of bio.blade.php: glowing mono title, intro
/// paragraph, headed prose blocks in noir boxes, a "Hire Me" CTA, and a
/// "View Timeline" link.
///
/// Content keys:
///   title          — h1 (default 'About')
///   intro          — lead paragraph under the title
///   blocks         — list of {heading, html} rendered as h2 + prose box
///   hireLabel      — CTA button text (default 'Get in Touch / Hire Me')
///   hireUrl        — CTA target (default '/hireme')
///   timelineLabel  — timeline link text (default 'View Timeline →')
///   timelineHref   — timeline link target (default '#timeline')
///   showHire / showTimeline — set false to hide each affordance
Element renderBioPageSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div') as HTMLElement
    ..className = 'bio-page';

  final content = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};
  final opts = <String, dynamic>{...content, ...section.config};

  container.appendChild(document.createElement('h1') as HTMLElement
    ..className = 'bio-title'
    ..textContent = (opts['title'] ?? 'About').toString());

  final intro = (opts['intro'] ?? '').toString();
  if (intro.isNotEmpty) {
    container.appendChild(document.createElement('p') as HTMLElement
      ..className = 'bio-intro'
      ..textContent = intro);
  }

  final rawBlocks = opts['blocks'];
  if (rawBlocks is List) {
    for (final raw in rawBlocks) {
      if (raw is! Map) continue;
      final block = raw.cast<String, dynamic>();
      final heading = (block['heading'] ?? '').toString();
      final html = (block['html'] ?? block['body'] ?? '').toString();
      if (heading.isEmpty && html.isEmpty) continue;

      if (heading.isNotEmpty) {
        container.appendChild(document.createElement('h2') as HTMLElement
          ..className = 'bio-heading'
          ..textContent = heading);
      }
      final box = document.createElement('div') as HTMLElement
        ..className = 'prose-noir bio-block';
      box.innerHTML = html.toJS;
      container.appendChild(box);
    }
  }

  final showHire = opts['showHire'] != false;
  if (showHire) {
    final wrap = document.createElement('div') as HTMLElement
      ..className = 'bio-cta';
    final btn = document.createElement('a') as HTMLAnchorElement
      ..className = 'bio-hire-btn'
      ..href = (opts['hireUrl'] ?? '/hireme').toString()
      ..textContent = (opts['hireLabel'] ?? 'Get in Touch / Hire Me')
          .toString();
    wrap.appendChild(btn);
    container.appendChild(wrap);
  }

  final showTimeline = opts['showTimeline'] != false;
  if (showTimeline) {
    final wrap = document.createElement('div') as HTMLElement
      ..className = 'bio-timeline-wrap';
    final link = document.createElement('a') as HTMLAnchorElement
      ..className = 'bio-timeline-link'
      ..href = (opts['timelineHref'] ?? '#timeline').toString()
      ..textContent = (opts['timelineLabel'] ?? 'View Timeline →')
          .toString();
    wrap.appendChild(link);
    container.appendChild(wrap);
  }

  return container;
}
