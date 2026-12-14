library tendrilmesh_shared.presentation.sections.client_documents;

import 'dart:js_interop';
import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import 'client_portal_common.dart';

/// Client portal: documents shared by the practitioner.
/// Backed by GET /api/booking/documents/mine and
/// GET /api/booking/documents/{id}/download (Bearer-authenticated fetch
/// → blob → object URL, since plain links can't carry the token).
Element renderClientDocumentsSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div') as HTMLElement;
  container.className = 'client-documents';
  final content = portalContent(section);

  final client = portalApiClient();
  if (client == null) {
    container.appendChild(portalEl('p', 'portal-note', 'Documents are unavailable.'));
    return container;
  }
  if (client.token == null) {
    final prompt = portalSignInPrompt(content);
    if (prompt != null) container.appendChild(prompt);
    return container;
  }

  container.appendChild(portalEl('h2', 'portal-section-title',
      content['title'] as String? ?? 'Your documents'));
  final list = document.createElement('div') as HTMLElement;
  list.className = 'portal-list';
  container.appendChild(list);

  () async {
    List<dynamic> docs;
    try {
      final data = await client.getJson('/booking/documents/mine');
      docs = (data['documents'] as List?) ?? const [];
    } catch (_) {
      clearChildren(list);
      list.appendChild(portalEl('p', 'portal-note',
          'Could not load documents.'));
      return;
    }
    clearChildren(list);
    if (docs.isEmpty) {
      list.appendChild(portalEl('p', 'portal-note',
          content['emptyText'] as String? ??
              'No documents have been shared with you yet.'));
      return;
    }
    for (final raw in docs) {
      if (raw is! Map) continue;
      final d = raw.cast<String, dynamic>();
      list.appendChild(_docRow(d, client));
    }
  }();

  return container;
}

HTMLElement _docRow(Map<String, dynamic> d, dynamic client) {
  final row = document.createElement('div') as HTMLElement;
  row.className = 'portal-row';

  final main = document.createElement('div') as HTMLElement;
  main.className = 'portal-row-main';
  main.appendChild(portalEl('div', 'portal-row-title',
      d['title'] as String? ?? d['filename'] as String? ?? 'Document'));
  final size = (d['size_bytes'] as num?) ?? 0;
  final kb = size > 1024 * 1024
      ? '${(size / 1024 / 1024).toStringAsFixed(1)} MB'
      : '${(size / 1024).ceil()} KB';
  main.appendChild(portalEl('div', 'portal-row-meta',
      '${d['filename'] ?? ''} · $kb'));
  row.appendChild(main);

  final btn = document.createElement('button') as HTMLButtonElement;
  btn.className = 'portal-btn';
  btn.textContent = 'Download';
  btn.onClick.listen((event) async {
    btn.disabled = true;
    try {
      await _download(d['id'] as num, client, d['filename'] as String? ?? 'document');
    } catch (_) {
      btn.disabled = false;
    }
  });
  row.appendChild(btn);
  return row;
}

Future<void> _download(num id, dynamic client, String filename) async {
  final meta = document
      .querySelector('meta[name="api-url"]') as HTMLMetaElement?;
  if (meta == null) return;
  final headers = <String, String>{'Authorization': 'Bearer ${client.token}'};
  final resp = await window.fetch(
    '${meta.content}/booking/documents/$id/download'.toJS,
    RequestInit(method: 'GET', headers: headers.jsify() as JSObject),
  ).toDart;
  if (!resp.ok) throw Exception('download failed');
  final blob = await resp.blob().toDart;
  final url = URL.createObjectURL(blob);
  final a = document.createElement('a') as HTMLAnchorElement
    ..href = url
    ..download = filename;
  document.body?.appendChild(a);
  a.click();
  a.remove();
  URL.revokeObjectURL(url);
}
