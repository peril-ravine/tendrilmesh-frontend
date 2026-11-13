part of trellis_shared.widgets.site_configurator_render;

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

  // Public-page sections only — Dashboard/OPA/admin sections are
  // wired to dashboard pages, not draggable page content.
  const publicCategories = {'Frontend', 'Booking'};
  final publicComponents = <Map<String, String>>[
    for (final entry in availableSections.entries)
      if (publicCategories.contains(entry.value['category']))
        {
          'type': entry.key,
          'label': '${paletteMeta[entry.key]?.$1 ?? _humanizeSection(entry.key)}',
          'desc': '${paletteMeta[entry.key]?.$2 ?? '${entry.value['category']} section'}',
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

/// 'bookingPicker' → 'Booking Picker' — fallback label for sections
/// without a paletteMeta entry.
String _humanizeSection(String type) {
  final words = type
      .replaceAllMapped(RegExp('([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}')
      .split(RegExp('[\s_\-]+'))
      .where((w) => w.isNotEmpty)
      .toList();
  if (words.isEmpty) return type;
  return words
      .map((w) => w[0].toUpperCase() + w.substring(1))
      .join(' ');
}
