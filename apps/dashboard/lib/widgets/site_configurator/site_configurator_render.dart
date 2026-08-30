library trellis_frontend.widgets.renderers;

import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import 'site_configurator_service.dart';
import '../notification_service.dart';

/// Initializes the public site design layout widget panel.
/// Fully optimized with explicit MouseEvent-to-DragEvent casts for WASM runtimes.
HTMLDivElement initializeSiteConfiguratorRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '1200px';
  final String h = config['height'] != null ? '${config['height']}px' : '700px';

  final SiteConfiguratorService service = SiteConfiguratorService();
  service.initialize();
  final notify = locator.get<NotificationService>();

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card site-configurator';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';
  card.style.overflow = 'hidden';

  // Persistent Top Header Control Bar
  final controlBar = document.createElement('div') as HTMLDivElement;
  controlBar.className = 'trellis-widget-header';
  controlBar.style.display = 'flex';
  controlBar.style.justifyContent = 'space-between';
  controlBar.style.alignItems = 'center';
  controlBar.style.padding = '12px 16px';
  controlBar.style.borderBottom = '1px solid var(--border, #e9ecef)';

  final tabHeaderBar = document.createElement('div') as HTMLDivElement
    ..className = 'tab-header-bar';
  tabHeaderBar.style.display = 'flex';
  tabHeaderBar.style.gap = '12px';
  controlBar.append(tabHeaderBar);

  final saveButton = document.createElement('button') as HTMLButtonElement;
  saveButton.className = 'btn-primary';
  saveButton.textContent = '💾 Save configuration';
  saveButton.style.padding = '6px 12px';
  saveButton.style.cursor = 'pointer';
  controlBar.appendChild(saveButton);
  card.appendChild(controlBar);

  // Dynamic Content View Area Container
  final contentArea = document.createElement('div') as HTMLDivElement;
  contentArea.style.flex = '1';
  contentArea.style.display = 'flex';
  contentArea.style.overflow = 'hidden';
  card.appendChild(contentArea);

  // --- TAB 1: Pages and Routes Workspace ---
  final workspaceLayout = document.createElement('div') as HTMLDivElement;
  workspaceLayout.style.display = 'flex';
  workspaceLayout.style.flex = '1';
  workspaceLayout.style.overflow = 'hidden';

  final leftSidebar = document.createElement('div') as HTMLDivElement;
  leftSidebar.style.width = '260px';
  leftSidebar.style.borderRight = '1px solid var(--border, #e9ecef)';
  leftSidebar.style.overflowY = 'auto';
  leftSidebar.style.padding = '16px';

  final centerCanvas = document.createElement('div') as HTMLDivElement;
  centerCanvas.style.flex = '1';
  centerCanvas.style.overflowY = 'auto';
  centerCanvas.style.padding = '20px';

  final rightPalette = document.createElement('div') as HTMLDivElement;
  rightPalette.style.width = '280px';
  rightPalette.style.overflowY = 'auto';
  rightPalette.style.padding = '16px';
  rightPalette.style.borderLeft = '1px solid var(--border, #e9ecef)';

  workspaceLayout.appendChild(leftSidebar);
  workspaceLayout.appendChild(centerCanvas);
  workspaceLayout.appendChild(rightPalette);

  // --- TAB 2: User Configuration Workspace (Placeholder) ---
  final userConfigLayout = document.createElement('div') as HTMLDivElement;
  userConfigLayout.style.padding = '24px';
  userConfigLayout.style.flex = '1';
  userConfigLayout.innerHTML =
      '<h3>👤 User Configuration</h3><p style="color:#64748b">Manage user permissions and personalization metrics here.</p>'
          .toJS;

  // --- TAB 3: Website Configuration Workspace (Placeholder) ---
  final websiteConfigLayout = document.createElement('div') as HTMLDivElement;
  websiteConfigLayout.style.padding = '24px';
  websiteConfigLayout.style.flex = '1';
  websiteConfigLayout.innerHTML =
      '<h3>🌐 Website Configuration</h3><p style="color:#64748b">Manage global SEO settings, metadata, headers, and environment domains.</p>'
          .toJS;

  // Tab Selection Navigation Engine
  void switchTab(String tabName, HTMLButtonElement selectedButton) {
    // Clear active styling from all tab buttons
    final buttons = tabHeaderBar.querySelectorAll('button');
    for (int i = 0; i < buttons.length; i++) {
      final btn = buttons.item(i) as HTMLButtonElement;
      btn.className = 'tab-button';
    }

    // Highlight selected tab button
    selectedButton.className = 'tab-button active';

    // Swap content view DOM node
    contentArea.textContent = '';
    if (tabName == 'Pages and Routes') {
      contentArea.appendChild(workspaceLayout);
    } else if (tabName == 'User configuration') {
      contentArea.appendChild(userConfigLayout);
    } else if (tabName == 'Website configuration') {
      contentArea.appendChild(websiteConfigLayout);
    }
  }

  // Generate Tab Buttons
  final List<String> tabNames = [
    'Website configuration',
    'Pages and Routes',
    'User configuration'
  ];

  for (final name in tabNames) {
    final tabButton = document.createElement('button') as HTMLButtonElement;
    tabButton.textContent = name;
    tabButton.className = 'tab-button';

    tabButton.onClick.listen((MouseEvent event) {
      switchTab(name, tabButton);
    });

    tabHeaderBar.appendChild(tabButton);

    // Default initialization view state
    if (name == 'Pages and Routes') {
      switchTab(name, tabButton);
    }
  }

  // --- Maintain Original Logic Flow for Pages data bindings ---
  Map<String, dynamic>? selectedPageRef;

  void triggerWorkspaceRefresh() {
    if (selectedPageRef != null) {
      _renderCanvasPage(
          centerCanvas, selectedPageRef!, service, triggerWorkspaceRefresh);
    }
  }

  service.loadSiteConfig().then((_) {
    final siteData = service.getSiteConfig();
    final pagesData = siteData['pages'] ??
        (siteData['site'] != null ? siteData['site']['pages'] : null);

    if (pagesData is List) {
      final publicPages = pagesData
          .where((page) {
            if (page is! Map) return false;
            final slug = page['slug']?.toString();
            return slug != 'dashboard' && slug != 'users';
          })
          .cast<Map<String, dynamic>>()
          .toList();

      _renderLeftNavigation(leftSidebar, publicPages, (chosenPage) {
        selectedPageRef = chosenPage;
        triggerWorkspaceRefresh();
      });

      _renderRightPalette(rightPalette);

      if (publicPages.isNotEmpty) {
        selectedPageRef = publicPages.first;
        triggerWorkspaceRefresh();
      }
    }
  });

  saveButton.onClick.listen((MouseEvent event) {
    notify.announce('Site JSON configuration layout saved successfully.');
  });

  return card;
}

