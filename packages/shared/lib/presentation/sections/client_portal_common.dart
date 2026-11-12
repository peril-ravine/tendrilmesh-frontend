library trellis_shared.presentation.sections.client_portal_common;

import 'package:web/web.dart';
import 'dart:js_interop';

import '../../domain/entities/section.dart';
import '../../infrastructure/api_client.dart';

/// Shared helpers for client-portal sections (appointments, intake,
/// profile). All are auth-gated: anonymous visitors get a sign-in prompt.

/// Build an [ApiClient] hydrated from localStorage, or null when the
/// page lacks the api-url meta tag.
ApiClient? portalApiClient() {
  final meta =
      document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
  if (meta == null) return null;
  final client = ApiClient(baseUrl: meta.content);
  client.initializeFromStorage();
  return client;
}

/// Sign-in / create-account prompt shown to anonymous visitors.
Element portalSignInPrompt(Map<String, dynamic> content,
    {String defaultTitle = 'My Account',
    String defaultText =
        'Please sign in or create an account to manage your appointments, intake form, and documents.'}) {
  final box = document.createElement('div') as HTMLElement;
  box.className = 'portal-signin';

  final h = document.createElement('h2') as HTMLElement;
  h.className = 'portal-section-title';
  h.textContent = content['signinTitle'] as String? ?? defaultTitle;
  box.appendChild(h);

  final p = document.createElement('p');
  p.textContent = content['signinText'] as String? ?? defaultText;
  box.appendChild(p);

  final link = document.createElement('a') as HTMLAnchorElement;
  link.href = content['signinLink'] as String? ?? '/account';
  link.className = 'cta-button';
  link.textContent = content['signinButton'] as String? ?? 'Sign in / Create account';
  box.appendChild(link);
  return box;
}

/// Section content map helper — content may be a Map or absent.
Map<String, dynamic> portalContent(Section section) {
  return section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};
}

HTMLElement portalEl(String tag, String className, String text) {
  final el = document.createElement(tag) as HTMLElement;
  el.className = className;
  el.textContent = text;
  return el;
}

String formatDayLabel(String isoDate) {
  final d = DateTime.parse('${isoDate}T00:00:00Z');
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return '${days[d.weekday - 1]} ${months[d.month - 1]} ${d.day}';
}

String formatTimeLabel(String iso) {
  final d = DateTime.parse(iso).toLocal();
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  final ap = d.hour < 12 ? 'am' : 'pm';
  return '$h:$m$ap';
}

/// "Mon Nov 16 · 10:00am" style label for an appointment row.
String appointmentWhen(Map<String, dynamic> a) {
  final start = a['starts_at'] as String? ?? '';
  final day = start.length >= 10 ? formatDayLabel(start.substring(0, 10)) : start;
  return '$day · ${formatTimeLabel(start)}';
}

String escapeHtml(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

/// Clear a container's children.
void clearChildren(HTMLElement el) {
  el.innerHTML = ''.toJS;
}
