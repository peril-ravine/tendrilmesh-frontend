import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;
import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';
import 'node_monitor_service.dart';
import '../notification_service.dart';

HTMLDivElement initializeNodeMonitorRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '600px';
  final String h = config['height'] != null ? '${config['height']}px' : '400px';

  final NodeMonitorService service = NodeMonitorService();
  service.initialize();
  locator.register<NodeMonitorService>(service);

  final notify = locator.get<NotificationService>();
  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  // Main UI Card Element Frame Container
  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card node-monitor $styleClassName';
  card.style.width = w;
  card.style.height = h;

  // 1. Cyber Header Setup
  final header = document.createElement('div') as HTMLDivElement;
  header.className = 'trellis-widget-header';

  final headerTitle = document.createElement('span') as HTMLSpanElement;
  headerTitle.innerText = '📡 P2P NODE ENGINE // CORE';

  final activePulse = document.createElement('span') as HTMLSpanElement;
  activePulse.className = 'flash';
  activePulse.innerText = '● NODE_ONLINE';
  activePulse.style.fontSize = '11px';
  activePulse.style.color = 'var(--primary)';

  header.append(headerTitle);
  header.append(activePulse);
  card.append(header);

  // 2. Navigation Tab Bar
  final tabContainer = document.createElement('div') as HTMLDivElement;
  tabContainer.className = 'tab-container';

  final peersTab = document.createElement('button') as HTMLButtonElement;
  peersTab.className = 'tab-button active';
  peersTab.innerText = 'Connected Peers';

  final bandwidthTab = document.createElement('button') as HTMLButtonElement;
  bandwidthTab.className = 'tab-button';
  bandwidthTab.innerText = 'Bandwidth IO';

  final blocksTab = document.createElement('button') as HTMLButtonElement;
  blocksTab.className = 'tab-button';
  blocksTab.innerText = 'Block Log';

  tabContainer.append(peersTab);
  tabContainer.append(bandwidthTab);
  tabContainer.append(blocksTab);
  card.append(tabContainer);

  // 3. Central Content Viewer Pane
  final contentPane = document.createElement('div') as HTMLDivElement;
  contentPane.className = 'trellis-widget-content';
  contentPane.style.padding = '16px';
  contentPane.style.overflowY = 'auto';
  card.append(contentPane);

  // Layout View Renderers
  void renderPeers() {
    contentPane.className = 'trellis-widget-content';
    contentPane.innerHTML = '''
      <table class="data-table">
        <thead>
          <tr>
            <th>Node Address ID</th>
            <th>Ping</th>
            <th>Client Version</th>
            <th>Status</th>
          </tr>
        </thead>
        <tbody>
          <tr><td>192.168.42.101:8033</td><td>14ms</td><td>v3.1.0-alpha</td><td style="color:var(--primary)">Synced</td></tr>
          <tr><td>[2001:db8::ff00:42]:8033</td><td>89ms</td><td>v3.0.8-stable</td><td style="color:var(--primary)">Synced</td></tr>
          <tr><td>45.79.112.30:8033</td><td>142ms</td><td>v3.1.0-alpha</td><td style="color:var(--warning)">Catching Up</td></tr>
          <tr><td>104.244.42.1:8033</td><td>310ms</td><td>v2.9.4-legacy</td><td style="color:var(--danger)">Stalled</td></tr>
        </tbody>
      </table>
    '''
        .toJS;
  }

  void renderBandwidth() {
    contentPane.className = 'trellis-widget-content';
    contentPane.innerHTML = '''
      <table class="data-table">
        <thead>
          <tr>
            <th>Direction</th>
            <th>Rate</th>
            <th>Total Aggregated</th>
          </tr>
        </thead>
        <tbody>
          <tr><td>Inbound Tx (Rx)</td><td>4.21 MB/s</td><td>142.8 GB</td></tr>
          <tr><td>Outbound Tx (Tx)</td><td>1.89 MB/s</td><td>64.1 GB</td></tr>
          <tr><td>Dropping Rate</td><td>0.00 B/s</td><td>1.2 MB (Corrupted)</td></tr>
        </tbody>
      </table>
    '''
        .toJS;
  }

  void renderBlocks() {
    contentPane.className = 'trellis-widget-content-uilog';
    contentPane.innerHTML = ''.toJS;

    final logWrapper = document.createElement('div') as HTMLDivElement;
    logWrapper.style.display = 'flex';
    logWrapper.style.flexDirection = 'column-reverse';
    logWrapper.style.maxHeight = '100%';
    contentPane.append(logWrapper);

    // Initial blocks
    final initialBlocks = [
      'Validated block #4,891,012 [0x8f2a...1e4c] - 12 Transactions',
      'Validated block #4,891,013 [0x3c11...89fa] - 45 Transactions',
      'Validated block #4,891,014 [0xaa12...09bc] - 8 Transactions',
    ];

    for (var blockLog in initialBlocks) {
      final line = document.createElement('span') as HTMLSpanElement;
      line.className = 'log-line-item';
      line.innerText =
          '[${DateTime.now().toIso8601String().substring(11, 19)}] $blockLog';
      logWrapper.append(line);
    }
  }

  // Interactive Tab Routing Logic
  void switchTab(HTMLButtonElement selectedButton, Function renderView) {
    peersTab.className = 'tab-button';
    bandwidthTab.className = 'tab-button';
    blocksTab.className = 'tab-button';

    selectedButton.className = 'tab-button active';
    renderView();
  }

  // JS-Interop converted Event Listeners via `.toJS`
  peersTab.addEventListener(
      'click', ((Event e) => switchTab(peersTab, renderPeers)).toJS);
  bandwidthTab.addEventListener(
      'click', ((Event e) => switchTab(bandwidthTab, renderBandwidth)).toJS);
  blocksTab.addEventListener(
      'click', ((Event e) => switchTab(blocksTab, renderBlocks)).toJS);

  // Initialize Default State
  renderPeers();

  // 4. Live P2P Ledger Block Stream Event Loop
  int blockHeight = 4891014;
  final List<String> nodes = ['0x8f2a', '0x3c11', '0xaa12', '0x5e44', '0x21b2'];

  Timer.periodic(const Duration(milliseconds: 4000), (timer) {
    if (!document.body!.contains(card)) {
      timer.cancel();
      return;
    }

    if (blocksTab.classList.contains('active')) {
      final logWrapper = contentPane.firstChild as HTMLDivElement?;
      if (logWrapper != null) {
        blockHeight++;
        final randomHash = (nodes..shuffle()).first;
        final int txCount = math.Random().nextInt(60) +
            1; // Generates a number between 1 and 60

        final newLine = document.createElement('span') as HTMLSpanElement;
        newLine.className = 'log-line-item';
        newLine.innerText =
            '[${DateTime.now().toIso8601String().substring(11, 19)}] Validated block #$blockHeight [$randomHash...${blockHeight.toRadixString(16)}] - $txCount Transactions';
        logWrapper.append(newLine);

        if (logWrapper.children.length > 25) {
          logWrapper.removeChild(logWrapper.firstChild!);
        }
      }
    }
  });

  return card;
}
