import 'dart:js_interop';
import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

HTMLDivElement initializeWebsiteTrafficAnalyticsRenderer(
    Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '600px';
  final String h = config['height'] != null ? '${config['height']}px' : '400px';

  final WebsiteTrafficAnalyticsService service =
      WebsiteTrafficAnalyticsService();
  service.initialize();

  final notify = locator.get<NotificationService>();
  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className =
      'trellis-widget-card website-traffic-analytics $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';

  // --- Header with day-range selector ---
  final header = document.createElement('div') as HTMLDivElement;
  header.className = 'trellis-widget-header';
  header.style.display = 'flex';
  header.style.justifyContent = 'space-between';
  header.style.alignItems = 'center';

  final headerTitle = document.createElement('span') as HTMLSpanElement;
  headerTitle.innerText = '🌐 Traffic Analytics';
  header.append(headerTitle);

  final rangeSelect = document.createElement('select') as HTMLSelectElement
    ..className = 'form-select';
  for (final entry in const [
    ['7', 'Last 7 days'],
    ['30', 'Last 30 days'],
    ['90', 'Last 90 days'],
  ]) {
    final opt = document.createElement('option') as HTMLOptionElement
      ..value = entry[0]
      ..text = entry[1];
    rangeSelect.appendChild(opt);
  }
  header.append(rangeSelect);
  card.append(header);

  // --- Tabs ---
  final tabContainer = document.createElement('div') as HTMLDivElement;
  tabContainer.className = 'tab-container';

  final overviewTab = document.createElement('button') as HTMLButtonElement
    ..className = 'tab-button active'
    ..innerText = 'Overview';
  final pagesTab = document.createElement('button') as HTMLButtonElement
    ..className = 'tab-button'
    ..innerText = 'Top Pages';
  final referrersTab = document.createElement('button') as HTMLButtonElement
    ..className = 'tab-button'
    ..innerText = 'Referrers';

  tabContainer.append(overviewTab);
  tabContainer.append(pagesTab);
  tabContainer.append(referrersTab);
  card.append(tabContainer);

  // --- Content pane ---
  final contentPane = document.createElement('div') as HTMLDivElement;
  contentPane.className = 'trellis-widget-content';
  contentPane.style.flex = '1';
  contentPane.style.padding = '16px';
  contentPane.style.overflowY = 'auto';
  card.append(contentPane);

  int currentDays() => int.tryParse(rangeSelect.value) ?? 7;

  void showLoading() {
    contentPane.textContent = 'Loading…';
  }

  void showError(Object e) {
    contentPane.textContent = 'Failed to load analytics.';
    notify.announce('Analytics error: $e');
  }

  // --- Overview: stat cards + top-pages summary ---
  void renderOverview() {
    showLoading();
    service.getSummary(days: currentDays()).then((summary) {
      contentPane.textContent = '';

      final statRow = document.createElement('div') as HTMLDivElement;
      statRow.style.display = 'flex';
      statRow.style.gap = '16px';
      statRow.style.marginBottom = '16px';
      statRow.style.flexWrap = 'wrap';

      void statCard(String label, String value) {
        final box = document.createElement('div') as HTMLDivElement;
        box.style.flex = '1';
        box.style.minWidth = '120px';
        box.style.padding = '12px';
        box.style.border = '1px solid rgba(74, 246, 38, 0.3)';
        box.style.borderRadius = '4px';

        final v = document.createElement('div') as HTMLDivElement
          ..textContent = value
          ..style.fontSize = '1.75rem'
          ..style.fontWeight = 'bold';
        final l = document.createElement('div') as HTMLDivElement
          ..textContent = label
          ..style.fontSize = '0.8rem'
          ..style.color = '#94a3b8';
        box.append(v);
        box.append(l);
        statRow.append(box);
      }

      statCard('Pageviews', '${summary['pageviews'] ?? 0}');
      statCard('Unique sessions', '${summary['unique_sessions'] ?? 0}');
      contentPane.append(statRow);

      // Top pages from the summary payload
      final topPages = summary['top_pages'];
      if (topPages is List && topPages.isNotEmpty) {
        contentPane.append(_pagesTable(topPages));
      } else {
        final empty = document.createElement('p') as HTMLParagraphElement
          ..textContent = 'No pageviews recorded in this window yet.'
          ..style.color = '#94a3b8';
        contentPane.append(empty);
      }
    }).catchError((e) {
      showError(e);
    });
  }

  void renderTopPages() {
    showLoading();
    service.getPages(days: currentDays()).then((pages) {
      contentPane.textContent = '';
      if (pages.isEmpty) {
        contentPane.textContent = 'No page data in this window.';
        return;
      }
      contentPane.append(_pagesTable(pages));
    }).catchError((e) {
      showError(e);
    });
  }

  void renderReferrers() {
    showLoading();
    service.getReferrers(days: currentDays()).then((refs) {
      contentPane.textContent = '';
      if (refs.isEmpty) {
        contentPane.textContent = 'No referrer data in this window.';
        return;
      }

      final table = document.createElement('table') as HTMLTableElement
        ..className = 'data-table';
      final thead = document.createElement('thead') as HTMLTableSectionElement;
      final hrow = document.createElement('tr') as HTMLTableRowElement;
      for (final head in const ['Referrer', 'Count']) {
        final th = document.createElement('th') as HTMLTableCellElement
          ..textContent = head;
        hrow.append(th);
      }
      thead.append(hrow);
      table.append(thead);

      final tbody = document.createElement('tbody') as HTMLTableSectionElement;
      for (final ref in refs) {
        final row = document.createElement('tr') as HTMLTableRowElement;
        final refCell = document.createElement('td') as HTMLTableCellElement
          ..textContent = ref['referrer']?.toString() ?? '(direct)';
        final countCell = document.createElement('td') as HTMLTableCellElement
          ..textContent = ref['count']?.toString() ?? '0';
        row.append(refCell);
        row.append(countCell);
        tbody.append(row);
      }
      table.append(tbody);
      contentPane.append(table);
    }).catchError((e) {
      showError(e);
    });
  }

  // Currently active renderer, re-invoked when the day-range changes.
  void Function() activeRenderer = renderOverview;

  void switchTab(HTMLButtonElement selectedButton, void Function() renderView) {
    overviewTab.className = 'tab-button';
    pagesTab.className = 'tab-button';
    referrersTab.className = 'tab-button';
    selectedButton.className = 'tab-button active';
    activeRenderer = renderView;
    renderView();
  }

  overviewTab.addEventListener(
      'click', ((Event e) => switchTab(overviewTab, renderOverview)).toJS);
  pagesTab.addEventListener(
      'click', ((Event e) => switchTab(pagesTab, renderTopPages)).toJS);
  referrersTab.addEventListener(
      'click', ((Event e) => switchTab(referrersTab, renderReferrers)).toJS);
  rangeSelect.addEventListener('change', ((Event e) => activeRenderer()).toJS);

  renderOverview();

  autoRefreshWidget(card, 'website_traffic_analytics',
      const Duration(seconds: 60), () async => activeRenderer());

  return card;
}

/// Builds a "page / views" table from an analytics pages/top_pages list.
HTMLTableElement _pagesTable(List<dynamic> pages) {
  final table = document.createElement('table') as HTMLTableElement
    ..className = 'data-table';

  final thead = document.createElement('thead') as HTMLTableSectionElement;
  final hrow = document.createElement('tr') as HTMLTableRowElement;
  for (final head in const ['Page', 'Views']) {
    final th = document.createElement('th') as HTMLTableCellElement
      ..textContent = head;
    hrow.append(th);
  }
  thead.append(hrow);
  table.append(thead);

  final tbody = document.createElement('tbody') as HTMLTableSectionElement;
  for (final page in pages) {
    if (page is! Map) continue;
    final row = document.createElement('tr') as HTMLTableRowElement;
    final slugCell = document.createElement('td') as HTMLTableCellElement
      ..textContent = page['page_slug']?.toString() ?? '(unknown)';
    final viewsCell = document.createElement('td') as HTMLTableCellElement
      ..textContent = page['views']?.toString() ?? '0';
    row.append(slugCell);
    row.append(viewsCell);
    tbody.append(row);
  }
  table.append(tbody);
  return table;
}
