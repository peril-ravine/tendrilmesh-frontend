library trellis_shared.presentation.opa.ui_kit;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'markdown.dart';

/// Shared DOM/HTML helpers for OPA dashboard views — consolidated port of
/// the PerilRavine dashboard's `ui/dom.dart`, `ui/widgets.dart`, `ui/modal.dart`
/// and `ui/tile.dart`, adapted to package:web and the Trellis design tokens.
class OpaDom {
  OpaDom._();

  static String esc(String? value) => (value ?? '')
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&#39;');

  /// Parse an HTML string into an Element.
  ///
  /// Returns the first *element* child — markup that starts with
  /// whitespace would otherwise yield a text node, which JS-interop casts
  /// don't reject and which breaks downstream `querySelectorAll` calls.
  static web.Element html(String markup) {
    final tpl = web.document.createElement('template') as web.HTMLTemplateElement;
    tpl.innerHTML = markup.toJS;
    final nodes = tpl.content.childNodes;
    for (var i = 0; i < nodes.length; i++) {
      final node = nodes.item(i);
      // nodeType check — `is web.Element` does not reliably discriminate
      // DOM node kinds under dart2wasm, so a leading text node could slip
      // through and break downstream querySelectorAll calls.
      if (node != null && node.nodeType == web.Node.ELEMENT_NODE) {
        return node as web.Element;
      }
    }
    throw StateError('OpaDom.html: markup contained no element');
  }

  /// Read named fields out of a form element (input/select/textarea by name).
  static Map<String, String> readForm(web.Element form) {
    final fields = <String, String>{};
    final inputs = form.querySelectorAll('input, select, textarea');
    for (var i = 0; i < inputs.length; i++) {
      final el = inputs.item(i) as web.Element?;
      if (el == null) continue;
      final name = el.getAttribute('name');
      if (name == null || name.isEmpty) continue;
      final tag = el.tagName.toUpperCase();
      // tagName discrimination — `is web.X` does not reliably check DOM
      // types under dart2wasm (every DOM object passes every check).
      if (tag == 'INPUT') {
        final input = el as web.HTMLInputElement;
        fields[name] =
            input.type == 'checkbox' ? (input.checked ? 'true' : 'false') : input.value;
      } else if (tag == 'SELECT') {
        fields[name] = (el as web.HTMLSelectElement).value;
      } else if (tag == 'TEXTAREA') {
        fields[name] = (el as web.HTMLTextAreaElement).value;
      } else {
        fields[name] = '';
      }
    }
    return fields;
  }
}

/// HTML snippet builders — Tailwind-free; styles come from trellis.css
/// `.opa-*` classes so views stay theme-consistent.
class OpaWidgets {
  OpaWidgets._();

  static String pageHeader(String title, {String subtitle = '', String actions = ''}) =>
      '''
    <div class="opa-page-header">
      <div>
        <h2 class="opa-page-title">${OpaDom.esc(title)}</h2>
        ${subtitle.isEmpty ? '' : '<p class="opa-page-subtitle">${OpaDom.esc(subtitle)}</p>'}
      </div>
      <div class="opa-page-actions">$actions</div>
    </div>''';

  static String button(String label,
          {String action = '', Map<String, String> data = const {},
          String variant = 'primary', bool disabled = false}) =>
      '''<button type="button" class="opa-btn opa-btn-$variant"
        ${disabled ? 'disabled' : ''}
        ${action.isEmpty ? '' : 'data-action="${OpaDom.esc(action)}"'}
        ${data.entries.map((e) => 'data-${OpaDom.esc(e.key)}="${OpaDom.esc(e.value)}"').join(' ')}
        >${OpaDom.esc(label)}</button>''';

  static String iconButton(String icon, String action,
          {Map<String, String> data = const {}, String title = ''}) =>
      '''<button type="button" class="opa-icon-btn" title="${OpaDom.esc(title)}"
        data-action="${OpaDom.esc(action)}"
        ${data.entries.map((e) => 'data-${OpaDom.esc(e.key)}="${OpaDom.esc(e.value)}"').join(' ')}
        >$icon</button>''';

  /// Quick-action tile used on Overview — navigates to another OPA tab.
  static String quickAction(
          {required String label, required String icon, required String target}) =>
      '''<button type="button" class="opa-quick-action" data-action="navigate" data-target="${OpaDom.esc(target)}">
        <span class="opa-quick-action-icon">$icon</span>
        <span class="opa-quick-action-label">${OpaDom.esc(label)}</span>
      </button>''';

