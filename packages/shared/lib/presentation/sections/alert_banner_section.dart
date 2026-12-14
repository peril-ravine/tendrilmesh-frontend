library tendrilmesh_shared.presentation.sections.alert_banner;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderAlertBannerSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div') as HTMLElement;
  container.className = 'alert-banner';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final message = content['message'] as String? ?? '';
  final type = content['type'] as String? ?? 'info';
  final dismissible = content['dismissible'] as bool? ?? true;

  container.setAttribute('data-alert-type', type);

  final messageEl = document.createElement('div');
  messageEl.className = 'alert-message';
  messageEl.textContent = message;
  container.appendChild(messageEl);

  if (dismissible) {
    final closeButton = document.createElement('button') as HTMLButtonElement;
    closeButton.className = 'alert-close';
    closeButton.textContent = '×';
    closeButton.setAttribute('aria-label', 'Close alert');
    container.appendChild(closeButton);
  }

  return container;
}
