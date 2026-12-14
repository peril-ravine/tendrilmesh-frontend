library tendrilmesh_shared.presentation.sections.client_profile;

import 'package:web/web.dart';
import 'dart:convert';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import 'client_portal_common.dart';

/// Client portal: account profile editor + sign-out.
/// Backed by /api/auth/profile (PUT) and /api/auth/logout (POST).
Element renderClientProfileSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div') as HTMLElement;
  container.className = 'client-profile';
  final content = portalContent(section);

  final client = portalApiClient();
  if (client == null) {
    container.appendChild(portalEl('p', 'portal-note', 'Accounts are unavailable.'));
    return container;
  }
  if (client.token == null) {
    final prompt = portalSignInPrompt(content);
    if (prompt != null) container.appendChild(prompt);
    return container;
  }

  container.appendChild(portalEl('h2', 'portal-section-title',
      content['title'] as String? ?? 'Account details'));

  final user = _storedUser();
  final statusLine = portalEl('p', 'portal-note', '');
  final form = document.createElement('form') as HTMLFormElement;
  form.className = 'portal-form';

  HTMLInputElement field(String name, String label, {String? value, bool password = false}) {
    final wrap = document.createElement('div') as HTMLElement;
    wrap.className = 'portal-field';
    final lab = document.createElement('label') as HTMLLabelElement;
    lab.className = 'portal-field-label';
    lab.textContent = label;
    final input = document.createElement('input') as HTMLInputElement
      ..type = password ? 'password' : 'text'
      ..className = 'portal-input'
      ..name = name
      ..value = value ?? '';
    wrap.appendChild(lab);
    wrap.appendChild(input);
    form.appendChild(wrap);
    return input;
  }

  final nameInput = field('name', 'Name', value: user?['name'] as String?);
  final emailInput = field('email', 'Email', value: user?['email'] as String?);
  final passwordInput = field('password', 'New password (leave blank to keep)');
  passwordInput.autocomplete = 'new-password';
  final confirmInput = field('password_confirmation', 'Confirm new password');
  confirmInput.autocomplete = 'new-password';

  final error = portalEl('p', 'portal-error', '');
  error.style.display = 'none';

  final btnRow = document.createElement('div') as HTMLElement;
  btnRow.className = 'portal-actions';

  final saveBtn = document.createElement('button') as HTMLButtonElement;
  saveBtn.className = 'cta-button';
  saveBtn.textContent = content['saveText'] as String? ?? 'Save changes';

  saveBtn.onClick.listen((event) async {
    event.preventDefault();
    error.style.display = 'none';
    final pw = passwordInput.value;
    if (pw.isNotEmpty && pw != confirmInput.value) {
      error.textContent = 'Passwords do not match.';
      error.style.display = '';
      return;
    }
    saveBtn.disabled = true;
    try {
      final body = <String, dynamic>{
        'name': nameInput.value,
        'email': emailInput.value,
      };
      if (pw.isNotEmpty) {
        body['password'] = pw;
        body['password_confirmation'] = confirmInput.value;
      }
      await client.putJson('/auth/profile', body: body);
      statusLine.textContent = 'Profile saved.';
      _storeUser(nameInput.value, emailInput.value);
    } catch (e) {
      error.textContent = 'Could not save — please check your details and try again.';
      error.style.display = '';
    }
    saveBtn.disabled = false;
  });

  final logoutBtn = document.createElement('button') as HTMLButtonElement;
  logoutBtn.className = 'portal-btn portal-btn-quiet';
  logoutBtn.textContent = content['logoutText'] as String? ?? 'Sign out';
  logoutBtn.onClick.listen((event) async {
    try {
      await client.postJson('/auth/logout', body: {});
    } catch (_) {}
    window.localStorage.removeItem('current_user');
    window.localStorage.removeItem('access_token');
    window.localStorage.removeItem('refresh_token');
    window.location.reload();
  });

  btnRow.appendChild(saveBtn);
  btnRow.appendChild(logoutBtn);

  container.appendChild(statusLine);
  container.appendChild(form);
  container.appendChild(error);
  container.appendChild(btnRow);
  return container;
}

Map<String, dynamic>? _storedUser() {
  try {
    final raw = window.localStorage.getItem('current_user');
    if (raw == null) return null;
    return (jsonDecode(raw) as Map).cast<String, dynamic>();
  } catch (_) {
    return null;
  }
}

void _storeUser(String name, String email) {
  try {
    final u = _storedUser() ?? <String, dynamic>{};
    u['name'] = name;
    u['email'] = email;
    window.localStorage.setItem('current_user', jsonEncode(u));
  } catch (_) {}
}