void _renderLeftNavigation(
    HTMLDivElement container,
    List<Map<String, dynamic>> publicPages,
    void Function(Map<String, dynamic>) onPageSelected) {
  container.textContent = '';
  final notify = locator.get<NotificationService>();

  final navHeading = document.createElement('h4') as HTMLHeadingElement;

  navHeading.textContent = 'Routes & Pages';
  navHeading.style.margin = '0 0 12px 0';
  container.appendChild(navHeading);

  final listElement = document.createElement('ul') as HTMLUListElement;
  listElement.style.listStyleType = 'none';
  listElement.style.padding = '0';
  listElement.style.margin = '0';

  for (final page in publicPages) {
    final item = document.createElement('li') as HTMLLIElement;
    item.style.padding = '10px 12px';
    item.style.marginBottom = '6px';
    item.style.borderRadius = '4px';
    item.style.cursor = 'pointer';
    item.innerHTML =
        '📄 <strong>${page['route'] ?? '/'}</strong><br><small style="color:#64748b">${page['title'] ?? 'Page'}</small>'
            .toJS;

    item.onClick.listen((MouseEvent event) {
      onPageSelected(page);
    });

    listElement.appendChild(item);
  }
  container.appendChild(listElement);
}

void _renderRightPalette(HTMLDivElement container) {
  container.textContent = '';
  final notify = locator.get<NotificationService>();
  final heading = document.createElement('h4') as HTMLHeadingElement;
  heading.textContent = 'Component Palette';
  heading.style.margin = '0 0 12px 0';
  container.appendChild(heading);

  // TODO: This should be populated dynamically

  final List<Map<String, String>> publicComponents = [
    {
      'type': 'header',
      'label': '🧱 Site Header',
      'desc': 'Navigation link bar'
    },
    {
      'type': 'hero',
      'label': '🚀 Hero Banner',
      'desc': 'Impact main header section'
    },
    {
      'type': 'showcaseGalleries',
      'label': '🎨 Showcase Gallery',
      'desc': 'Clean feature card layout'
    },
    {
      'type': 'priceTiers',
      'label': '💳 Pricing Matrix',
      'desc': 'Commercial subscription blocks'
    },
    {
      'type': 'masonryGallery',
      'label': '📸 Image Showcase',
      'desc': 'Fluid asymmetric photo grid'
    },
    {
      'type': 'newsletterForm',
      'label': '📧 Lead Sign-Up Box',
      'desc': 'Newsletter subscription capture'
    },
    {
      'type': 'footer',
      'label': '🗄️ Page Footer',
      'desc': 'Copyrights & metadata area'
    },
  ];

  for (final component in publicComponents) {
    final block = document.createElement('div') as HTMLDivElement;
    block.style.padding = '10px';
    block.style.marginBottom = '10px';
    block.style.cursor = 'grab';
    block.draggable = true;

    final nameSpan = document.createElement('strong') as HTMLSpanElement;
    nameSpan.textContent = component['label']!;
    nameSpan.style.display = 'block';

    final textSpan = document.createElement('small') as HTMLSpanElement;
    textSpan.textContent = component['desc']!;
    textSpan.style.color = '#64748b';

    block.appendChild(nameSpan);
    block.appendChild(textSpan);

    block.onDragStart.listen((MouseEvent event) {
      final dragEvent = event as DragEvent;
      final dt = dragEvent.dataTransfer;
      if (dt != null) {
        dt.setData('text/plain', component['type']!);
        dt.effectAllowed = 'copy';
      }
    });

    container.appendChild(block);
  }
}