  /// Stat card for Overview / Site pages. [value] is pre-formatted.
  static String statCard(String label, String value,
          {String color = '', String subtitle = '', String target = ''}) =>
      '''<button type="button" class="opa-stat-card ${target.isEmpty ? '' : 'opa-stat-card--link'}"
        ${target.isEmpty ? '' : 'data-action="navigate" data-target="${OpaDom.esc(target)}"'}>
        <span class="opa-stat-value $color">${OpaDom.esc(value)}</span>
        <span class="opa-stat-label">${OpaDom.esc(label)}</span>
        ${subtitle.isEmpty ? '' : '<span class="opa-stat-sub">${OpaDom.esc(subtitle)}</span>'}
      </button>''';

  static String card(String inner, {String className = ''}) =>
      '<div class="opa-card $className">$inner</div>';

  static String emptyState(String message) =>
      '<div class="opa-empty">${OpaDom.esc(message)}</div>';

  /// Standard filter/search toolbar — the single markup every OPA
  /// list view should use. [extraHtml] slots additional controls
  /// (level selects, date pickers) between the input and the count;
  /// [countHtml] is pre-formatted (e.g. "3 of 12").
  ///
  /// The input carries [data-opa-filter]; pair with
  /// [OpaWidgets.wireFilter] in mount() to handle it. [inputAttrs] adds
  /// extra attributes to the input (e.g. `{'data-log-tab': 'server_logs'}`).
  static String filterBar(
          {required String placeholder,
          String value = '',
          String countHtml = '',
          String extraHtml = '',
          Map<String, String> inputAttrs = const {}}) =>
      '''<div class="opa-toolbar">
        <input type="search" class="opa-input opa-search" data-opa-filter
               ${inputAttrs.entries.map((e) => '${e.key}="${OpaDom.esc(e.value)}"').join(' ')}
               placeholder="${OpaDom.esc(placeholder)}" value="${OpaDom.esc(value)}">
        $extraHtml
        ${countHtml.isEmpty ? '' : '<span class="opa-count">$countHtml</span>'}
      </div>''';

  /// Wire every [data-opa-filter] input under [root]: on each keystroke
  /// [onFilter] receives the input's value and element — call rerender()
  /// (or repaint a subregion) inside it as usual. Focus and caret
  /// position are restored automatically after the repaint, so
  /// full-view rerenders don't kick the user out of the box mid-typing.
  static void wireFilter(web.Element root,
      void Function(String value, web.HTMLInputElement input) onFilter) {
    root.addEventListener('input', ((web.Event e) {
      final t = e.target;
      if (t is! web.Element) return;
      final f = t.closest('[data-opa-filter]');
      if (f is! web.HTMLInputElement) return;
      final pos = f.selectionStart ?? f.value.length;
      onFilter(f.value, f);
      // onFilter usually rerenders synchronously, destroying the input
      // — restore focus/caret into the fresh element on the next tick.
      Timer(Duration.zero, () {
        final el = root.querySelector('[data-opa-filter]')
            as web.HTMLInputElement?;
        if (el != null) {
          el.focus();
          if (pos <= el.value.length) {
            el.setSelectionRange(pos, pos);
          }
        }
      });
    }).toJS);
  }
}

/// Modal helper — renders an overlay dialog; `wireModal` closes on
/// backdrop click / Escape / [data-action="close-modal"].
class OpaModal {
  OpaModal._();

  static const String hostId = 'opa-modal-host';

  /// Show a modal. [contentHtml] is injected raw (caller escapes user data).
  /// Returns the host element so callers can wire form handlers.
  static web.Element show({
    required String title,
    required String contentHtml,
    String size = 'medium',
    void Function(web.Element host)? onReady,
  }) {
    close();
    final host = OpaDom.html('''
      <div class="opa-modal-backdrop" id="$hostId" data-action="close-modal-backdrop">
        <div class="opa-modal opa-modal-$size" role="dialog" aria-modal="true">
          <div class="opa-modal-header">
            <h3>${OpaDom.esc(title)}</h3>
            <button type="button" class="opa-modal-close" data-action="close-modal" aria-label="Close">×</button>
          </div>
          <div class="opa-modal-body">$contentHtml</div>
        </div>
      </div>''');
    (web.document.body ?? web.document.documentElement)!.append(host);
    onReady?.call(host);
    return host;
  }

  static void close() {
    web.document.getElementById(hostId)?.remove();
    // Modal hosts are appended without the id on the backdrop; remove any
    // stray opa-modal-backdrop nodes too.
    final strays = web.document.querySelectorAll('.opa-modal-backdrop');
    for (var i = 0; i < strays.length; i++) {
      (strays.item(i) as web.Element?)?.remove();
    }
  }

