library tendrilmesh_shared.presentation.opa.markdown;

import 'package:web/web.dart' as web;

/// Minimal markdown ⇄ HTML codec for [OpaRichEditor] content.
///
/// Covers the toolbar's tag set (bold, italic, underline-as-HTML,
/// headings, lists, blockquote, links) plus the common extras a paste
/// can bring (ordered lists, images, code, rules, strikethrough).
/// Round-trips the editor's own output; hand-written markdown gets a
/// reasonable CommonMark-ish subset. Not a spec implementation.
class OpaMarkdown {
  OpaMarkdown._();

  static final _knownTag = RegExp(
      r'<(p|div|br|hr|b|strong|i|em|u|s|ul|ol|li|h[1-6]|blockquote|'
      r'a|span|img|pre|code|sub|sup|font)[\s>/]');

  /// True when [source] already looks like stored HTML — legacy
  /// rich-editor content, or hand-written markup. Requires a leading
  /// tag, or at least two known-tag matches *with* a closing tag, so
  /// prose that mentions "<div> and <span>" doesn't get misclassified.
  static bool looksLikeHtml(String source) {
    final t = source.trimLeft();
    if (t.startsWith('<')) return true;
    return _knownTag.allMatches(t).length >= 2 &&
        RegExp(r'</[a-zA-Z]').hasMatch(t);
  }

  /// Stored source → HTML for the contenteditable body. Markdown is
  /// converted; existing HTML passes through untouched (and converts
  /// to markdown on the next save — self-migrating).
  static String toHtml(String source) =>
      looksLikeHtml(source) ? source : _mdToHtml(source);

  /// Serialize a contenteditable subtree back to markdown.
  static String fromElement(web.Element body) {
    final blocks = <String>[];
    final children = body.childNodes;
    for (var i = 0; i < children.length; i++) {
      _collectBlock(children.item(i), blocks);
    }
    return blocks.join('\n\n').trim();
  }

  // ------------------------------------------------ md → html

  static const _blockTags = {
    'p', 'div', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6',
    'ul', 'ol', 'li', 'blockquote', 'pre', 'hr', 'table', 'section',
    'article', 'header', 'footer',
  };

  static String _mdToHtml(String md) {
    final lines = md.replaceAll('\r\n', '\n').split('\n');
    final out = StringBuffer();
    final para = <String>[];

    void flushPara() {
      if (para.isEmpty) return;
      out.write('<p>${_inlineMd(para.join('\n'))}</p>');
      para.clear();
    }

    void flushQuote(List<String> quote) {
      if (quote.isEmpty) return;
      out.write('<blockquote><p>${_inlineMd(quote.join('\n'))}</p></blockquote>');
      quote.clear();
    }

    var i = 0;
    final quote = <String>[];
    while (i < lines.length) {
      final line = lines[i];
      final trimmed = line.trimRight();

      if (trimmed.isEmpty) {
        flushPara();
        flushQuote(quote);
        i++;
        continue;
      }
      if (trimmed.startsWith('```')) {
        flushPara();
        flushQuote(quote);
        final buf = StringBuffer();
        i++;
        while (i < lines.length && !lines[i].trim().startsWith('```')) {
          buf.writeln(lines[i]);
          i++;
        }
        i++; // closing fence (or EOF)
        out.write('<pre><code>${_escHtml(buf.toString().trimRight())}</code></pre>');
        continue;
      }
      final h = RegExp(r'^(#{1,6})\s+(.*)$').firstMatch(trimmed);
      if (h != null) {
        flushPara();
        flushQuote(quote);
        final level = h.group(1)!.length;
        out.write('<h$level>${_inlineMd(h.group(2)!)}</h$level>');
        i++;
        continue;
      }
      if (RegExp(r'^(---|\*\*\*|___)\s*$').hasMatch(trimmed)) {
        flushPara();
        flushQuote(quote);
        out.write('<hr>');
        i++;
        continue;
      }
      final q = RegExp(r'^>\s?(.*)$').firstMatch(trimmed);
      if (q != null) {
        flushPara();
        quote.add(q.group(1)!);
        i++;
        continue;
      }
      final ul = RegExp(r'^[-*+]\s+(.*)$').firstMatch(trimmed);
      if (ul != null) {
        flushPara();
        flushQuote(quote);
        final items = <String>[];
        while (i < lines.length) {
          final m = RegExp(r'^[-*+]\s+(.*)$').firstMatch(lines[i].trimRight());
          if (m == null) break;
          items.add('<li>${_inlineMd(m.group(1)!)}</li>');
          i++;
        }
        out.write('<ul>${items.join()}</ul>');
        continue;
      }
      final ol = RegExp(r'^\d{1,9}[.)]\s+(.*)$').firstMatch(trimmed);
      if (ol != null) {
        flushPara();
        flushQuote(quote);
        final items = <String>[];
        while (i < lines.length) {
          final m = RegExp(r'^\d{1,9}[.)]\s+(.*)$')
              .firstMatch(lines[i].trimRight());
          if (m == null) break;
          items.add('<li>${_inlineMd(m.group(1)!)}</li>');
          i++;
        }
        out.write('<ol>${items.join()}</ol>');
        continue;
      }
      // Consecutive '>' lines belong to an open quote; a non-quote line
      // after quote lines closes the quote first.
      if (quote.isNotEmpty) flushQuote(quote);
      para.add(trimmed);
      i++;
    }
    flushPara();
    flushQuote(quote);
    return out.toString();
  }

