library tendrilmesh_shared.presentation.sections.client_portal_common;

import 'package:web/web.dart';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import '../../application/services/service_locator.dart';
import '../../domain/entities/section.dart';
import '../../infrastructure/api_client.dart';
import 'login_modal_section.dart';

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

/// The node's shared [ApiClient] — the standardized transport every
/// section/widget should use. Prefers the app-registered instance
/// (locator); falls back to a meta-tag client for contexts where the
/// app shell didn't register one. Returns null when no api-url meta
/// exists and nothing is registered.
ApiClient? nodeApiClient() {
  try {
    return locator.get<ApiClient>();
  } catch (_) {
    // Not registered — fall through to the meta-tag client.
  }
  return portalApiClient();
}

/// Sign-in / create-account prompt shown to anonymous visitors.
///
/// Returns null when a prompt is already on the page — portal pages stack
/// several auth-gated sections and only the first should carry the prompt.
Element? portalSignInPrompt(Map<String, dynamic> content,
    {String defaultTitle = 'My Account',
    String defaultText =
        'Please sign in or create an account to manage your appointments, intake form, and documents.'}) {
  if (document.querySelector('.portal-signin') != null) return null;
  final box = document.createElement('div') as HTMLElement;
  box.className = 'portal-signin';

  final h = document.createElement('h2') as HTMLElement;
  h.className = 'portal-section-title';
  h.textContent = content['signinTitle'] as String? ?? defaultTitle;
  box.appendChild(h);

  final p = document.createElement('p');
  p.textContent = content['signinText'] as String? ?? defaultText;
  box.appendChild(p);

  final cta = document.createElement('button') as HTMLButtonElement;
  cta.className = 'cta-button';
  cta.textContent = content['signinButton'] as String? ?? 'Sign in / Create account';
  cta.onClick.listen((event) => showPortalSignIn());
  box.appendChild(cta);
  return box;
}

/// Open the shared login/register modal and arrange for the post-auth
/// redirect to return to the current page (clients shouldn't land on the
/// practitioner dashboard).
void showPortalSignIn() {
  (window as JSObject).setProperty(
      '__tendrilMeshPostAuthNext'.toJS, window.location.pathname.toJS);
  document.getElementById('login-modal')?.remove();
  document.body?.append(renderLoginModalSection());
}

/// Clear the session and reload so every surface falls back to guest
/// mode consistently (presence keys, cached membership, HUD state).
void portalSignOut(ApiClient client) {
  client.clearTokens();
  window.location.reload();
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

/// Parse a datetime string from the node API. The API emits naive UTC
/// ("Y-m-d H:i:s") — DateTime.parse would treat that as *local* time and
/// silently shift every slot/time by the browser's UTC offset.
DateTime parseApiUtc(String value) {
  var v = value.trim().replaceFirst(' ', 'T');
  final hasZone = v.endsWith('Z') || RegExp(r'[+-]\d{2}:?\d{2}$').hasMatch(v);
  if (!hasZone) v += 'Z';
  return DateTime.parse(v).toUtc();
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
  final d = parseApiUtc(iso).toLocal();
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

/// Inline sign-in button for auth-gated surfaces — opens the shared
/// login/register modal and returns to the current page on success.
/// Pair with a short explanatory note; style via [cls] (defaults to a
/// neutral portal button look).
HTMLButtonElement portalSignInButton({String label = 'Sign in',
    String cls = 'portal-signin-btn'}) {
  final btn = document.createElement('button') as HTMLButtonElement
    ..className = cls
    ..type = 'button'
    ..textContent = label;
  btn.onClick.listen((event) => showPortalSignIn());
  return btn;
}
