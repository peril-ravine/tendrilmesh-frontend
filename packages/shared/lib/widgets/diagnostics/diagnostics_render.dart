import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

/// Diagnostics widget — runs the node health-check battery and lists each
/// check with pass/warn/fail status, plus client-side widget↔server
/// channel smoke results. Manual refresh + auto-refresh every 60s.
HTMLDivElement initializeDiagnosticsRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '560px';
  final String h = config['height'] != null ? '${config['height']}px' : '420px';

  final service = DiagnosticsService();
  final notify = locator.get<NotificationService>();
  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card diagnostics $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';

  final header = document.createElement('div') as HTMLDivElement
    ..className = 'trellis-widget-header';
  header.append(document.createElement('span') as HTMLSpanElement
    ..innerText = '🩺 DIAGNOSTICS');
  final refresh = document.createElement('button') as HTMLButtonElement
    ..className = 'diagnostics-refresh'
    ..innerText = '↻ Run checks'
    ..style.marginLeft = 'auto'
    ..style.fontSize = '11px';
  header.append(refresh);
  card.append(header);

  final summary = document.createElement('div') as HTMLDivElement
    ..className = 'diagnostics-summary';
  card.append(summary);

  final pane = document.createElement('div') as HTMLDivElement
    ..className = 'trellis-widget-content diagnostics-checks';
  pane.style.flex = '1';
  pane.style.overflowY = 'auto';
  pane.style.padding = '12px 16px';
  card.append(pane);

  final checksPane = document.createElement('div') as HTMLDivElement
    ..className = 'diagnostics-checks-list';
  pane.append(checksPane);

  final smokeHeader = document.createElement('div') as HTMLDivElement
    ..className = 'diagnostics-section-label'
    ..innerText = 'WIDGET CHANNELS';
  pane.append(smokeHeader);
  final smokePane = document.createElement('div') as HTMLDivElement
    ..className = 'diagnostics-smoke';
  pane.append(smokePane);

  void render(Map<String, dynamic> data) {
    final checks = (data['checks'] as List?) ?? const [];
    final sum = (data['summary'] as Map?)?.cast<String, dynamic>() ?? {};

    summary.textContent = '';
    void chip(String label, String cls) {
      summary.append(document.createElement('span') as HTMLSpanElement
        ..className = 'diagnostics-chip $cls'
        ..innerText = label);
    }

    chip('✓ ${sum['pass'] ?? 0} pass', 'ok');
    chip('⚠ ${sum['warn'] ?? 0} warn', 'warn');
    chip('✗ ${sum['fail'] ?? 0} fail', 'fail');
    if (data['ran_at'] != null) {
      summary.append(document.createElement('span') as HTMLSpanElement
        ..className = 'diagnostics-ran'
        ..innerText = 'ran ${data['ran_at']}');
    }

    checksPane.textContent = '';
    for (final raw in checks) {
      if (raw is! Map) continue;
      final check = raw.cast<String, dynamic>();
      final status = '${check['status'] ?? 'pass'}';
      final row = document.createElement('div') as HTMLDivElement
        ..className = 'diagnostics-check diagnostics-$status';

      final icon = document.createElement('span') as HTMLSpanElement
        ..className = 'diagnostics-icon'
        ..innerText = status == 'pass' ? '✓' : (status == 'warn' ? '⚠' : '✗');
      final name = document.createElement('span') as HTMLSpanElement
        ..className = 'diagnostics-name'
        ..innerText = '${check['name'] ?? ''}';
      final detail = document.createElement('span') as HTMLSpanElement
        ..className = 'diagnostics-detail'
        ..innerText = '${check['detail'] ?? ''}';

      row.append(icon);
      row.append(name);
      row.append(detail);
      checksPane.append(row);
    }
  }

  void renderSmoke(List<WidgetSmokeResult> results) {
    smokePane.textContent = '';
    var pass = 0;
    var fail = 0;
    for (final r in results) {
      if (r.ok) {
        pass++;
      } else {
        fail++;
      }
      final row = document.createElement('div') as HTMLDivElement
        ..className = 'diagnostics-check diagnostics-${r.ok ? 'pass' : 'fail'}';
      final icon = document.createElement('span') as HTMLSpanElement
        ..className = 'diagnostics-icon'
        ..innerText = r.ok ? '✓' : '✗';
      final name = document.createElement('span') as HTMLSpanElement
        ..className = 'diagnostics-name'
        ..innerText = r.probe.label;
      final detail = document.createElement('span') as HTMLSpanElement
        ..className = 'diagnostics-detail'
        ..innerText = r.ok
            ? '${r.latencyMs}ms'
            : (r.error ?? 'unreachable');
      row.append(icon);
      row.append(name);
      row.append(detail);
      smokePane.append(row);
    }
    smokeHeader.innerText =
        'WIDGET CHANNELS — $pass ok${fail > 0 ? ', $fail failed' : ''}';
  }

  void fail(Object e) {
    pane.textContent = 'Diagnostics unavailable — admin role required.';
    notify.announce('Diagnostics error: $e');
  }

  Future<void> run() async {
    smokePane.textContent = '';
    smokePane.append(document.createElement('div') as HTMLDivElement
      ..className = 'diagnostics-detail'
      ..innerText = 'probing widget channels…');
    try {
      final results = await locator.get<WidgetSmokeService>().run();
      renderSmoke(results);
    } catch (_) {
      smokeHeader.innerText = 'WIDGET CHANNELS — unavailable';
    }
    try {
      final data = await service.run();
      if (data != null) render(data);
    } catch (e) {
      fail(e);
    }
  }

  refresh.onClick.listen((_) => run());
  run();
  autoRefreshWidget(card, 'diagnostics', const Duration(seconds: 60), run,
      livePrefixes: const {});

  return card;
}
