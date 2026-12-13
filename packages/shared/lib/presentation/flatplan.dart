/// Flatplan rendering — the canonical read-only renderer for the
/// flatplan JSON document model shared by Office (editor) and Design
/// (viewer). Frames are percentage-positioned over a sized sheet;
/// doc frames typeset the article body (columns, block ranges), asset
/// frames hold images, text frames hold free text.
library;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart';

import 'opa/markdown.dart';

/// Sheet presets + default flatplan document.
abstract final class Flatplan {
  static const sheetPresets = <String, Map<String, dynamic>>{
    'bmh_fold': {
      'label': 'BMH fold — 17″×23″',
      'w': 17.0,
      'h': 23.0,
      'unit': 'in'
    },
    'letter': {'label': 'Letter — 8.5″×11″', 'w': 8.5, 'h': 11.0, 'unit': 'in'},
    'tabloid': {'label': 'Tabloid — 11″×17″', 'w': 11.0, 'h': 17.0, 'unit': 'in'},
    'legal': {'label': 'Legal — 8.5″×14″', 'w': 8.5, 'h': 14.0, 'unit': 'in'},
    'square': {'label': 'Square — 7.6″', 'w': 7.6, 'h': 7.6, 'unit': 'in'},
  };

  static const defaultFlatplan = <String, dynamic>{
    'size': 'bmh_fold',
    'sheet': {'w': 17.0, 'h': 23.0, 'unit': 'in', 'label': 'BMH fold'},
    'pages': <dynamic>[],
  };

  /// Physical sheet size in inches — fp['sheet'] when present, else
  /// the named preset, else letter.
  static ({double w, double h, String label}) sheetInfo(
      Map<String, dynamic> fp) {
    final sh = fp['sheet'];
    if (sh is Map) {
      final w = (sh['w'] as num?)?.toDouble();
      final h = (sh['h'] as num?)?.toDouble();
      if (w != null && h != null && w > 0 && h > 0) {
        final f = switch ('${sh['unit'] ?? 'in'}') {
          'mm' => 1 / 25.4,
          'cm' => 1 / 2.54,
          'pt' => 1 / 72,
          'px' => 1 / 96,
          _ => 1.0,
        };
        return (
          w: w * f,
          h: h * f,
          label: '${sh['label'] ?? 'Custom sheet'}',
        );
      }
    }
    final p = sheetPresets['${fp['size'] ?? 'bmh_fold'}'] ??
        sheetPresets['letter']!;
    return (
      w: (p['w'] as num).toDouble(),
      h: (p['h'] as num).toDouble(),
      label: '${p['label']}',
    );
  }

  /// Width/height ratio for the sheet.
  static double sheetRatio(Map<String, dynamic> fp) {
    final s = sheetInfo(fp);
    return s.w / s.h;
  }

  static String kindLabel(String k) => switch (k) {
        'article' => 'Article',
        'artwork' => 'Artwork',
        'letter' => 'Letter',
        'photo' => 'Photo',
        'column' => 'Column',
        'want_ad' => 'Want ad',
        'crossword' => 'Crossword',
        'doodle' => 'Doodle',
        'retraction' => 'Retraction',
        _ => 'Other',
      };

  static String statusName(String s) => switch (s) {
        'in_review' => 'in review',
        'approved' => 'approved',
        'published' => 'published',
        _ => 'draft',
      };

  static HTMLElement _el(String tag, {String? className, String? text}) {
    final el = document.createElement(tag) as HTMLElement;
    if (className != null) el.className = className;
    if (text != null) el.textContent = text;
    return el;
  }

  /// One flatplan page rendered as a sheet. [index] shows "Page N";
  /// omit for the raw page id.
  static HTMLElement sheet(Map<String, dynamic> page,
      Map<String, Map<String, dynamic>> docs, Map<String, dynamic> fp,
      {int? index}) {
    final sheet = _el('div')
      ..style.cssText =
          'position:relative;width:min(620px,92%);aspect-ratio:${sheetRatio(fp)};background:#fff;color:#222;border:1px solid rgba(0,0,0,0.4);border-radius:4px;box-shadow:0 2px 14px rgba(0,0,0,0.12);margin:0 auto 1.25rem;overflow:hidden;';
    sheet.append(_el('div',
            text: index == null
                ? '${page['id'] ?? ''}'
                : 'Page ${index + 1}')
        ..style.cssText =
            'position:absolute;top:4px;right:8px;font-size:0.65rem;opacity:0.4;');

    for (final f in ((page['frames'] as List?) ?? const [])
        .whereType<Map>()) {
      sheet.append(frame(f.cast<String, dynamic>(), docs));
    }
    return sheet;
  }

