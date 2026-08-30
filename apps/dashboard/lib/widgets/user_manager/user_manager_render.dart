import 'dart:js_interop';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import 'user_manager_service.dart';

HTMLDivElement initializeUserManagerRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '1000px';
  final String h = config['height'] != null ? '${config['height']}px' : '600px';

  // Start service
  final service = UserManagerService();
  service.initialize();

  // Resolve StyleResolver
  final styleResolver = locator.get<StyleResolver>();

  // Resolve styles from config
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  // Main UI Card Element Frame Container
  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card user-manager $styleClassName';
  card.style.width = w;
  card.style.height = h;

  // User table container
  final tableContainer = document.createElement('div') as HTMLDivElement;
  tableContainer.className = 'trellis-widget-content';
  tableContainer.style.padding = resolvedStyles['padding'] ?? '12px';
  card.appendChild(tableContainer);

  // User table
  final table = document.createElement('table') as HTMLTableElement;
  table.className = 'data-table';

  // Table header
  final thead = document.createElement('thead') as HTMLTableSectionElement;
  final headerRow = document.createElement('tr') as HTMLTableRowElement;

  final headers = ['ID', 'Name', 'Email', 'Role', 'Created', 'Actions'];
  for (final headerText in headers) {
    final th = document.createElement('th') as HTMLTableCellElement;
    th.textContent = headerText;
    headerRow.appendChild(th);
  }
  thead.appendChild(headerRow);
  table.appendChild(thead);

  // Table body
  final tbody = document.createElement('tbody') as HTMLTableSectionElement;
  table.appendChild(tbody);
  tableContainer.appendChild(table);

  // Load users
  service.getUsers().then((users) {
    for (final user in users) {
      final row = document.createElement('tr') as HTMLTableRowElement;

      final idCell = document.createElement('td') as HTMLTableCellElement;
      idCell.textContent = user['id'].toString();
      row.appendChild(idCell);

      final nameCell = document.createElement('td') as HTMLTableCellElement;
      nameCell.textContent = user['name'] as String? ?? '';
      row.appendChild(nameCell);

      final emailCell = document.createElement('td') as HTMLTableCellElement;
      emailCell.textContent = user['email'] as String? ?? '';
      row.appendChild(emailCell);

      final roleCell = document.createElement('td') as HTMLTableCellElement;
      final roleSelect = document.createElement('select') as HTMLSelectElement;
      roleSelect.className = 'form-select';

      final roles = ['user', 'admin', 'superAdmin'];
      for (final role in roles) {
        final option = document.createElement('option') as HTMLOptionElement;
        option.value = role;
        option.text = role;

        option.style.color = '#4AF626';
        if (role == user['role']) {
          option.selected = true;
        }
        roleSelect.appendChild(option);
      }

      roleSelect.addEventListener(
          'change',
          ((Event event) {
            final newRole = roleSelect.value;
            service.updateUserRole(user['id'].toString(), newRole).then((_) {
              TrellisLogger.info(
                  'Role updated', {'user_id': user['id'], 'new_role': newRole});
            }, onError: (e) {
              TrellisLogger.error('Failed to update role', e);
              roleSelect.value = user['role'] as String? ?? 'user';
            });
          }).toJS);

      roleCell.appendChild(roleSelect);
      row.appendChild(roleCell);

      final createdCell = document.createElement('td') as HTMLTableCellElement;
      createdCell.textContent = user['created_at'] as String? ?? '';
      row.appendChild(createdCell);

      final actionsCell = document.createElement('td') as HTMLTableCellElement;
      final deleteButton =
          document.createElement('button') as HTMLButtonElement;
      deleteButton.textContent = 'Delete';
      deleteButton.className = 'btn-danger btn-small';

      deleteButton.addEventListener(
          'click',
          ((Event event) {
            if (window.confirm('Are you sure you want to delete this user?')) {
              service.deleteUser(user['id'].toString()).then((_) {
                row.remove();
                TrellisLogger.info('User deleted', {'user_id': user['id']});
              }, onError: (e) {
                TrellisLogger.error('Failed to delete user', e);
              });
            }
          }).toJS);

      actionsCell.appendChild(deleteButton);
      row.appendChild(actionsCell);

      tbody.appendChild(row);
    }
  }, onError: (e) {
    TrellisLogger.error('Failed to load users', e);
    tableContainer.textContent = 'Failed to load users';
  });

  // Add user button container
  final buttonContainer = document.createElement('div') as HTMLDivElement;
  buttonContainer.style.padding = '12px';
  buttonContainer.style.borderTop = '1px solid rgba(74, 246, 38, 0.2)';
  buttonContainer.style.display = 'flex';
  buttonContainer.style.justifyContent = 'flex-end';

  final addButton = document.createElement('button') as HTMLButtonElement;
  addButton.textContent = 'Add User';
  addButton.className = 'btn-primary';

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
            'Enter user role (user, admin, super_admin):', 'user');

        service
            .createUser(
          name: name,
          email: email,
          password: password,
          role: role,
        )
            .then((_) {
          TrellisLogger.info('User created successfully');
          // Reload the page to show the new user
          window.location.reload();
        }, onError: (e) {
          TrellisLogger.error('Failed to create user', e);
        });
      }).toJS);

  buttonContainer.appendChild(addButton);
  card.appendChild(buttonContainer);

  return card;
}
