library tendrilmesh_shared.presentation.sections.search_bar;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';

/// Search bar — submits to the node's public `GET /api/search` and
/// renders grouped hits inline beneath the form. Content hits link to
/// `/{collection}/{slug}`; catalog/geo/media hits render as text rows
/// (they have no public detail route).
Element renderSearchBarSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'search-bar';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final placeholder = content['placeholder'] as String? ?? 'Search...';
  final submitLabel = content['submitText'] as String? ?? 'Search';

  final form = document.createElement('form');
  form.className = 'search-form';

  final input = document.createElement('input') as HTMLInputElement;
  input.type = 'text';
  input.placeholder = placeholder;
  input.className = 'search-input';
  input.setAttribute('aria-label', placeholder);

  final button = document.createElement('button') as HTMLButtonElement;
  button.type = 'submit';
  button.className = 'search-button';
  button.textContent = submitLabel;

  form.appendChild(input);
  form.appendChild(button);
  container.appendChild(form);

  final results = document.createElement('div') as HTMLElement;
  results.className = 'search-results';
  container.appendChild(results);

  void onSubmit(Event e) {
    e.preventDefault();
    final q = input.value.trim();
    if (q.length < 2) {
      results.textContent = '';
      final note = document.createElement('p') as HTMLElement
        ..className = 'search-note'
        ..textContent = 'Type at least 2 characters to search.';
      results.appendChild(note);
      return;
    }
    unawaited(_runSearch(q, results, button));
  }

  form.addEventListener('submit', onSubmit.toJS);

  return container;
}

Future<void> _runSearch(
    String q, HTMLElement results, HTMLButtonElement button) async {
  button.disabled = true;
  results.textContent = '';
  final loading = document.createElement('p') as HTMLElement
    ..className = 'search-note'
    ..textContent = 'Searching…';
  results.appendChild(loading);

  try {
    final apiUrl =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement;
    final client = ApiClient(baseUrl: apiUrl.content);
    final data = await client.getJson(
        '/search?q=${Uri.encodeQueryComponent(q)}');

    results.textContent = '';
    var any = false;

    void addGroup(String label, List<dynamic> items,
        String Function(Map<String, dynamic>) describe,
        String Function(Map<String, dynamic>)? href) {
      if (items.isEmpty) return;
      any = true;
      final head = document.createElement('h4') as HTMLElement
        ..className = 'search-group-label'
        ..textContent = label;
      results.appendChild(head);
      final list = document.createElement('ul') as HTMLUListElement
        ..className = 'search-group';
      for (final raw in items) {
        if (raw is! Map) continue;
        final item = raw.map((k, v) => MapEntry(k.toString(), v));
        final li = document.createElement('li') as HTMLLIElement;
        final link = href?.call(item);
        if (link != null && link.isNotEmpty) {
          final a = document.createElement('a') as HTMLAnchorElement
            ..href = link
            ..textContent = describe(item);
          li.appendChild(a);
        } else {
          li.textContent = describe(item);
        }
        list.appendChild(li);
      }
      results.appendChild(list);
    }

    addGroup('Content', (data['content'] as List?) ?? const [],
        (i) => (i['title'] ?? i['slug'] ?? '').toString(),
        (i) {
          final c = i['collection']?.toString() ?? '';
          final s = i['slug']?.toString() ?? '';
          return c.isEmpty || s.isEmpty ? '' : '/$c/$s';
        });
    addGroup('Catalog', (data['catalog'] as List?) ?? const [],
        (i) => (i['name'] ?? i['sku'] ?? '').toString(), null);
    addGroup('Places', (data['geo'] as List?) ?? const [],
        (i) => (i['name'] ?? i['title'] ?? i['slug'] ?? '').toString(), null);
    addGroup('Media', (data['media'] as List?) ?? const [],
        (i) => (i['title'] ?? i['name'] ?? i['slug'] ?? '').toString(), null);

    if (!any) {
      final note = document.createElement('p') as HTMLElement
        ..className = 'search-note'
        ..textContent = 'No results for "$q".';
      results.appendChild(note);
    }
  } catch (e) {
    TendrilMeshLogger.error('Search failed', e);
    results.textContent = '';
    final note = document.createElement('p') as HTMLElement
      ..className = 'search-note search-error'
      ..textContent = 'Search is unavailable right now — please try again.';
    results.appendChild(note);
  } finally {
    button.disabled = false;
  }
}
