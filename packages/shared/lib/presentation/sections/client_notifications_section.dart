library tendrilmesh_shared.presentation.sections.client_notifications;

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import 'client_portal_common.dart';

/// Client portal: notification preferences.
/// Backed by GET/PUT /api/notification-preferences.
Element renderClientNotificationsSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div') as HTMLElement;
  container.className = 'client-notifications';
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
      content['title'] as String? ?? 'Notification preferences'));

  // [storage key, label, default]
  final toggles = <List<Object>>[
    ['booking_enabled', 'Appointment updates (booked, cancelled, rescheduled)', true],
    ['booking_reminders_enabled', 'Appointment reminders', true],
    ['email_enabled', 'Email notifications', true],
    ['in_app_enabled', 'In-app notifications', true],
  ];

  final statusLine = portalEl('p', 'portal-note', 'Loading…');
  final list = document.createElement('div') as HTMLElement;
  list.className = 'portal-toggles';
  final checks = <String, HTMLInputElement>{};

  for (final t in toggles) {
    final key = t[0] as String;
    final wrap = document.createElement('label') as HTMLLabelElement;
    wrap.className = 'portal-toggle';
    final cb = document.createElement('input') as HTMLInputElement
      ..type = 'checkbox'
      ..className = 'portal-checkbox'
      ..checked = t[2] as bool;
    checks[key] = cb;
    wrap.appendChild(cb);
    wrap.appendChild(document.createTextNode(' ${t[1]}'));
    list.appendChild(wrap);
  }

  () async {
    try {
      final data = await client.getJson('/notification-preferences');
      final prefs = (data['preferences'] as Map?)?.cast<String, dynamic>() ?? {};
      checks.forEach((key, cb) {
        if (prefs.containsKey(key)) cb.checked = prefs[key] == true;
      });
      statusLine.textContent = '';
    } catch (_) {
      statusLine.textContent = 'Could not load preferences — defaults shown.';
    }
  }();

  final btn = document.createElement('button') as HTMLButtonElement;
  btn.className = 'cta-button';
  btn.textContent = content['saveText'] as String? ?? 'Save preferences';
  btn.onClick.listen((event) async {
    btn.disabled = true;
    try {
      final body = <String, dynamic>{};
      checks.forEach((key, cb) => body[key] = cb.checked);
      await client.putJson('/notification-preferences', body: body);
      statusLine.textContent = 'Preferences saved.';
    } catch (_) {
      statusLine.textContent = 'Could not save — try again.';
    }
    btn.disabled = false;
  });

  container.appendChild(statusLine);
  container.appendChild(list);
  container.appendChild(btn);
  return container;
}
