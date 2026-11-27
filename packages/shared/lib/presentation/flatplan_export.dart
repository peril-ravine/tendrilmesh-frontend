import 'dart:js_interop';

import 'package:web/web.dart';

import 'flatplan.dart';

/// PNG/SVG export for rendered flatplan sheets.
///
/// Sheets are DOM — the export serializes the sheet element into an
/// SVG <foreignObject> document (full fidelity: typeset text, images,
/// frame styles) then rasterizes through an <img>+canvas for PNG.
/// Same-origin images only; cross-origin assets without CORS will
/// fail the PNG step (SVG still downloads).
class FlatplanExport {
  /// CSS-pixel width used for exports (~8.5in at 96dpi).
  static const double exportWidthPx = 816;

  /// Attach small PNG/SVG buttons to a rendered sheet element.
  /// [status] receives user-facing messages.
  static void attachButtons(
    HTMLElement sheet,
    Map<String, dynamic> fp, {
    void Function(String message, [bool isError])? status,
  }) {
    final bar = document.createElement('div') as HTMLElement
      ..style.cssText =
          'position:absolute;top:6px;left:8px;display:flex;gap:0.3rem;z-index:5;';
    bar.className = 'fp-export-bar';
    for (final (label, kind) in [('PNG', 'png'), ('SVG', 'svg')]) {
      final b = document.createElement('button') as HTMLButtonElement
        ..className = 'trellis-btn trellis-btn-sm'
        ..textContent = label
        ..style.cssText =
            'font-size:0.62rem;padding:0.1rem 0.4rem;opacity:0.85;';
      b.title = 'Download this sheet as $label';
      b.onClick.listen((_) async {
        b.disabled = true;
        try {
          if (kind == 'svg') {
            saveDataUrl(svgDataUrl(sheet, fp),
                'flatplan-${DateTime.now().millisecondsSinceEpoch}.svg');
            status?.call('SVG downloaded.');
          } else {
            final url = await pngDataUrl(sheet, fp);
            if (url == null) {
              status?.call(
                  'PNG export failed — image may be cross-origin.', true);
            } else {
              saveDataUrl(url,
                  'flatplan-${DateTime.now().millisecondsSinceEpoch}.png');
              status?.call('PNG downloaded.');
            }
          }
        } finally {
          b.disabled = false;
        }
      });
      bar.append(b);
    }
    sheet.append(bar);
  }

  /// Sheet geometry at export width.
  static ({double w, double h}) exportSize(Map<String, dynamic> fp) {
    final w = exportWidthPx;
    return (w: w, h: w / Flatplan.sheetRatio(fp));
  }

  /// Standalone SVG markup for [sheetEl] (a Flatplan.sheet element).
  static String sheetSvg(HTMLElement sheetEl, Map<String, dynamic> fp,
      {double scale = 1}) {
    final size = exportSize(fp);
    final clone = sheetEl.cloneNode(true) as HTMLElement;
    clone.style.width = '${size.w}px';
    clone.style.height = '${size.h}px';
    clone.style.margin = '0';
    clone.style.maxWidth = 'none';
    clone.querySelector('.fp-export-bar')?.remove();

    // Images inside the SVG must be absolute + CORS-enabled: the SVG
    // document has an opaque origin, so relative srcs never resolve
    // and non-CORS images taint the canvas (PNG step). The node sends
    // Access-Control-Allow-Origin: * on every response.
    final origin = window.location.origin;
    final imgs = clone.querySelectorAll('img');
    for (var i = 0; i < imgs.length; i++) {
      final img = imgs.item(i) as Element?;
      if (img == null) continue;
      final src = img.getAttribute('src') ?? '';
      if (src.startsWith('/')) {
        img.setAttribute('src', '$origin$src');
      }
      img.setAttribute('crossorigin', 'anonymous');
    }

    var html = (clone.outerHTML as JSString?)?.toDart ?? '';
    html = html.replaceFirst(
        '<div', '<div xmlns="http://www.w3.org/1999/xhtml"');
    // foreignObject content is parsed as XML — HTML void elements
    // (<img>, <br>, …) must self-close or the document is malformed.
    html = html.replaceAllMapped(
        RegExp(
            r'<(area|base|br|col|embed|hr|img|input|link|meta|param|source|track|wbr)(\s[^<>]*?)?/?>',
            caseSensitive: false),
        (m) => '<${m[1]}${m[2] ?? ''} />');
    html = _xmlSafeEntities(html);
    final w = (size.w * scale).round();
    final h = (size.h * scale).round();
    return '<svg xmlns="http://www.w3.org/2000/svg" width="$w" height="$h" '
        'viewBox="0 0 ${size.w.round()} ${size.h.round()}">'
        '<foreignObject width="100%" height="100%">$html</foreignObject>'
        '</svg>';
  }

  static String svgDataUrl(HTMLElement sheetEl, Map<String, dynamic> fp) =>
      'data:image/svg+xml;charset=utf-8,' +
      Uri.encodeComponent(sheetSvg(sheetEl, fp));

  /// Rasterize the sheet to a PNG data URL at 2× export size.
  /// Returns null if the SVG fails to render (e.g. tainted images).
  static Future<String?> pngDataUrl(HTMLElement sheetEl,
      Map<String, dynamic> fp) async {
    final size = exportSize(fp);
    const scale = 2.0;
    final img = document.createElement('img') as HTMLImageElement;
    img.src = _svgDataUrlScaled(sheetEl, fp, scale);
    try {
      await img.decode().toDart;
      final canvas = document.createElement('canvas') as HTMLCanvasElement;
      canvas.width = (size.w * scale).round();
      canvas.height = (size.h * scale).round();
      final ctx = canvas.getContext('2d') as CanvasRenderingContext2D?;
      if (ctx == null) return null;
      ctx.drawImage(
          img, 0, 0, canvas.width.toDouble(), canvas.height.toDouble());
      return canvas.toDataURL('image/png');
    } catch (_) {
      return null;
    }
  }

  /// Named HTML entities that aren't valid in XML (&nbsp;, &mdash;…)
  /// are decoded to literal characters; the five XML entities pass
  /// through, and anything undecodable gets its & escaped.
  static final _entityRe = RegExp(r'&([a-zA-Z][a-zA-Z0-9]+);');
  static const _xmlEntities = {'amp', 'lt', 'gt', 'quot', 'apos'};

  static String _xmlSafeEntities(String html) {
    return html.replaceAllMapped(_entityRe, (m) {
      final name = m[1]!;
      if (_xmlEntities.contains(name)) return m[0]!;
      final tmp = document.createElement('div') as HTMLElement;
      tmp.innerHTML = m[0]!.toJS;
      var decoded = tmp.textContent ?? m[0]!;
      if (decoded.contains('&')) {
        decoded = decoded.replaceAll('&', '&amp;');
      }
      return decoded;
    });
  }

  static String _svgDataUrlScaled(
          HTMLElement sheetEl, Map<String, dynamic> fp, double scale) =>
      'data:image/svg+xml;charset=utf-8,' +
      Uri.encodeComponent(sheetSvg(sheetEl, fp, scale: scale));

  static void saveDataUrl(String dataUrl, String filename) {
    final a = document.createElement('a') as HTMLAnchorElement
      ..href = dataUrl
      ..download = filename;
    document.body?.append(a);
    a.click();
    a.remove();
  }
}
