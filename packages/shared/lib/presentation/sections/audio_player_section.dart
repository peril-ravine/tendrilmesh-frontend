library tendrilmesh_shared.presentation.sections.audio_player;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderAudioPlayerSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'audio-player';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final title = content['title'] as String? ?? '';
  final tracks = content['tracks'] as List<dynamic>? ?? [];

  if (title.isNotEmpty) {
    final heading = document.createElement('h3');
    heading.className = 'player-title';
    heading.textContent = title;
    container.appendChild(heading);
  }

  final player = document.createElement('div');
  player.className = 'player-controls';

  final audio = document.createElement('audio') as HTMLAudioElement;
  audio.controls = true;
  audio.className = 'audio-element';
  player.appendChild(audio);

  final trackList = document.createElement('div');
  trackList.className = 'track-list';

  String? activeUrl;

  void playTrack(String url, HTMLElement el) {
    if (activeUrl == url) {
      if (audio.paused) {
        audio.play();
      } else {
        audio.pause();
      }
      return;
    }
    activeUrl = url;
    audio.src = url;
    audio.play();
    el.classList.add('track-active');
  }

  for (var i = 0; i < tracks.length; i++) {
    final trackData = tracks[i] as Map<String, dynamic>?;
    if (trackData == null) continue;

    final url = (trackData['url'] ?? trackData['src'] ?? trackData['audioUrl'])
            as String? ??
        '';
    final duration = trackData['duration'] as String? ?? '';
    final metadata = trackData['metadata'] as Map<String, dynamic>? ?? {};
    final trackTitle = metadata['title'] as String? ?? "Track ${i + 1}";
    final artist = metadata['artist'] as String? ?? '';

    final trackEl = document.createElement('div') as HTMLElement;
    trackEl.className = 'track-item';
    trackEl.setAttribute('data-track-index', i.toString());

    if (url.isNotEmpty) {
      trackEl.classList.add('track-playable');
      final trackUrl = url;
      trackEl.onClick.listen((_) => playTrack(trackUrl, trackEl));
    }

    final titleEl = document.createElement('span');
    titleEl.className = 'track-title';
    titleEl.textContent = artist.isEmpty ? trackTitle : '$trackTitle — $artist';
    trackEl.appendChild(titleEl);

    if (duration.isNotEmpty) {
      final durationEl = document.createElement('span');
      durationEl.className = 'track-duration';
      durationEl.textContent = duration;
      trackEl.appendChild(durationEl);
    }

    trackList.appendChild(trackEl);
  }

  container.appendChild(player);
  container.appendChild(trackList);

  return container;
}
