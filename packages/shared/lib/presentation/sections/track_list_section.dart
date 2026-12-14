library tendrilmesh_shared.presentation.sections.track_list;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import 'waveform_player_section.dart';

/// Track list for song detail pages — fetches the enriched song payload
/// from `/api/songs/{slug}` (tracks, projects, series) and renders each
/// track with a waveform player.
///
/// Content options:
///   slug / item_slug / item.slug — song slug
///   title                       — optional heading override
Element renderTrackListSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'track-list';

  final content = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  final item = content['item'] is Map
      ? (content['item'] as Map).cast<String, dynamic>()
      : null;

  final slug = (content['slug'] ??
          content['item_slug'] ??
          item?['slug'] ??
          item?['id'] ??
          '')
      .toString();

  if (slug.isEmpty) return container;

  final title = (content['title'] ?? 'Tracks').toString();

  final heading = document.createElement('h3') as HTMLElement
    ..className = 'track-list-title'
    ..textContent = title;
  container.appendChild(heading);

  final apiUrl =
      document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
  if (apiUrl == null) return container;
  final client = ApiClient(baseUrl: apiUrl.content);

  client.getJson('/songs/$slug').then((song) {
    if (container.parentNode == null) return;

    final tracks = song['tracks'] is List
        ? (song['tracks'] as List).cast<Map<String, dynamic>>()
        : <Map<String, dynamic>>[];

    if (tracks.isEmpty) {
      final empty = document.createElement('p') as HTMLElement
        ..className = 'track-list-empty'
        ..textContent = 'No tracks available.';
      container.appendChild(empty);
      return;
    }

    for (final track in tracks) {
      final itemEl = document.createElement('div') as HTMLElement
        ..className = 'track-item';

      final header = document.createElement('div') as HTMLElement
        ..className = 'track-item-header';
      final meta = [
        track['track_type']?.toString(),
        track['duration'] != null ? '${track['duration']}s' : null,
        track['bpm'] != null ? '${track['bpm']} bpm' : null,
        track['key'],
      ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
      header.textContent = meta.isEmpty
          ? (track['name']?.toString() ?? 'Track')
          : '${track['name'] ?? 'Track'} — $meta';
      itemEl.appendChild(header);

      final src =
          (track['file_url'] ?? track['url'] ?? track['file_path'] ?? '')
              .toString();
      if (src.isNotEmpty) {
        final playerSection = Section(
          id: 'track-${track['id'] ?? tracks.indexOf(track)}',
          type: SectionType.waveformPlayer,
          config: const {},
          content: {
            'src': src,
            'label': track['name']?.toString() ?? '',
            'peaks': track['waveform_data'],
          },
        );
        itemEl.appendChild(
            renderWaveformPlayerSection(playerSection, designTokens));
      }

      container.appendChild(itemEl);
    }
  }).catchError((Object e) {
    TendrilMeshLogger.error('trackList fetch failed', e);
    final err = document.createElement('p') as HTMLElement
      ..className = 'track-list-empty'
      ..textContent = 'Could not load tracks.';
    container.appendChild(err);
  });

  return container;
}
