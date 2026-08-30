import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import 'package:trellis_shared/application/services/style_resolver.dart';
import 'ui_log_viewer_service.dart';

HTMLDivElement initializeLogViewerRenderer(Map<String, dynamic> config) {
  // Read size strings directly from your localhost.json configuration file
  final String w = config['width'] != null ? '${config['width']}px' : '650px';
  final String h = config['height'] != null ? '${config['height']}px' : '350px';

  final LogViewerService service = LogViewerService();
  service.initialize();

  // Resolve StyleResolver
  final styleResolver = locator.get<StyleResolver>();

  // Resolve styles from config
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  // 1. Main UI Card Element Frame Container
  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card terminal-shell $styleClassName';
  card.style.width = w;
  card.style.height = h;

  // 3. Scrollable Screen Terminal Panel Body
  final logBody = document.createElement('div') as HTMLDivElement;
  logBody.className = 'trellis-widget-content-uilog';
  logBody.style.padding = resolvedStyles['padding'] ?? '12px';
  logBody.style.fontFamily = 'monospace';
  logBody.style.color = resolvedStyles['textColor'] ?? '#4AF626';
  logBody.style.fontSize = '14px';
  logBody.style.lineHeight = '1.4';
  logBody.style.whiteSpace = 'pre-wrap';
  card.appendChild(logBody);

  // Initial stream populate
  logBody.textContent = service.logLines.join('\n');

  // 4. Update elements safely upon incoming port logs
  // Modify ui_log_viewer_service to run appendLog notify events if needed
  // Or leverage a simple periodic polling loop for this sandbox branch:
  _attachLogUpdateListener(service, logBody);

  return card;
}

void _attachLogUpdateListener(LogViewerService service, HTMLDivElement body) {
  const int maxRollingLines = 5000;

  // Clean initial population setup
  body.textContent = '';
  for (var line in service.logLines) {
    final lineDiv = document.createElement('div') as HTMLDivElement;
    lineDiv.className = 'log-line-item';
    lineDiv.textContent = line;
    body.appendChild(lineDiv);
  }
  body.scrollTop = body.scrollHeight;

  // Listen directly to the service's stream instead of window
  service.onNewLog.listen((newLine) {
    final lineDiv = document.createElement('div') as HTMLDivElement;
    lineDiv.className = 'log-line-item';
    lineDiv.textContent = newLine;
    body.appendChild(lineDiv);

    // Cap memory leak overhead: drop old nodes off the top
    while (body.children.length > maxRollingLines) {
      body.removeChild(body.firstChild!);
    }

    // Pin scroll cleanly to bottom tracker line
    body.scrollTop = body.scrollHeight;
  });
}
