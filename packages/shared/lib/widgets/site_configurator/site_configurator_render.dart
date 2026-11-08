library trellis_shared.widgets.site_configurator_render;

import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import 'section_content_form.dart';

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

  // Changes save per-action against the admin API (validated + broadcast
  // server-side); this button just refreshes the workspace from the server.
  final saveButton = document.createElement('button') as HTMLButtonElement;
  saveButton.className = 'btn-primary';
  saveButton.textContent = '🔄 Refresh';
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

  // --- TAB 2: User Configuration Workspace ---
  // How users are organized (departments / teams / design groups), distinct
  // from the User Manager tool (accounts / roles / permissions). Populated by
  // _renderUserConfigTab on first view.
  final userConfigLayout = document.createElement('div') as HTMLDivElement;
  userConfigLayout.style.padding = '24px';
  userConfigLayout.style.flex = '1';
  userConfigLayout.style.overflowY = 'auto';
  var userConfigLoaded = false;

  // --- TAB 3: Website Configuration Workspace ---
  // Populated on config load by _renderWebsiteConfigTab (General settings,
  // Theme & Design Tokens, SEO).
  final websiteConfigLayout = document.createElement('div') as HTMLDivElement;
  websiteConfigLayout.style.padding = '24px';
  websiteConfigLayout.style.flex = '1';
  websiteConfigLayout.style.overflowY = 'auto';
  websiteConfigLayout.textContent = 'Loading website configuration…';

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
      if (!userConfigLoaded) {
        userConfigLoaded = true;
        _renderUserConfigTab(userConfigLayout, service);
      }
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

      _renderLeftNavigation(leftSidebar, publicPages, service, (chosenPage) {
        selectedPageRef = chosenPage;
        triggerWorkspaceRefresh();
      });

      _renderRightPalette(rightPalette);

      if (publicPages.isNotEmpty) {
        selectedPageRef = publicPages.first;
        triggerWorkspaceRefresh();
      }
    }

    // Populate the Website-configuration tab (General + Theme + SEO).
    _renderWebsiteConfigTab(websiteConfigLayout, service);
  });

  // Live reload: when the server broadcasts a config change (from any admin
  // action, including our own writes), refresh the workspace. Uses the unified
  // RealtimeService so it also works under the LAMP polling fallback.
  try {
    final realtime = locator.get<RealtimeService>();
    realtime.events.listen((event) {
      final name = (event['event'] ?? event['type'])?.toString() ?? '';
      if (name == 'config-updated') {
        TrellisLogger.info('Site configurator: applying live config update');
        service.loadSiteConfig().then((_) => triggerWorkspaceRefresh());
      }
    });
  } catch (_) {
    // RealtimeService not registered (e.g. isolated widget test) — skip.
  }

  saveButton.onClick.listen((MouseEvent event) {
    service.loadSiteConfig().then((_) {
      triggerWorkspaceRefresh();
      notify.announce('Configuration reloaded from server.');
    });
  });

  return card;
}

