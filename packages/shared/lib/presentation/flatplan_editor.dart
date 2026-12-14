/// Interactive flatplan frame editor — drag/resize frames, props
/// panel, sheet presets, auto-place, page management. Shared by
/// Office and Design; both write the same flatplan JSON via PUT
/// /api/pencraft/issues/{slug}/flatplan.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart';

import '../infrastructure/api_client.dart';
import 'flatplan.dart';
import 'opa/image_picker.dart';

// package:web types erase to JSObject on dart2wasm — `as` after isA()
// is a required retype, not a redundant cast.
// ignore_for_file: unnecessary_cast

class FlatplanEditor {
  FlatplanEditor({
    required this.api,
    required this.allDocs,
    required this.rerender,
    required this.status,
    required this.reloadIssue,
  });

  final ApiClient api;
  final List<Map<String, dynamic>> Function() allDocs;
  final void Function() rerender;
  final void Function(String message, [bool isError]) status;
  final Future<void> Function() reloadIssue;

  bool editing = false;
  Map<String, dynamic>? work;
  List<Map<String, dynamic>>? _templates;
  List<Map<String, dynamic>>? _kits;
  int selPageIndex = -1;
  int selFrameIndex = -1;
  final Set<String> _selIds = {};

  // ---- canvas state: undo/redo, zoom ----
  final List<String> _undo = [];
  final List<String> _redo = [];
  String? _prevSig;
  bool _restoring = false;
  bool _keysBound = false;
  double _zoom = 1.0;

  /// Active pointer drags — rerender requests during a drag are
  /// dropped, because a rebuild detaches the element under the
  /// pointer and kills the gesture. Mouseup always repaints, so
  /// nothing is lost.
  int _dragDepth = 0;

  /// True while a frame drag/resize gesture is in flight — hosts can
  /// use this to defer their own full-view repaints too.
  bool get isDragging => _dragDepth > 0;

  /// rerender(), skipped while a frame drag is in flight.
  void requestRerender() {
    if (_dragDepth > 0) return;
    rerender();
  }

  /// Leave edit mode and discard any unsaved working copy.
  void close() {
    editing = false;
    work = null;
    selPageIndex = -1;
    selFrameIndex = -1;
    _selIds.clear();
    _undo.clear();
    _redo.clear();
    _prevSig = null;
    _restoring = false;
    _zoom = 1.0;
    _dragDepth = 0;
  }

  /// Snapshot tracking for undo/redo. Called at the top of pane(): the
  /// previous signature is the pre-mutation state, so each entry into
  /// pane() with changed work pushes one undo step. Restores set
  /// [_restoring] so they don't push themselves.
  void _trackWork(Map<String, dynamic> work) {
    final sig = jsonEncode(work);
    if (_restoring) {
      _restoring = false;
    } else if (_prevSig != null && _prevSig != sig) {
      _undo.add(_prevSig!);
      if (_undo.length > 50) _undo.removeAt(0);
      _redo.clear();
    }
    _prevSig = sig;
  }

  void _restoreWork(String sig) {
    _restoring = true;
    work = (jsonDecode(sig) as Map).cast<String, dynamic>();
    selPageIndex = -1;
    selFrameIndex = -1;
    _selIds.clear();
    requestRerender();
  }

  void _undoStep() {
    if (_undo.isEmpty) return;
    _redo.add(jsonEncode(work));
    if (_redo.length > 50) _redo.removeAt(0);
    _restoreWork(_undo.removeLast());
  }

  void _redoStep() {
    if (_redo.isEmpty) return;
    _undo.add(jsonEncode(work!));
    if (_undo.length > 50) _undo.removeAt(0);
    _restoreWork(_redo.removeLast());
  }

  /// Ctrl/Cmd+Z, Ctrl+Shift+Z, Ctrl+Y while editing; Ctrl+wheel zoom.
  void _bindCanvasKeys() {
    if (_keysBound) return;
    _keysBound = true;
    document.addEventListener('keydown', ((KeyboardEvent e) {
      if (!editing || work == null) return;
      // Arrow keys nudge the frame selection — skipped while typing
      // in a field so text editing keeps its caret movement.
      final tgt = e.target;
      final inField = tgt.isA<HTMLElement>() &&
          (tgt.isA<HTMLInputElement>() ||
              tgt.isA<HTMLTextAreaElement>() ||
              tgt.isA<HTMLSelectElement>() ||
              (tgt as HTMLElement)
                      .closest('[contenteditable="true"]') !=
                  null);
      if (!inField) {
        final step = e.shiftKey ? 0.1 : 0.5;
        switch (e.key) {
          case 'ArrowLeft':
            e.preventDefault();
            _nudgeSelected(-step, 0);
            return;
          case 'ArrowRight':
            e.preventDefault();
            _nudgeSelected(step, 0);
            return;
          case 'ArrowUp':
            e.preventDefault();
            _nudgeSelected(0, -step);
            return;
          case 'ArrowDown':
            e.preventDefault();
            _nudgeSelected(0, step);
            return;
        }
      }
      final mod = e.ctrlKey || e.metaKey;
      if (!mod) return;
      final k = e.key.toLowerCase();
      if (k == 'z' && e.shiftKey) {
        e.preventDefault();
        _redoStep();
      } else if (k == 'z') {
        e.preventDefault();
        _undoStep();
      } else if (k == 'y') {
        e.preventDefault();
        _redoStep();
      } else if (k == '=' || k == '+') {
        e.preventDefault();
        _setZoom(_zoom + 0.1);
      } else if (k == '-' || k == '_') {
        e.preventDefault();
        _setZoom(_zoom - 0.1);
      }
    }).toJS);
    document.addEventListener('wheel', ((WheelEvent e) {
      if (!editing || !(e.ctrlKey || e.metaKey)) return;
      e.preventDefault();
      _setZoom(_zoom + (e.deltaY < 0 ? 0.1 : -0.1));
    }).toJS, AddEventListenerOptions(passive: false));
  }

  void _setZoom(double z) {
    _zoom = z.clamp(0.25, 2.5);
    _zoom = (_zoom * 10).round() / 10;
    requestRerender();
  }

