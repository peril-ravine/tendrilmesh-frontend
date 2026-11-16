import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

HTMLDivElement initializeDigitalCommonsRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '1100px';
  final String h = config['height'] != null ? '${config['height']}px' : '650px';

  final service = DigitalCommonsService();
  service.initialize();

  final notify = locator.get<NotificationService>();
  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card digital-commons $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';

  final header = document.createElement('div') as HTMLDivElement
    ..className = 'trellis-widget-header';
  header.append(document.createElement('span') as HTMLSpanElement
    ..innerText = '🌐 DIGITAL COMMONS');
  card.appendChild(header);

  // --- Tab bar ---
  final tabBar = document.createElement('div') as HTMLDivElement
    ..className = 'tab-container';
  card.appendChild(tabBar);

  // --- Content pane ---
  final pane = document.createElement('div') as HTMLDivElement
    ..className = 'trellis-widget-content';
  pane.style.flex = '1';
  pane.style.overflowY = 'auto';
  pane.style.padding = '16px';
  card.appendChild(pane);

  void loading() => pane.textContent = 'Loading…';
  void error(Object e) {
    pane.textContent = 'Failed to load.';
    notify.announce('Digital Commons error: $e');
  }

  // ----- Renderers per tab -----

  void renderBrowse() {
    loading();
    service.listResources().then((page) {
      pane.textContent = '';
      final resources = page['data'];
      if (resources is! List || resources.isEmpty) {
        pane.textContent = 'No resources yet.';
        return;
      }
      pane.appendChild(_resourceGrid(
        resources.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList(),
        service,
        notify,
        onChanged: renderBrowse,
      ));
    }).catchError((e) {
      error(e);
    });
  }

  void renderTrending() {
    loading();
    service.trending().then((list) {
      pane.textContent = '';
      if (list.isEmpty) {
        pane.textContent = 'Nothing trending in the last 7 days.';
        return;
      }
      pane.appendChild(_resourceGrid(list, service, notify, onChanged: renderTrending));
    }).catchError((e) {
      error(e);
    });
  }

  void renderSearch() {
    pane.textContent = '';

    final bar = document.createElement('div') as HTMLDivElement;
    bar.style.display = 'flex';
    bar.style.gap = '8px';
    bar.style.marginBottom = '12px';
    bar.style.flexWrap = 'wrap';

    final qInput = document.createElement('input') as HTMLInputElement
      ..className = 'form-input'
      ..placeholder = 'Search…'
      ..style.flex = '1';
    final typeInput = document.createElement('input') as HTMLInputElement
      ..className = 'form-input'
      ..placeholder = 'type (image, document…)';
    final tagsInput = document.createElement('input') as HTMLInputElement
      ..className = 'form-input'
      ..placeholder = 'tags (comma-sep)';
    final goBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-primary'
      ..textContent = 'Search';

    final results = document.createElement('div') as HTMLDivElement;

    void runSearch() {
      results.textContent = 'Searching…';
      service
          .search(
        q: qInput.value.trim(),
        type: typeInput.value.trim(),
        tags: tagsInput.value.trim(),
      )
          .then((list) {
        results.textContent = '';
        if (list.isEmpty) {
          results.textContent = 'No matches.';
          return;
        }
        results.appendChild(
            _resourceGrid(list, service, notify, onChanged: runSearch));
      }).catchError((e) {
        error(e);
      });
    }

    goBtn.addEventListener('click', ((Event e) => runSearch()).toJS);
    qInput.addEventListener('input', ((Event e) => runSearch()).toJS);

    bar.append(qInput);
    bar.append(typeInput);
    bar.append(tagsInput);
    bar.append(goBtn);
    pane.append(bar);
    pane.append(results);
  }

  void renderUpload() {
    pane.textContent = '';

    final form = document.createElement('div') as HTMLDivElement;
    form.style.maxWidth = '520px';
    form.style.display = 'flex';
    form.style.flexDirection = 'column';
    form.style.gap = '10px';

    final nameInput = document.createElement('input') as HTMLInputElement
      ..className = 'form-input'
      ..placeholder = 'Resource name';
    final typeSelect = document.createElement('select') as HTMLSelectElement
      ..className = 'form-select';
    for (final t in const [
      'document',
      'image',
      'video',
      'audio',
      'dataset',
      'code',
      'other'
    ]) {
      final o = document.createElement('option') as HTMLOptionElement
        ..value = t
        ..text = t;
      typeSelect.appendChild(o);
    }
    final descInput = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'form-input'
      ..placeholder = 'Description';
    final licenseInput = document.createElement('input') as HTMLInputElement
      ..className = 'form-input'
      ..placeholder = 'License (MIT, CC-BY…)';
    final tagsInput = document.createElement('input') as HTMLInputElement
      ..className = 'form-input'
      ..placeholder = 'tags (comma-separated)';
    final permSelect = document.createElement('select') as HTMLSelectElement
      ..className = 'form-select';
    for (final p in const ['public', 'private', 'collaborative']) {
      final o = document.createElement('option') as HTMLOptionElement
        ..value = p
        ..text = p;
      permSelect.appendChild(o);
    }
    final fileInput = document.createElement('input') as HTMLInputElement
      ..type = 'file'
      ..className = 'form-input';

    final createBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-primary'
      ..textContent = 'Create resource + upload';

    createBtn.addEventListener(
        'click',
        ((Event e) {
          final name = nameInput.value.trim();
          if (name.isEmpty) {
            notify.announce('Resource name is required.');
            return;
          }
          final tags = tagsInput.value
              .split(',')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();

          service
              .createResource(
            name: name,
            type: typeSelect.value,
            description: descInput.value.trim(),
            license: licenseInput.value.trim(),
            permissionLevel: permSelect.value,
            tags: tags,
          )
              .then((resource) {
            final id = resource['id']?.toString();
            final files = fileInput.files;
            if (id != null && files != null && files.length > 0) {
              return service.uploadFile(id, files.item(0)!).then((_) {
                notify.announce('Resource "$name" created and uploaded.');
                renderBrowse();
              });
            }
            notify.announce('Resource "$name" created.');
            return null;
          }).catchError((err) {
            notify.announce('Failed to create resource: $err');
          });
        }).toJS);

    for (final el in [
      _labeled('Name', nameInput),
      _labeled('Type', typeSelect),
      _labeled('Description', descInput),
      _labeled('License', licenseInput),
      _labeled('Tags', tagsInput),
      _labeled('Visibility', permSelect),
      _labeled('File', fileInput),
      createBtn,
    ]) {
      form.append(el);
    }
    pane.append(form);
  }

  // ----- Guilds tab — the village's guilds surfaced in the commons.
  // Read-only preview: rules, member roll, latest discussion and
  // classifieds. Full management lives in the Village widget.
  VillageService? villageService;

  void renderGuilds() {
    loading();
    villageService ??= VillageService();
    villageService!.guildsGet().then((res) {
      pane.textContent = '';
      if (res == null) {
        pane.textContent =
            'Guild directory unavailable — sign in and join a village.';
        return;
      }
      final guilds = (res['guilds'] as List? ?? const [])
          .whereType<Map>()
          .map((g) => g.cast<String, dynamic>())
          .toList();
      if (guilds.isEmpty) {
        pane.textContent =
            'No guilds in this village yet — villagers can found one '
            'from the Village widget.';
        return;
      }
      for (final g in guilds) {
        final cardEl = document.createElement('div') as HTMLDivElement
          ..className = 'content-item'
          ..style.marginBottom = '10px';
        final members = (g['members'] as List? ?? const [])
            .whereType<Map>()
            .where((m) => m['status'] == 'joined')
            .map((m) => '${m['user_name'] ?? 'member'}'
                '${m['role'] == 'founder' ? ' ★' : ''}')
            .join(', ');
        cardEl.append(document.createElement('div') as HTMLDivElement
          ..className = 'content-item-title'
          ..textContent = '🛡 ${g['name'] ?? 'Guild'}');
        cardEl.append(document.createElement('div') as HTMLDivElement
          ..className = 'content-item-meta'
          ..textContent = members.isEmpty ? 'No members' : members);

        final rules = (g['rules'] as String?)?.trim() ?? '';
        if (rules.isNotEmpty) {
          cardEl.append(document.createElement('div') as HTMLDivElement
            ..className = 'content-item-meta'
            ..style.whiteSpace = 'pre-wrap'
            ..textContent = '📜 $rules');
        }

        final posts = (g['posts'] as List? ?? const [])
            .whereType<Map>()
            .map((p) => p.cast<String, dynamic>())
            .take(3)
            .toList();
        for (final p in posts) {
          cardEl.append(document.createElement('div') as HTMLDivElement
            ..className = 'content-item-meta'
            ..textContent =
                '💬 ${p['user_name'] ?? 'member'}: ${p['body'] ?? ''}');
        }

        final classifieds = (g['classifieds'] as List? ?? const [])
            .whereType<Map>()
            .map((c) => c.cast<String, dynamic>())
            .take(3)
            .toList();
        for (final c in classifieds) {
          cardEl.append(document.createElement('div') as HTMLDivElement
            ..className = 'content-item-meta'
            ..textContent =
                '📌 ${c['title']}${(c['description'] as String?)?.isNotEmpty == true ? ' — ${c['description']}' : ''}');
        }
        pane.append(cardEl);
      }
      pane.append(document.createElement('p') as HTMLParagraphElement
        ..className = 'content-item-meta'
        ..textContent =
            'Manage guilds, funds and quests from the Village widget.');
    }).catchError((e) {
      error(e);
    });
  }

  /// Collapsible "Post a listing" form for village members.
  /// [onPosted] re-renders the tab so the new card appears immediately.
  HTMLDivElement _marketPostForm(void Function() onPosted) {
    final wrap = document.createElement('div') as HTMLDivElement
      ..style.marginBottom = '12px';
    final toggle = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-small'
      ..textContent = 'Post a listing';
    final form = document.createElement('div') as HTMLDivElement
      ..style.display = 'none'
      ..style.flexDirection = 'column'
      ..style.gap = '8px'
      ..style.marginTop = '8px'
      ..style.maxWidth = '520px';

    final titleInput = document.createElement('input') as HTMLInputElement
      ..className = 'form-input'
      ..placeholder = 'Title *'
      ..maxLength = 140;
    final businessInput = document.createElement('input') as HTMLInputElement
      ..className = 'form-input'
      ..placeholder = 'Business / stall name (default: The village)';
    final categorySelect = document.createElement('select') as HTMLSelectElement
      ..className = 'form-select';
    for (final c in const [
      'general', 'goods', 'services', 'food', 'health', 'art', 'other'
    ]) {
      categorySelect.appendChild(
          (document.createElement('option') as HTMLOptionElement)
            ..value = c
            ..text = c);
    }
    final priceInput = document.createElement('input') as HTMLInputElement
      ..className = 'form-input'
      ..placeholder = 'Price (e.g. \$20/hr, free, trade)';
    final urlInput = document.createElement('input') as HTMLInputElement
      ..className = 'form-input'
      ..placeholder = 'Link (optional)';
    final descInput = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'form-input'
      ..placeholder = 'Description (optional)'
      ..rows = 2;
    final status = document.createElement('div') as HTMLDivElement
      ..className = 'content-item-meta';
    final submit = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-primary'
      ..textContent = 'Post to The Market';

    submit.addEventListener(
        'click',
        ((Event e) {
          final title = titleInput.value.trim();
          if (title.isEmpty) {
            status.textContent = 'A title is required.';
            return;
          }
          submit.disabled = true;
          status.textContent = 'Posting…';
          villageService!
              .marketPost(
                title: title,
                business: businessInput.value.trim(),
                category: categorySelect.value,
                price: priceInput.value.trim(),
                url: urlInput.value.trim(),
                description: descInput.value.trim(),
              )
              .then((ok) {
            if (ok) {
              onPosted();
            } else {
              submit.disabled = false;
              status.textContent =
                  'Could not post — check the listing limit.';
            }
          });
        }).toJS);

    toggle.addEventListener(
        'click',
        ((Event e) {
          final show = form.style.display == 'none';
          form.style.display = show ? 'flex' : 'none';
          toggle.textContent = show ? 'Close' : 'Post a listing';
        }).toJS);

    form.append(titleInput);
    form.append(businessInput);
    form.append(categorySelect);
    form.append(priceInput);
    form.append(urlInput);
    form.append(descInput);
    form.append(submit);
    form.append(status);
    wrap.append(toggle);
    wrap.append(form);
    return wrap;
  }

  /// Inline purchase-inquiry form for a Market listing. [onDone]
  /// re-renders the tab after a successful send.
  HTMLDivElement _marketInquireForm(int id, void Function() onDone) {
    final wrap = document.createElement('div') as HTMLDivElement
      ..style.marginTop = '6px';
    final toggle = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-small'
      ..textContent = 'Inquire';
    final form = document.createElement('div') as HTMLDivElement
      ..style.display = 'none'
      ..style.flexDirection = 'column'
      ..style.gap = '6px'
      ..style.marginTop = '6px'
      ..style.maxWidth = '420px';
    final msg = document.createElement('textarea') as HTMLTextAreaElement
      ..className = 'form-input'
      ..placeholder = 'Interested? Ask the seller about price, '
          'availability, or booking…'
      ..rows = 2;
    final status = document.createElement('div') as HTMLDivElement
      ..className = 'content-item-meta';
    final send = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-primary'
      ..textContent = 'Send inquiry';

    send.addEventListener(
        'click',
        ((Event e) {
          final text = msg.value.trim();
          if (text.isEmpty) {
            status.textContent = 'Write a message first.';
            return;
          }
          send.disabled = true;
          status.textContent = 'Sending…';
          villageService!.marketInquire(id, text).then((err) {
            if (err == null) {
              onDone();
            } else {
              send.disabled = false;
              status.textContent = 'Could not send: $err';
            }
          });
        }).toJS);

    toggle.addEventListener(
        'click',
        ((Event e) {
          final show = form.style.display == 'none';
          form.style.display = show ? 'flex' : 'none';
          toggle.textContent = show ? 'Close' : 'Inquire';
        }).toJS);

    form.append(msg);
    form.append(send);
    form.append(status);
    wrap.append(toggle);
    wrap.append(form);
    return wrap;
  }

  // ----- The Market tab — services and products advertised by the
  // node's businesses and villagers. Members post listings; authors,
  // leadership and admins may remove them (`can_delete` comes from
  // the API). Federated peer listings are read-only here.
  void renderMarket() {
    loading();
    villageService ??= VillageService();
    Future.wait([
      villageService!.marketList(),
      // Membership gates the post form — anonymous/non-members get a
      // read-only market. me() throws 401 for strangers.
      villageService!.me().then<Map<String, dynamic>?>((m) => m)
          .catchError((_) => null),
    ]).then((results) {
      pane.textContent = '';
      final res = results[0];
      final meRes = results[1];
      final isMember = meRes?['member'] != null;
      final listings = (res?['listings'] as List? ?? const [])
          .whereType<Map>()
          .map((l) => l.cast<String, dynamic>())
          .toList();

      if (isMember) {
        pane.appendChild(_marketPostForm(renderMarket));
      }
      if (listings.isEmpty) {
        pane.appendChild(document.createElement('div') as HTMLDivElement
          ..className = 'content-item-meta'
          ..textContent = isMember
              ? 'The Market is empty — be the first to advertise '
                  'a service or product.'
              : 'The Market is empty — villagers can advertise '
                  'services and products here.');
        return;
      }
      for (final l in listings) {
        final cardEl = document.createElement('div') as HTMLDivElement
          ..className = 'content-item'
          ..style.marginBottom = '10px';
        final title = document.createElement('div') as HTMLDivElement
          ..className = 'content-item-title'
          ..textContent = '🏪 ${l['title'] ?? '(untitled)'}'
              '${(l['price'] as String?)?.isNotEmpty == true ? ' — ${l['price']}' : ''}';
        cardEl.append(title);
        var meta =
            '${l['business'] ?? 'The village'} · ${l['category'] ?? 'general'}';
        final author = (l['author_name'] as String?)?.trim() ?? '';
        if (author.isNotEmpty) {
          meta += ' · by $author';
        }
        meta +=
            '${(l['origin'] as String?)?.isNotEmpty == true ? ' · via ${l['origin']}' : ''}';
        cardEl.append(document.createElement('div') as HTMLDivElement
          ..className = 'content-item-meta'
          ..textContent = meta);
        final desc = (l['description'] as String?)?.trim() ?? '';
        if (desc.isNotEmpty) {
          cardEl.append(document.createElement('div') as HTMLDivElement
            ..className = 'content-item-meta'
            ..textContent = desc);
        }
        final actions = document.createElement('div') as HTMLDivElement;
        actions.style.display = 'flex';
        actions.style.gap = '8px';
        actions.style.marginTop = '6px';
        final url = (l['url'] as String?)?.trim() ?? '';
        if (url.isNotEmpty) {
          final link = document.createElement('a') as HTMLAnchorElement
            ..className = 'btn-small'
            ..textContent = 'Visit →'
            ..href = url
            ..target = '_blank';
          actions.append(link);
        }
        if (l['can_delete'] == true && l['id'] is int) {
          final del = document.createElement('button') as HTMLButtonElement
            ..className = 'btn-small'
            ..textContent = 'Remove';
          final id = (l['id'] as num).toInt();
          del.addEventListener(
              'click',
              ((Event e) {
                del.disabled = true;
                villageService!.marketDelete(id).then((ok) {
                  if (ok) {
                    renderMarket();
                  } else {
                    del.disabled = false;
                    notify.announce('Could not remove listing.');
                  }
                });
              }).toJS);
          actions.append(del);
        }
        if (actions.firstChild != null) {
          cardEl.append(actions);
        }
        // Purchase inquiries: members can inquire; the author and
        // leadership see the messages (API strips them otherwise).
        if (l['can_inquire'] == true && l['id'] is int) {
          cardEl.appendChild(_marketInquireForm(
              (l['id'] as num).toInt(), renderMarket));
        }
        final inquiries = l['inquiries'];
        if (inquiries is List && inquiries.isNotEmpty) {
          final box = document.createElement('div') as HTMLDivElement
            ..className = 'content-item-meta'
            ..style.marginTop = '6px';
          box.append(document.createElement('div') as HTMLDivElement
            ..textContent = '💬 ${inquiries.length} '
                'inquir${inquiries.length == 1 ? 'y' : 'ies'}');
          for (final iq in inquiries.whereType<Map>()) {
            final m = iq.cast<String, dynamic>();
            box.append(document.createElement('div') as HTMLDivElement
              ..className = 'content-item-meta'
              ..style.paddingLeft = '10px'
              ..textContent =
                  '${m['from_name'] ?? 'A villager'}: ${m['message'] ?? ''}');
          }
          cardEl.append(box);
        }
        pane.append(cardEl);
      }
    }).catchError((e) {
      error(e);
    });
  }

  // ----- Tab wiring -----
  final tabs = <String, void Function()>{
    'Browse': renderBrowse,
    'Search': renderSearch,
    'Trending': renderTrending,
    'Upload': renderUpload,
    'Guilds': renderGuilds,
    'Market': renderMarket,
  };

  final tabButtons = <HTMLButtonElement>[];
  String activeTab = 'Browse';
  tabs.forEach((label, renderFn) {
    final btn = document.createElement('button') as HTMLButtonElement
      ..className = 'tab-button'
      ..textContent = label;
    btn.addEventListener(
        'click',
        ((Event e) {
          for (final b in tabButtons) {
            b.className = 'tab-button';
          }
          btn.className = 'tab-button active';
          activeTab = label;
          renderFn();
        }).toJS);
    tabButtons.add(btn);
    tabBar.append(btn);
  });

  // Default tab
  tabButtons.first.className = 'tab-button active';
  renderBrowse();

  // Poll only data tabs — re-rendering Search/Upload would wipe user input.
  autoRefreshWidget(card, 'digital_commons', const Duration(seconds: 45),
      () async {
    if (activeTab == 'Browse' || activeTab == 'Trending'
        || activeTab == 'Guilds' || activeTab == 'Market') {
      tabs[activeTab]?.call();
    }
  }, livePrefixes: const {'/api/digital-commons', '/api/village'});

  return card;
}

