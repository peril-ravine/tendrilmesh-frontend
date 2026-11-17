/// Pure-Dart mustache-subset template renderer (G.1).
///
/// Server-driven widget chrome: nodes serve HTML templates via
/// `/api/templates/{key}` and widgets fill them with JSON data. This
/// renderer is deliberately DOM-free and framework-free so it stays in
/// the domain layer and is unit-testable.
///
/// Supported syntax (mustache subset):
///   {{name}}                    escaped interpolation; dotted paths ok
///                               ({{user.name}}, {{items.0.title}})
///   {{{name}}}                  unescaped (raw HTML) interpolation
///   {{#each items}}…{{/each}}   iterate a list; inside, the context is
///                               the item. {{this}}/{{.}} is the item
///                               itself; {{@index}}, {{@first}},
///                               {{@last}} are available.
///   {{#if cond}}…{{/if}}        render when truthy
///   {{#name}}…{{/name}}         generic truthy section (a map value
///                               pushes a scope; lists iterate like each)
///   {{^cond}}…{{/cond}}         inverted section (if/each);
///                            {{else}} is the inverted marker inside
///                            a section
///   {{! comment}}               ignored
///
/// Everything else (partials, lambdas, custom delimiters) is out of
/// scope — templates are node-authored chrome, not arbitrary programs.
library;

class TemplateRenderer {
  TemplateRenderer._();

  /// Render [template] against [context] (a decoded JSON object).
  static String render(String template, Map<String, dynamic> context) {
    return _Renderer(template).run(_Ctx(context));
  }
}

class _Ctx {
  _Ctx(this.data, [this.parent]);

  final Object? data;
  final _Ctx? parent;

  Object? lookup(String path) {
    if (path == 'this' || path == '.') {
      return data;
    }
    final segments = path.split('.');
    var current = data;
    for (final seg in segments) {
      if (current is Map && current.containsKey(seg)) {
        current = current[seg];
      } else if (current is List && seg == 'length') {
        current = current.length;
      } else if (current is List && _isIndex(seg)) {
        final i = int.parse(seg);
        if (i < 0 || i >= current.length) {
          return parent?.lookup(path);
        }
        current = current[i];
      } else {
        return parent?.lookup(path);
      }
    }
    return current;
  }
}

bool _isIndex(String s) =>
    s.isNotEmpty && s.codeUnits.every((c) => c >= 48 && c <= 57);

bool _truthy(Object? v) {
  if (v == null || v == false) {
    return false;
  }
  if (v is String) {
    return v.isNotEmpty;
  }
  if (v is List) {
    return v.isNotEmpty;
  }
  if (v is Map) {
    return v.isNotEmpty;
  }
  if (v is num) {
    return v != 0;
  }
  return true;
}