  /// Wire close handling once per modal host.
  static void wire(web.Element host) {
    host.addEventListener(
      'click',
      ((web.Event e) {
        final target = e.target as web.Element?;
        if (target == null) return;
        if (target.closest('[data-action="close-modal"]') != null ||
            target.getAttribute('data-action') == 'close-modal-backdrop' ||
            target.hasAttribute('data-action-close-backdrop')) {
          close();
        }
      }).toJS,
    );
    // Escape closes — document-level so it works while focus sits in a
    // form field inside the modal. No-ops once this host is detached.
    web.document.addEventListener(
      'keydown',
      ((web.KeyboardEvent e) {
        if (e.key == 'Escape' && host.isConnected) close();
      }).toJS,
    );
  }
}

/// Lightweight contenteditable rich-text editor — port of PerilRavine's
/// RichEditor: toolbar + editable region syncing to a hidden input so the
/// standard form-read flow picks it up.
class OpaRichEditor {
  OpaRichEditor._();

  /// Field markup: label + toolbar + editable div + hidden input `name`.
  ///
  /// [format] controls what the hidden input stores: `'html'` (default)
  /// keeps innerHTML; `'md'` stores markdown — [html] is then treated as
  /// the *stored source* (markdown or legacy HTML, auto-detected) and is
  /// converted for editing by [OpaMarkdown].
  static String field(String label, String name,
      {String html = '', int minHeightPx = 220, String format = 'html'}) {
    final isMd = format == 'md';
    final bodyHtml = isMd ? '' : html;
    final srcAttr =
        isMd ? ' data-rich-source="${OpaDom.esc(html)}"' : '';
    return '''
      <div class="opa-field">
        <label class="opa-field-label">${OpaDom.esc(label)}</label>
        <div class="opa-rich-editor" data-rich-editor data-rich-format="$format"$srcAttr>
          <div class="opa-rich-toolbar">
            <button type="button" data-cmd="bold" title="Bold"><b>B</b></button>
            <button type="button" data-cmd="italic" title="Italic"><i>I</i></button>
            <button type="button" data-cmd="underline" title="Underline"><u>U</u></button>
            <button type="button" data-cmd="formatBlock" data-value="h2" title="Heading">H2</button>
            <button type="button" data-cmd="insertUnorderedList" title="List">•≡</button>
            <button type="button" data-cmd="formatBlock" data-value="blockquote" title="Quote">❝</button>
            <button type="button" data-cmd="createLink" title="Link">🔗</button>
            <button type="button" data-cmd="insertImage" title="Image"
                    style="display:none">🖼</button>
          </div>
          <div class="opa-rich-body" contenteditable="true"
               style="min-height:${minHeightPx}px">$bodyHtml</div>
          <input type="hidden" name="$name" value="">
        </div>
      </div>''';
  }

  /// Wire all rich editors inside [root]: toolbar commands, input syncing.
  ///
  /// [onPickImage], when provided, reveals each editor's hidden image
  /// button; it should resolve to a URL (e.g. after an upload) or null.
  static void mount(web.Element root,
      {Future<String?> Function()? onPickImage}) {
    final editors = root.querySelectorAll('[data-rich-editor]');
    for (var i = 0; i < editors.length; i++) {
      final editor = editors.item(i) as web.Element?;
      if (editor == null) continue;
      final body = editor.querySelector('.opa-rich-body');
      final input = editor.querySelector('input[type="hidden"]');
      if (body == null || input == null) continue;
      final isMd =
          (editor.getAttribute('data-rich-format') ?? 'html') == 'md';

      if (isMd) {
        final src = editor.getAttribute('data-rich-source') ?? '';
        body.innerHTML = OpaMarkdown.toHtml(src).toJS;
      }

      void sync() {
        final value = isMd
            ? OpaMarkdown.fromElement(body)
            : (body.innerHTML as JSString?)?.toDart ?? '';
        (input as web.HTMLInputElement).value = value;
      }

      body.addEventListener('input', ((web.Event _) => sync()).toJS);
      sync();

      final buttons = editor.querySelectorAll('[data-cmd]');
      for (var j = 0; j < buttons.length; j++) {
        final btn = buttons.item(j) as web.Element?;
        if (btn == null) continue;
        if (btn.getAttribute('data-cmd') == 'insertImage') {
          if (onPickImage == null) continue;
          (btn as web.HTMLElement).style.display = '';
          btn.addEventListener(
            'click',
            ((web.MouseEvent e) {
              e.preventDefault();
              onPickImage().then((url) {
                if (url != null && url.isNotEmpty) {
                  web.document.execCommand('insertImage', false, url);
                  sync();
                }
              });
            }).toJS,
          );
          continue;
        }
        btn.addEventListener(
          'click',
          ((web.MouseEvent e) {
            e.preventDefault();
            final cmd = btn.getAttribute('data-cmd') ?? '';
            final value = btn.getAttribute('data-value');
            if (cmd == 'createLink') {
              final url = web.window.prompt('Link URL', 'https://') ?? '';
              if (url.isNotEmpty) {
                web.document.execCommand(cmd, false, url);
              }
            } else {
              web.document.execCommand(cmd, false, value ?? '');
            }
            sync();
          }).toJS,
        );
      }
    }
  }
}

