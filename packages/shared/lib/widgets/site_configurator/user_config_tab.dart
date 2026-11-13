part of trellis_shared.widgets.site_configurator_render;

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
