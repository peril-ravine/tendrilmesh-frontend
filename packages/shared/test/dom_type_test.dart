@TestOn('browser')
library;

import 'dart:js_interop';
import 'package:test/test.dart';
import 'package:web/web.dart' as web;

/// Regression guard: under dart2js/dart2wasm, `is web.Element` (and every
/// other `is web.*` DOM check) returns true for ALL DOM objects — it does
/// not discriminate node types. Code that needs node-kind discrimination
/// must use `nodeType`/`tagName` instead. This test documents that
/// contract so the OpaDom.html fix isn't reverted to an `is` check.
void main() {
  test('is web.* checks do not discriminate DOM node types', () {
    final tpl = web.document.createElement('template') as web.HTMLTemplateElement;
    tpl.innerHTML = '  <div>x</div>'.toJS;
    final nodes = tpl.content.childNodes;

    web.Node? textNode;
    web.Node? elementNode;
    for (var i = 0; i < nodes.length; i++) {
      final n = nodes.item(i);
      if (n == null) continue;
      if (n.nodeType == web.Node.TEXT_NODE) {
        textNode = n;
      } else if (n.nodeType == web.Node.ELEMENT_NODE) {
        elementNode = n;
      }
    }

    expect(textNode, isNotNull);
    expect(elementNode, isNotNull);

    // Both nodes pass `is web.Element` — proving the check is useless
    // for DOM discrimination. nodeType is the reliable discriminator.
    expect(textNode is web.Element, isTrue);
    expect(elementNode!.nodeType, web.Node.ELEMENT_NODE);
    expect(textNode!.nodeType, web.Node.TEXT_NODE);
  });
}