  /// Fold (duplex) view — BMH pairing: sheet i carries page i on the
  /// front and page N-1-i on the back (12 pages → 1&12, 2&11, …).
  /// An odd page count leaves the middle page unpaired.
  static HTMLElement foldView(List<dynamic> pages,
      Map<String, Map<String, dynamic>> docs, Map<String, dynamic> fp) {
    final wrap = _el('div');
    final pm = pages
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    final n = pm.length;
    void pair(int i, {required bool withBack}) {
      final card = _el('div')
        ..style.cssText = 'margin:0 auto 1.5rem;max-width:1300px;';
      final backIdx = n - 1 - i;
      card.append(_el('div',
              text: withBack
                  ? 'Sheet ${i + 1} — front: page ${i + 1} · back: page ${n - i}'
                  : 'Unpaired page ${i + 1} — add a page to pair it')
          ..style.cssText =
              'font-size:0.78rem;font-weight:600;opacity:0.65;margin-bottom:0.4rem;text-align:center;');
      final row = _el('div')
        ..style.cssText =
            'display:flex;gap:1rem;justify-content:center;flex-wrap:wrap;';
      for (final (label, pi) in [
        ('front', i),
        if (withBack) ('back', backIdx),
      ]) {
        final cell = _el('div')
          ..style.cssText = 'flex:0 1 620px;min-width:280px;';
        cell.append(_el('div', text: label.toUpperCase())
          ..style.cssText =
              'font-size:0.62rem;font-weight:700;letter-spacing:0.06em;opacity:0.45;text-align:center;margin-bottom:0.3rem;');
        final sh = sheet(pm[pi], docs, fp, index: pi);
        sh.style.margin = '0 auto 0.5rem';
        cell.append(sh);
        row.append(cell);
      }
      card.append(row);
      wrap.append(card);
    }

    for (var i = 0; i < n; i++) {
      final backIdx = n - 1 - i;
      if (backIdx <= i) break;
      pair(i, withBack: true);
    }
    if (n.isOdd) pair(n ~/ 2, withBack: false);
    return wrap;
  }

  /// A single frame element — doc frames typeset the article body
  /// (columns + optional from/to block range), asset frames hold an
  /// image, text frames hold free text.
  static HTMLElement frame(Map<String, dynamic> f,
      Map<String, Map<String, dynamic>> docs) {
    double pct(String k) {
      final v = f[k];
      return v is num ? v.toDouble() : 0;
    }

    final frame = _el('div')
      ..style.cssText =
          'position:absolute;left:${pct('x')}%;top:${pct('y')}%;width:${pct('w')}%;height:${pct('h')}%;'
          'border:1px dashed rgba(0,0,0,0.45);border-radius:3px;padding:4px;overflow:hidden;'
          'font-size:0.72rem;line-height:1.35;background:rgba(255,255,255,0.6);box-sizing:border-box;'
          'display:flex;flex-direction:column;';
    // Frame styling keys live at the top level of the frame object:
    // bg/color/font/size/align/headline.
    String styleOf(String k) => '${f[k] ?? ''}';
    if (styleOf('bg').isNotEmpty) frame.style.background = styleOf('bg');
    final type = '${f['type'] ?? 'doc'}';

    switch (type) {
      case 'asset':
        final ref = '${f['ref'] ?? ''}';
        if (ref.isNotEmpty) {
          final img = (document.createElement('img') as HTMLImageElement)
            ..src = ref
            ..draggable = false
            ..style.cssText =
                'width:100%;height:calc(100% - 12px);object-fit:cover;border-radius:2px;';
          frame.append(img);
        }
      case 'text':
        final st = StringBuffer('white-space:pre-wrap;');
        if (styleOf('color').isNotEmpty) st.write('color:${styleOf('color')};');
        if (styleOf('font').isNotEmpty) {
          st.write('font-family:${styleOf('font')};');
        }
        final tsize = (f['size'] as num?)?.toDouble();
        if (tsize != null) st.write('font-size:${tsize}px;line-height:1.3;');
        if (styleOf('align').isNotEmpty) {
          st.write('text-align:${styleOf('align')};');
        }
        frame.append(_el('div',
                text:
                    '${f['text'] ?? ''}${(f['caption'] ?? '').toString().isNotEmpty ? '\n${f['caption']}' : ''}')
            ..style.cssText = st.toString());
      case 'shape':
        final kind = '${f['shape'] ?? 'rect'}';
        final fill = styleOf('bg').isNotEmpty
            ? styleOf('bg')
            : 'rgba(0,0,0,0.22)';
        final stroke = styleOf('color').isNotEmpty
            ? styleOf('color')
            : 'rgba(0,0,0,0.5)';
        final shapeDiv = _el('div')
          ..style.cssText =
              'flex:1;min-height:0;border:2px solid $stroke;background:$fill;'
              'border-radius:${kind == 'ellipse' ? '50%' : '4px'};'
              'display:flex;align-items:center;justify-content:center;';
        final label = '${f['text'] ?? ''}';
        if (label.isNotEmpty) {
          final lcss = StringBuffer('font-size:0.7rem;');
          if (styleOf('font').isNotEmpty) {
            lcss.write('font-family:${styleOf('font')};');
          }
          if ((f['size'] as num?) != null) {
            lcss.write('font-size:${(f['size'] as num).toDouble()}px;');
          }
          shapeDiv.append(_el('div', text: label)
            ..style.cssText = lcss.toString());
        }
        frame.append(shapeDiv);
      default: // doc
        final ref = '${f['ref'] ?? ''}';
        final doc = docs[ref];
        if (doc == null) {
          frame.append(_el('div', text: '⚠ $ref (not found)')
            ..style.cssText = 'color:crimson;');
        } else {
          final cols = (f['columns'] as num?)?.toInt() ?? 1;
          // Opt-in headline — the doc title prints above the body only
          // when the frame asks for it; kind/status are workflow
          // metadata and never render.
          if (f['headline'] == true) {
            final titleCss = StringBuffer(
                'font-weight:700;font-size:0.74rem;margin-bottom:1px;');
            if (styleOf('color').isNotEmpty) {
              titleCss.write('color:${styleOf('color')};');
            }
            if (styleOf('font').isNotEmpty) {
              titleCss.write('font-family:${styleOf('font')};');
            }
            frame.append(_el('div', text: '${doc['title'] ?? '(untitled)'}')
              ..style.cssText = titleCss.toString());
          }
          // Bodies may be markdown (older/mobile-authored docs) —
          // toHtml auto-detects; HTML passes through. Slicing then
          // operates on real block elements either way.
          var bodyHtml = OpaMarkdown.toHtml('${doc['body'] ?? ''}');
          final bf = f['from'], bt = f['to'];
          if (bf != null || bt != null) {
            bodyHtml = sliceBlocks(bodyHtml,
                (bf as num?)?.toInt(), (bt as num?)?.toInt());
          }
          final bodyDiv = _el('div')..className = 'fp-doc-body';
          bodyDiv.innerHTML = bodyHtml.toJS;
          final dsize = (f['size'] as num?)?.toDouble();
          final bodyCss = StringBuffer(
              'flex:1;min-height:0;overflow:hidden;font-size:0.64rem;line-height:1.4;'
              '${cols > 1 ? 'column-count:$cols;column-gap:10px;' : ''}');
          if (styleOf('font').isNotEmpty) {
            bodyCss.write('font-family:${styleOf('font')};');
          }
          if (dsize != null) {
            // Explicit size wins — autoFitAll skips marked bodies.
            bodyCss.write('font-size:${dsize}px;');
            bodyDiv.setAttribute('data-fp-fixed', '1');
          }
          bodyDiv.style.cssText = bodyCss.toString();
          frame.append(bodyDiv);
        }
        final cap = '${f['caption'] ?? ''}';
        if (cap.isNotEmpty) {
          frame.append(_el('div', text: cap)
            ..style.cssText =
                'font-size:0.62rem;font-style:italic;opacity:0.6;margin-top:2px;');
        }
    }
    return frame;
  }

