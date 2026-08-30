import 'dart:async';
import 'dart:js_interop';
import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';
import 'website_traffic_analytics_service.dart';
import '../notification_service.dart';

HTMLDivElement initializeWebsiteTrafficAnalyticsRenderer(
    Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '600px';
  final String h = config['height'] != null ? '${config['height']}px' : '400px';

  final WebsiteTrafficAnalyticsService service =
      WebsiteTrafficAnalyticsService();
  service.initialize();
  locator.register<WebsiteTrafficAnalyticsService>(service);

  final notify = locator.get<NotificationService>();
  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  // Main UI Card Element Frame Container
  final card = document.createElement('div') as HTMLDivElement;
  card.className =
      'trellis-widget-card website-traffic-analytics $styleClassName';
  card.style.width = w;
  card.style.height = h;

  // 1. Header Area
  final header = document.createElement('div') as HTMLDivElement;
  header.className = 'trellis-widget-header';

  final headerTitle = document.createElement('span') as HTMLSpanElement;
  headerTitle.innerText = '🌐 TRAFFIC MONITOR // LIVE';

  final activePulse = document.createElement('span') as HTMLSpanElement;
  activePulse.className = 'flash';
  activePulse.innerText = '● LIVE RECON';
  activePulse.style.fontSize = '11px';
  activePulse.style.color = 'var(--primary)';

  header.append(headerTitle);
  header.append(activePulse);
  card.append(header);

  // 2. Navigation Tab Bar
  final tabContainer = document.createElement('div') as HTMLDivElement;
  tabContainer.className = 'tab-container';

  final overviewTab = document.createElement('button') as HTMLButtonElement;
  overviewTab.className = 'tab-button active';
  overviewTab.innerText = 'Overview';

  final pagesTab = document.createElement('button') as HTMLButtonElement;
  pagesTab.className = 'tab-button';
  pagesTab.innerText = 'Top Pages';

  final referrersTab = document.createElement('button') as HTMLButtonElement;
  referrersTab.className = 'tab-button';
  referrersTab.innerText = 'Referrers';

  tabContainer.append(overviewTab);
  tabContainer.append(pagesTab);
  tabContainer.append(referrersTab);
  card.append(tabContainer);

  // 3. Central Content Viewer Pane
  final contentPane = document.createElement('div') as HTMLDivElement;
  contentPane.className = 'trellis-widget-content-uilog';
  contentPane.style.padding = '16px';
  contentPane.style.overflowY = 'auto';
  card.append(contentPane);

  // Layout View Renderers
  void renderOverview() {
    contentPane.className = 'trellis-widget-content-uilog';
    contentPane.innerHTML = ''.toJS;

    final logWrapper = document.createElement('div') as HTMLDivElement;
    logWrapper.style.display = 'flex';
    logWrapper.style.flexDirection = 'column-reverse';
    logWrapper.style.maxHeight = '100%';
    contentPane.append(logWrapper);

    // Initial dummy data logs
    final initialLogs = [
      'GET /api/v1/auth - 200 OK [FR]',
      'GET /dashboard - 200 OK [US]',
      'POST /telemetry/dispatch - 201 Created [JP]',
    ];

    for (var logText in initialLogs) {
      final line = document.createElement('span') as HTMLSpanElement;
      line.className = 'log-line-item';
      line.innerText =
          '[${DateTime.now().toIso8601String().substring(11, 19)}] $logText';
      logWrapper.append(line);
    }
  }

  void renderTopPages() {
    contentPane.className = 'trellis-widget-content';
    contentPane.innerHTML = '''
      <table class="data-table">
        <thead>
          <tr>
            <th>Endpoint Route</th>
            <th>Visits</th>
            <th>Bounce Rate</th>
          </tr>
        </thead>
        <tbody>
          <tr><td>/dashboard</td><td>14,205</td><td>24.2%</td></tr>
          <tr><td>/docs/api/v2</td><td>8,912</td><td>12.5%</td></tr>
          <tr><td>/pricing/enterprise</td><td>3,114</td><td>48.9%</td></tr>
          <tr><td>/checkout/success</td><td>942</td><td>4.1%</td></tr>
        </tbody>
      </table>
    '''
        .toJS;
  }

  void renderReferrers() {
    contentPane.className = 'trellis-widget-content';
    contentPane.innerHTML = '''
      <table class="data-table">
        <thead>
          <tr>
            <th>Source Domain</th>
            <th>Traffic Weight</th>
            <th>Conversion Rate</th>
          </tr>
        </thead>
        <tbody>
          <tr><td>github.com/repositories</td><td>54.2%</td><td>12.4%</td></tr>
          <tr><td>google.com / organic</td><td>28.1%</td><td>8.2%</td></tr>
          <tr><td>news.ycombinator.com</td><td>12.5%</td><td>18.1%</td></tr>
          <tr><td>t.co / twitter</td><td>5.2%</td><td>2.0%</td></tr>
        </tbody>
      </table>
    '''
        .toJS;
  }

  // Interactive Tab Routing Logic
  void switchTab(HTMLButtonElement selectedButton, Function renderView) {
    overviewTab.className = 'tab-button';
    pagesTab.className = 'tab-button';
    referrersTab.className = 'tab-button';

    selectedButton.className = 'tab-button active';
    renderView();
  }

  // 2. Add .toJS to convert the Dart closures to JavaScript event listeners
  overviewTab.addEventListener(
      'click', ((Event e) => switchTab(overviewTab, renderOverview)).toJS);
  pagesTab.addEventListener(
      'click', ((Event e) => switchTab(pagesTab, renderTopPages)).toJS);
  referrersTab.addEventListener(
      'click', ((Event e) => switchTab(referrersTab, renderReferrers)).toJS);

  // Initialize Default State
  renderOverview();

  // 4. Live Stream Traffic Simulator Network Hook
  final List<String> paths = [
    '/index',
    '/analytics',
    '/billing',
    '/settings',
    '/api/v2/metrics'
  ];
  final List<String> codes = [
    '200 OK',
    '200 OK',
    '404 Not Found',
    '500 Err',
    '204 No Content'
  ];
  final List<String> locs = ['US', 'DE', 'BR', 'CA', 'SG', 'UK'];

  Timer.periodic(const Duration(milliseconds: 2500), (timer) {
    // Stop if the widget element is removed from DOM to avoid memory leak
    if (!document.body!.contains(card)) {
      timer.cancel();
      return;
    }

    if (overviewTab.classList.contains('active')) {
      final logWrapper = contentPane.firstChild as HTMLDivElement?;
      if (logWrapper != null) {
        final randomPath = (paths..shuffle()).first;
        final randomCode = (codes..shuffle()).first;
        final randomLoc = (locs..shuffle()).first;

        final newLine = document.createElement('span') as HTMLSpanElement;
        newLine.className = 'log-line-item';
        newLine.innerText =
            '[${DateTime.now().toIso8601String().substring(11, 19)}] GET $randomPath - $randomCode [$randomLoc]';

        logWrapper.append(newLine);

        // Keep terminal memory footprint lightweight
        if (logWrapper.children.length > 25) {
          logWrapper.removeChild(logWrapper.firstChild!);
        }
      }
    }
  });

  return card;
}