void _renderLeftNavigation(
    HTMLDivElement container,
    List<Map<String, dynamic>> publicPages,
    SiteConfiguratorService service,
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
    item.style.display = 'flex';
    item.style.justifyContent = 'space-between';
    item.style.alignItems = 'center';
    item.style.padding = '10px 12px';
    item.style.marginBottom = '6px';
    item.style.borderRadius = '4px';
    item.style.cursor = 'pointer';

    final label = document.createElement('span') as HTMLSpanElement;
    label.innerHTML =
        '📄 <strong>${page['route'] ?? '/'}</strong><br><small style="color:#64748b">${page['title'] ?? 'Page'}</small>'
            .toJS;
    label.style.flex = '1';
    label.onClick.listen((MouseEvent event) {
      onPageSelected(page);
    });
    item.appendChild(label);

    // Per-page delete
    final delBtn = document.createElement('button') as HTMLButtonElement;
    delBtn.textContent = '🗑️';
    delBtn.className = 'btn-danger btn-small';
    delBtn.title = 'Delete page';
    delBtn.onClick.listen((MouseEvent event) {
      event.stopPropagation();
      final slug = page['slug'] as String? ?? '';
      final ok = window.confirm('Delete page "$slug"? This cannot be undone.');
      if (!ok) return;
      service.deletePage(slug).then((_) {
        notify.announce('Page "$slug" deleted.');
      }).catchError((e) {
        notify.announce('Failed to delete page: $e');
      });
    });
    item.appendChild(delBtn);

    listElement.appendChild(item);
  }
  container.appendChild(listElement);

  // --- Add-page form ---
  final addWrap = document.createElement('div') as HTMLDivElement;
  addWrap.style.marginTop = '16px';
  addWrap.style.paddingTop = '12px';
  addWrap.style.borderTop = '1px solid var(--border, #e9ecef)';

  final addHeading = document.createElement('h5') as HTMLHeadingElement;
  addHeading.textContent = '➕ Add page';
  addHeading.style.margin = '0 0 8px 0';
  addWrap.appendChild(addHeading);

  final titleInput = document.createElement('input') as HTMLInputElement
    ..className = 'form-input'
    ..placeholder = 'Title (e.g. About)'
    ..style.width = '100%'
    ..style.marginBottom = '6px';
  final slugInput = document.createElement('input') as HTMLInputElement
    ..className = 'form-input'
    ..placeholder = 'slug (e.g. about)'
    ..style.width = '100%'
    ..style.marginBottom = '6px';
  final routeInput = document.createElement('input') as HTMLInputElement
    ..className = 'form-input'
    ..placeholder = 'route (e.g. /about)'
    ..style.width = '100%'
    ..style.marginBottom = '6px';

  final addBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'btn-primary btn-small'
    ..textContent = 'Create page';
  addBtn.onClick.listen((MouseEvent event) {
    final title = titleInput.value.trim();
    final slug = slugInput.value.trim();
    final route = routeInput.value.trim();
    if (title.isEmpty || slug.isEmpty || route.isEmpty) {
      notify.announce('Title, slug and route are all required.');
      return;
    }
    service.createPage(slug: slug, title: title, route: route).then((_) {
      notify.announce('Page "$title" created.');
    }).catchError((e) {
      notify.announce('Failed to create page: $e');
    });
  });

  addWrap.appendChild(titleInput);
  addWrap.appendChild(slugInput);
  addWrap.appendChild(routeInput);
  addWrap.appendChild(addBtn);
  container.appendChild(addWrap);
}

/// Builds the "Website configuration" tab as stacked sections:
///   1. General settings (site title / description / theme)
///   2. Theme & Design Tokens (existing token editor)
///   3. SEO & metadata (site-level + per-page)
void _renderWebsiteConfigTab(
    HTMLDivElement container, SiteConfiguratorService service) {
  container.textContent = '';

  // 1. General settings
  final generalSection = document.createElement('section') as HTMLElement;
  generalSection.style.marginBottom = '28px';
  container.appendChild(generalSection);
  _renderGeneralSettings(generalSection, service);

  // 2. Theme & design tokens
  final tokensSection = document.createElement('section') as HTMLElement;
  tokensSection.style.marginBottom = '28px';
  tokensSection.style.paddingTop = '20px';
  tokensSection.style.borderTop = '1px solid var(--border, #e9ecef)';
  container.appendChild(tokensSection);
  _renderDesignTokensEditor(tokensSection, service);

  // 3. SEO & metadata
  final seoSection = document.createElement('section') as HTMLElement;
  seoSection.style.paddingTop = '20px';
  seoSection.style.borderTop = '1px solid var(--border, #e9ecef)';
  container.appendChild(seoSection);
  _renderSeoEditor(seoSection, service);
}