  /// Slice an HTML fragment to a range of top-level block elements —
  /// doc frames use from/to for manual text continuation.
  static String sliceBlocks(String html, int? from, int? to) {
    final tmp = _el('div');
    tmp.innerHTML = html.toJS;
    final els = <Element>[];
    for (var i = 0; i < tmp.children.length; i++) {
      final e = tmp.children.item(i);
      if (e != null) els.add(e);
    }
    if (els.isEmpty) return html;
    final start = (from ?? 0).clamp(0, els.length);
    final end = (to == null ? els.length : to).clamp(0, els.length);
    if (end <= start) return '';
    final out = _el('div');
    for (var i = start; i < end; i++) {
      out.append(els[i]);
    }
    return '${out.innerHTML}';
  }

  /// Slug → doc lookup across an app's doc list and the issue's
  /// resolved items, for flatplan frame previews.
  static Map<String, Map<String, dynamic>> docLookup(
      List<Map<String, dynamic>> allDocs, Map<String, dynamic> issue) {
    final out = <String, Map<String, dynamic>>{};
    for (final d in allDocs) {
      out['${d['slug']}'] = d;
    }
    for (final r in ((issue['resolved'] as List?) ?? const [])) {
      if (r is Map) out['${r['slug']}'] = r.cast<String, dynamic>();
    }
    return out;
  }

  /// Shrink each .fp-doc-body font until its content fits the cell —
  /// both axes checked because multi-column frames can overflow
  /// horizontally. No-op for frames that aren't laid out. Call after
  /// the target has been rendered (e.g. via Future.delayed).
  static Future<void> autoFitAll(Element root) async {
    final bodies = root.querySelectorAll('.fp-doc-body');
    for (var i = 0; i < bodies.length; i++) {
      final el = bodies.item(i) as HTMLElement?;
      if (el == null ||
          !el.isA<HTMLElement>() ||
          el.clientHeight <= 0 ||
          el.hasAttribute('data-fp-fixed')) {
        continue;
      }
      var px = 10.5;
      while (px > 6.0) {
        el.style.fontSize = '${px}px';
        if (el.scrollHeight <= el.clientHeight + 1 &&
            el.scrollWidth <= el.clientWidth + 1) {
          break;
        }
        px -= 0.6;
      }
      el.style.fontSize = '${px}px';
    }
  }
}