/// A grid of resource cards with rating, share, download, delete.
HTMLDivElement _resourceGrid(
  List<Map<String, dynamic>> resources,
  DigitalCommonsService service,
  NotificationService notify, {
  required void Function() onChanged,
}) {
  final grid = document.createElement('div') as HTMLDivElement;
  grid.style.display = 'grid';
  grid.style.gridTemplateColumns = 'repeat(auto-fill, minmax(240px, 1fr))';
  grid.style.gap = '12px';

  for (final res in resources) {
    final id = res['id'].toString();
    final cardEl = document.createElement('div') as HTMLDivElement
      ..className = 'content-item';

    final title = document.createElement('div') as HTMLDivElement
      ..className = 'content-item-title'
      ..textContent = res['name']?.toString() ?? '(untitled)';
    cardEl.append(title);

    final meta = document.createElement('div') as HTMLDivElement
      ..className = 'content-item-meta'
      ..textContent =
          '${res['type'] ?? '?'} · ★ ${res['rating'] ?? 0} · ${res['download_count'] ?? 0} downloads';
    cardEl.append(meta);

    if (res['license'] != null) {
      final lic = document.createElement('div') as HTMLDivElement
        ..className = 'content-item-meta'
        ..textContent = 'License: ${res['license']}';
      cardEl.append(lic);
    }

    // Action row
    final actions = document.createElement('div') as HTMLDivElement;
    actions.style.display = 'flex';
    actions.style.gap = '6px';
    actions.style.marginTop = '8px';
    actions.style.flexWrap = 'wrap';

    final dlBtn = document.createElement('a') as HTMLAnchorElement
      ..className = 'btn-small'
      ..textContent = '⬇'
      ..title = 'Download'
      ..href = service.downloadUrl(id);
    dlBtn.target = '_blank';
    actions.append(dlBtn);

    final rateBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-small'
      ..textContent = '★'
      ..title = 'Rate';
    rateBtn.addEventListener(
        'click',
        ((Event e) {
          final val = window.prompt('Rate 1–5:', '5');
          final n = int.tryParse(val ?? '');
          if (n == null || n < 1 || n > 5) return;
          service.rate(id, n).then((_) {
            notify.announce('Rated ${res['name']} $n★.');
            onChanged();
          }).catchError((err) {
            notify.announce('Rating failed: $err');
          });
        }).toJS);
    actions.append(rateBtn);

    final shareBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-small'
      ..textContent = '📡'
      ..title = 'Share to P2P mesh';
    shareBtn.addEventListener(
        'click',
        ((Event e) {
          service.share(id).then((result) {
            notify.announce(
                'Shared to ${result['peers_contacted'] ?? 0} peer(s).');
          }).catchError((err) {
            notify.announce('Share failed: $err');
          });
        }).toJS);
    actions.append(shareBtn);

    final delBtn = document.createElement('button') as HTMLButtonElement
      ..className = 'btn-danger btn-small'
      ..textContent = '🗑️'
      ..title = 'Delete';
    delBtn.addEventListener(
        'click',
        ((Event e) {
          if (!window.confirm('Delete "${res['name']}"?')) return;
          service.deleteResource(id).then((_) {
            notify.announce('Resource deleted.');
            onChanged();
          }).catchError((err) {
            notify.announce('Delete failed: $err');
          });
        }).toJS);
    actions.append(delBtn);

    cardEl.append(actions);
    grid.append(cardEl);
  }

  return grid;
}

/// Wraps a form control with a label in a vertical group.
HTMLDivElement _labeled(String label, HTMLElement control) {
  final group = document.createElement('div') as HTMLDivElement;
  group.style.display = 'flex';
  group.style.flexDirection = 'column';
  group.style.gap = '4px';

  final lbl = document.createElement('label') as HTMLLabelElement
    ..textContent = label
    ..style.fontSize = '0.8rem';
  control.style.width = '100%';

  group.append(lbl);
  group.append(control);
  return group;
}
