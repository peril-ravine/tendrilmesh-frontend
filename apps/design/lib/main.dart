library trellis_design;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import 'package:trellis_shared/presentation/sections/client_portal_common.dart';

void main() {
  final appLogger = AppLogger()
    ..setLevel(TrellisLogger.INFO)
    ..addTransport(WebLogTransport());
  locator.register<AppLogger>(appLogger);
  TrellisLogger.attach(appLogger);
  DesignApp().init().catchError((error, stackTrace) {
    TrellisLogger.error('Failed to initialize Design', error, stackTrace);
  });
}

/// Design — the flatplan viewer (I.2 M1). Read-only rendering of an
/// issue's flatplan JSON: pages or folded physical sheets, typeset
/// doc frames, asset frames, print/PDF proofs in page or press order.
/// Auth-gated like Office; editing stays in Office until the canvas
/// work lands.
class DesignApp {
  late ApiClient _api;
  late AuthService _auth;
  Map<String, dynamic>? _lastUser;

  List<Map<String, dynamic>> _issues = [];
  Map<String, dynamic>? _issue;
  List<Map<String, dynamic>> _docs = [];
  String? _issueSlug;
  bool _fold = false;
  String? _loadError;

  static const _sheetPresets = <String, Map<String, dynamic>>{
    'bmh_fold': {'label': 'BMH fold — 17″×23″', 'w': 17.0, 'h': 23.0, 'unit': 'in'},
    'letter': {'label': 'Letter — 8.5″×11″', 'w': 8.5, 'h': 11.0, 'unit': 'in'},
    'tabloid': {'label': 'Tabloid — 11″×17″', 'w': 11.0, 'h': 17.0, 'unit': 'in'},
    'legal': {'label': 'Legal — 8.5″×14″', 'w': 8.5, 'h': 14.0, 'unit': 'in'},
    'square': {'label': 'Square — 7.6″', 'w': 7.6, 'h': 7.6, 'unit': 'in'},
  };

  static const _defaultFlatplan = <String, dynamic>{
    'size': 'bmh_fold',
    'sheet': {'w': 17.0, 'h': 23.0, 'unit': 'in', 'label': 'BMH fold'},
    'pages': <dynamic>[],
  };

  Future<void> init() async {
    final apiUrl = document
            .querySelector('meta[name="api-url"]')
            ?.getAttribute('content') ??
        '';
    _api = ApiClient(baseUrl: apiUrl);
    _api.initializeFromStorage();
    _api.onUnauthorized = _handleUnauthorized;
    locator.register<ApiClient>(_api);
    _auth = AuthService(_api);
    _auth.initializeFromStorage();

    final host =
        (document.getElementById('app') as HTMLElement?) ?? document.body!;
    host.textContent = '';
    (document.body as HTMLElement).style.backgroundColor = '#f5efe3';
    (document.body as HTMLElement).style.color = '#2b2118';

    final token = window.localStorage.getItem('auth_token');
    Map<String, dynamic>? user;
    if (token != null && token.isNotEmpty) {
      try {
        user = await _auth.getCurrentUser();
      } catch (_) {
        final raw = window.localStorage.getItem('current_user');
        if (raw != null) {
          user = jsonDecode(raw) as Map<String, dynamic>;
        }
      }
    }

    if (user == null) {
      _renderGate(host);
    } else {
      host.append(_el('div',
              text: 'Loading Design…', className: 'office-shell')
        ..style.cssText =
            'padding:3rem 1.5rem;text-align:center;opacity:0.7;');
      try {
        await _loadAll();
      } catch (e) {
        _loadError = '$e';
      }
      _renderShell(host, user);
    }
  }

  void _handleUnauthorized() {
    _api.clearTokens();
    window.localStorage.removeItem('current_user');
    final host = document.getElementById('app') as HTMLElement?;
    if (host != null) {
      host.textContent = '';
      _renderGate(host);
    }
  }

  // ---------- helpers ----------

  HTMLElement _el(String tag, {String? className, String? text}) {
    final el = document.createElement(tag) as HTMLElement;
    if (className != null) el.className = className;
    if (text != null) el.textContent = text;
    return el;
  }