/// General site settings: title, description, theme. Saved via a partial
/// site-config update (`PUT /admin/site-config`).
void _renderGeneralSettings(
    HTMLElement container, SiteConfiguratorService service) {
  final notify = locator.get<NotificationService>();
  final site = service.getSiteBlock();

  final heading = document.createElement('h3') as HTMLHeadingElement
    ..textContent = '⚙️ General settings'
    ..style.margin = '0 0 16px 0';
  container.appendChild(heading);

  final titleInput = document.createElement('input') as HTMLInputElement
    ..className = 'form-input'
    ..value = site['title']?.toString() ?? '';
  titleInput.style.width = '100%';
  final descInput = document.createElement('textarea') as HTMLTextAreaElement
    ..className = 'form-input'
    ..value = site['description']?.toString() ?? '';
  descInput.style.width = '100%';
  descInput.rows = 3;
  final themeInput = document.createElement('input') as HTMLInputElement
    ..className = 'form-input'
    ..value = site['theme']?.toString() ?? 'default';
  themeInput.style.width = '100%';

  container.appendChild(_labeledRow('Site title', titleInput));
  container.appendChild(_labeledRow('Site description', descInput));
  container.appendChild(_labeledRow('Theme', themeInput));

  final saveBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'btn-primary'
    ..textContent = '💾 Save general settings'
    ..style.marginTop = '8px';
  saveBtn.onClick.listen((MouseEvent event) {
    final partial = {
      'site': {
        'title': titleInput.value.trim(),
        'description': descInput.value.trim(),
        'theme': themeInput.value.trim(),
      }
    };
    service.updateSiteConfig(partial).then((_) {
      notify.announce('General settings saved.');
    }).catchError((e) {
      notify.announce('Failed to save settings: $e');
    });
  });
  container.appendChild(saveBtn);
}

/// A label + control stacked vertically (shared by the config sub-editors).
HTMLDivElement _labeledRow(String label, HTMLElement control) {
  final group = document.createElement('div') as HTMLDivElement;
  group.style.display = 'flex';
  group.style.flexDirection = 'column';
  group.style.gap = '4px';
  group.style.marginBottom = '12px';
  group.style.maxWidth = '560px';
  final lbl = document.createElement('label') as HTMLLabelElement
    ..textContent = label
    ..style.fontSize = '0.82rem'
    ..style.fontWeight = 'bold';
  group.appendChild(lbl);
  group.appendChild(control);
  return group;
}

/// Renders the design-token editor into the "Website configuration" tab.
/// Groups tokens by category (colors/typography/spacing/borderRadius) with a
/// simple key/value editor and a single save that PUTs /admin/design-tokens.
void _renderDesignTokensEditor(
    HTMLElement container, SiteConfiguratorService service) {
  container.textContent = '';
  final notify = locator.get<NotificationService>();

  final heading = document.createElement('h3') as HTMLHeadingElement;
  heading.textContent = '🎨 Design Tokens';
  heading.style.margin = '0 0 16px 0';
  container.appendChild(heading);

  final status = document.createElement('p') as HTMLParagraphElement;
  status.style.color = '#64748b';
  status.textContent = 'Loading design tokens…';
  container.appendChild(status);

  // key/value inputs registered per "category.key" so we can rebuild the map.
  final Map<String, HTMLInputElement> tokenInputs = {};

  service.getDesignTokens().then((tokens) {
    status.remove();

    if (tokens.isEmpty) {
      final empty = document.createElement('p') as HTMLParagraphElement;
      empty.style.color = '#64748b';
      empty.textContent = 'No design tokens defined for this site.';
      container.appendChild(empty);
      return;
    }

    tokens.forEach((category, value) {
      if (value is! Map) return;

      final catHeading = document.createElement('h4') as HTMLHeadingElement;
      catHeading.textContent = category;
      catHeading.style.margin = '16px 0 8px 0';
      catHeading.style.textTransform = 'capitalize';
      container.appendChild(catHeading);

      value.forEach((k, v) {
        final row = document.createElement('div') as HTMLDivElement;
        row.style.display = 'flex';
        row.style.alignItems = 'center';
        row.style.gap = '8px';
        row.style.marginBottom = '6px';

        final keyLabel = document.createElement('label') as HTMLLabelElement;
        keyLabel.textContent = k.toString();
        keyLabel.style.width = '140px';
        keyLabel.style.fontSize = '13px';

        final input = document.createElement('input') as HTMLInputElement
          ..className = 'form-input'
          ..value = v.toString()
          ..style.flex = '1';

        tokenInputs['$category.$k'] = input;

        row.appendChild(keyLabel);
        row.appendChild(input);
        container.appendChild(row);
      });
    });

    final saveTokensBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-primary'
      ..textContent = '💾 Save design tokens'
      ..style.marginTop = '16px';

    saveTokensBtn.onClick.listen((MouseEvent event) {
      // Rebuild the nested token map from the flat inputs.
      final rebuilt = <String, dynamic>{};
      tokenInputs.forEach((composite, input) {
        final dot = composite.indexOf('.');
        final category = composite.substring(0, dot);
        final key = composite.substring(dot + 1);
        (rebuilt[category] ??= <String, dynamic>{})[key] = input.value;
      });
      service.updateDesignTokens(rebuilt).then((_) {
        notify.announce('Design tokens saved.');
      }).catchError((e) {
        notify.announce('Failed to save design tokens: $e');
      });
    });

    container.appendChild(saveTokensBtn);
  }).catchError((e) {
    status.textContent = 'Failed to load design tokens: $e';
  });
}

