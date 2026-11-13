import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';

HTMLDivElement initializeUserManagerRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '1000px';
  final String h = config['height'] != null ? '${config['height']}px' : '600px';

  // Assignable roles — nodes pass ["user","admin"] (superAdmin is a
  // Trellis-Control network role); Control keeps the full list.
  final roles = (config['roles'] as List?)
          ?.map((e) => e.toString())
          .where((e) => e.isNotEmpty)
          .toList() ??
      const ['user', 'admin', 'superAdmin'];

  final service = UserManagerService();
  service.initialize();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);
  final notify = locator.get<NotificationService>();

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card user-manager $styleClassName';
  card.style.width = w;
  card.style.height = h;
  card.style.display = 'flex';
  card.style.flexDirection = 'column';

  // --- Filter bar: search + role filter ---
  final filterBar = document.createElement('div') as HTMLDivElement;
  filterBar.className = 'trellis-widget-header';
  filterBar.style.display = 'flex';
  filterBar.style.gap = '8px';
  filterBar.style.alignItems = 'center';
  filterBar.style.padding = '10px 12px';

  final searchInput = document.createElement('input') as HTMLInputElement
    ..className = 'form-input'
    ..placeholder = 'Search name or email…'
    ..style.flex = '1';

  final roleFilter = document.createElement('select') as HTMLSelectElement
    ..className = 'form-select';
  for (final entry in [
    ['', 'All roles'],
    for (final role in roles) [role, role],
  ]) {
    final opt = document.createElement('option') as HTMLOptionElement
      ..value = entry[0]
      ..text = entry[1];
    roleFilter.appendChild(opt);
  }

  filterBar.appendChild(searchInput);
  filterBar.appendChild(roleFilter);
  card.appendChild(filterBar);

  // --- Table ---
  final tableContainer = document.createElement('div') as HTMLDivElement;
  tableContainer.className = 'trellis-widget-content';
  tableContainer.style.flex = '1';
  tableContainer.style.overflowY = 'auto';
  tableContainer.style.padding = resolvedStyles['padding'] ?? '12px';
  card.appendChild(tableContainer);

  final table = document.createElement('table') as HTMLTableElement;
  table.className = 'data-table';

  final thead = document.createElement('thead') as HTMLTableSectionElement;
  final headerRow = document.createElement('tr') as HTMLTableRowElement;
  for (final headerText in const [
    'ID',
    'Name',
    'Email',
    'Role',
    'Actions'
  ]) {
    final th = document.createElement('th') as HTMLTableCellElement;
    th.textContent = headerText;
    headerRow.appendChild(th);
  }
  thead.appendChild(headerRow);
  table.appendChild(thead);

  final tbody = document.createElement('tbody') as HTMLTableSectionElement;
  table.appendChild(tbody);
  tableContainer.appendChild(table);

  // --- Row rendering ---
  void renderRows(List<Map<String, dynamic>> users) {
    tbody.textContent = '';

    for (final user in users) {
      final userId = user['id'].toString();
      final row = document.createElement('tr') as HTMLTableRowElement;

      final idCell = document.createElement('td') as HTMLTableCellElement
        ..textContent = userId;
      row.appendChild(idCell);

      final nameCell = document.createElement('td') as HTMLTableCellElement
        ..textContent = user['name'] as String? ?? '';
      row.appendChild(nameCell);

      final emailCell = document.createElement('td') as HTMLTableCellElement
        ..textContent = user['email'] as String? ?? '';
      row.appendChild(emailCell);

      // Role select (inline update)
      final roleCell = document.createElement('td') as HTMLTableCellElement;
      final roleSelect = document.createElement('select') as HTMLSelectElement
        ..className = 'form-select';
      for (final role in roles) {
        final option = document.createElement('option') as HTMLOptionElement
          ..value = role
          ..text = role;
        if (role == user['role']) option.selected = true;
        roleSelect.appendChild(option);
      }
      roleSelect.addEventListener(
          'change',
          ((Event event) {
            final newRole = roleSelect.value;
            service.updateUserRole(userId, newRole).then((_) {
              notify.announce('Role updated for ${user['email']}.');
            }, onError: (e) {
              notify.announce('Failed to update role: $e');
              roleSelect.value = user['role'] as String? ?? 'user';
            });
          }).toJS);
      roleCell.appendChild(roleSelect);
      row.appendChild(roleCell);

      // Actions: permissions + delete
      final actionsCell = document.createElement('td') as HTMLTableCellElement;
      actionsCell.style.display = 'flex';
      actionsCell.style.gap = '6px';

      final permsButton = document.createElement('button') as HTMLButtonElement
        ..textContent = '🔑'
        ..title = 'Edit permissions'
        ..className = 'btn-small';
      permsButton.addEventListener(
          'click',
          ((Event event) {
            _editPermissions(service, notify, userId, user['email'] as String? ?? userId);
          }).toJS);
      actionsCell.appendChild(permsButton);

      final deleteButton = document.createElement('button') as HTMLButtonElement
        ..textContent = 'Delete'
        ..className = 'btn-danger btn-small';
      deleteButton.addEventListener(
          'click',
          ((Event event) {
            if (window.confirm('Delete user ${user['email']}?')) {
              service.deleteUser(userId).then((_) {
                row.remove();
                notify.announce('User deleted.');
              }, onError: (e) {
                notify.announce('Failed to delete user: $e');
              });
            }
          }).toJS);
      actionsCell.appendChild(deleteButton);
      row.appendChild(actionsCell);

      tbody.appendChild(row);
    }

    if (users.isEmpty) {
      final emptyRow = document.createElement('tr') as HTMLTableRowElement;
      final cell = document.createElement('td') as HTMLTableCellElement
        ..textContent = 'No users match the current filters.'
        ..colSpan = 5;
      emptyRow.appendChild(cell);
      tbody.appendChild(emptyRow);
    }
  }

  // --- Load + filter ---
  void reload() {
    service
        .getUsers(
      search: searchInput.value.trim(),
      role: roleFilter.value,
    )
        .then(renderRows, onError: (e) {
      TrellisLogger.error('Failed to load users', e);
      tableContainer.textContent = 'Failed to load users';
    });
  }

  // Debounced search; immediate role filter.
  searchInput.addEventListener('input', ((Event e) => reload()).toJS);
  roleFilter.addEventListener('change', ((Event e) => reload()).toJS);

  reload();

  // --- Add-user footer ---
  final buttonContainer = document.createElement('div') as HTMLDivElement;
  buttonContainer.style.padding = '12px';
  buttonContainer.style.borderTop = '1px solid rgba(74, 246, 38, 0.2)';
  buttonContainer.style.display = 'flex';
  buttonContainer.style.justifyContent = 'flex-end';

  final addButton = document.createElement('button') as HTMLButtonElement
    ..textContent = 'Add User'
    ..className = 'btn-primary';
  addButton.addEventListener(
      'click',
      ((Event event) {
        final name = window.prompt('Enter user name:');
        if (name == null || name.isEmpty) return;
        final email = window.prompt('Enter user email:');
        if (email == null || email.isEmpty) return;
        final password = window.prompt('Enter user password:');
        if (password == null || password.isEmpty) return;
        final role = window.prompt(
            'Enter user role (${roles.join(', ')}):', roles.first);

        service
            .createUser(
                name: name, email: email, password: password, role: role)
            .then((_) {
          notify.announce('User "$name" created.');
          reload();
        }, onError: (e) {
          notify.announce('Failed to create user: $e');
        });
      }).toJS);

  buttonContainer.appendChild(addButton);
  card.appendChild(buttonContainer);

  autoRefreshWidget(card, 'user_manager', const Duration(seconds: 60),
      () async => reload(),
      livePrefixes: const {'/api/users', 'users'});

  return card;
}

/// Prompt-based permission editor. Loads current permissions, lets the admin
/// edit a comma-separated list, and PUTs the result.
void _editPermissions(UserManagerService service, NotificationService notify,
    String userId, String label) {
  service.getUserPermissions(userId).then((perms) {
    final current = perms.join(', ');
    final input = window.prompt(
        'Permissions for $label (comma-separated):', current);
    if (input == null) return; // cancelled

    final updated = input
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    service.updateUserPermissions(userId, updated).then((_) {
      notify.announce('Permissions updated for $label.');
    }, onError: (e) {
      notify.announce('Failed to update permissions: $e');
    });
  }, onError: (e) {
    notify.announce('Failed to load permissions: $e');
  });
}
