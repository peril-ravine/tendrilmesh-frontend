import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import 'server_log_viewer_service.dart';

HTMLDivElement initializeServerLogViewerRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '650px';
  final String h = config['height'] != null ? '${config['height']}px' : '350px';

  final ServerLogViewerService service = ServerLogViewerService();
  service.initialize();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card terminal-shell $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';

  // --- Filter bar: level filter (server-side) ---
  final filterBar = document.createElement('div') as HTMLDivElement;
  filterBar.className = 'trellis-widget-header';
  filterBar.style.display = 'flex';
  filterBar.style.gap = '8px';
  filterBar.style.alignItems = 'center';

  final levelSelect = document.createElement('select') as HTMLSelectElement
    ..className = 'form-select';
  for (final entry in const [
    ['', 'All levels'],
    ['ERROR', 'Error'],
    ['WARNING', 'Warning'],
    ['INFO', 'Info'],
    ['DEBUG', 'Debug'],
  ]) {
    final opt = document.createElement('option') as HTMLOptionElement
      ..value = entry[0]
      ..text = entry[1];
    levelSelect.appendChild(opt);
  }
  levelSelect.addEventListener(
      'change',
      ((Event e) {
        service.levelFilter = levelSelect.value;
        service.reload();
      }).toJS);

  final filterLabel = document.createElement('span') as HTMLSpanElement
    ..textContent = 'Level:'
    ..style.fontSize = '0.8rem';
  filterBar.append(filterLabel);
  filterBar.append(levelSelect);
  card.appendChild(filterBar);

  // --- Scrollable terminal body ---
  final logBody = document.createElement('div') as HTMLDivElement;
  logBody.className = 'trellis-widget-content';
  logBody.style.flex = '1';
  logBody.style.padding = resolvedStyles['padding'] ?? '12px';
  logBody.style.fontFamily = 'monospace';
  logBody.style.color = resolvedStyles['textColor'] ?? '#4AF626';
  logBody.style.fontSize = '14px';
  logBody.style.lineHeight = '1.4';
  logBody.style.whiteSpace = 'pre-wrap';
  logBody.style.overflowY = 'auto';
  card.appendChild(logBody);

  _attachLogUpdateListener(service, logBody);

  return card;
}

void _attachLogUpdateListener(
    ServerLogViewerService service, HTMLDivElement body) {
  const int maxRollingLines = 100;

  int lastProcessedIndex = 0;
  int lastReplaceRevision = service.replaceRevision;

  void rebuild() {
    body.textContent = '';
    for (final line in service.logLines) {
      final lineDiv = document.createElement('div') as HTMLDivElement
        ..className = 'log-line-item'
        ..textContent = line;
      body.appendChild(lineDiv);
    }
    while (body.children.length > maxRollingLines) {
      body.removeChild(body.firstChild!);
    }
    lastProcessedIndex = service.logLines.length;
    body.scrollTop = body.scrollHeight;
  }

  // Initial population.
  rebuild();

  // The service dispatches a window 'message' event on any buffer change.
  EventStreamProviders.messageEvent.forTarget(window).listen((event) {
    // A backfill or poll snapshot replaces the whole buffer and bumps
    // replaceRevision — rebuild wholesale in that case.
    if (service.replaceRevision != lastReplaceRevision) {
      lastReplaceRevision = service.replaceRevision;
      rebuild();
      return;
    }

    // Otherwise it's a live single-line append — draw only the new tail.
    if (service.logLines.length > lastProcessedIndex) {
      for (int i = lastProcessedIndex; i < service.logLines.length; i++) {
        final lineDiv = document.createElement('div') as HTMLDivElement
          ..className = 'log-line-item'
          ..textContent = service.logLines[i];
        body.appendChild(lineDiv);
        while (body.children.length > maxRollingLines) {
          body.removeChild(body.firstChild!);
        }
      }
      lastProcessedIndex = service.logLines.length;
      body.scrollTop = body.scrollHeight;
    }
  });
}