  static String _inputStyle() =>
      'padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(112,86,60,0.35);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;';

  void _status(String msg, [bool isErr = false]) {
    final host = document.getElementById('app') as HTMLElement?;
    host?.querySelector('.design-status')?.remove();
    if (host == null) return;
    host.append(_el('div', text: msg, className: 'design-status')
      ..style.cssText =
          'position:fixed;bottom:1rem;left:50%;transform:translateX(-50%);'
          'padding:0.5rem 1rem;border-radius:8px;font-size:0.82rem;'
          'background:${isErr ? '#8c2f22' : '#3d5a3a'};color:#f5efe4;'
          'box-shadow:0 2px 10px rgba(0,0,0,0.25);z-index:60;');
    Timer(const Duration(seconds: 4), () {
      host.querySelector('.design-status')?.remove();
    });
  }

  String _kindLabel(String k) => switch (k) {
        'article' => 'Article',
        'artwork' => 'Artwork',
        'letter' => 'Letter',
        'photo' => 'Photo',
        'column' => 'Column',
        'want_ad' => 'Want ad',
        'crossword' => 'Crossword',
        'doodle' => 'Doodle',
        _ => 'Other',
      };

  String _statusName(String s) => switch (s) {
        'in_review' => 'in review',
        'approved' => 'approved',
        'published' => 'published',
        _ => 'draft',
      };

  // ---------- data ----------

