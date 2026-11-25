library trellis_design;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import 'package:trellis_shared/presentation/opa/image_picker.dart';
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
  bool _flatplanFrames = false;
  Map<String, dynamic>? _flatplanWork;
  int _flatplanSelPage = -1;
  int _flatplanSelFrame = -1;
  String? _loadError;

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

    final editBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm',
        text: _flatplanFrames ? 'Done editing' : 'Edit layout')
      ..style.cssText = 'font-size:0.78rem;';
    editBtn.onClick.listen((_) {
      _flatplanFrames = !_flatplanFrames;
      if (!_flatplanFrames) {
        _flatplanWork = null;
        _flatplanSelPage = -1;
        _flatplanSelFrame = -1;
      }
      _rerender(host);
    });
    head.append(editBtn);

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
        Map<String, dynamic>.from(Flatplan.defaultFlatplan);
    final pages = (fp['pages'] as List?) ?? const [];

    if (_flatplanFrames) {
      _flatplanFrameEditor(body, '${_issue!['slug']}', fp);
      return;
    }
    if (pages.isEmpty) {
      body.append(_el('p',
              text: 'This issue has no flatplan pages yet — lay it out in Office.')
          ..style.cssText = 'opacity:0.65;font-size:0.9rem;');
      return;
    }
    final sheetLabel = Flatplan.sheetInfo(fp).label;
    body.append(_el('p',
            text: '${_issue!['title'] ?? ''} · $sheetLabel · ${pages.length} page${pages.length == 1 ? '' : 's'}')
        ..style.cssText = 'font-size:0.8rem;opacity:0.6;margin-bottom:0.75rem;');

    final docs = _docLookup();
    if (_fold) {
      body.append(Flatplan.foldView(pages, docs, fp));
    } else {
      var pi = 0;
      for (final p in pages.whereType<Map>()) {
        body.append(Flatplan.sheet(p.cast<String, dynamic>(), docs, fp, index: pi++));
      }
    }
    Future.delayed(const Duration(milliseconds: 150),
        () => Flatplan.autoFitAll(body));
  }

  Future<void> _guard(Future<void> Function() fn) async {
    try {
      await fn();
    } catch (e) {
      _status('Error: $e', true);
    }
  }

  // ---------- print ----------

  Future<void> _print({bool duplex = false}) async {
    final issue = _issue;
    if (issue == null) return;
    final fp = ((issue['flatplan'] as Map?)?.cast<String, dynamic>()) ??
        Map<String, dynamic>.from(Flatplan.defaultFlatplan);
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
    final info = Flatplan.sheetInfo(fp);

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
        sheet.append(Flatplan.frame(f.cast<String, dynamic>(), docs));
      }
      root.append(sheet);
    }
    document.body?.append(root);

    root.style.display = 'block';
    root.style.position = 'fixed';
    root.style.left = '-10000px';
    root.style.top = '0';
    root.style.visibility = 'hidden';
    await Flatplan.autoFitAll(root);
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

  /// Auto-place issue documents that aren't framed yet, in assembly
  /// order, into a 2×3 grid per sheet. Returns the count placed.
  /// [pages] is the editor's working page list; [work] receives the
  /// updated pages list (new sheets appended as needed).
  int _autoPlaceDocs(List<Map<String, dynamic>> pages,
      Map<String, dynamic> work, Map<String, dynamic> issue) {
    const slotsPerPage = 6;
    final used = <String>{};
    for (final p in pages) {
      for (final f in ((p['frames'] as List?) ?? const [])) {
        if (f is Map && '${f['type']}' == 'doc') {
          final r = '${f['ref'] ?? ''}';
          if (r.isNotEmpty) used.add(r);
        }
      }
    }
    var placed = 0;
    for (final r in ((issue['resolved'] as List?) ?? const [])) {
      if (r is! Map) continue;
      final slug = '${r['slug'] ?? ''}';
      if (slug.isEmpty || slug == 'null' || used.contains(slug)) continue;
      // First page with a free grid slot, else a new sheet.
      Map<String, dynamic>? page;
      var slot = -1;
      for (final p in pages) {
        final n = ((p['frames'] as List?) ?? const []).length;
        if (n < slotsPerPage) {
          page = p;
          slot = n;
          break;
        }
      }
      if (page == null) {
        page = {
          'id': 'p${DateTime.now().millisecondsSinceEpoch}',
          'frames': <dynamic>[],
        };
        pages.add(page);
        slot = 0;
      }
      final col = slot % 2, row = slot ~/ 2;
      final fs = ((page['frames'] as List?) ?? <dynamic>[])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
      fs.add({
        'id': 'f${DateTime.now().millisecondsSinceEpoch}$placed',
        'type': 'doc',
        'ref': slug,
        'x': col == 0 ? 4.0 : 52.0,
        'y': 4.0 + row * 31.0,
        'w': 44.0,
        'h': 28.0,
      });
      page['frames'] = fs;
      used.add(slug);
      placed++;
    }
    if (placed > 0) work['pages'] = pages;
    return placed;
  }

  /// Media URLs attached to docs referenced by this flatplan (or in
  /// the issue), pinned to the top of the asset picker.
  List<String> _flatplanPinnedMedia(Map<String, dynamic> issue,
      List<dynamic> pages, Map<String, Map<String, dynamic>> docs) {
    final urls = <String>[];
    final slugs = <String>{};
    for (final p in pages) {
      if (p is! Map) continue;
      for (final f in ((p['frames'] as List?) ?? const [])) {
        if (f is Map && '${f['type']}' == 'doc') {
          final s = '${f['ref'] ?? ''}';
          if (s.isNotEmpty) slugs.add(s);
        }
      }
    }
    for (final r in ((issue['resolved'] as List?) ?? const [])) {
      if (r is Map) slugs.add('${r['slug']}');
    }
    for (final s in slugs) {
      final d = docs[s];
      if (d == null) continue;
      for (final m in (d['media'] as List?) ?? const []) {
        final u = '${m}';
        if (u.isNotEmpty && u != 'null' && !urls.contains(u)) urls.add(u);
      }
    }
    return urls;
  }

  // ---------- flatplan frame editing ----------

  /// Interactive frame-editing mode: drag to move, corner handle to
  /// resize, props panel for the selected frame, add/remove pages and
  /// frames. Works on _flatplanWork; Save PUTs the whole document.
  HTMLElement _flatplanFrameEditor(HTMLElement pane, String slug,
      Map<String, dynamic> fp) {
    final work = _flatplanWork ??
        (jsonDecode(jsonEncode(fp)) as Map).cast<String, dynamic>();
    _flatplanWork = work;
    final pages = (work['pages'] as List?) ?? <dynamic>[];
    final docs = _docLookup();

    void rerender() => _rerender(
        document.getElementById('app') as HTMLElement);

    List<Map<String, dynamic>> workPages() => pages
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();

    Map<String, dynamic>? selFrame() {
      final ps = workPages();
      if (_flatplanSelPage < 0 ||
          _flatplanSelPage >= ps.length ||
          _flatplanSelFrame < 0) {
        return null;
      }
      final fs = (ps[_flatplanSelPage]['frames'] as List?) ?? const [];
      if (_flatplanSelFrame >= fs.length) return null;
      final f = fs[_flatplanSelFrame];
      return f is Map ? f.cast<String, dynamic>() : null;
    }

    // ---- toolbar ----
    final bar = _el('div')
      ..style.cssText =
          'display:flex;gap:0.4rem;align-items:center;flex-wrap:wrap;margin-bottom:0.6rem;';
    bar.append(_el('span',
            text: 'Drag frames to move · corner handle resizes · click to edit')
        ..style.cssText = 'font-size:0.78rem;opacity:0.65;margin-right:0.4rem;');

    // ---- sheet (layout) controls ----
    bar.append(_el('span', text: 'Sheet')
      ..style.cssText = 'font-size:0.78rem;opacity:0.65;');
    final curSize = '${work['size'] ?? 'bmh_fold'}';
    final isPreset = Flatplan.sheetPresets.containsKey(curSize);
    final sheetSel = document.createElement('select') as HTMLSelectElement
      ..style.cssText = '${_inputStyle()}font-size:0.78rem;padding:0.2rem 0.4rem;';
    for (final e in Flatplan.sheetPresets.entries) {
      final o = document.createElement('option') as HTMLOptionElement
        ..value = e.key
        ..text = '${e.value['label']}'
        ..selected = isPreset && curSize == e.key;
      sheetSel.append(o);
    }
    final customOpt = document.createElement('option') as HTMLOptionElement
      ..value = 'custom'
      ..text = 'Custom size…'
      ..selected = !isPreset;
    sheetSel.append(customOpt);
    sheetSel.onChange.listen((_) {
      final v = sheetSel.value;
      if (v == 'custom') {
        work['size'] = 'custom';
        final sh = (work['sheet'] as Map?)?.cast<String, dynamic>();
        work['sheet'] = {
          'w': (sh?['w'] as num?)?.toDouble() ?? 8.5,
          'h': (sh?['h'] as num?)?.toDouble() ?? 11.0,
          'unit': '${sh?['unit'] ?? 'in'}',
          'label': 'Custom',
        };
      } else {
        work['size'] = v;
        final p = Flatplan.sheetPresets[v]!;
        work['sheet'] = {
          'w': p['w'],
          'h': p['h'],
          'unit': p['unit'],
          'label': p['label'],
        };
      }
      rerender();
    });
    bar.append(sheetSel);

    // Custom w/h/unit inputs — only for non-preset sheets.
    if (!isPreset) {
      final sh = (work['sheet'] as Map?)?.cast<String, dynamic>() ??
          const <String, dynamic>{};
      for (final (key, label, def) in [
        ('w', 'w', 8.5),
        ('h', 'h', 11.0),
      ]) {
        final inp = (document.createElement('input') as HTMLInputElement)
          ..type = 'number'
          ..step = '0.1'
          ..min = '0.1'
          ..value = '${(sh[key] as num?)?.toDouble() ?? def}'
          ..style.cssText =
              '${_inputStyle()}font-size:0.78rem;width:64px;padding:0.2rem 0.35rem;';
        inp.title = 'sheet $label';
        inp.onChange.listen((_) {
          final sheet = ((work['sheet'] as Map?) ?? {})
              .cast<String, dynamic>();
          sheet[key] =
              double.tryParse(inp.value) ?? (sh[key] as num?)?.toDouble() ?? def;
          sheet['unit'] = '${sheet['unit'] ?? 'in'}';
          sheet['label'] = 'Custom';
          work['sheet'] = sheet;
          work['size'] = 'custom';
          rerender();
        });
        bar.append(inp);
      }
      final unitSel = document.createElement('select') as HTMLSelectElement
        ..style.cssText = '${_inputStyle()}font-size:0.78rem;padding:0.2rem 0.4rem;';
      for (final u in ['in', 'mm', 'cm', 'pt', 'px']) {
        final o = document.createElement('option') as HTMLOptionElement
          ..value = u
          ..text = u
          ..selected = '${sh['unit'] ?? 'in'}' == u;
        unitSel.append(o);
      }
      unitSel.onChange.listen((_) {
        final sheet = ((work['sheet'] as Map?) ?? {}).cast<String, dynamic>();
        sheet['unit'] = unitSel.value;
        sheet['label'] = 'Custom';
        work['sheet'] = sheet;
        work['size'] = 'custom';
        rerender();
      });
      bar.append(unitSel);
    }

    for (final t in ['doc', 'asset', 'text']) {
      final b = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: '+ $t')
        ..style.cssText = 'font-size:0.72rem;';
      b.onClick.listen((_) {
        var ps = workPages();
        if (ps.isEmpty) {
          ps = [
            {'id': 'p1', 'frames': <dynamic>[]}
          ];
          work['pages'] = ps;
        }
        final page = ps.last;
        final fs = ((page['frames'] as List?) ?? [])
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList();
        final id = 'f${DateTime.now().millisecondsSinceEpoch}';
        final frame = <String, dynamic>{
          'id': id,
          'type': t,
          'x': 10.0,
          'y': 10.0,
          'w': t == 'doc' ? 40.0 : 35.0,
          'h': t == 'doc' ? 60.0 : 30.0,
          if (t == 'text') 'text': 'Text',
        };
        fs.add(frame);
        page['frames'] = fs;
        _flatplanSelPage = ps.length - 1;
        _flatplanSelFrame = fs.length - 1;
        rerender();
      });
      bar.append(b);
    }
    final autoBtn = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Auto-place docs')
      ..style.cssText = 'font-size:0.72rem;';
    autoBtn.title =
        'Place issue documents not yet on the flatplan, in assembly order';
    autoBtn.onClick.listen((_) {
      final placed = _autoPlaceDocs(workPages(), work, _issue ?? {});
      if (placed == 0) {
        _status('Nothing to place — all issue documents are already framed.');
      } else {
        _status('Placed $placed document(s) — Save flatplan to keep.');
      }
      rerender();
    });
    bar.append(autoBtn);
    final addPage = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: '+ page')
      ..style.cssText = 'font-size:0.72rem;';
    addPage.onClick.listen((_) {
      final ps = workPages();
      ps.add({
        'id': 'p${DateTime.now().millisecondsSinceEpoch}',
        'frames': <dynamic>[],
      });
      work['pages'] = ps;
      rerender();
    });
    bar.append(addPage);
    bar.append(_el('span')..style.cssText = 'flex:1;');
    final save = _el('button', className: 'trellis-btn', text: 'Save flatplan')
      ..style.cssText = 'font-size:0.85rem;';
    save.onClick.listen((_) => _guard(() async {
          await _api.putJson('/pencraft/issues/$slug/flatplan',
              body: work.cast<String, dynamic>());
          _flatplanFrames = false;
          _flatplanWork = null;
          _flatplanSelPage = -1;
          _flatplanSelFrame = -1;
          await _loadIssue();
          _status('Flatplan saved.');
          rerender();
        }));
    final cancel = _el('button', className: 'trellis-btn', text: 'Cancel')
      ..style.cssText = 'font-size:0.85rem;opacity:0.7;';
    cancel.onClick.listen((_) {
      _flatplanFrames = false;
      _flatplanWork = null;
      _flatplanSelPage = -1;
      _flatplanSelFrame = -1;
      rerender();
    });
    bar..append(save)..append(cancel);
    pane.append(bar);

    // ---- selected-frame properties ----
    final sel = selFrame();
    if (sel != null) {
      pane.append(_flatplanProps(sel, docs, workPages(), rerender,
          pinnedMedia: _flatplanPinnedMedia(
              _issue ?? const {}, workPages(), docs)));
    }

    // ---- sheets ----
    final ps = workPages();
    if (ps.isEmpty) {
      pane.append(_el('p', text: 'No pages — add one above.')
        ..style.cssText = 'opacity:0.65;font-size:0.9rem;');
      return pane;
    }
    for (var pi = 0; pi < ps.length; pi++) {
      pane.append(_flatplanSheetEdit(
          ps[pi], docs, work, pi, workPages(), rerender));
    }
    Future.delayed(const Duration(milliseconds: 150),
        () => Flatplan.autoFitAll(pane));
    return pane;
  }

  /// Property inputs for the selected frame; 'change' events commit
  /// straight into _flatplanWork then rerender.
  HTMLElement _flatplanProps(Map<String, dynamic> f,
      Map<String, Map<String, dynamic>> docs,
      List<Map<String, dynamic>> workPages,
      void Function() rerender,
      {List<String> pinnedMedia = const []}) {
    final card = _el('div')
      ..style.cssText =
          'border:1px solid rgba(112,86,60,0.35);border-radius:8px;padding:0.6rem 0.8rem;margin-bottom:0.9rem;background:rgba(112,86,60,0.05);';
    card.append(_el('div', text: 'Frame ${f['id'] ?? ''}')
      ..style.cssText = 'font-size:0.8rem;font-weight:700;margin-bottom:0.45rem;');

    void commit(void Function() fn) {
      fn();
      rerender();
    }

    double numOf(String k) {
      final v = f[k];
      return v is num ? v.toDouble() : 0;
    }

    // Type select
    final typeRow = _el('div')
      ..style.cssText = 'display:flex;gap:0.5rem;align-items:center;margin-bottom:0.45rem;';
    typeRow.append(_el('span', text: 'type')
      ..style.cssText = 'font-size:0.78rem;opacity:0.65;width:34px;');
    final typeSel = (document.createElement('select') as HTMLSelectElement)
      ..style.cssText = _inputStyle();
    for (final t in ['doc', 'asset', 'text']) {
      typeSel.append((document.createElement('option') as HTMLOptionElement)
        ..value = t
        ..text = t
        ..selected = t == '${f['type'] ?? 'doc'}');
    }
    typeSel.onChange.listen((_) => commit(() {
          f['type'] = typeSel.value;
          if (typeSel.value != 'text' && f['ref'] == null) f['ref'] = '';
        }));
    typeRow.append(typeSel);
    card.append(typeRow);

    // Ref picker — doc: dropdown of known docs; asset: URL text input.
    final type = '${f['type'] ?? 'doc'}';
    if (type == 'doc') {
      final refSel = (document.createElement('select') as HTMLSelectElement)
        ..style.cssText = '${_inputStyle()}width:100%;margin-bottom:0.45rem;';
      final sorted = docs.values.toList()
        ..sort((a, b) => '${a['title']}'.compareTo('${b['title']}'));
      var hasCurrent = false;
      for (final d in sorted) {
        final s = '${d['slug']}';
        if (s == '${f['ref'] ?? ''}') hasCurrent = true;
        refSel.append((document.createElement('option') as HTMLOptionElement)
          ..value = s
          ..text = '${d['title'] ?? s}');
      }
      if (!hasCurrent && '${f['ref'] ?? ''}'.isNotEmpty) {
        refSel.append((document.createElement('option') as HTMLOptionElement)
          ..value = '${f['ref']}'
          ..text = '⚠ ${f['ref']} (not in issue/docs)'
          ..selected = true);
      }
      if (refSel.options.length == 0) {
        refSel.append((document.createElement('option') as HTMLOptionElement)
          ..value = ''
          ..text = '(no documents available)');
      }
      refSel.onChange.listen((_) => commit(() => f['ref'] = refSel.value));
      card.append(refSel);
    } else if (type == 'asset') {
      final refRow = _el('div')
        ..style.cssText =
            'display:flex;gap:0.4rem;margin-bottom:0.45rem;';
      final pickBtn = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: '🖼 Library…')
        ..style.cssText = 'font-size:0.75rem;flex-shrink:0;';
      pickBtn.onClick.listen((_) {
        OpaImagePicker.open(
          assetType: 'image',
          pinned: pinnedMedia,
          onSelect: (url) => commit(() => f['ref'] = url),
        );
      });
      refRow.append(pickBtn);
      final refI = (document.createElement('input') as HTMLInputElement)
        ..type = 'text'
        ..value = '${f['ref'] ?? ''}'
        ..placeholder = '…or paste an asset URL'
        ..style.cssText = '${_inputStyle()}flex:1;min-width:0;';
      refI.onChange.listen((_) => commit(() => f['ref'] = refI.value.trim()));
      refRow.append(refI);
      card.append(refRow);
    }

    // Geometry: x y w h
    final geo = _el('div')
      ..style.cssText =
          'display:grid;grid-template-columns:repeat(4,1fr);gap:0.35rem;margin-bottom:0.45rem;';
    for (final k in ['x', 'y', 'w', 'h']) {
      final wrap = _el('label')
        ..style.cssText = 'display:block;font-size:0.68rem;opacity:0.6;';
      wrap.append(document.createTextNode(k));
      final inp = (document.createElement('input') as HTMLInputElement)
        ..type = 'number'
        ..step = '0.5'
        ..value = '${numOf(k)}'
        ..style.cssText = '${_inputStyle()}width:100%;margin-top:0.1rem;';
      inp.onChange.listen((_) => commit(() {
            final v = double.tryParse(inp.value) ?? numOf(k);
            f[k] = v.clamp(0.0, 100.0);
            if (k == 'w' || k == 'h') {
              f[k] = (f[k] as num).clamp(1.0, 100.0);
            }
          }));
      wrap.append(inp);
      geo.append(wrap);
    }
    card.append(geo);

    // Columns (doc frames) — text flow density
    if (type == 'doc') {
      final colsRow = _el('div')
        ..style.cssText =
            'display:flex;gap:0.5rem;align-items:center;margin-bottom:0.45rem;';
      colsRow.append(_el('span', text: 'columns')
        ..style.cssText = 'font-size:0.78rem;opacity:0.65;width:52px;');
      final colsI = (document.createElement('input') as HTMLInputElement)
        ..type = 'number'
        ..min = '1'
        ..max = '6'
        ..step = '1'
        ..value = '${(f['columns'] as num?)?.toInt() ?? 1}'
        ..style.cssText = '${_inputStyle()}width:64px;';
      colsI.onChange.listen((_) => commit(() {
            final v = int.tryParse(colsI.value) ?? 1;
            f['columns'] = v.clamp(1, 6);
          }));
      colsRow.append(colsI);
      card.append(colsRow);

      // Block range — continue a long article in another frame.
      final blkRow = _el('div')
        ..style.cssText =
            'display:flex;gap:0.5rem;align-items:center;margin-bottom:0.45rem;';
      blkRow.append(_el('span', text: 'blocks')
        ..style.cssText = 'font-size:0.78rem;opacity:0.65;width:52px;');
      for (final k in ['from', 'to']) {
        final inp = (document.createElement('input') as HTMLInputElement)
          ..type = 'number'
          ..min = '0'
          ..step = '1'
          ..placeholder = k
          ..value = f[k] == null ? '' : '${f[k]}'
          ..style.cssText = '${_inputStyle()}width:56px;';
        inp.onChange.listen((_) {
          commit(() {
            final v = int.tryParse(inp.value);
            if (v == null || inp.value.trim().isEmpty) {
              f.remove(k);
            } else {
              f[k] = v.clamp(0, 9999);
            }
          });
        });
        blkRow.append(inp);
      }
      blkRow.append(_el('span',
              text: 'top-level blocks (blank = all) — split long articles across frames')
          ..style.cssText = 'font-size:0.68rem;opacity:0.55;flex:1;');
      card.append(blkRow);
    }

    // Caption (doc/asset) or text body
    if (type == 'text') {
      final ta = document.createElement('textarea') as HTMLTextAreaElement
        ..value = '${f['text'] ?? ''}'
        ..rows = 3
        ..style.cssText =
            'width:100%;${_inputStyle()}font-size:0.82rem;resize:vertical;box-sizing:border-box;';
      ta.onChange.listen((_) => commit(() => f['text'] = ta.value));
      card.append(ta);
    }
    final capI = (document.createElement('input') as HTMLInputElement)
      ..type = 'text'
      ..value = '${f['caption'] ?? ''}'
      ..placeholder = 'caption (optional)'
      ..style.cssText =
          '${_inputStyle()}width:100%;margin-top:0.4rem;box-sizing:border-box;';
    capI.onChange.listen((_) => commit(() => f['caption'] = capI.value));
    card.append(capI);

    // Z-order — frames render in array order, later = on top.
    final zRow = _el('div')
      ..style.cssText =
          'display:flex;gap:0.4rem;margin-bottom:0.45rem;';
    for (final (label, dir) in [('Send back', -1), ('Bring forward', 1)]) {
      final b = _el('button',
          className: 'trellis-btn trellis-btn-sm', text: label)
        ..style.cssText = 'font-size:0.72rem;';
      b.onClick.listen((_) => commit(() {
            for (final p in workPages) {
              final fs =
                  ((p['frames'] as List?) ?? const []).toList();
              final idx = fs.indexWhere((e) =>
                  e is Map && '${e['id']}' == '${f['id']}');
              if (idx < 0) continue;
              final to = idx + dir;
              if (to < 0 || to >= fs.length) return;
              fs.insert(to, fs.removeAt(idx));
              p['frames'] = fs;
              return;
            }
          }));
      zRow.append(b);
    }
    card.append(zRow);

    // Delete frame
    final del = _el('button',
        className: 'trellis-btn trellis-btn-sm', text: 'Delete frame')
      ..style.cssText = 'font-size:0.75rem;color:crimson;margin-top:0.5rem;';
    del.onClick.listen((_) => commit(() {
          for (final p in workPages) {
            final fs =
                ((p['frames'] as List?) ?? const []).toList();
            fs.removeWhere((e) =>
                e is Map && '${e['id']}' == '${f['id']}');
            p['frames'] = fs;
          }
          _flatplanSelPage = -1;
          _flatplanSelFrame = -1;
        }));
    card.append(del);
    return card;
  }

  /// Sheet in edit mode: frames are positioned from _flatplanWork and
  /// get drag/resize/select handlers. [pi] is the page index.
  HTMLElement _flatplanSheetEdit(Map<String, dynamic> page,
      Map<String, Map<String, dynamic>> docs, Map<String, dynamic> fp,
      int pi, List<Map<String, dynamic>> workPages,
      void Function() rerender) {
    final frames = (page['frames'] as List?) ?? const [];
    final sheet = _el('div')
      ..style.cssText =
          'position:relative;width:min(620px,92%);aspect-ratio:${Flatplan.sheetRatio(fp)};background:#fff;color:#222;border:1px solid rgba(112,86,60,0.4);border-radius:4px;box-shadow:0 2px 14px rgba(0,0,0,0.12);margin:0 auto 1.25rem;overflow:hidden;';

    final head = _el('div')
      ..style.cssText =
          'position:absolute;top:2px;left:8px;right:60px;font-size:0.65rem;opacity:0.45;display:flex;align-items:center;gap:0.4rem;';
    head.append(_el('span', text: 'page ${pi + 1}')
      ..style.cssText = 'font-weight:700;');
    // Reorder — fold pairing depends on page order.
    for (final (label, dir) in [('◀', -1), ('▶', 1)]) {
      final mv = _el('button', text: label)
        ..style.cssText =
            'background:none;border:none;cursor:pointer;font-size:0.7rem;opacity:0.6;padding:0 2px;';
      mv.onClick.listen((_) {
        final j = pi + dir;
        if (j < 0 || j >= workPages.length) return;
        final tmp = workPages[pi];
        workPages[pi] = workPages[j];
        workPages[j] = tmp;
        _flatplanWork!['pages'] = workPages;
        _flatplanSelPage = j;
        rerender();
      });
      head.append(mv);
    }
    final delPage = _el('button', text: '✕')
      ..style.cssText =
          'margin-left:auto;background:none;border:none;cursor:pointer;font-size:0.7rem;opacity:0.5;color:crimson;';
    delPage.onClick.listen((_) => _guard(() async {
          workPages.removeWhere((p) => p['id'] == page['id']);
          _flatplanWork!['pages'] = workPages;
          if (_flatplanSelPage >= workPages.length) {
            _flatplanSelPage = workPages.length - 1;
            _flatplanSelFrame = -1;
          }
          rerender();
        }));
    head.append(delPage);
    sheet.append(head);

    for (var fi = 0; fi < frames.length; fi++) {
      final f = frames[fi];
      if (f is! Map) continue;
      final fm = f.cast<String, dynamic>();
      final el = Flatplan.frame(fm, docs);
      final selected = pi == _flatplanSelPage && fi == _flatplanSelFrame;
      if (selected) {
        el.style.outline = '2px solid #2b6cb0';
        el.style.outlineOffset = '-1px';
      }
      _makeFrameInteractive(el, fm, sheet, pi, fi, rerender);
      sheet.append(el);
    }
    return sheet;
  }

  /// Drag-to-move / corner-drag-to-resize / click-to-select on a
  /// flatplan frame element. Mutates the frame map live; caller
  /// rerenders on mouseup.
  void _makeFrameInteractive(HTMLElement el, Map<String, dynamic> f,
      HTMLElement sheet, int pi, int fi, void Function() rerender) {
    el.style.cursor = 'move';
    el.style.userSelect = 'none';

    // Resize handle
    final handle = _el('div')
      ..style.cssText =
          'position:absolute;right:0;bottom:0;width:12px;height:12px;cursor:nwse-resize;background:rgba(43,108,176,0.55);border-radius:2px 0 3px 0;';
    el.append(handle);

    void startDrag(MouseEvent e, bool resize) {
      if (e.button != 0) return;
      e.preventDefault();
      final sx = e.clientX.toDouble();
      final sy = e.clientY.toDouble();
      final r = sheet.getBoundingClientRect();
      final ox = (f['x'] as num?)?.toDouble() ?? 0;
      final oy = (f['y'] as num?)?.toDouble() ?? 0;
      final ow = (f['w'] as num?)?.toDouble() ?? 10;
      final oh = (f['h'] as num?)?.toDouble() ?? 10;
      var moved = false;

      // Snap to a 1% grid while dragging/resizing — keeps flatplan
      // geometry tidy and the JSON readable.
      double snap(double v) => v.roundToDouble();

      void onMove(MouseEvent ev) {
        final dx = ((ev.clientX - sx) / r.width) * 100;
        final dy = ((ev.clientY - sy) / r.height) * 100;
        if (dx.abs() > 0.3 || dy.abs() > 0.3) moved = true;
        if (resize) {
          f['w'] = snap((ow + dx).clamp(2.0, 100.0));
          f['h'] = snap((oh + dy).clamp(2.0, 100.0));
          el.style.width = '${f['w']}%';
          el.style.height = '${f['h']}%';
        } else {
          f['x'] = snap((ox + dx).clamp(0.0, 100.0 - (f['w'] as num).toDouble()));
          f['y'] = snap((oy + dy).clamp(0.0, 100.0 - (f['h'] as num).toDouble()));
          el.style.left = '${f['x']}%';
          el.style.top = '${f['y']}%';
        }
      }

      final moveJs = onMove.toJS;
      late JSFunction upJs;
      void onUp(MouseEvent ev) {
        document.removeEventListener('mousemove', moveJs);
        document.removeEventListener('mouseup', upJs);
        if (moved) {
          rerender();
        } else if (pi != _flatplanSelPage || fi != _flatplanSelFrame) {
          _flatplanSelPage = pi;
          _flatplanSelFrame = fi;
          rerender();
        }
      }

      upJs = onUp.toJS;
      document.addEventListener('mousemove', moveJs);
      document.addEventListener('mouseup', upJs);
    }

    el.addEventListener('mousedown', ((MouseEvent e) => startDrag(e, false)).toJS);
    handle.addEventListener('mousedown', ((MouseEvent e) {
      e.stopPropagation();
      startDrag(e, true);
    }).toJS);
  }


}
