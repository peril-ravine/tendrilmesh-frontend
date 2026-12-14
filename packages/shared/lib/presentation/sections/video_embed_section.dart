library tendrilmesh_shared.presentation.sections.video_embed;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderVideoEmbedSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'video-embed';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final videoUrl = content['videoUrl'] as String? ?? '';
  final title = content['title'] as String? ?? '';
  final autoplay = content['autoplay'] as bool? ?? false;

  if (videoUrl.isEmpty) {
    return container;
  }

  final videoContainer = document.createElement('div');
  videoContainer.className = 'video-container';

  final iframe = document.createElement('iframe') as HTMLIFrameElement;
  iframe.src = videoUrl;
  if (autoplay) {
    iframe.allow = 'autoplay';
  }
  iframe.className = 'video-iframe';

  videoContainer.appendChild(iframe);
  container.appendChild(videoContainer);

  if (title.isNotEmpty) {
    final titleEl = document.createElement('h3');
    titleEl.className = 'video-title';
    titleEl.textContent = title;
    container.appendChild(titleEl);
  }

  return container;
}