  Future<void> _loadAll() async {
    final issues = await _api.getJson('/pencraft/issues');
    _issues = ((issues['issues'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    final docs = await _api.getJson('/pencraft/docs');
    _docs = ((docs['docs'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    _issueSlug ??= _issues.isEmpty ? null : '${_issues.first['slug']}';
    await _loadIssue();
  }

  Future<void> _loadIssue() async {
    if (_issueSlug == null) {
      _issue = null;
      return;
    }
    _issue = await _api.getJson('/pencraft/issues/$_issueSlug');
  }

  // ---------- sheet geometry ----------

  ({double w, double h, String label}) _sheetInfo(Map<String, dynamic> fp) {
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
        return (w: w * f, h: h * f, label: '${sh['label'] ?? 'Custom sheet'}');
      }
    }
    final p = _sheetPresets['${fp['size'] ?? 'bmh_fold'}'] ??
        _sheetPresets['letter']!;
    return (
      w: (p['w'] as num).toDouble(),
      h: (p['h'] as num).toDouble(),
      label: '${p['label']}',
    );
  }

  double _sheetRatio(Map<String, dynamic> fp) {
    final s = _sheetInfo(fp);
    return s.w / s.h;
  }

  /// Slug → doc lookup across the doc list and the issue's resolved
  /// items, for flatplan frame previews.
  Map<String, Map<String, dynamic>> _docLookup() {
    final out = <String, Map<String, dynamic>>{};
    for (final d in _docs) {
      out['${d['slug']}'] = d;
    }
    for (final r in ((_issue?['resolved'] as List?) ?? const [])) {
      if (r is Map) out['${r['slug']}'] = r.cast<String, dynamic>();
    }
    return out;
  }

  // ---------- render ----------

  void _renderGate(HTMLElement host) {
    final wrap = _el('div', className: 'office-shell')
      ..style.cssText =
          'max-width:520px;margin:12vh auto;padding:0 1.5rem;text-align:center;';
    wrap
      ..append(_el('h1', text: 'Design')
        ..style.cssText = 'font-size:1.6rem;margin-bottom:0.5rem;')
      ..append(_el('p',
              text: 'The flatplan workspace — proof sheets and press '
                  'order for the next edition. Sign in to continue.')
          ..style.cssText = 'opacity:0.7;margin-bottom:1.5rem;');
    final btn = _el('button', className: 'trellis-btn', text: 'Sign in');
    btn.onClick.listen((_) => showPortalSignIn());
    wrap.append(btn);
    host.append(wrap);
  }

  void _rerender(HTMLElement host) {
    host.textContent = '';
    _renderShell(host, _lastUser!);
  }

  void _renderShell(HTMLElement host, Map<String, dynamic> user) {
    _lastUser = user;
    final wrap = _el('div', className: 'office-shell design-shell')
      ..style.cssText =
          'display:flex;flex-direction:column;min-height:100vh;';

    final head = _el('header')
      ..style.cssText =
          'display:flex;align-items:center;gap:1rem;flex-wrap:wrap;padding:0.75rem 1.25rem;border-bottom:1px solid rgba(112,86,60,0.2);';
    head.append(_el('strong', text: 'Design')
      ..style.cssText = 'font-size:1.1rem;');

    final issueSel = document.createElement('select') as HTMLSelectElement
      ..style.cssText = _inputStyle() + 'max-width:300px;';
    for (final i in _issues) {
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = '${i['slug']}'
        ..text = '${i['title']}${i['status'] == 'released' ? ' (released)' : ''}';
      if ('${i['slug']}' == _issueSlug) opt.selected = true;
      issueSel.append(opt);
    }
    issueSel.onChange.listen((_) async {
      _issueSlug = issueSel.value;
      _loadError = null;
      try {
        await _loadIssue();
      } catch (e) {
        _loadError = '$e';
      }
      _rerender(host);
    });
    head.append(issueSel);

    // Pages / Fold switcher
    final viewSeg = _el('div')
      ..style.cssText =
          'display:flex;border:1px solid rgba(112,86,60,0.4);border-radius:6px;overflow:hidden;';
    for (final (label, fold) in [
      ('Pages', false),
      ('Fold (sheets)', true),
    ]) {
      final active = _fold == fold;
      final vb = _el('button', text: label)
        ..style.cssText =
            'font-size:0.75rem;padding:0.28rem 0.7rem;border:none;cursor:pointer;'
            '${active ? 'background:#7a4a21;color:#f5efe4;' : 'background:transparent;color:inherit;opacity:0.65;'}';
      vb.onClick.listen((_) {
        _fold = fold;
        _rerender(host);
      });
      viewSeg.append(vb);
    }
    viewSeg.title =
        'Pages: each flatplan page as a sheet face · Fold: physical sheets with front/back pairing';
    head.append(viewSeg);
    head.append(_el('span')..style.cssText = 'flex:1;');

    final printBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Print / PDF')
      ..style.cssText = 'font-size:0.78rem;';
    printBtn.onClick.listen((_) => _guard(() => _print()));
    head.append(printBtn);
    final foldPrintBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Print fold order')
      ..style.cssText = 'font-size:0.78rem;';
    foldPrintBtn.title =
        'Print in press order: each sheet\'s front then back (1,12,2,11…)';
    foldPrintBtn.onClick.listen((_) => _guard(() => _print(duplex: true)));
    head.append(foldPrintBtn);

    wrap.append(head);

    final body = _el('div')
      ..style.cssText = 'flex:1;padding:1rem 1.25rem;';
    wrap.append(body);
    host.append(wrap);

    if (_loadError != null) {
      body.append(_el('div')
        ..style.cssText =
            'padding:0.75rem 1rem;border:1px solid crimson;border-radius:8px;color:crimson;font-size:0.85rem;margin-bottom:1rem;'
        ..append(_el('span', text: 'Could not load: $_loadError'))
        ..append(_el('button',
                className: 'trellis-btn trellis-btn-sm', text: 'Retry')
            ..style.cssText = 'margin-left:0.75rem;font-size:0.78rem;'
            ..onClick.listen((_) async {
              _loadError = null;
              try {
                await _loadAll();
              } catch (e) {
                _loadError = '$e';
              }
              _rerender(host);
            })));
      return;
    }

    if (_issue == null) {
      body.append(_el('p', text: 'Select an issue above.')
        ..style.cssText = 'opacity:0.65;font-size:0.9rem;');
      return;
    }

    final fp = ((_issue!['flatplan'] as Map?)?.cast<String, dynamic>()) ??
        Map<String, dynamic>.from(_defaultFlatplan);
    final pages = (fp['pages'] as List?) ?? const [];
    if (pages.isEmpty) {
      body.append(_el('p',
              text: 'This issue has no flatplan pages yet — lay it out in Office.')
          ..style.cssText = 'opacity:0.65;font-size:0.9rem;');
      return;
    }
    final sheetLabel = _sheetInfo(fp).label;
    body.append(_el('p',
            text: '${_issue!['title'] ?? ''} · $sheetLabel · ${pages.length} page${pages.length == 1 ? '' : 's'}')
        ..style.cssText = 'font-size:0.8rem;opacity:0.6;margin-bottom:0.75rem;');

    final docs = _docLookup();
    if (_fold) {
      body.append(_foldView(pages, docs, fp));
    } else {
      var pi = 0;
      for (final p in pages.whereType<Map>()) {
        body.append(_sheet(p.cast<String, dynamic>(), docs, fp, index: pi++));
      }
    }
    Future.delayed(const Duration(milliseconds: 150),
        () => _autoFitAll(body));
  }

  Future<void> _guard(Future<void> Function() fn) async {
    try {
      await fn();
    } catch (e) {
      _status('Error: $e', true);
    }
  }

  // ---------- flatplan rendering ----------

  HTMLElement _sheet(Map<String, dynamic> page,
      Map<String, Map<String, dynamic>> docs, Map<String, dynamic> fp,
      {int? index}) {
    final sheet = _el('div')
      ..style.cssText =
          'position:relative;width:min(620px,92%);aspect-ratio:${_sheetRatio(fp)};background:#fff;color:#222;border:1px solid rgba(112,86,60,0.4);border-radius:4px;box-shadow:0 2px 14px rgba(0,0,0,0.12);margin:0 auto 1.25rem;overflow:hidden;';
    sheet.append(_el('div',
            text: index == null ? '${page['id'] ?? ''}' : 'Page ${index + 1}')
        ..style.cssText =
            'position:absolute;top:4px;right:8px;font-size:0.65rem;opacity:0.4;');
    for (final f in ((page['frames'] as List?) ?? const [])
        .whereType<Map>()) {
      sheet.append(_frame(f.cast<String, dynamic>(), docs));
    }
    return sheet;
  }

  /// Fold view — BMH pairing: sheet i carries page i on the front and
  /// page N-1-i on the back.
  HTMLElement _foldView(List<dynamic> pages,
      Map<String, Map<String, dynamic>> docs, Map<String, dynamic> fp) {
    final wrap = _el('div');
    final pm = pages
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    final n = pm.length;
    void pair(int i, {required bool withBack}) {
      final card = _el('div')..style.cssText = 'margin:0 auto 1.5rem;max-width:1300px;';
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
        final sh = _sheet(pm[pi], docs, fp, index: pi);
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

  HTMLElement _frame(Map<String, dynamic> f,
      Map<String, Map<String, dynamic>> docs) {
    double pct(String k) {
      final v = f[k];
      return v is num ? v.toDouble() : 0;
    }

    final frame = _el('div')
      ..style.cssText =
          'position:absolute;left:${pct('x')}%;top:${pct('y')}%;width:${pct('w')}%;height:${pct('h')}%;'
          'border:1px dashed rgba(112,86,60,0.45);border-radius:3px;padding:4px;overflow:hidden;'
          'font-size:0.72rem;line-height:1.35;background:rgba(255,255,255,0.6);box-sizing:border-box;'
          'display:flex;flex-direction:column;';
    final type = '${f['type'] ?? 'doc'}';
    frame.append(_el('div', text: type)
      ..style.cssText =
          'font-size:0.58rem;font-weight:700;text-transform:uppercase;opacity:0.5;letter-spacing:0.04em;');

    switch (type) {
      case 'asset':
        final ref = '${f['ref'] ?? ''}';
        if (ref.isNotEmpty) {
          final img = (document.createElement('img') as HTMLImageElement)
            ..src = ref
            ..style.cssText =
                'width:100%;height:calc(100% - 12px);object-fit:cover;border-radius:2px;';
          frame.append(img);
        }
      case 'text':
        frame.append(_el('div',
                text:
                    '${f['text'] ?? ''}${(f['caption'] ?? '').toString().isNotEmpty ? '\n${f['caption']}' : ''}')
            ..style.cssText = 'white-space:pre-wrap;');
      default: // doc
        final ref = '${f['ref'] ?? ''}';
        final doc = docs[ref];
        if (doc == null) {
          frame.append(_el('div', text: '⚠ $ref (not found)')
            ..style.cssText = 'color:crimson;');
        } else {
          final docStatus = _statusName('${doc['status'] ?? 'draft'}');
          final docKind = _kindLabel('${doc['kind'] ?? 'other'}');
          final cols = (f['columns'] as num?)?.toInt() ?? 1;
          frame
            ..append(_el('div', text: '${doc['title'] ?? '(untitled)'}')
              ..style.cssText =
                  'font-weight:700;font-size:0.74rem;margin-bottom:1px;')
            ..append(_el('div', text: '$docKind · $docStatus')
              ..style.cssText =
                  'font-size:0.6rem;opacity:0.55;margin-bottom:2px;');
          var bodyHtml = '${doc['body'] ?? ''}';
          final bf = f['from'], bt = f['to'];
          if (bf != null || bt != null) {
            bodyHtml = _sliceBlocks(bodyHtml,
                (bf as num?)?.toInt(), (bt as num?)?.toInt());
          }
          final bodyDiv = _el('div')..className = 'fp-doc-body';
          bodyDiv.innerHTML = bodyHtml.toJS;
          bodyDiv.style.cssText =
              'flex:1;min-height:0;overflow:hidden;font-size:0.64rem;line-height:1.4;'
              '${cols > 1 ? 'column-count:$cols;column-gap:10px;' : ''}';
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

  /// Slice an HTML fragment to a range of top-level block elements.
  String _sliceBlocks(String html, int? from, int? to) {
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

  /// Shrink each .fp-doc-body font until its content fits the cell.
  Future<void> _autoFitAll(Element root) async {
    final bodies = root.querySelectorAll('.fp-doc-body');
    for (var i = 0; i < bodies.length; i++) {
      final el = bodies.item(i);
      if (el is! HTMLElement || el.clientHeight <= 0) continue;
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

  // ---------- print ----------

  Future<void> _print({bool duplex = false}) async {
    final issue = _issue;
    if (issue == null) return;
    final fp = ((issue['flatplan'] as Map?)?.cast<String, dynamic>()) ??
        Map<String, dynamic>.from(_defaultFlatplan);
    final allPages = ((fp['pages'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    if (allPages.isEmpty) {
      _status('Nothing to print — the flatplan has no pages.', true);
      return;
    }
    final pages = <Map<String, dynamic>>[];
    if (duplex) {
      final n = allPages.length;
      for (var i = 0; i < n; i++) {
        final b = n - 1 - i;
        if (b <= i) break;
        pages.add(allPages[i]);
        pages.add(allPages[b]);
      }
      if (n.isOdd) pages.add(allPages[n ~/ 2]);
    } else {
      pages.addAll(allPages);
    }
    final docs = _docLookup();
    final info = _sheetInfo(fp);

    final pageStyle = _el('style')
      ..textContent = '@page{size:${info.w}in ${info.h}in;margin:0;}';
    document.head?.append(pageStyle);

    final root = _el('div')..className = 'flatplan-print';
    for (final pm in pages) {
      final sheet = _el('div')
        ..className = 'fp-sheet'
        ..style.cssText =
            'position:relative;width:${info.w}in;aspect-ratio:${info.w / info.h};'
            'background:#fff;color:#222;border:1px solid #ccc;overflow:hidden;';
      for (final f in ((pm['frames'] as List?) ?? const [])
          .whereType<Map>()) {
        sheet.append(_frame(f.cast<String, dynamic>(), docs));
      }
      root.append(sheet);
    }
    document.body?.append(root);

    root.style.display = 'block';
    root.style.position = 'fixed';
    root.style.left = '-10000px';
    root.style.top = '0';
    root.style.visibility = 'hidden';
    await _autoFitAll(root);
    root.style.display = '';
    root.style.position = '';
    root.style.left = '';
    root.style.top = '';
    root.style.visibility = '';

    var cleaned = false;
    void cleanup() {
      if (cleaned) return;
      cleaned = true;
      root.remove();
      pageStyle.remove();
    }

    window.addEventListener('afterprint', ((Event _) => cleanup()).toJS);
    Timer(const Duration(seconds: 90), cleanup);
    window.print();
  }
}
