library tendrilmesh_shared.presentation.sections.media_modal;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderMediaModalSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'media-modal';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final mediaUrl = content['mediaUrl'] as String? ?? '';
  final mediaType = content['mediaType'] as String? ?? 'image';
  final title = content['title'] as String? ?? '';
  final description = content['description'] as String? ?? '';

  if (mediaUrl.isEmpty) {
    return container;
  }

  final mediaEl = document.createElement('div');
  mediaEl.className = 'media-content';

  if (mediaType == 'image') {
    final img = document.createElement('img') as HTMLImageElement;
    img.src = mediaUrl;
    img.alt = title;
    mediaEl.appendChild(img);
  } else if (mediaType == 'video') {
    final video = document.createElement('video') as HTMLVideoElement;
    video.src = mediaUrl;
    video.controls = true;
    mediaEl.appendChild(video);
  }

  container.appendChild(mediaEl);

  if (title.isNotEmpty) {
    final titleEl = document.createElement('h3');
    titleEl.className = 'media-title';
    titleEl.textContent = title;
    container.appendChild(titleEl);
  }

  if (description.isNotEmpty) {
    final descEl = document.createElement('p');
    descEl.className = 'media-description';
    descEl.textContent = description;
    container.appendChild(descEl);
  }

  return container;
}
