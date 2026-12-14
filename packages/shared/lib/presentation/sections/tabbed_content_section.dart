library tendrilmesh_shared.presentation.sections.tabbed_content;

import 'dart:js_interop';

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderTabbedContentSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'tabbed-content';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final tabs = content['tabs'] as List<dynamic>? ?? [];
  final defaultTab = content['defaultTab'] as int? ?? 0;

  final tabsNav = document.createElement('div');
  tabsNav.className = 'tabs-nav';

  final tabsContent = document.createElement('div');
  tabsContent.className = 'tabs-content';

  for (var i = 0; i < tabs.length; i++) {
    final tabData = tabs[i] as Map<String, dynamic>?;
    if (tabData == null) continue;

    final label = tabData['label'] as String? ?? '';
    final tabContent = tabData['content'] as String? ?? '';

    final tabButton = document.createElement('button') as HTMLButtonElement;
    tabButton.className = 'tab-button ${i == defaultTab ? 'active' : ''}';
    tabButton.textContent = label;
    tabButton.setAttribute('data-tab-index', i.toString());
    tabsNav.appendChild(tabButton);

    final tabPanel = document.createElement('div') as HTMLElement;
    tabPanel.className = 'tab-panel ${i == defaultTab ? 'active' : ''}';
    tabPanel.setAttribute('data-tab-index', i.toString());
    tabPanel.innerHTML = tabContent.toJS;
    tabsContent.appendChild(tabPanel);
  }

  container.appendChild(tabsNav);
  container.appendChild(tabsContent);

  return container;
}
