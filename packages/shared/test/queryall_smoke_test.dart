@TestOn('browser')
library;

import 'dart:js_interop';
import 'package:test/test.dart';
import 'package:web/web.dart' as web;
import 'package:tendrilmesh_shared/presentation/dom.dart';

void main() {
  test('queryAllElements iterates querySelectorAll matches', () {
    final host = web.document.createElement('div') as web.HTMLDivElement;
    host.innerHTML = '<span id="a"></span><b id="b"></b>'.toJS;
    web.document.body!.appendChild(host);
    final els = queryAllElements(host, 'span, b').toList();
    expect(els, hasLength(2));
    expect(els.first.id, 'a');
    host.remove();
  });
}