  /// Keyboard accessibility: arrow keys move the selected frame(s) on
  /// the primary page by [dx]/[dy] percent, clamped to the sheet.
  /// Shift gives 0.1% fine steps; plain arrows step 0.5%.
  void _nudgeSelected(double dx, double dy) {
    final w = work;
    if (w == null || selPageIndex < 0) return;
    final pages = ((w['pages'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    if (selPageIndex >= pages.length) return;
    final frames = ((pages[selPageIndex]['frames'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    final primary = selFrameIndex >= 0 && selFrameIndex < frames.length
        ? frames[selFrameIndex]
        : null;
    var moved = false;
    for (final fr in frames) {
      if (fr != primary && !_selIds.contains('${fr['id']}')) continue;
      final fw = (fr['w'] as num?)?.toDouble() ?? 10;
      final fh = (fr['h'] as num?)?.toDouble() ?? 10;
      final nx = (((fr['x'] as num?)?.toDouble() ?? 0) + dx)
          .clamp(0.0, 100.0 - fw);
      final ny = (((fr['y'] as num?)?.toDouble() ?? 0) + dy)
          .clamp(0.0, 100.0 - fh);
      if (nx != (fr['x'] as num?)?.toDouble() ||
          ny != (fr['y'] as num?)?.toDouble()) {
        fr['x'] = nx;
        fr['y'] = ny;
        moved = true;
      }
    }
    if (moved) requestRerender();
  }

  static String _inputStyle() =>
      'padding:0.4rem 0.55rem;border-radius:6px;border:1px solid rgba(0,0,0,0.35);background:transparent;color:inherit;font:inherit;font-size:0.85rem;box-sizing:border-box;';

  static HTMLElement _el(String tag, {String? className, String? text}) {
    final el = document.createElement(tag) as HTMLElement;
    if (className != null) el.className = className;
    if (text != null) el.textContent = text;
    return el;
  }

  Future<void> _guard(Future<void> Function() fn) async {
    try {
      await fn();
    } catch (err) {
      status('Error: $err', true);
    }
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

  /// Saved flatplan templates (name + validated flatplan JSON).
  Future<void> _loadTemplates() async {
    try {
      final res = await api.getJson('/pencraft/flatplan-templates');
      _templates = (res['templates'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
    } catch (e) {
      status('Could not load flatplan templates: $e', true);
      _templates = const [];
    }
  }

  /// Saved brand kits (name + style preset).
  Future<void> _loadKits() async {
    try {
      final res = await api.getJson('/pencraft/brand-kits');
      _kits = (res['brand_kits'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
    } catch (e) {
      status('Could not load brand kits: $e', true);
      _kits = const [];
    }
  }

  // ---------- flatplan frame editing ----------

  /// Interactive frame-editing mode: drag to move, corner handle to
  /// resize, props panel for the selected frame, add/remove pages and
  /// frames. Works on this.work; Save PUTs the whole document.
  /// [toolsLeft] puts the layers panel on the left of the canvas;
  /// [fill] lets the canvas grow to fill the pane height (focus mode).
  HTMLElement pane(HTMLElement pane, String slug,
      Map<String, dynamic> issue, Map<String, dynamic> fp,
      {bool toolsLeft = false, bool fill = false}) {
    if (this.work == null) {
      this.work =
          (jsonDecode(jsonEncode(fp)) as Map).cast<String, dynamic>();
      _undo.clear();
      _redo.clear();
      _prevSig = null;
      _restoring = false;
      _selIds.clear();
    }
    final work = this.work!;
    _trackWork(work);
    _bindCanvasKeys();
    final pages = (work['pages'] as List?) ?? <dynamic>[];
    final docs = Flatplan.docLookup(allDocs(), issue);


    List<Map<String, dynamic>> workPages() => pages
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();

    Map<String, dynamic>? selFrame() {
      final ps = workPages();
      if (selPageIndex < 0 ||
          selPageIndex >= ps.length ||
          selFrameIndex < 0) {
        return null;
      }
      final fs = (ps[selPageIndex]['frames'] as List?) ?? const [];
      if (selFrameIndex >= fs.length) return null;
      final f = fs[selFrameIndex];
      return f is Map ? f.cast<String, dynamic>() : null;
    }

    // ---- toolbar ----
    final bar = _el('div')
      ..style.cssText =
          'display:flex;gap:0.4rem;align-items:center;flex-wrap:wrap;margin-bottom:0.6rem;';
    bar.append(_el('span',
            text: 'Drag frames to move · corner handle resizes · click to edit · arrows nudge')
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
      requestRerender();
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
          requestRerender();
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
        requestRerender();
      });
      bar.append(unitSel);
    }

    for (final t in ['doc', 'asset', 'text', 'shape']) {
      final b = _el('button',
          className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: '+ $t')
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
          'w': t == 'doc' ? 40.0 : (t == 'shape' ? 22.0 : 35.0),
          'h': t == 'doc' ? 60.0 : (t == 'shape' ? 22.0 : 30.0),
          if (t == 'text') 'text': 'Text',
          if (t == 'shape') 'shape': 'rect',
        };
        fs.add(frame);
        page['frames'] = fs;
        selPageIndex = ps.length - 1;
        selFrameIndex = fs.length - 1;
        requestRerender();
      });
      bar.append(b);
    }
    final autoBtn = _el('button',
        className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: 'Auto-place docs')
      ..style.cssText = 'font-size:0.72rem;';
    autoBtn.title =
        'Place issue documents not yet on the flatplan, in assembly order';
    autoBtn.onClick.listen((_) {
      final placed = _autoPlaceDocs(workPages(), work, issue);
      if (placed == 0) {
        status('Nothing to place — all issue documents are already framed.');
      } else {
        status('Placed $placed document(s) — Save flatplan to keep.');
      }
      requestRerender();
    });
    bar.append(autoBtn);

    // ---- templates: apply a saved layout or store the current one ----
    if (_templates == null) {
      unawaited(_loadTemplates().then((_) => requestRerender()));
    }
    final tplSel = document.createElement('select') as HTMLSelectElement
      ..style.cssText = '${_inputStyle()}font-size:0.78rem;max-width:11rem;';
    tplSel.append((document.createElement('option') as HTMLOptionElement)
      ..value = ''
      ..text = 'Templates…');
    for (final t in _templates ?? const <Map<String, dynamic>>[]) {
      tplSel.append((document.createElement('option') as HTMLOptionElement)
        ..value = '${t['slug']}'
        ..text = '${t['name'] ?? t['slug']}');
    }
    tplSel.onChange.listen((_) {
      final slug = tplSel.value;
      if (slug.isEmpty) return;
      final t = (_templates ?? const <Map<String, dynamic>>[])
          .firstWhere((e) => '${e['slug']}' == slug,
              orElse: () => const <String, dynamic>{});
      final fp = t['flatplan'];
      if (fp is Map) {
        // Swap the working copy in place — `pages` is captured above and
        // must stay the same list object workPages() reads.
        final copy =
            (jsonDecode(jsonEncode(fp)) as Map).cast<String, dynamic>();
        work
          ..clear()
          ..addAll(copy);
        final tp = (copy['pages'] as List?) ?? <dynamic>[];
        pages
          ..clear()
          ..addAll(tp);
        work['pages'] = pages;
        selPageIndex = -1;
        selFrameIndex = -1;
        status('Template applied — Save flatplan to keep.');
      }
      requestRerender();
    });
    bar.append(tplSel);
    final tplSave = _el('button',
        className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: 'Save as template')
      ..style.cssText = 'font-size:0.72rem;';
    tplSave.title = 'Store the current layout as a reusable template';
    tplSave.onClick.listen((_) {
      final name = window.prompt('Template name', 'Untitled template');
      if (name == null || name.trim().isEmpty) return;
      _guard(() async {
        await api.postJson('/pencraft/flatplan-templates',
            body: {'name': name.trim(), 'flatplan': work});
        _templates = null;
        status('Template saved.');
        requestRerender();
      });
    });
    bar.append(tplSave);
    final tplDel = _el('button',
        className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: '✕ template')
      ..style.cssText = 'font-size:0.72rem;';
    tplDel.title = 'Delete the selected template (admin only)';
    tplDel.onClick.listen((_) {
      final slug = tplSel.value;
      if (slug.isEmpty) {
        status('Pick a template in the dropdown first.');
        return;
      }
      final t = (_templates ?? const <Map<String, dynamic>>[])
          .firstWhere((e) => '${e['slug']}' == slug,
              orElse: () => const <String, dynamic>{});
      final name = '${t['name'] ?? slug}';
      if (!window.confirm('Delete template "$name"?')) return;
      _guard(() async {
        await api.delete('/pencraft/flatplan-templates/$slug');
        _templates = null;
        status('Template deleted.');
        requestRerender();
      });
    });
    bar.append(tplDel);
    final addPage = _el('button',
        className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: '+ page')
      ..style.cssText = 'font-size:0.72rem;';
    addPage.onClick.listen((_) {
      final ps = workPages();
      ps.add({
        'id': 'p${DateTime.now().millisecondsSinceEpoch}',
        'frames': <dynamic>[],
      });
      work['pages'] = ps;
      requestRerender();
    });
    bar.append(addPage);

    // ---- canvas controls: undo/redo + zoom ----
    for (final (label, fn, tip) in [
      ('↶ undo', _undoStep, 'Undo (Ctrl+Z)'),
      ('↷ redo', _redoStep, 'Redo (Ctrl+Shift+Z)'),
    ]) {
      final b = _el('button',
          className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: label)
        ..style.cssText = 'font-size:0.72rem;'
        ..title = tip;
      (b as HTMLButtonElement).disabled =
          (_undo.isEmpty && label.contains('undo')) ||
              (_redo.isEmpty && label.contains('redo'));
      b.onClick.listen((_) => fn());
      bar.append(b);
    }
    final zoomOut = _el('button',
        className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: '−')
      ..style.cssText = 'font-size:0.72rem;';
    zoomOut.onClick.listen((_) => _setZoom(_zoom - 0.1));
    bar.append(zoomOut);
    bar.append(_el('span', text: '${(_zoom * 100).round()}%')
      ..style.cssText = 'font-size:0.75rem;opacity:0.7;min-width:2.6rem;text-align:center;');
    final zoomIn = _el('button',
        className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: '+')
      ..style.cssText = 'font-size:0.72rem;';
    zoomIn.onClick.listen((_) => _setZoom(_zoom + 0.1));
    bar.append(zoomIn);
    final zoomFit = _el('button',
        className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: 'fit')
      ..style.cssText = 'font-size:0.72rem;';
    zoomFit.title = 'Reset zoom to 100%';
    zoomFit.onClick.listen((_) => _setZoom(1.0));
    bar.append(zoomFit);

    bar.append(_el('span')..style.cssText = 'flex:1;');
    final save = _el('button', className: 'tendrilmesh-btn', text: 'Save flatplan')
      ..style.cssText = 'font-size:0.85rem;';
    save.onClick.listen((_) => _guard(() async {
          await api.putJson('/pencraft/issues/$slug/flatplan',
              body: work.cast<String, dynamic>());
          close();
          await reloadIssue();
          status('Flatplan saved.');
          requestRerender();
        }));
    final cancel = _el('button', className: 'tendrilmesh-btn', text: 'Cancel')
      ..style.cssText = 'font-size:0.85rem;opacity:0.7;';
    cancel.onClick.listen((_) {
      close();
      requestRerender();
    });
    bar..append(save)..append(cancel);
    pane.append(bar);

    // ---- canvas: zoomed sheet + side pane (props + layers) ----
    // The selected frame's properties used to render as a full-width
    // strip above the canvas, eating a third of the vertical space.
    // They now share a side column with the layers panel.
    final ps = workPages();
    if (ps.isEmpty) {
      pane.append(_el('p', text: 'No pages — add one above.')
        ..style.cssText = 'opacity:0.65;font-size:0.9rem;');
      return pane;
    }

    final side = _el('div')
      ..style.cssText =
          'width:${fill ? 320 : 270}px;flex-shrink:0;min-height:0;'
          'display:flex;flex-direction:column;gap:0.9rem;overflow-y:auto;'
          '${fill ? 'height:100%;' : 'position:sticky;top:0;max-height:75vh;'}';
    final sel = selFrame();
    if (sel != null) {
      final props = _flatplanProps(sel, docs, workPages(), requestRerender,
          pinnedMedia: _flatplanPinnedMedia(issue, workPages(), docs));
      props.style.marginBottom = '0';
      side.append(props);
    }
    side.append(_layersPanel(ps, work, requestRerender, fill: fill));

    final body = _el('div')
      ..style.cssText =
          'display:flex;gap:0.9rem;align-items:${fill ? 'stretch' : 'flex-start'};'
          '${fill ? 'flex:1;min-height:0;' : ''}';
    final canvas = _el('div')
      ..style.cssText =
          'flex:1;min-width:0;min-height:0;overflow:auto;'
          '${fill ? 'max-height:none;' : 'max-height:75vh;'}'
          'border:1px solid rgba(0,0,0,0.2);border-radius:8px;padding:0.6rem;';
    final scaled = _el('div')
      ..style.cssText =
          'transform:scale($_zoom);transform-origin:top left;'
          'width:${(100 / _zoom).toStringAsFixed(1)}%;';
    for (var pi = 0; pi < ps.length; pi++) {
      scaled.append(_flatplanSheetEdit(
          ps[pi], docs, work, pi, workPages(), requestRerender));
    }
    canvas.append(scaled);
    if (toolsLeft) {
      body.append(side);
      body.append(canvas);
    } else {
      body.append(canvas);
      body.append(side);
    }
    pane.append(body);
    Future.delayed(const Duration(milliseconds: 150),
        () => Flatplan.autoFitAll(pane));
    return pane;
  }

  /// Right-hand layers panel: frames listed top-most first per page.
  /// Click selects, ▲▼ reorder within the page (z-order), ✕ deletes.
  HTMLElement _layersPanel(List<Map<String, dynamic>> ps,
      Map<String, dynamic> work, void Function() rerender,
      {bool fill = false}) {
    String glyph(String t) => switch (t) {
          'doc' => '¶',
          'asset' => '▣',
          'text' => 'T',
          'shape' => '◆',
          _ => '·',
        };
    // Fills its parent side column — scrolling/positioning is handled
    // by that column, not here.
    final panel = _el('div')
      ..style.cssText =
          'width:100%;flex-shrink:0;'
          'border:1px solid rgba(0,0,0,0.25);border-radius:8px;padding:0.5rem 0.6rem;'
          'font-size:0.78rem;background:rgba(0,0,0,0.04);';
    panel.append(_el('div', text: 'Layers')
      ..style.cssText =
          'font-weight:700;font-size:0.8rem;margin-bottom:0.35rem;');
    for (var pi = 0; pi < ps.length; pi++) {
      final fs = ((ps[pi]['frames'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
      if (fs.isEmpty) continue;
      panel.append(_el('div', text: 'Page ${pi + 1}')
        ..style.cssText =
            'font-size:0.66rem;font-weight:700;opacity:0.55;'
            'text-transform:uppercase;letter-spacing:0.05em;'
            'margin:0.55rem 0 0.15rem;');
      for (var fi = fs.length - 1; fi >= 0; fi--) {
        final f = fs[fi];
        final sel = selPageIndex == pi && selFrameIndex == fi;
        final row = _el('div')
          ..style.cssText =
              'display:flex;align-items:center;gap:0.2rem;padding:0.18rem 0.3rem;'
              'border-radius:4px;cursor:pointer;'
              '${sel ? 'background:rgba(43,108,176,0.16);' : ''}';
        row.append(_el('span', text: glyph('${f['type']}'))
          ..style.cssText = 'width:0.95rem;text-align:center;opacity:0.65;');
        final raw = '${f['caption'] ?? f['text'] ?? f['ref'] ?? ''}';
        final label = raw.isEmpty
            ? '${f['type'] ?? '?'}'
            : '${f['type']}: ${raw.length > 20 ? '${raw.substring(0, 20)}…' : raw}';
        row.append(_el('span', text: label)
          ..style.cssText =
              'flex:1;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;');
        void mini(String t, void Function() fn) {
          final b = _el('button', text: t)
            ..style.cssText =
                'border:none;background:transparent;cursor:pointer;'
                'font-size:0.62rem;padding:0 0.12rem;opacity:0.55;line-height:1;';
          b.onClick.listen((MouseEvent e) {
            e.stopPropagation();
            fn();
          });
          row.append(b);
        }

        // fi indexes the frames list in page order; later = on top.
        mini('▲', () {
          if (fi >= fs.length - 1) return;
          final arr = (ps[pi]['frames'] as List).toList();
          final i = arr.indexWhere((e) =>
              e is Map && '${e['id']}' == '${f['id']}');
          if (i < 0 || i >= arr.length - 1) return;
          arr.insert(i + 1, arr.removeAt(i));
          ps[pi]['frames'] = arr;
          requestRerender();
        });
        mini('▼', () {
          if (fi <= 0) return;
          final arr = (ps[pi]['frames'] as List).toList();
          final i = arr.indexWhere((e) =>
              e is Map && '${e['id']}' == '${f['id']}');
          if (i <= 0) return;
          arr.insert(i - 1, arr.removeAt(i));
          ps[pi]['frames'] = arr;
          requestRerender();
        });
        mini('✕', () {
          if (!window.confirm('Delete this frame?')) return;
          final arr = (ps[pi]['frames'] as List)
              .whereType<Map>()
              .map((e) => e.cast<String, dynamic>())
              .where((e) => '${e['id']}' != '${f['id']}')
              .toList();
          _selIds.remove('${f['id']}');
          ps[pi]['frames'] = arr;
          if (selPageIndex == pi) {
            if (selFrameIndex == fi) {
              selFrameIndex = -1;
            } else if (selFrameIndex > fi) {
              selFrameIndex--;
            }
          }
          requestRerender();
        });
        row.onClick.listen((_) {
          selPageIndex = pi;
          selFrameIndex = fi;
          requestRerender();
        });
        panel.append(row);
      }
    }
    return panel;
  }

  /// Property inputs for the selected frame; 'change' events commit
  /// straight into this.work then rerender.
  HTMLElement _flatplanProps(Map<String, dynamic> f,
      Map<String, Map<String, dynamic>> docs,
      List<Map<String, dynamic>> workPages,
      void Function() rerender,
      {List<String> pinnedMedia = const []}) {
    final card = _el('div')
      ..style.cssText =
          'border:1px solid rgba(0,0,0,0.35);border-radius:8px;padding:0.6rem 0.8rem;margin-bottom:0.9rem;background:rgba(0,0,0,0.05);';
    card.append(_el('div', text: 'Frame ${f['id'] ?? ''}')
      ..style.cssText = 'font-size:0.8rem;font-weight:700;margin-bottom:0.45rem;');

    void commit(void Function() fn) {
      fn();
      requestRerender();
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
    for (final t in ['doc', 'asset', 'text', 'shape']) {
      typeSel.append((document.createElement('option') as HTMLOptionElement)
        ..value = t
        ..text = t
        ..selected = t == '${f['type'] ?? 'doc'}');
    }
    typeSel.onChange.listen((_) => commit(() {
          f['type'] = typeSel.value;
          if (!['text', 'shape'].contains(typeSel.value) &&
              f['ref'] == null) {
            f['ref'] = '';
          }
        }));
    typeRow.append(typeSel);
    card.append(typeRow);

    // Shape kind (shape frames only)
    if ('${f['type'] ?? 'doc'}' == 'shape') {
      final kindRow = _el('div')
        ..style.cssText =
            'display:flex;gap:0.5rem;align-items:center;margin-bottom:0.45rem;';
      kindRow.append(_el('span', text: 'shape')
        ..style.cssText = 'font-size:0.78rem;opacity:0.65;width:44px;');
      final kindSel =
          (document.createElement('select') as HTMLSelectElement)
            ..style.cssText = _inputStyle();
      for (final k in ['rect', 'ellipse']) {
        kindSel.append(
            (document.createElement('option') as HTMLOptionElement)
              ..value = k
              ..text = k
              ..selected = k == '${f['shape'] ?? 'rect'}');
      }
      kindSel.onChange.listen(
          (_) => commit(() => f['shape'] = kindSel.value));
      kindRow.append(kindSel);
      card.append(kindRow);
    }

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
          className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: '🖼 Library…')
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

      // Headline — opt-in doc title above the body. Off = content only.
      final hlRow = _el('label')
        ..style.cssText =
            'display:flex;gap:0.45rem;align-items:center;font-size:0.78rem;'
            'opacity:0.75;margin-bottom:0.45rem;cursor:pointer;';
      final hlCb = document.createElement('input') as HTMLInputElement
        ..type = 'checkbox';
      hlCb.checked = f['headline'] == true;
      hlCb.onChange.listen((_) => commit(() {
            if (hlCb.checked) {
              f['headline'] = true;
            } else {
              f.remove('headline');
            }
          }));
      hlRow
        ..append(hlCb)
        ..append(_el('span',
            text: 'headline — print the document title above the body'));
      card.append(hlRow);
    }

    // Caption (doc/asset) or text body / shape label
    if (type == 'text' || type == 'shape') {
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

    // ---- style ----
    HTMLElement styleRow(String label, HTMLElement input) {
      final row = _el('div')
        ..style.cssText =
            'display:flex;gap:0.5rem;align-items:center;margin-bottom:0.4rem;';
      row.append(_el('span', text: label)
        ..style.cssText =
            'font-size:0.78rem;opacity:0.65;width:44px;flex-shrink:0;');
      input.style.flex = '1';
      input.style.minWidth = '0';
      row.append(input);
      return row;
    }

    void bindText(HTMLInputElement inp, String key, String placeholder) {
      inp
        ..type = 'text'
        ..value = '${f[key] ?? ''}'
        ..placeholder = placeholder
        ..style.cssText = _inputStyle();
      inp.onChange.listen((_) => commit(() {
            final v = inp.value.trim();
            if (v.isEmpty) {
              f.remove(key);
            } else {
              f[key] = v;
            }
          }));
    }

    void bindSelect(HTMLSelectElement sel, String key,
        List<(String, String)> options, String blankLabel) {
      sel.style.cssText = _inputStyle();
      sel.append((document.createElement('option') as HTMLOptionElement)
        ..value = ''
        ..text = blankLabel
        ..selected = '${f[key] ?? ''}'.isEmpty);
      final cur = '${f[key] ?? ''}';
      var hasCur = cur.isEmpty;
      for (final (v, label) in options) {
        if (v == cur) hasCur = true;
        sel.append((document.createElement('option') as HTMLOptionElement)
          ..value = v
          ..text = label
          ..selected = v == cur);
      }
      if (!hasCur) {
        sel.append((document.createElement('option') as HTMLOptionElement)
          ..value = cur
          ..text = cur
          ..selected = true);
      }
      sel.onChange.listen((_) => commit(() {
            if (sel.value.isEmpty) {
              f.remove(key);
            } else {
              f[key] = sel.value;
            }
          }));
    }

    card.append(_el('div', text: 'style')
      ..style.cssText =
          'font-size:0.72rem;font-weight:700;opacity:0.6;margin:0.3rem 0 0.35rem;');

    // bg applies to every frame type.
    final bgI = (document.createElement('input') as HTMLInputElement);
    bindText(bgI, 'bg', '#hex / color / blank = default');
    card.append(styleRow('bg', bgI));

    if (type != 'asset') {
      final colorI = (document.createElement('input') as HTMLInputElement);
      bindText(colorI, 'color', '#hex / color / blank = ink');
      card.append(styleRow('color', colorI));

      // Free-text font-family — any CSS family works (installed fonts,
      // or add a webfont). Datalist offers common presets.
      final fontI = document.createElement('input') as HTMLInputElement;
      bindText(fontI, 'font',
          'font-family — e.g. Georgia, serif (blank = theme)');
      fontI.setAttribute('list', 'fp-font-suggestions');
      card.append(styleRow('font', fontI));
      final dl = document.createElement('datalist');
      dl.id = 'fp-font-suggestions';
      for (final fam in const [
        'Georgia, serif',
        'Times New Roman, serif',
        'Garamond, serif',
        'Palatino, serif',
        'Arial, sans-serif',
        'Helvetica, sans-serif',
        'Verdana, sans-serif',
        'Trebuchet MS, sans-serif',
        'Futura, sans-serif',
        'Optima, sans-serif',
        'Courier New, monospace',
      ]) {
        dl.append((document.createElement('option') as HTMLOptionElement)
          ..value = fam);
      }
      card.append(dl);

      final sizeI = (document.createElement('input') as HTMLInputElement)
        ..type = 'number'
        ..min = '4'
        ..max = '200'
        ..step = '1'
        ..placeholder = type == 'doc' ? 'auto-fit' : 'px'
        ..value = f['size'] == null ? '' : '${f['size']}'
        ..style.cssText = _inputStyle();
      sizeI.onChange.listen((_) => commit(() {
            final v = double.tryParse(sizeI.value);
            if (v == null || sizeI.value.trim().isEmpty) {
              f.remove('size');
            } else {
              f['size'] = v.clamp(4.0, 200.0);
            }
          }));
      card.append(styleRow('size', sizeI));

      if (type == 'text') {
        final alignSel =
            (document.createElement('select') as HTMLSelectElement);
        bindSelect(alignSel, 'align', const [
          ('left', 'left'),
          ('center', 'center'),
          ('right', 'right'),
          ('justify', 'justify'),
        ], 'default align');
        card.append(styleRow('align', alignSel));
      }
    }

    // ---- brand kit: apply a saved style preset to this frame ----
    if (_kits == null) {
      unawaited(_loadKits().then((_) => requestRerender()));
    }
    final kitRow = _el('div')
      ..style.cssText =
          'display:flex;gap:0.35rem;align-items:center;margin:0.45rem 0 0.6rem;';
    final kitSel = (document.createElement('select') as HTMLSelectElement)
      ..style.cssText = '${_inputStyle()}flex:1;min-width:0;font-size:0.78rem;';
    kitSel.append((document.createElement('option') as HTMLOptionElement)
      ..value = ''
      ..text = 'Brand kit…');
    for (final k in _kits ?? const <Map<String, dynamic>>[]) {
      kitSel.append((document.createElement('option') as HTMLOptionElement)
        ..value = '${k['slug']}'
        ..text = '${k['name'] ?? k['slug']}');
    }
    kitRow.append(kitSel);
    final kitApply = _el('button',
        className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: 'Apply')
      ..style.cssText = 'font-size:0.72rem;flex-shrink:0;';
    kitApply.onClick.listen((_) {
      final slug = kitSel.value;
      if (slug.isEmpty) {
        status('Pick a brand kit first.');
        return;
      }
      final kit = (_kits ?? const <Map<String, dynamic>>[])
          .firstWhere((e) => '${e['slug']}' == slug,
              orElse: () => const <String, dynamic>{});
      final st = kit['style'];
      if (st is Map) {
        commit(() {
          for (final e in st.entries) {
            final v = '${e.value ?? ''}'.trim();
            if (v.isEmpty) {
              f.remove(e.key);
            } else {
              f[e.key] = e.value;
            }
          }
        });
        status('Brand kit applied.');
      }
    });
    kitRow.append(kitApply);
    final kitSave = _el('button',
        className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: 'Save as kit')
      ..style.cssText = 'font-size:0.72rem;flex-shrink:0;';
    kitSave.title = 'Store this frame\'s style as a reusable brand kit';
    kitSave.onClick.listen((_) {
      final name = window.prompt('Brand kit name', 'Untitled kit');
      if (name == null || name.trim().isEmpty) return;
      final style = <String, dynamic>{};
      for (final k in ['color', 'bg', 'font', 'size', 'align']) {
        if (f[k] != null) style[k] = f[k];
      }
      _guard(() async {
        await api.postJson('/pencraft/brand-kits',
            body: {'name': name.trim(), 'style': style});
        _kits = null;
        status('Brand kit saved.');
        requestRerender();
      });
    });
    kitRow.append(kitSave);
    card.append(kitRow);

    // Z-order — frames render in array order, later = on top.
    final zRow = _el('div')
      ..style.cssText =
          'display:flex;gap:0.4rem;margin-bottom:0.45rem;';
    for (final (label, dir) in [('Send back', -1), ('Bring forward', 1)]) {
      final b = _el('button',
          className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: label)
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

    // ---- align / distribute (shift+click selects multiple) ----
    final selCount = _selectedFrames(workPages).length;
    if (selCount > 0) {
      final alignRow = _el('div')
        ..style.cssText =
            'display:flex;flex-wrap:wrap;gap:0.3rem;margin:0.5rem 0 0.4rem;'
            'align-items:center;';
      alignRow.append(_el('span',
              text: selCount > 1 ? 'align $selCount' : 'align')
        ..style.cssText = 'font-size:0.72rem;opacity:0.6;width:52px;');
      for (final (label, mode) in [
        ('left', 'left'), ('h-center', 'centerX'), ('right', 'right'),
        ('top', 'top'), ('v-center', 'middleY'), ('bottom', 'bottom'),
      ]) {
        final b = _el('button',
            className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: label)
          ..style.cssText = 'font-size:0.68rem;padding:0.2rem 0.45rem;';
        b.onClick.listen((_) => commit(() => _alignFrames(mode, workPages)));
        alignRow.append(b);
      }
      card.append(alignRow);
      final distRow = _el('div')
        ..style.cssText =
            'display:flex;flex-wrap:wrap;gap:0.3rem;margin-bottom:0.4rem;'
            'align-items:center;';
      distRow.append(_el('span', text: 'distribute')
        ..style.cssText = 'font-size:0.72rem;opacity:0.6;width:52px;');
      for (final (label, mode) in [
        ('⇹ horizontal', 'distX'), ('⇵ vertical', 'distY'),
      ]) {
        final b = _el('button',
            className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: label)
          ..style.cssText = 'font-size:0.68rem;padding:0.2rem 0.45rem;'
          '${selCount < 3 ? 'opacity:0.4;' : ''}';
        (b as HTMLButtonElement).disabled = selCount < 3;
        b.onClick.listen((_) => commit(() => _alignFrames(mode, workPages)));
        distRow.append(b);
      }
      card.append(distRow);
    }

    // ---- group: selected frames on this page move together ----
    final grpRow = _el('div')
      ..style.cssText =
          'display:flex;flex-wrap:wrap;gap:0.3rem;margin-bottom:0.4rem;'
          'align-items:center;';
    grpRow.append(_el('span', text: 'group')
      ..style.cssText = 'font-size:0.72rem;opacity:0.6;width:52px;');
    final grpBtn = _el('button',
        className: 'tendrilmesh-btn tendrilmesh-btn-sm',
        text: selCount > 1 ? 'Group $selCount selected' : 'Group')
      ..style.cssText =
          'font-size:0.68rem;padding:0.2rem 0.45rem;${selCount < 2 ? 'opacity:0.4;' : ''}';
    (grpBtn as HTMLButtonElement).disabled = selCount < 2;
    grpBtn.title =
        'Frames in a group drag together (same page only)';
    grpBtn.onClick.listen((_) => commit(() {
          final gid = 'g${DateTime.now().millisecondsSinceEpoch}';
          for (final fr in _selectedFrames(workPages)) {
            fr['group'] = gid;
          }
        }));
    grpRow.append(grpBtn);
    final curGrp = '${f['group'] ?? ''}';
    if (curGrp.isNotEmpty) {
      final unBtn = _el('button',
          className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: 'Ungroup')
        ..style.cssText = 'font-size:0.68rem;padding:0.2rem 0.45rem;';
      unBtn.onClick.listen((_) => commit(() {
            for (final p in workPages) {
              final fs = ((p['frames'] as List?) ?? const [])
                  .whereType<Map>()
                  .map((e) => e.cast<String, dynamic>());
              for (final fr in fs) {
                if ('${fr['group']}' == curGrp) fr.remove('group');
              }
            }
          }));
      grpRow.append(unBtn);
      grpRow.append(_el('span', text: 'moves together')
        ..style.cssText = 'font-size:0.68rem;opacity:0.5;');
    }
    card.append(grpRow);

    // Delete frame
    final del = _el('button',
        className: 'tendrilmesh-btn tendrilmesh-btn-sm', text: 'Delete frame')
      ..style.cssText = 'font-size:0.75rem;color:crimson;margin-top:0.5rem;';
    del.onClick.listen((_) => commit(() {
          for (final p in workPages) {
            final fs =
                ((p['frames'] as List?) ?? const []).toList();
            fs.removeWhere((e) =>
                e is Map && '${e['id']}' == '${f['id']}');
            p['frames'] = fs;
          }
          _selIds.remove('${f['id']}');
          selPageIndex = -1;
          selFrameIndex = -1;
        }));
    card.append(del);
    return card;
  }

  /// Frames participating in align/distribute: everything in
  /// [_selIds] on the primary page, plus the primary frame itself.
  List<Map<String, dynamic>> _selectedFrames(
      List<Map<String, dynamic>> workPages) {
    if (selPageIndex < 0 || selPageIndex >= workPages.length) {
      return const [];
    }
    final fs = ((workPages[selPageIndex]['frames'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList();
    return fs
        .where((fr) =>
            _selIds.contains('${fr['id']}') || fs.indexOf(fr) == selFrameIndex)
        .toList();
  }

  /// Align/distribute selected frames on the primary page. One frame
  /// aligns to the page box (0–100%); several align to their own
  /// bounding box. distX/distY need at least 3 frames.
  void _alignFrames(String mode,
      List<Map<String, dynamic>> workPages) {
    final targets = _selectedFrames(workPages);
    if (targets.isEmpty) return;
    if (mode.startsWith('dist') && targets.length < 3) {
      status('Distribute needs 3+ selected frames on one page.');
      return;
    }
    double v(Map<String, dynamic> f, String k) {
      final x = f[k];
      return x is num ? x.toDouble() : 0;
    }

    if (mode == 'distX' || mode == 'distY') {
      final horizontal = mode == 'distX';
      final sorted = targets.toList()
        ..sort((a, b) => v(a, horizontal ? 'x' : 'y')
            .compareTo(v(b, horizontal ? 'x' : 'y')));
      final pos = horizontal ? 'x' : 'y';
      final size = horizontal ? 'w' : 'h';
      final first = v(sorted.first, pos);
      final last = v(sorted.last, pos) + v(sorted.last, size);
      final totalSize =
          sorted.fold<double>(0, (a, f) => a + v(f, size));
      final gap = (last - first - totalSize) / (sorted.length - 1);
      var cursor = first;
      for (final f in sorted) {
        f[pos] = cursor;
        cursor += v(f, size) + gap;
      }
    } else {
      double bx, by, bw, bh;
      if (targets.length == 1) {
        bx = 0;
        by = 0;
        bw = 100;
        bh = 100;
      } else {
        bx = targets.map((f) => v(f, 'x')).reduce((a, b) => a < b ? a : b);
        by = targets.map((f) => v(f, 'y')).reduce((a, b) => a < b ? a : b);
        final ex = targets
            .map((f) => v(f, 'x') + v(f, 'w'))
            .reduce((a, b) => a > b ? a : b);
        final ey = targets
            .map((f) => v(f, 'y') + v(f, 'h'))
            .reduce((a, b) => a > b ? a : b);
        bw = ex - bx;
        bh = ey - by;
      }
      for (final f in targets) {
        final w = v(f, 'w'), h = v(f, 'h');
        switch (mode) {
          case 'left':
            f['x'] = bx;
          case 'centerX':
            f['x'] = bx + (bw - w) / 2;
          case 'right':
            f['x'] = bx + bw - w;
          case 'top':
            f['y'] = by;
          case 'middleY':
            f['y'] = by + (bh - h) / 2;
          case 'bottom':
            f['y'] = by + bh - h;
        }
        f['x'] = (f['x'] as num).clamp(0.0, 100.0 - w);
        f['y'] = (f['y'] as num).clamp(0.0, 100.0 - h);
      }
    }
    requestRerender();
  }

  /// Sheet in edit mode: frames are positioned from this.work and
  /// get drag/resize/select handlers. [pi] is the page index.
  HTMLElement _flatplanSheetEdit(Map<String, dynamic> page,
      Map<String, Map<String, dynamic>> docs, Map<String, dynamic> fp,
      int pi, List<Map<String, dynamic>> workPages,
      void Function() rerender) {
    final frames = (page['frames'] as List?) ?? const [];
    final sheet = _el('div')
      ..style.cssText =
          'position:relative;width:min(620px,92%);aspect-ratio:${Flatplan.sheetRatio(fp)};background:#fff;color:#222;border:1px solid rgba(0,0,0,0.4);border-radius:4px;box-shadow:0 2px 14px rgba(0,0,0,0.12);margin:0 auto 1.25rem;overflow:hidden;';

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
        this.work!['pages'] = workPages;
        selPageIndex = j;
        requestRerender();
      });
      head.append(mv);
    }
    final delPage = _el('button', text: '✕')
      ..style.cssText =
          'margin-left:auto;background:none;border:none;cursor:pointer;font-size:0.7rem;opacity:0.5;color:crimson;';
    delPage.onClick.listen((_) => _guard(() async {
          workPages.removeWhere((p) => p['id'] == page['id']);
          this.work!['pages'] = workPages;
          if (selPageIndex >= workPages.length) {
            selPageIndex = workPages.length - 1;
            selFrameIndex = -1;
          }
          requestRerender();
        }));
    head.append(delPage);
    sheet.append(head);

    for (var fi = 0; fi < frames.length; fi++) {
      final f = frames[fi];
      if (f is! Map) continue;
      final fm = f.cast<String, dynamic>();
      final el = Flatplan.frame(fm, docs);
      el.setAttribute('data-frame-id', '${fm['id']}');
      final selected = pi == selPageIndex && fi == selFrameIndex;
      if (selected) {
        el.style.outline = '2px solid #2b6cb0';
        el.style.outlineOffset = '-1px';
      } else if (_selIds.contains('${fm['id']}')) {
        el.style.outline = '1px dashed #2b6cb0';
        el.style.outlineOffset = '-1px';
      }
      _makeFrameInteractive(el, fm, sheet, pi, fi, rerender,
          siblings: frames
              .whereType<Map>()
              .map((e) => e.cast<String, dynamic>())
              .toList());
      sheet.append(el);
    }
    return sheet;
  }

  /// Drag-to-move / corner-drag-to-resize / click-to-select on a
  /// flatplan frame element. Mutates the frame map live; caller
  /// rerenders on mouseup.
  void _makeFrameInteractive(HTMLElement el, Map<String, dynamic> f,
      HTMLElement sheet, int pi, int fi, void Function() rerender,
      {List<Map<String, dynamic>> siblings = const []}) {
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
      _dragDepth++;
      final sx = e.clientX.toDouble();
      final sy = e.clientY.toDouble();
      final r = sheet.getBoundingClientRect();
      final ox = (f['x'] as num?)?.toDouble() ?? 0;
      final oy = (f['y'] as num?)?.toDouble() ?? 0;
      final ow = (f['w'] as num?)?.toDouble() ?? 10;
      final oh = (f['h'] as num?)?.toDouble() ?? 10;
      var moved = false;

      // Group drag: frames sharing f['group'] on this page move by
      // the same delta. Capture their start geometry once.
      final grpId = '${f['group'] ?? ''}';
      final groupStart = <String, (double, double)>{};
      if (!resize && grpId.isNotEmpty) {
        for (final sib in siblings) {
          if ('${sib['group']}' == grpId) {
            groupStart['${sib['id']}'] = (
              (sib['x'] as num?)?.toDouble() ?? 0,
              (sib['y'] as num?)?.toDouble() ?? 0,
            );
          }
        }
      }

      // Snap to a 1% grid while dragging/resizing — keeps flatplan
      // geometry tidy and the JSON readable. Moving also snaps to
      // smart guides: page edges/center and sibling frame
      // edges/centers, within a 1% threshold, with a guide line shown.
      double snap(double v) => v.roundToDouble();

      List<double> guides(bool horiz) {
        final g = <double>[0, 50, 100];
        final pos = horiz ? 'x' : 'y';
        final size = horiz ? 'w' : 'h';
        for (final sib in siblings) {
          if ('${sib['id']}' == '${f['id']}') continue;
          final sv = (sib[pos] as num?)?.toDouble() ?? 0;
          final sw = (sib[size] as num?)?.toDouble() ?? 0;
          g.add(sv);
          g.add(sv + sw / 2);
          g.add(sv + sw);
        }
        return g;
      }

      final gx = guides(true);
      final gy = guides(false);
      HTMLElement? guideV;
      HTMLElement? guideH;

      // Returns (value, guide position or null). Aligns the frame's
      // leading edge or its center to each guide, whichever is closer.
      (double, double?) guideSnap(double raw, double size, List<double> gs) {
        var bestV = raw.roundToDouble();
        double? bestG;
        var bestD = 1.0;
        for (final g in gs) {
          for (final cand in [g, g - size / 2]) {
            final d = (cand - raw).abs();
            if (d < bestD) {
              bestD = d;
              bestV = cand;
              bestG = g;
            }
          }
        }
        return (bestV, bestG);
      }

      void showGuide(bool vertical, double? g) {
        (vertical ? guideV : guideH)?.remove();
        if (vertical) {
          guideV = null;
        } else {
          guideH = null;
        }
        if (g == null) return;
        final guide = _el('div')
          ..style.cssText = vertical
              ? 'position:absolute;top:0;bottom:0;left:${g}%;width:1px;background:#e53e3e;pointer-events:none;z-index:60;'
              : 'position:absolute;left:0;right:0;top:${g}%;height:1px;background:#e53e3e;pointer-events:none;z-index:60;';
        sheet.append(guide);
        if (vertical) {
          guideV = guide;
        } else {
          guideH = guide;
        }
      }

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
          final w = (f['w'] as num).toDouble();
          final h = (f['h'] as num).toDouble();
          final sxr = guideSnap(ox + dx, w, gx);
          final syr = guideSnap(oy + dy, h, gy);
          f['x'] = sxr.$1.clamp(0.0, 100.0 - w);
          f['y'] = syr.$1.clamp(0.0, 100.0 - h);
          showGuide(true, sxr.$2);
          showGuide(false, syr.$2);
          el.style.left = '${f['x']}%';
          el.style.top = '${f['y']}%';
          if (groupStart.isNotEmpty) {
            final dX = (f['x'] as num).toDouble() - ox;
            final dY = (f['y'] as num).toDouble() - oy;
            for (final sib in siblings) {
              final sid = '${sib['id']}';
              final st = groupStart[sid];
              if (st == null || sid == '${f['id']}') continue;
              final sw = (sib['w'] as num?)?.toDouble() ?? 10;
              final sh = (sib['h'] as num?)?.toDouble() ?? 10;
              sib['x'] = (st.$1 + dX).clamp(0.0, 100.0 - sw);
              sib['y'] = (st.$2 + dY).clamp(0.0, 100.0 - sh);
              final sel = sheet.querySelector(
                  '[data-frame-id="${sib['id']}"]');
              if (sel != null && sel.isA<HTMLElement>()) {
                (sel as HTMLElement).style.left = '${sib['x']}%';
                (sel as HTMLElement).style.top = '${sib['y']}%';
              }
            }
          }
        }
      }

      final moveJs = onMove.toJS;
      late JSFunction upJs;
      void onUp(MouseEvent ev) {
        document.removeEventListener('mousemove', moveJs);
        document.removeEventListener('mouseup', upJs);
        guideV?.remove();
        guideH?.remove();
        _dragDepth--;
        // The unconditional requestRerender() below repaints with
        // the final geometry — covering anything that tried to
        // rerender mid-drag.
        if (moved) {
          requestRerender();
        } else {
          // Plain click selects one; shift+click toggles in the
          // multi-selection used by align/distribute.
          final id = '${f['id']}';
          if (ev.shiftKey) {
            if (_selIds.contains(id)) {
              _selIds.remove(id);
            } else {
              _selIds.add(id);
            }
          } else {
            _selIds
              ..clear()
              ..add(id);
          }
          selPageIndex = pi;
          selFrameIndex = fi;
          requestRerender();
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