  /// Inline tags markdown can't express, passed through raw. Whitelisted
  /// so hand-written markdown can't smuggle arbitrary markup.
  static final _inlineHtmlTag = RegExp(
      r'</?(?:u|sub|sup|small|mark|span|abbr|kbd|samp|var|time|bdi|bdo|'
      r'data|wbr)(?:\s[^>]*)?>');

  /// Inline markdown → HTML for one chunk of text (no block syntax).
  /// Backslash escapes and whitelisted inline HTML are sentinel-protected
  /// first so they can't form (or be mangled by) markdown markup.
  static String _inlineMd(String chunk) {
    // 1. Whitelisted inline HTML tags → \u0003 index \u0004 (restored raw).
    final tags = <String>[];
    var s = chunk.replaceAllMapped(_inlineHtmlTag, (m) {
      tags.add(m.group(0)!);
      return '\u0003${tags.length - 1}\u0004';
    });
    // 2. Protect \x escapes → \u0001 codepoint \u0002.
    s = s.replaceAllMapped(RegExp(r'\\(.)'),
        (m) => '\u0001${m.group(1)!.codeUnitAt(0)}\u0002');
    // 3. HTML-escape, then soft line breaks → <br>.
    s = _escHtml(s).replaceAll('\n', '<br>');
    // 3. Markdown tokens (images before links so ![..] wins). URLs are
    // scheme-allowlisted — the output lands in innerHTML, so a
    // javascript:/data: href would be stored XSS.
    s = s.replaceAllMapped(
        RegExp(r'!\[([^\]]*)\]\(([^)\s]+)\)'),
        (m) {
      final url = _safeUrl(m.group(2)!);
      if (url == null) return m.group(0)!;
      // group(2) is already HTML-escaped (step 3 ran _escHtml first).
      return '<img src="$url" alt="${m.group(1)}">';
    });
    s = s.replaceAllMapped(
        RegExp(r'\[([^\]]+)\]\(([^)\s]+)\)'),
        (m) {
      final url = _safeUrl(m.group(2)!);
      if (url == null) return m.group(1)!;
      return '<a href="$url">${m.group(1)}</a>';
    });
    s = s.replaceAllMapped(RegExp(r'`([^`\n]+)`'),
        (m) => '<code>${m.group(1)}</code>');
    s = s.replaceAllMapped(RegExp(r'\*\*([^*]+)\*\*'),
        (m) => '<strong>${m.group(1)}</strong>');
    s = s.replaceAllMapped(RegExp(r'__([^_]+)__'),
        (m) => '<strong>${m.group(1)}</strong>');
    s = s.replaceAllMapped(RegExp(r'\*([^*\n]+)\*'),
        (m) => '<em>${m.group(1)}</em>');
    s = s.replaceAllMapped(RegExp(r'_([^_\n]+)_'),
        (m) => '<em>${m.group(1)}</em>');
    s = s.replaceAllMapped(RegExp(r'~~([^~\n]+)~~'),
        (m) => '<s>${m.group(1)}</s>');
    // 5. Restore sentinels: escapes → literal (HTML-escaped where
    // needed); tags → raw whitelisted HTML.
    s = s.replaceAllMapped(RegExp('\u0001(\\d+)\u0002'), (m) {
      final cp = int.tryParse(m.group(1)!) ?? 0;
      return _escChar(String.fromCharCode(cp));
    });
    s = s.replaceAllMapped(RegExp('\u0003(\\d+)\u0004'),
        (m) => tags[int.parse(m.group(1)!)]);
    return s;
  }

