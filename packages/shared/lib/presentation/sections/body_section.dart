library tendrilmesh_shared.presentation.sectionns.body;

import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

/// Body sectionn renderer
Element renderBodySection(Section sectionn, DesignTokens? designTokens) {
  final body = document.createElement('div');
  body.className = 'body-section';

  final config = sectionn.config;
  final content = sectionn.content;
  final styles = sectionn.styles;

  // Apply styles from sectionn configuration
  if (styles != null) {
    final bodyElement = body as HTMLElement;
    if (styles['backgroundColor'] != null) {
      bodyElement.style.backgroundColor = styles['backgroundColor'] as String;
    }
    if (styles['paddingY'] != null) {
      final paddingY = styles['paddingY'] as String;
      bodyElement.style.paddingTop = paddingY;
      bodyElement.style.paddingBottom = paddingY;
    }
    if (styles['textAlign'] != null) {
      bodyElement.style.textAlign = styles['textAlign'] as String;
    }
  }

  // Apply layout
  final layout = config['layout'] as String? ?? 'full-width';
  body.className = 'body-section layout-$layout';

  // Add content. Content may arrive as a raw HTML string, or as a structured
  // map. The backend content parser wraps plain HTML as `{html: "..."}`
  // (parseGeneric), so unwrap that; other maps fall back to any `text`/`html`
  // field, and only stringify as a last resort.
  if (content is String) {
    (body as HTMLElement).innerHTML = content.toJS;
  } else if (content is Map) {
    final map = content.cast<String, dynamic>();
    final html = map['html'] ?? map['content'];
    final text = map['text'];
    if (html is String) {
      (body as HTMLElement).innerHTML = html.toJS;
    } else if (text is String) {
      (body as HTMLElement).textContent = text;
    }
    // Unknown map shape: render nothing rather than dumping a Dart map literal.
  }

  return body;
}
