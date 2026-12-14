library tendrilmesh_shared.presentation.sections.series_list;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';

/// Series index — grid of published series cards linking to
/// `/series/{slug}` detail pages. Port of the original /series listing.
Element renderSeriesListSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'series-list detail-noir';

  final apiUrl =
      document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
  if (apiUrl == null) return container;
  final client = ApiClient(baseUrl: apiUrl.content);

  client.getJson('/series').then((data) {
    container.textContent = '';
    final list = data['data'] is List ? data['data'] as List : const [];
    if (list.isEmpty) {
      container.appendChild(document.createElement('p') as HTMLElement
        ..className = 'feed-empty'
        ..textContent = 'No series yet.');
      return;
    }
    final grid = document.createElement('div') as HTMLElement
      ..className = 'detail-related-grid';
    for (final raw in list) {
      if (raw is! Map) continue;
      final s = raw.cast<String, dynamic>();
      final slug = '${s['slug'] ?? ''}';
      if (slug.isEmpty) continue;
      final a = document.createElement('a') as HTMLAnchorElement
        ..className = 'detail-related-card'
        ..href = '/series/$slug';
      final image = '${s['featured_image'] ?? ''}';
      if (image.isNotEmpty) {
        a.appendChild(document.createElement('div') as HTMLElement
          ..className = 'detail-related-media'
          ..appendChild(document.createElement('img') as HTMLImageElement
            ..src = image
            ..alt = '${s['title'] ?? ''}'
            ..loading = 'lazy'));
      }
      a.appendChild(document.createElement('span') as HTMLElement
        ..className = 'detail-related-type'
        ..textContent = '${s['kind'] ?? 'series'}');
      a.appendChild(document.createElement('h4') as HTMLElement
        ..className = 'detail-related-title'
        ..textContent = '${s['title'] ?? ''}');
      final desc = '${s['description'] ?? ''}';
      if (desc.isNotEmpty) {
        a.appendChild(document.createElement('p') as HTMLElement
          ..className = 'detail-related-sub'
          ..textContent = desc);
      }
      grid.appendChild(a);
    }
    container.appendChild(grid);
  }).catchError((Object e) {
    TendrilMeshLogger.error('series list fetch failed', e);
  });

  return container;
}