String _escape(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');

String _stringify(Object? v) {
  if (v == null) {
    return '';
  }
  if (v is String) {
    return v;
  }
  return v.toString();
}

sealed class _Node {}

class _Text extends _Node {
  _Text(this.text);
  final String text;
}

class _Var extends _Node {
  _Var(this.path, {this.raw = false});
  final String path;
  final bool raw;
}

class _Section extends _Node {
  _Section(this.kind, this.name, this.children, this.inverse);

  /// 'each' | 'if'
  final String kind;
  final String name;
  final List<_Node> children;
  final List<_Node>? inverse;
}

/// A stop signal from the parser: which tag ended the current level and
/// where parsing should resume (just past that tag).
class _Stop {
  _Stop(this.name, this.inverted, this.resume);
  final String name;
  final bool inverted;
  final int resume;
}

class _Renderer {
  _Renderer(this.template);

  final String template;

  static final _tagRe = RegExp(r'\{\{(\{)?(.*?)(\})?\}\}', dotAll: true);

  String run(_Ctx ctx) {
    final parsed = _parseNodes(0, null);
    return _renderNodes(parsed.nodes, ctx);
  }

  // ------------------------------------------------------------------
  // Parsing
  // ------------------------------------------------------------------

  /// Parse nodes until EOF or a stop tag whose name is in [stopNames]
  /// (`{{/name}}` or `{{^name}}`). Mismatched closers are emitted as
  /// literal text so malformed templates degrade gracefully.
  ({List<_Node> nodes, _Stop? stop}) _parseNodes(int start, Set<String>? stopNames) {
    final nodes = <_Node>[];
    var i = start;
    while (i < template.length) {
      final open = template.indexOf('{{', i);
      if (open == -1) {
        if (i < template.length) {
          nodes.add(_Text(template.substring(i)));
        }
        return (nodes: nodes, stop: null);
      }
      if (open > i) {
        nodes.add(_Text(template.substring(i, open)));
      }
      final m = _tagRe.firstMatch(template.substring(open));
      if (m == null) {
        nodes.add(_Text(template.substring(open)));
        return (nodes: nodes, stop: null);
      }
      final raw = m.group(1) != null;
      final inner = (m.group(2) ?? '').trim();
      final tagEnd = open + m.group(0)!.length;

      if (inner.startsWith('!')) {
        i = tagEnd;
        continue;
      }
      if (inner == 'else' && stopNames != null) {
        return (nodes: nodes, stop: _Stop('', true, tagEnd));
      }
      if (inner.startsWith('#')) {
        final (kind, name) = _sectionSpec(inner.substring(1).trim());
        final section = _parseSection(tagEnd, kind, name);
        nodes.add(section.node);
        i = section.resume;
        continue;
      }
      if (inner.startsWith('^')) {
        final name = inner.substring(1).trim();
        if (stopNames != null && stopNames.contains(name)) {
          return (nodes: nodes, stop: _Stop(name, true, tagEnd));
        }
        // Standalone inverted section: {{^cond}}body{{/cond}} renders
        // body when cond is falsy. Model as an 'if' whose positive body
        // is empty and whose inverse is the parsed body.
        final body = _parseNodes(tagEnd, {name});
        nodes.add(_Section('if', name, const [], body.nodes));
        i = body.stop?.resume ?? template.length;
        continue;
      }
      if (inner.startsWith('/')) {
        final name = inner.substring(1).trim();
        if (stopNames != null && stopNames.contains(name)) {
          return (nodes: nodes, stop: _Stop(name, false, tagEnd));
        }
        nodes.add(_Text(template.substring(open, tagEnd)));
        i = tagEnd;
        continue;
      }
      nodes.add(_Var(inner, raw: raw));
      i = tagEnd;
    }
    return (nodes: nodes, stop: null);
  }

  /// Parse `{{#kind name}}body{{^name}}inverse{{/kind-or-name}}` starting
  /// just after the opening tag. The section closes on the keyword
  /// (`{{/each}}`, `{{/if}}`) or the variable name (`{{/items}}`,
  /// `{{/user}}`) — both are accepted. Returns the node plus the resume
  /// position (just past the closer, or EOF if unclosed).
  ({_Section node, int resume}) _parseSection(int start, String kind, String name) {
    final closers = kind == 'if' ? {kind, name} : {kind, name};
    final positive = _parseNodes(start, closers);
    List<_Node>? inverse;
    var resume = positive.stop?.resume ?? template.length;

    if (positive.stop != null && positive.stop!.inverted) {
      final negative = _parseNodes(resume, closers);
      inverse = negative.nodes;
      resume = negative.stop?.resume ?? template.length;
      // Templates may close the inverted tail AND the section
      // ({{^x}}…{{/x}}{{/if}}) — swallow a redundant immediate closer.
      final close = _matchCloseTag(resume, closers);
      if (close != null) {
        resume = close;
      }
    }

    return (
      node: _Section(kind, name, positive.nodes, inverse),
      resume: resume,
    );
  }

  /// If a `{{/name}}` tag for one of [closers] sits exactly at [pos],
  /// return the position just past it; otherwise null.
  int? _matchCloseTag(int pos, Set<String> closers) {
    if (!template.startsWith('{{/', pos)) {
      return null;
    }
    final end = template.indexOf('}}', pos + 3);
    if (end == -1) {
      return null;
    }
    final name = template.substring(pos + 3, end).trim();
    return closers.contains(name) ? end + 2 : null;
  }

  /// `each items` → ('each','items'); `if cond`/`user` → ('if', ...);
  /// `if_eq status active` → ('ifeq','status active').
  (String, String) _sectionSpec(String spec) {
    if (spec.startsWith('each ')) {
      return ('each', spec.substring(5).trim());
    }
    if (spec.startsWith('ifeq ')) {
      return ('ifeq', spec.substring(5).trim());
    }
    if (spec.startsWith('if ')) {
      return ('if', spec.substring(3).trim());
    }
    return ('if', spec);
  }

  // ------------------------------------------------------------------
  // Rendering
  // ------------------------------------------------------------------

  String _renderNodes(List<_Node> nodes, _Ctx ctx) {
    final buf = StringBuffer();
    for (final node in nodes) {
      switch (node) {
        case _Text(:final text):
          buf.write(text);
        case _Var(:final path, :final raw):
          final v = ctx.lookup(path);
          buf.write(raw ? _stringify(v) : _escape(_stringify(v)));
        case _Section():
          buf.write(_renderSection(node, ctx));
      }
    }
    return buf.toString();
  }

  String _renderSection(_Section section, _Ctx ctx) {
    // Equality section: {{#ifeq field literal}} — the right side is a
    // literal string (templates can't compare two lookups).
    if (section.kind == 'ifeq') {
      final sp = section.name.indexOf(' ');
      final left = ctx.lookup(sp < 0 ? section.name : section.name.substring(0, sp));
      final right = sp < 0 ? '' : section.name.substring(sp + 1).trim();
      if (_stringify(left) == right) {
        return _renderNodes(section.children, ctx);
      }

      return section.inverse != null
          ? _renderNodes(section.inverse!, ctx) : '';
    }

    final value = ctx.lookup(section.name);

    if (section.kind == 'each') {
      final items = value is List ? value : const [];
      if (items.isEmpty) {
        return section.inverse != null ? _renderNodes(section.inverse!, ctx) : '';
      }
      final buf = StringBuffer();
      for (var i = 0; i < items.length; i++) {
        // Lookup order: item fields → @vars → outer context.
        final itemCtx = _Ctx(
          items[i],
          _Ctx(
            {'@index': i, '@first': i == 0, '@last': i == items.length - 1},
            ctx,
          ),
        );
        buf.write(_renderNodes(section.children, itemCtx));
      }
      return buf.toString();
    }

    // 'if' / generic truthy section.
    if (!_truthy(value)) {
      return section.inverse != null ? _renderNodes(section.inverse!, ctx) : '';
    }
    if (value is List) {
      // {{#items}} over a list behaves like each.
      final buf = StringBuffer();
      for (var i = 0; i < value.length; i++) {
        buf.write(_renderNodes(
            section.children,
            _Ctx(value[i],
                _Ctx({'@index': i, '@first': i == 0, '@last': i == value.length - 1}, ctx))));
      }
      return buf.toString();
    }
    if (value is Map) {
      return _renderNodes(section.children, _Ctx(value, ctx));
    }
    return _renderNodes(section.children, ctx);
  }
}
