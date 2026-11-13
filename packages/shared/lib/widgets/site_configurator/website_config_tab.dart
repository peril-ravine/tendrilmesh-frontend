part of trellis_shared.widgets.site_configurator_render;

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