/// Form-field builders for CRUD modals.
class OpaFields {
  OpaFields._();

  static String text(String name, String label,
          {String value = '', String placeholder = '', bool required = false}) =>
      '''<div class="opa-field">
        <label class="opa-field-label">${OpaDom.esc(label)}</label>
        <input type="text" name="$name" class="opa-input" value="${OpaDom.esc(value)}"
               placeholder="${OpaDom.esc(placeholder)}" ${required ? 'required' : ''}>
      </div>''';

  static String textarea(String name, String label,
          {String value = '', int rows = 3}) =>
      '''<div class="opa-field">
        <label class="opa-field-label">${OpaDom.esc(label)}</label>
        <textarea name="$name" class="opa-input opa-textarea" rows="$rows">${OpaDom.esc(value)}</textarea>
      </div>''';

  static String select(String name, String label, Map<String, String> options,
          {String value = ''}) =>
      '''<div class="opa-field">
        <label class="opa-field-label">${OpaDom.esc(label)}</label>
        <select name="$name" class="opa-input">
          ${options.entries.map((e) => '<option value="${OpaDom.esc(e.key)}" ${e.key == value ? 'selected' : ''}>${OpaDom.esc(e.value)}</option>').join('')}
        </select>
      </div>''';

  static String checkbox(String name, String label, {bool checked = false}) =>
      '''<label class="opa-field opa-field--inline">
        <input type="checkbox" name="$name" ${checked ? 'checked' : ''}>
        <span>${OpaDom.esc(label)}</span>
      </label>''';

  static String imagePicker(String name, String label,
          {String value = '', String assetType = 'image'}) =>
      _mediaPicker(name, label, value: value, assetType: assetType);

  /// Media picker — same field chrome as [imagePicker] but the picker
  /// can select/upload any asset type. [assetType] scopes it:
  /// 'image' | 'video' | 'audio' | 'file' | '' (whole library).
  static String mediaPicker(String name, String label,
          {String value = '', String assetType = ''}) =>
      _mediaPicker(name, label, value: value, assetType: assetType);

  static String _mediaPicker(String name, String label,
      {required String value, required String assetType}) {
    final isImage = assetType == 'image';
    final disp = value.isEmpty ? 'none' : (isImage ? 'block' : 'inline');
    final preview = isImage
        ? '<img class="opa-image-preview" src="${OpaDom.esc(value)}" alt="" '
            'style="display:$disp">'
        : '<span class="opa-media-attached" style="display:$disp">'
            '${OpaDom.esc(value.isEmpty ? '' : '📎 ' + value.split('/').last)}</span>';
    return '''<div class="opa-field">
        <label class="opa-field-label">${OpaDom.esc(label)}</label>
        <div class="opa-image-picker">
          <div class="opa-image-picker-row">
            $preview
            <input type="text" name="$name" class="opa-input" value="${OpaDom.esc(value)}"
                   placeholder="https://… — or pick/upload below">
          </div>
          <div class="opa-image-picker-actions">
            <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm"
                    data-action="pick-image" data-field="$name" data-asset-type="$assetType">🖼 Library / Upload</button>
            <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm"
                    data-action="clear-image" data-field="$name">Clear</button>
          </div>
          <div class="opa-image-url-hint">Web URLs only (https://…, /path) — use the picker for uploads.</div>
        </div>
      </div>''';
  }
}

/// "Nov 9, 2026, 1:49 AM" — the human date-time stamp used by
/// status-style posts.
String opaDateTimeLabel(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  final period = d.hour < 12 ? 'AM' : 'PM';
  return '${months[d.month - 1]} ${d.day}, ${d.year}, '
      '$hour:$minute $period';
}
