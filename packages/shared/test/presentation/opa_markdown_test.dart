@TestOn('browser')
library;

import 'dart:js_interop';
import 'package:test/test.dart';
import 'package:web/web.dart' as web;
import 'package:tendrilmesh_shared/presentation/opa/markdown.dart';

web.Element _dom(String html) {
  final tpl = web.document.createElement('template') as web.HTMLTemplateElement;
  tpl.innerHTML = html.toJS;
  return tpl.content.firstElementChild as web.Element;
}

void main() {
  group('OpaMarkdown.toHtml', () {
    test('passes legacy HTML through untouched', () {
      expect(OpaMarkdown.toHtml('<p>Hello <b>world</b></p>'),
          '<p>Hello <b>world</b></p>');
    });

    test('converts markdown basics', () {
      expect(OpaMarkdown.toHtml('Hello **bold** and *italic*'),
          '<p>Hello <strong>bold</strong> and <em>italic</em></p>');
      expect(OpaMarkdown.toHtml('## Title'), '<h2>Title</h2>');
      expect(OpaMarkdown.toHtml('- one\n- two'),
          '<ul><li>one</li><li>two</li></ul>');
      expect(OpaMarkdown.toHtml('1. a\n2. b'),
          '<ol><li>a</li><li>b</li></ol>');
      expect(OpaMarkdown.toHtml('> quoted'),
          '<blockquote><p>quoted</p></blockquote>');
      expect(OpaMarkdown.toHtml('[site](https://x.test)'),
          '<p><a href="https://x.test">site</a></p>');
    });

    test('soft line breaks become <br>', () {
      expect(OpaMarkdown.toHtml('line one\nline two'),
          '<p>line one<br>line two</p>');
    });

    test('escaped chars stay literal', () {
      expect(OpaMarkdown.toHtml('a \\*not italic\\* b'),
          '<p>a *not italic* b</p>');
      expect(OpaMarkdown.toHtml('1 < 2 and 5 > 3'),
          '<p>1 &lt; 2 and 5 &gt; 3</p>');
    });

    test('prose mentioning tags is not misclassified as HTML', () {
      expect(OpaMarkdown.looksLikeHtml('use <div> and <span> wisely'),
          isFalse);
      expect(OpaMarkdown.looksLikeHtml('<p>real</p><p>html</p>'), isTrue);
    });
  });

  group('OpaMarkdown.fromElement round-trip', () {
    test('editor HTML → markdown', () {
      final el = _dom(
          '<div><p>Hello <b>bold</b> and <i>it</i></p><ul><li>one</li><li>two</li></ul><blockquote><p>note</p></blockquote></div>');
      final md = OpaMarkdown.fromElement(el);
      expect(md, contains('**bold**'));
      expect(md, contains('*it*'));
      expect(md, contains('- one'));
      expect(md, contains('> note'));
    });

    test('md → html → md is stable', () {
      const md = 'Hello **bold** world\n\n- item one\n- item two\n\n> a quote';
      final el = _dom('<div>${OpaMarkdown.toHtml(md)}</div>');
      final back = OpaMarkdown.fromElement(el);
      expect(back, contains('**bold**'));
      expect(back, contains('- item one'));
      expect(back, contains('> a quote'));
    });

    test('underline survives as inline HTML', () {
      final el = _dom('<div><p>a <u>under</u> b</p></div>');
      final md = OpaMarkdown.fromElement(el);
      expect(md, contains('<u>under</u>'));
      // …and back through toHtml without becoming a tag-soup doc.
      expect(OpaMarkdown.toHtml(md), contains('<u>under</u>'));
    });

    test('links round-trip', () {
      final el = _dom('<div><p>see <a href="https://x.test">here</a></p></div>');
      final md = OpaMarkdown.fromElement(el);
      expect(md, contains('[here](https://x.test)'));
    });
  });
}
