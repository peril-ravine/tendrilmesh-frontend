library tendrilmesh_design;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart';
import 'package:tendrilmesh_shared/tendrilmesh_shared.dart';
import 'package:tendrilmesh_shared/presentation/sections/client_portal_common.dart';

void main() {
  final appLogger = AppLogger()
    ..setLevel(TendrilMeshLogger.INFO)
    ..addTransport(WebLogTransport());
  locator.register<AppLogger>(appLogger);
  TendrilMeshLogger.attach(appLogger);
  DesignApp().init().catchError((error, stackTrace) {
    TendrilMeshLogger.error('Failed to initialize Design', error, stackTrace);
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
  late FlatplanEditor _fpEditor;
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
    _fpEditor = FlatplanEditor(
      api: _api,
      allDocs: () => _docs,
      rerender: () {
        final h = document.getElementById('app') as HTMLElement?;
        if (h != null && _lastUser != null) _rerender(h);
      },
      status: _status,
      reloadIssue: _loadIssue,
    );

    // Deep link — /design?issue={slug} opens that issue's flatplan.
    try {
      final q = Uri.base.queryParameters;
      if (q['issue'] != null) _issueSlug = q['issue'];
    } catch (_) {}

    final host =
        (document.getElementById('app') as HTMLElement?) ?? document.body!;
    host.textContent = '';
    (document.body as HTMLElement).style.backgroundColor = '#f4f4f4';
    (document.body as HTMLElement).style.color = '#262626';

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
      // Clear the "Loading Design…" placeholder — _renderShell only
      // appends, it doesn't reset host content.
      host.textContent = '';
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
      'padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(0,0,0,0.20);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;';

  void _status(String msg, [bool isErr = false]) {
    final host = document.getElementById('app') as HTMLElement?;
    host?.querySelector('.design-status')?.remove();
    if (host == null) return;
    host.append(_el('div', text: msg, className: 'design-status')
      ..style.cssText =
          'position:fixed;bottom:1rem;left:50%;transform:translateX(-50%);'
          'padding:0.5rem 1rem;border-radius:8px;font-size:0.82rem;'
          'background:${isErr ? '#8c2f22' : '#3d5a3a'};color:#f4f4f4;'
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
    if (_issueSlug == null ||
        !_issues.any((i) => '${i['slug']}' == _issueSlug)) {
      _issueSlug = _issues.isEmpty ? null : '${_issues.first['slug']}';
    }
    await _loadIssue();
  }

  Future<void> _loadIssue() async {
    if (_issueSlug == null) {
      _issue = null;
      return;
    }
    _issue = await _api.getJson('/pencraft/issues/$_issueSlug');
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
    final btn = _el('button', className: 'tendrilmesh-btn', text: 'Sign in');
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
          'display:flex;align-items:center;gap:1rem;flex-wrap:wrap;padding:0.75rem 1.25rem;border-bottom:1px solid rgba(0,0,0,0.12);';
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
          'display:flex;border:1px solid rgba(0,0,0,0.25);border-radius:6px;overflow:hidden;';
    for (final (label, fold) in [
      ('Pages', false),
      ('Fold (sheets)', true),
    ]) {
      final active = _fold == fold;
      final vb = _el('button', text: label)
        ..style.cssText =
            'font-size:0.75rem;padding:0.28rem 0.7rem;border:none;cursor:pointer;'
            '${active ? 'background:#3f3f46;color:#f4f4f4;' : 'background:transparent;color:inherit;opacity:0.65;'}';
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
        className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: 'Print / PDF')
      ..style.cssText = 'font-size:0.78rem;';
    printBtn.onClick.listen((_) => _guard(() => _print()));
    head.append(printBtn);
    final foldPrintBtn = _el('button',
        className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: 'Print fold order')
      ..style.cssText = 'font-size:0.78rem;';
    foldPrintBtn.title =
        'Print in press order: each sheet\'s front then back (1,12,2,11…)';
    foldPrintBtn.onClick.listen((_) => _guard(() => _print(duplex: true)));
    head.append(foldPrintBtn);

    final editBtn = _el('button',
        className: 'tendrilmesh-btn tendrilmesh-btn-sm',
        text: _fpEditor.editing ? 'Done editing' : 'Edit layout')
      ..style.cssText = 'font-size:0.78rem;';
    editBtn.onClick.listen((_) {
      if (_fpEditor.editing) {
        _fpEditor.close();
      } else {
        _fpEditor.editing = true;
      }
      _rerender(host);
    });
    head.append(editBtn);
    if (!_fpEditor.editing && _issueSlug != null) {
      final linkBtn = _el('button',
          className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: 'Copy link')
        ..style.cssText = 'font-size:0.78rem;';
      linkBtn.title = 'Copy a link that opens this flatplan directly';
      linkBtn.onClick.listen((_) async {
        final url = Uri.base.replace(queryParameters: {
          'issue': _issueSlug!,
        }).toString();
        try {
          await window.navigator.clipboard.writeText(url).toDart;
          _status('Flatplan link copied.');
        } catch (_) {
          _status('Could not copy — link: $url', true);
        }
      });
      head.append(linkBtn);
    }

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
                className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: 'Retry')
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

    if (_fpEditor.editing) {
      _fpEditor.pane(body, '${_issue!['slug']}', _issue!, fp);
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

    final docs = Flatplan.docLookup(_docs, _issue ?? {});
    if (_fold) {
      body.append(Flatplan.foldView(pages, docs, fp));
    } else {
      var pi = 0;
      for (final p in pages.whereType<Map>()) {
        final sh = Flatplan.sheet(
            p.cast<String, dynamic>(), docs, fp, index: pi++);
        FlatplanExport.attachButtons(sh, fp, status: _status);
        body.append(sh);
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
    final docs = Flatplan.docLookup(_docs, _issue ?? {});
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
}