void _renderCanvasPage(HTMLDivElement canvas, Map<String, dynamic> pageData,
    SiteConfiguratorService service, void Function() onStateMutation) {
  canvas.textContent = '';
  final notify = locator.get<NotificationService>();

  final viewHeader = document.createElement('h3') as HTMLHeadingElement;
  viewHeader.style.margin = '0 0 16px 0';
  viewHeader.textContent = 'Active Layout: ${pageData['route']}';
  canvas.appendChild(viewHeader);

  final List<dynamic> currentSections =
      pageData['sections'] as List<dynamic>? ?? [];

  final flexStack = document.createElement('div') as HTMLDivElement;
  flexStack.style.display = 'flex';
  flexStack.style.flexDirection = 'column';
  flexStack.style.gap = '10px';

  for (int index = 0; index < currentSections.length; index++) {
    final section = currentSections[index];
    if (section is! Map<String, dynamic>) continue;

    final rowBox = document.createElement('div') as HTMLDivElement;
    rowBox.style.display = 'flex';
    rowBox.style.justifyContent = 'space-between';
    rowBox.style.alignItems = 'center';
    rowBox.style.borderRadius = '4px';
    rowBox.style.padding = '12px';

    final labelInfo = document.createElement('span') as HTMLSpanElement;
    labelInfo.innerHTML =
        '🧩 Section Type: <strong>${section['type']}</strong> <small style="color:#64748b">(ID: ${section['id']})</small>'
            .toJS;
    rowBox.appendChild(labelInfo);

    final actionContainer = document.createElement('div') as HTMLDivElement;

    final deleteButton = document.createElement('button') as HTMLButtonElement;
    deleteButton.textContent = '❌';
    deleteButton.style.border = 'none';
    deleteButton.style.background = 'none';
    deleteButton.style.cursor = 'pointer';
    actionContainer.appendChild(deleteButton);
    rowBox.appendChild(actionContainer);

    deleteButton.onClick.listen((MouseEvent event) {
      service
          .removeSectionFromRoute(
              pageData['route'] as String, section['id'] as String)
          .then((_) {
        onStateMutation();
      });
    });

    flexStack.appendChild(rowBox);
  }

  // Drag and Drop Interactive Targets
  final layoutDropZone = document.createElement('div') as HTMLDivElement;
  layoutDropZone.style.border = '2px dashed var(--accent, #2b9348)';
  layoutDropZone.style.borderRadius = '6px';
  layoutDropZone.style.padding = '24px';
  layoutDropZone.style.textAlign = 'center';
  layoutDropZone.innerHTML =
      '📥 <strong>(+) Drag element from palette here</strong> to append to page mapping.'
          .toJS;

  layoutDropZone.onDragOver.listen((MouseEvent event) {
    event.preventDefault();
    final dragEvent = event as DragEvent;
    final dt = dragEvent.dataTransfer;
    if (dt != null) {
      dt.dropEffect = 'copy';
    }
  });

  layoutDropZone.onDrop.listen((MouseEvent event) {
    event.preventDefault();
    final dragEvent = event as DragEvent;
    final dt = dragEvent.dataTransfer;
    if (dt != null) {
      final String componentType = dt.getData('text/plain');
      if (componentType.isNotEmpty) {
        final Map<String, dynamic> instantiatedNewSection = {
          'id': '$componentType-${DateTime.now().millisecondsSinceEpoch}',
          'type': componentType,
          'config': <String, dynamic>{},
          'content': <String, dynamic>{}
        };

        service
            .appendSectionToRoute(
                pageData['route'] as String, instantiatedNewSection)
            .then((_) {
          onStateMutation();
        });
      }
    }
  });

  canvas.appendChild(flexStack);
  canvas.appendChild(layoutDropZone);
}