  /// URL schemes allowed in rendered markdown links/images. Anything
  /// else (javascript:, data:, vbscript:, file:, …) is dropped so the
  /// markup can't become stored XSS when injected via innerHTML.
  static final _urlScheme = RegExp(r'^([a-zA-Z][a-zA-Z0-9+.-]*):');
  static const _allowedSchemes = {'http', 'https', 'mailto', 'tel'};

  /// Returns [url] when its scheme is allowed (or it's a relative /
  /// anchor / protocol-relative reference), null otherwise.
  static String? _safeUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return null;
    final m = _urlScheme.firstMatch(trimmed);
    if (m == null) {
      // No scheme — relative path, anchor, or protocol-relative //host.
      return trimmed;
    }
    return _allowedSchemes.contains(m.group(1)!.toLowerCase())
        ? trimmed
        : null;
  }

  static String _escHtml(String s) => s
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');

  static String _escChar(String c) => switch (c) {
        '&' => '&amp;',
        '<' => '&lt;',
        '>' => '&gt;',
        '"' => '&quot;',
        _ => c,
      };

  // ------------------------------------------------ html → md

  static void _collectBlock(web.Node? node, List<String> blocks) {
    if (node == null) return;
    if (node.nodeType == web.Node.TEXT_NODE) {
      if ((node.nodeValue ?? '').trim().isNotEmpty) {
        blocks.add(_escapeLineStart(_inlineText(node)));
      }
      return;
    }
    if (node.nodeType != web.Node.ELEMENT_NODE) return;
    final el = node as web.Element;
    final tag = el.tagName.toLowerCase();

    String inlineChildren() {
      final buf = StringBuffer();
      final kids = el.childNodes;
      for (var i = 0; i < kids.length; i++) {
        _inlineInto(kids.item(i), buf);
      }
      return buf.toString();
    }

    bool hasBlockChild() {
      final kids = el.childNodes;
      for (var i = 0; i < kids.length; i++) {
        final k = kids.item(i);
        if (k != null &&
            k.nodeType == web.Node.ELEMENT_NODE &&
            _blockTags.contains(
                (k as web.Element).tagName.toLowerCase())) {
          return true;
        }
      }
      return false;
    }

    switch (tag) {
      case 'br':
        return; // stray break at block level — drop
      case 'hr':
        blocks.add('---');
      case 'pre':
        blocks.add('```\n${(el.textContent ?? '').trim()}\n```');
      case 'h1' || 'h2' || 'h3' || 'h4' || 'h5' || 'h6':
        final t = inlineChildren().trim();
        if (t.isNotEmpty) {
          blocks.add('${'#' * int.parse(tag.substring(1))} $t');
        }
      case 'blockquote':
        final t = inlineChildren().trim();
        if (t.isNotEmpty) {
          blocks.add(t
              .split('\n')
              .map((l) => l.isEmpty ? '>' : '> $l')
              .join('\n'));
        }
      case 'ul' || 'ol':
        final ordered = tag == 'ol';
        var n = 0;
        final items = <String>[];
        final kids = el.childNodes;
        for (var i = 0; i < kids.length; i++) {
          final k = kids.item(i);
          if (k == null ||
              k.nodeType != web.Node.ELEMENT_NODE ||
              (k as web.Element).tagName.toLowerCase() != 'li') {
            continue;
          }
          n++;
          final buf = StringBuffer();
          final liKids = k.childNodes;
          for (var j = 0; j < liKids.length; j++) {
            _inlineInto(liKids.item(j), buf);
          }
          final text = buf.toString().trim();
          if (text.isNotEmpty) {
            items.add('${ordered ? '$n.' : '-'} $text');
          }
        }
        if (items.isNotEmpty) blocks.add(items.join('\n'));
      case 'p' || 'div':
        if (hasBlockChild()) {
          final kids = el.childNodes;
          for (var i = 0; i < kids.length; i++) {
            _collectBlock(kids.item(i), blocks);
          }
        } else {
          final t = inlineChildren().trim();
          if (t.isNotEmpty) blocks.add(_escapeLineStart(t));
        }
      default:
        // Inline element or unknown block at top level — treat its
        // content as a paragraph so nothing is silently dropped.
        final t = inlineChildren().trim();
        if (t.isNotEmpty) blocks.add(_escapeLineStart(t));
    }
  }

  /// Prefix `\` when a block's first character would be re-read as
  /// block syntax (heading, list, quote, fence, ordered marker).
  static String _escapeLineStart(String s) {
    if (s.isEmpty) return s;
    final c = s[0];
    if ('#-+>`'.contains(c) ||
        RegExp(r'^\d{1,9}[.)]').hasMatch(s)) {
      return '\\$s';
    }
    return s;
  }

  static String _inlineText(web.Node node) {
    final buf = StringBuffer();
    _inlineInto(node, buf);
    return buf.toString();
  }

  static void _inlineInto(web.Node? node, StringBuffer buf) {
    if (node == null) return;
    if (node.nodeType == web.Node.TEXT_NODE) {
      buf.write(_escText(node.nodeValue ?? ''));
      return;
    }
    if (node.nodeType != web.Node.ELEMENT_NODE) return;
    final el = node as web.Element;
    final tag = el.tagName.toLowerCase();

    String inner() {
      final b = StringBuffer();
      final kids = el.childNodes;
      for (var i = 0; i < kids.length; i++) {
        _inlineInto(kids.item(i), b);
      }
      return b.toString();
    }

    switch (tag) {
      case 'br':
        buf.write('\n');
      case 'b' || 'strong':
        _wrap(buf, '**', inner());
      case 'i' || 'em':
        _wrap(buf, '*', inner());
      case 'u':
        // Markdown has no underline — keep it as inline HTML, which
        // _inlineMd passes through.
        _wrap(buf, '<u>', inner(), close: '</u>');
      case 's' || 'del' || 'strike':
        _wrap(buf, '~~', inner());
      case 'code':
        _wrap(buf, '`', (el.textContent ?? '').trim());
      case 'a':
        final href = el.getAttribute('href') ?? '';
        final text = (el.textContent ?? '').trim();
        if (href.isEmpty || text.isEmpty) {
          buf.write(text.isEmpty ? inner() : _escText(text));
        } else {
          buf.write('[$text]($href)');
        }
      case 'img':
        final src = el.getAttribute('src') ?? '';
        if (src.isNotEmpty) {
          buf.write('![${el.getAttribute('alt') ?? ''}]($src)');
        }
      default:
        buf.write(inner());
    }
  }

  static void _wrap(StringBuffer buf, String mark, String inner,
      {String? close}) {
    final c = close ?? mark;
    if (inner.trim().isEmpty) {
      buf.write(inner);
      return;
    }
    buf.write('$mark$inner$c');
  }

  /// Escape markdown-significant characters in text content. `\<`,
  /// `\&` etc. round-trip through _inlineMd's sentinel protection.
  static String _escText(String s) {
    final buf = StringBuffer();
    for (final ch in s.split('')) {
      if ('\\&<>*_`[]~'.contains(ch)) {
        buf.write('\\');
      }
      buf.write(ch);
    }
    return buf.toString();
  }
}