/// The SEO fields shared by site-level and page-level metadata. Order + labels
/// mirror the frontend `PageSeo` shape the public renderer consumes.
const List<List<String>> _seoFields = [
  ['ogTitle', 'OG title'],
  ['ogDescription', 'OG description'],
  ['ogImage', 'OG image URL'],
  ['ogType', 'OG type (website, article…)'],
  ['twitterCard', 'Twitter card (summary, summary_large_image)'],
  ['canonical', 'Canonical URL'],
  ['robots', 'Robots (e.g. index, follow)'],
];

/// SEO & metadata editor. Site-level SEO saves via a partial site-config update;
/// per-page SEO saves via the page update endpoint. Both feed the `seo` object
/// the public renderer already reads.
void _renderSeoEditor(HTMLElement container, SiteConfiguratorService service) {
  final notify = locator.get<NotificationService>();

  final heading = document.createElement('h3') as HTMLHeadingElement
    ..textContent = '🔎 SEO & metadata'
    ..style.margin = '0 0 12px 0';
  container.appendChild(heading);

  // --- Site-level SEO ---
  final siteHeading = document.createElement('h4') as HTMLHeadingElement
    ..textContent = 'Site defaults'
    ..style.margin = '0 0 8px 0';
  container.appendChild(siteHeading);

  final site = service.getSiteBlock();
  final siteSeo = (site['seo'] is Map)
      ? (site['seo'] as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  final siteInputs = <String, HTMLInputElement>{};
  for (final field in _seoFields) {
    final key = field[0];
    final input = document.createElement('input') as HTMLInputElement
      ..className = 'form-input'
      ..value = siteSeo[key]?.toString() ?? '';
    input.style.width = '100%';
    siteInputs[key] = input;
    container.appendChild(_labeledRow(field[1], input));
  }

  final saveSiteBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'btn-primary'
    ..textContent = '💾 Save site SEO'
    ..style.marginBottom = '20px';
  saveSiteBtn.onClick.listen((MouseEvent event) {
    final seo = <String, dynamic>{};
    siteInputs.forEach((key, input) {
      final v = input.value.trim();
      if (v.isNotEmpty) seo[key] = v;
    });
    service.updateSiteConfig({
      'site': {'seo': seo}
    }).then((_) {
      notify.announce('Site SEO saved.');
    }).catchError((e) {
      notify.announce('Failed to save site SEO: $e');
    });
  });
  container.appendChild(saveSiteBtn);

  // --- Per-page SEO ---
  final pageHeading = document.createElement('h4') as HTMLHeadingElement
    ..textContent = 'Per-page overrides'
    ..style.margin = '12px 0 8px 0';
  container.appendChild(pageHeading);

  final pages = service.getPages().where((p) {
    final slug = p['slug']?.toString();
    return slug != 'dashboard' && slug != 'users';
  }).toList();

  if (pages.isEmpty) {
    final none = document.createElement('p') as HTMLParagraphElement
      ..className = 'content-item-meta'
      ..textContent = 'No pages to configure.';
    container.appendChild(none);
    return;
  }

  // Page selector + a form that rebinds to the chosen page's seo.
  final pageSelect = document.createElement('select') as HTMLSelectElement
    ..className = 'form-select';
  for (final p in pages) {
    final opt = document.createElement('option') as HTMLOptionElement
      ..value = p['slug']?.toString() ?? ''
      ..text = '${p['title'] ?? p['slug']} (${p['route'] ?? ''})';
    pageSelect.appendChild(opt);
  }
  container.appendChild(_labeledRow('Page', pageSelect));

  final pageFormHost = document.createElement('div') as HTMLDivElement;
  container.appendChild(pageFormHost);

  void renderPageForm() {
    pageFormHost.textContent = '';
    final slug = pageSelect.value;
    final page = pages.firstWhere(
      (p) => p['slug']?.toString() == slug,
      orElse: () => <String, dynamic>{},
    );
    final pageSeo = (page['seo'] is Map)
        ? (page['seo'] as Map).cast<String, dynamic>()
        : <String, dynamic>{};

    final pageInputs = <String, HTMLInputElement>{};
    for (final field in _seoFields) {
      final key = field[0];
      final input = document.createElement('input') as HTMLInputElement
        ..className = 'form-input'
        ..value = pageSeo[key]?.toString() ?? '';
      input.style.width = '100%';
      pageInputs[key] = input;
      pageFormHost.appendChild(_labeledRow(field[1], input));
    }

    final savePageBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-primary'
      ..textContent = '💾 Save page SEO';
    savePageBtn.onClick.listen((MouseEvent event) {
      final seo = <String, dynamic>{};
      pageInputs.forEach((key, input) {
        final v = input.value.trim();
        if (v.isNotEmpty) seo[key] = v;
      });
      service.updatePage(slug, {'seo': seo}).then((_) {
        notify.announce('SEO saved for "$slug".');
      }).catchError((e) {
        notify.announce('Failed to save page SEO: $e');
      });
    });
    pageFormHost.appendChild(savePageBtn);
  }

  pageSelect.onChange.listen((Event event) => renderPageForm());
  renderPageForm();
}

/// User configuration tab — manages the user-organization structure
/// (departments / teams / design groups) and memberships. Distinct from the
/// User Manager (accounts / roles / permissions).
void _renderUserConfigTab(
    HTMLDivElement container, SiteConfiguratorService service) {
  final notify = locator.get<NotificationService>();

  void refresh() => _renderUserConfigTab(container, service);

  container.textContent = '';

  final heading = document.createElement('h3') as HTMLHeadingElement
    ..textContent = '👥 User organization'
    ..style.margin = '0 0 4px 0';
  container.appendChild(heading);

  final blurb = document.createElement('p') as HTMLParagraphElement
    ..className = 'content-item-meta'
    ..textContent =
        'Organize users into departments, teams, and design groups. This is '
            'separate from account roles and permissions.'
    ..style.margin = '0 0 16px 0';
  container.appendChild(blurb);

  final listHost = document.createElement('div') as HTMLDivElement
    ..textContent = 'Loading organization units…';
  container.appendChild(listHost);

  // --- Create-unit form ---
  final createWrap = document.createElement('div') as HTMLDivElement;
  createWrap.style.marginTop = '20px';
  createWrap.style.paddingTop = '16px';
  createWrap.style.borderTop = '1px solid var(--border, #e9ecef)';
  createWrap.style.maxWidth = '560px';

  final createHeading = document.createElement('h4') as HTMLHeadingElement
    ..textContent = '➕ New unit'
    ..style.margin = '0 0 8px 0';
  createWrap.appendChild(createHeading);

  final nameInput = document.createElement('input') as HTMLInputElement
    ..className = 'form-input'
    ..placeholder = 'Name (e.g. Engineering)';
  nameInput.style.width = '100%';
  final typeSelect = document.createElement('select') as HTMLSelectElement
    ..className = 'form-select';
  for (final t in const ['department', 'team', 'group']) {
    final o = document.createElement('option') as HTMLOptionElement
      ..value = t
      ..text = t;
    typeSelect.appendChild(o);
  }
  final descInput = document.createElement('input') as HTMLInputElement
    ..className = 'form-input'
    ..placeholder = 'Description (optional)';
  descInput.style.width = '100%';

  final createBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'btn-primary'
    ..textContent = 'Create unit';
  createBtn.onClick.listen((MouseEvent event) {
    final name = nameInput.value.trim();
    if (name.isEmpty) {
      notify.announce('Unit name is required.');
      return;
    }
    service
        .createOrganizationUnit(
          name: name,
          type: typeSelect.value,
          description: descInput.value.trim(),
        )
        .then((_) {
      notify.announce('Unit "$name" created.');
      refresh();
    }).catchError((e) {
      notify.announce('Failed to create unit: $e');
    });
  });

  createWrap.appendChild(_labeledRow('Name', nameInput));
  createWrap.appendChild(_labeledRow('Type', typeSelect));
  createWrap.appendChild(_labeledRow('Description', descInput));
  createWrap.appendChild(createBtn);
  container.appendChild(createWrap);

  // --- Load + render the unit list ---
  service.getOrganizationUnits().then((units) {
    listHost.textContent = '';
    if (units.isEmpty) {
      listHost.className = 'content-item-meta';
      listHost.textContent = 'No organization units yet. Create one below.';
      return;
    }

    for (final unit in units) {
      listHost.appendChild(_orgUnitRow(unit, service, notify, refresh));
    }
  }).catchError((e) {
    listHost.textContent = 'Failed to load organization units: $e';
  });
}

/// One organization unit row: name/type/member-count with delete + a toggle to
/// manage members inline.
HTMLDivElement _orgUnitRow(
    Map<String, dynamic> unit,
    SiteConfiguratorService service,
    NotificationService notify,
    void Function() onChanged) {
  final id = unit['id'] is int ? unit['id'] as int : int.tryParse('${unit['id']}')!;

  final box = document.createElement('div') as HTMLDivElement
    ..className = 'content-item';
  box.style.marginBottom = '8px';

  final headerRow = document.createElement('div') as HTMLDivElement;
  headerRow.style.display = 'flex';
  headerRow.style.justifyContent = 'space-between';
  headerRow.style.alignItems = 'center';

  final title = document.createElement('div') as HTMLDivElement;
  title.innerHTML =
      '<strong>${unit['name']}</strong> <small style="color:#64748b">'
              '${unit['type']} · ${unit['members_count'] ?? 0} member(s)</small>'
          .toJS;
  headerRow.appendChild(title);

  final btnRow = document.createElement('div') as HTMLDivElement;
  btnRow.style.display = 'flex';
  btnRow.style.gap = '6px';

  final membersBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'btn-small'
    ..textContent = '👥 Members';
  final delBtn = document.createElement('button') as HTMLButtonElement
    ..className = 'btn-danger btn-small'
    ..textContent = '🗑️';
  delBtn.title = 'Delete unit';
  delBtn.onClick.listen((MouseEvent event) {
    if (!window.confirm('Delete unit "${unit['name']}"?')) return;
    service.deleteOrganizationUnit(id).then((_) {
      notify.announce('Unit deleted.');
      onChanged();
    }).catchError((e) {
      notify.announce('Failed to delete unit: $e');
    });
  });
  btnRow.appendChild(membersBtn);
  btnRow.appendChild(delBtn);
  headerRow.appendChild(btnRow);

  box.appendChild(headerRow);

  // Collapsible member-management panel.
  final memberPanel = document.createElement('div') as HTMLDivElement;
  memberPanel.style.display = 'none';
  memberPanel.style.marginTop = '10px';
  memberPanel.style.paddingTop = '10px';
  memberPanel.style.borderTop = '1px solid var(--border, #e9ecef)';
  box.appendChild(memberPanel);

  var loaded = false;
  membersBtn.onClick.listen((MouseEvent event) {
    final showing = memberPanel.style.display != 'none';
    memberPanel.style.display = showing ? 'none' : 'block';
    if (!showing && !loaded) {
      loaded = true;
      _renderMemberPanel(memberPanel, id, service, notify);
    }
  });

  return box;
}

/// Members list + add/remove controls for a single unit.
void _renderMemberPanel(HTMLDivElement panel, int unitId,
    SiteConfiguratorService service, NotificationService notify) {
  panel.textContent = 'Loading members…';

  void reload() => _renderMemberPanel(panel, unitId, service, notify);

  // Load the unit (members) and the user list (picker) together.
  service.getOrganizationUnit(unitId).then((unit) {
    panel.textContent = '';

    final members = (unit['members'] is List)
        ? (unit['members'] as List)
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList()
        : <Map<String, dynamic>>[];

    // Current members table.
    if (members.isEmpty) {
      final none = document.createElement('div') as HTMLDivElement
        ..className = 'content-item-meta'
        ..textContent = 'No members yet.';
      panel.appendChild(none);
    } else {
      for (final m in members) {
        final row = document.createElement('div') as HTMLDivElement;
        row.style.display = 'flex';
        row.style.justifyContent = 'space-between';
        row.style.alignItems = 'center';
        row.style.padding = '4px 0';

        final label = document.createElement('span') as HTMLSpanElement;
        final pivotTitle = (m['pivot'] is Map)
            ? (m['pivot'] as Map)['title']?.toString()
            : null;
        label.textContent = '${m['name']}'
            '${pivotTitle != null && pivotTitle.isNotEmpty ? ' — $pivotTitle' : ''}';
        row.appendChild(label);

        final removeBtn = document.createElement('button') as HTMLButtonElement
          ..className = 'btn-danger btn-small'
          ..textContent = 'Remove';
        final uid = m['id'] is int ? m['id'] as int : int.tryParse('${m['id']}');
        removeBtn.onClick.listen((MouseEvent event) {
          if (uid == null) return;
          service.removeOrgMember(unitId, uid).then((_) {
            notify.announce('Member removed.');
            reload();
          }).catchError((e) {
            notify.announce('Failed to remove member: $e');
          });
        });
        row.appendChild(removeBtn);
        panel.appendChild(row);
      }
    }

    // Add-member controls.
    final addRow = document.createElement('div') as HTMLDivElement;
    addRow.style.display = 'flex';
    addRow.style.gap = '6px';
    addRow.style.marginTop = '10px';
    addRow.style.flexWrap = 'wrap';

    final userSelect = document.createElement('select') as HTMLSelectElement
      ..className = 'form-select';
    final loadingOpt = document.createElement('option') as HTMLOptionElement
      ..value = ''
      ..text = 'Loading users…';
    userSelect.appendChild(loadingOpt);

    final titleInput = document.createElement('input') as HTMLInputElement
      ..className = 'form-input'
      ..placeholder = 'Title (optional)';

    final addBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-primary btn-small'
      ..textContent = 'Add member';
    addBtn.onClick.listen((MouseEvent event) {
      final uid = int.tryParse(userSelect.value);
      if (uid == null) {
        notify.announce('Choose a user to add.');
        return;
      }
      service
          .addOrgMember(unitId, uid, title: titleInput.value.trim())
          .then((_) {
        notify.announce('Member added.');
        reload();
      }).catchError((e) {
        notify.announce('Failed to add member: $e');
      });
    });

    addRow.appendChild(userSelect);
    addRow.appendChild(titleInput);
    addRow.appendChild(addBtn);
    panel.appendChild(addRow);

    // Populate the user picker.
    service.getUsers().then((users) {
      userSelect.textContent = '';
      final placeholder = document.createElement('option') as HTMLOptionElement
        ..value = ''
        ..text = 'Select a user…';
      userSelect.appendChild(placeholder);
      for (final u in users) {
        final opt = document.createElement('option') as HTMLOptionElement
          ..value = '${u['id']}'
          ..text = '${u['name'] ?? u['email'] ?? 'User ${u['id']}'}';
        userSelect.appendChild(opt);
      }
    }).catchError((e) {
      userSelect.textContent = '';
      final opt = document.createElement('option') as HTMLOptionElement
        ..value = ''
        ..text = 'Failed to load users';
      userSelect.appendChild(opt);
    });
  }).catchError((e) {
    panel.textContent = 'Failed to load members: $e';
  });
}

void _renderRightPalette(HTMLDivElement container) {
  container.textContent = '';
  final heading = document.createElement('h4') as HTMLHeadingElement;
  heading.textContent = 'Component Palette';
  heading.style.margin = '0 0 12px 0';
  container.appendChild(heading);

  // Palette is generated from the shared section registry so every
  // registered Frontend section (including the PerilRavine-parity ones)
  // is draggable onto any page.
  const paletteMeta = <String, (String, String)>{
    'header': ('🧱 Site Header', 'Navigation link bar'),
    'hero': ('🚀 Hero Banner', 'Impact main header section'),
    'footer': ('🗄️ Page Footer', 'Copyrights & metadata area'),
    'feedList': ('📰 Content Feed', 'Aggregated type-filterable feed'),
    'postDetail': ('📄 Detail View', 'Noir content detail chrome'),
    'seriesList': ('📚 Series Index', 'Grid of series cards'),
    'seriesDetail': ('🗂️ Series Detail', 'Sections + media lightbox'),
    'trackList': ('🎵 Track List', 'Song tracks with players'),
    'waveformPlayer': ('🌊 Waveform', 'Canvas waveform audio player'),
    'timelineFeed': ('🕰️ Timeline', 'Year-grouped timeline feed'),
    'cartPanel': ('🛒 Cart & Checkout', 'Shopping cart panel'),
    'commercePanel': ('💳 Buy Box', 'Product purchase panel'),
    'donationForm': ('❤️ Donation', 'Donation form'),
    'comments': ('💬 Comments', 'Comment list + form'),
    'fanJoin': ('🤘 Fan Signup', 'Fan registration form'),
    'masonryGallery': ('📸 Image Showcase', 'Fluid asymmetric photo grid'),
    'showcaseGalleries': ('🎨 Showcase Gallery', 'Clean feature card layout'),
    'priceTiers': ('💳 Pricing Matrix', 'Commercial subscription blocks'),
    'newsletterForm': ('📧 Lead Sign-Up Box', 'Newsletter subscription capture'),
    'blogList': ('📝 Blog List', 'Post card grid'),
    'eventTimeline': ('📅 Events', 'Event schedule'),
    'productGrid': ('🛍️ Products', 'Merch card grid'),
    'audioPlayer': ('🎧 Player', 'Audio player'),
    'contactForm': ('✉️ Contact', 'Contact form'),
    'body': ('📄 Body', 'Rich text body'),
    'statsCounter': ('📊 Stats', 'Animated counters'),
    'ctaBlock': ('👉 CTA', 'Call to action block'),
    'alertBanner': ('🚨 Banner', 'Alert banner'),
  };

  final publicComponents = <Map<String, String>>[
    for (final entry in availableSections.entries)
      if (entry.value['category'] == 'Frontend')
        {
          'type': entry.key,
          'label': '${paletteMeta[entry.key]?.$1 ?? entry.key}',
          'desc': '${paletteMeta[entry.key]?.$2 ?? 'Section'}',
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

    // Edit the section's live content (text, images, buttons…).
    final editButton = document.createElement('button') as HTMLButtonElement;
    editButton.textContent = '✏️';
    editButton.title = 'Edit content';
    editButton.style.border = 'none';
    editButton.style.background = 'none';
    editButton.style.cursor = 'pointer';
    editButton.style.marginRight = '4px';
    actionContainer.appendChild(editButton);

    editButton.onClick.listen((MouseEvent event) {
      final slug = pageData['slug'] as String? ?? '';
      openSectionContentEditor(
        pageSlug: slug,
        section: section,
        service: service,
        onSaved: onStateMutation,
      );
    });

    final deleteButton = document.createElement('button') as HTMLButtonElement;
    deleteButton.textContent = '❌';
    deleteButton.style.border = 'none';
    deleteButton.style.background = 'none';
    deleteButton.style.cursor = 'pointer';
    actionContainer.appendChild(deleteButton);
    rowBox.appendChild(actionContainer);

    deleteButton.onClick.listen((MouseEvent event) {
      final slug = pageData['slug'] as String? ?? '';
      service.deleteSection(slug, section['id'] as String).then((_) {
        onStateMutation();
      }).catchError((e) {
        notify.announce('Failed to remove section: $e');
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
        final slug = pageData['slug'] as String? ?? '';
        service.addSection(
          slug,
          id: '$componentType-${DateTime.now().millisecondsSinceEpoch}',
          type: componentType,
          config: <String, dynamic>{},
          content: <String, dynamic>{},
        ).then((_) {
          onStateMutation();
        }).catchError((e) {
          final notify = locator.get<NotificationService>();
          notify.announce('Failed to add section: $e');
        });
      }
    }
  });

  canvas.appendChild(flexStack);
  canvas.appendChild(layoutDropZone);
}
