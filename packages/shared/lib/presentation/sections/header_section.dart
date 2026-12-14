library tendrilmesh_shared.presentation.sections.header;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart';
import '../../application/services/cart_store.dart';
import '../../application/services/service_locator.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import 'login_modal_section.dart' show renderLoginModalSection;
import '../dom.dart';

/// Header section renderer
Element renderHeaderSection(Section section, DesignTokens? designTokens) {
  final header = document.createElement('header');
  header.className = 'header-section';

  final config = section.config;
  final content = section.content;
  final contentMap = content is Map
      ? content.cast<String, dynamic>()
      : const <String, dynamic>{};
  final opts = <String, dynamic>{...contentMap, ...config};

  // Apply sticky option
  final sticky = opts['sticky'] == true || opts['sticky'] == 'true';
  if (sticky) {
    final headerElement = header as HTMLElement;
    headerElement.style.position = 'sticky';
    headerElement.style.top = '0';
    headerElement.style.zIndex = '100';
  }

  // Apply styles from section configuration
  final styles = section.styles;
  if (styles != null) {
    final headerElement = header as HTMLElement;
    if (styles['backgroundColor'] != null) {
      headerElement.style.backgroundColor = styles['backgroundColor'] as String;
    }
    if (styles['paddingY'] != null) {
      final paddingY = styles['paddingY'] as String;
      headerElement.style.paddingTop = paddingY;
      headerElement.style.paddingBottom = paddingY;
    }
    if (styles['textColor'] != null) {
      headerElement.style.color = styles['textColor'] as String;
    }
  }

  // Create logo container
  final logoDiv = document.createElement('div');
  logoDiv.className = 'header-logo';

  final logoSrc = opts['logo'];
  final logoText = opts['logoText'];
  final hasLogo = logoSrc is String && logoSrc.isNotEmpty;
  if (hasLogo || logoText != null) {
    final brand = document.createElement('a') as HTMLAnchorElement
      ..className = 'header-brand'
      ..href = '/';
    if (hasLogo) {
      final logo = document.createElement('img') as HTMLImageElement;
      logo.src = logoSrc;
      logo.alt = 'Logo';
      brand.append(logo);
    }
    if (logoText != null) {
      brand.append(document.createElement('span') as HTMLElement
        ..className = 'header-brand-text'
        ..textContent = logoText as String);
    }
    logoDiv.append(brand);
  }

  header.append(logoDiv);

  // Create navigation menu
  if (content != null && content['navigation'] != null) {
    final navItems = content['navigation'] as List<dynamic>;

    // Hamburger toggle — the nav collapses behind it on narrow screens
    // (see .header-nav-toggle in tendrilmesh.css).
    final toggle = document.createElement('button') as HTMLButtonElement
      ..type = 'button'
      ..className = 'header-nav-toggle'
      ..setAttribute('aria-label', 'Menu')
      ..setAttribute('aria-expanded', 'false');
    for (var i = 0; i < 3; i++) {
      toggle.appendChild(document.createElement('span'));
    }

    final nav = document.createElement('nav');
    nav.className = 'header-navigation';
    nav.setAttribute('id', 'header-nav-${section.id}');

    for (final item in navItems) {
      final link = document.createElement('a') as HTMLAnchorElement;
      link.href = item['link'] as String;
      link.textContent = item['text'] as String;
      link.className = 'nav-link';
      nav.append(link);
    }

    toggle.onClick.listen((event) {
      final open = nav.classList.toggle('header-nav-open');
      toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
    // Close the menu after following a link (mobile UX).
    for (var i = 0; i < navItems.length; i++) {
      (nav.children.item(i) as HTMLElement).onClick.listen((event) {
        nav.classList.remove('header-nav-open');
        toggle.setAttribute('aria-expanded', 'false');
      });
    }

    header.append(toggle);
    header.append(nav);
  }

  // Cart icon with item-count badge (enabled via `cartIcon` option).
  final showCart = opts['cartIcon'] == true || opts['cartIcon'] == 'true';
  if (showCart) {
    header.append(_renderCartLink());
  }

  // Create login/logout button if configured
  final showLogin = opts['showLogin'] == true || opts['showLogin'] == 'true';
  if (showLogin) {
    final authDiv = document.createElement('div');
    authDiv.className = 'header-auth';

    // Check if user is authenticated
    final storage = window.localStorage;
    final authToken = storage.getItem('auth_token');

    // Only show dashboard link if auth token exists
    // TODO: only show when not on dashboard
    if (authToken != null) {
      // Show who is signed in — clients shouldn't have to dig through
      // Account details to remember which email they used.
      final userName = _currentUserName();
      if (userName != null) {
        final who = document.createElement('span') as HTMLElement
          ..className = 'auth-user'
          ..textContent = userName;
        authDiv.append(who);
      }

      // Show logout button and a role-appropriate link: practitioners get
      // the dashboard, plain users (clients) get their account portal.
      final role = _currentUserRole();
      final isStaff =
          role == null || role == 'admin' || role == 'superAdmin';
      final portalLink = document.createElement('a') as HTMLAnchorElement;
      portalLink.href = isStaff ? '/dashboard' : '/account';
      portalLink.textContent = isStaff ? 'Dashboard' : 'My Account';
      portalLink.className = 'auth-link';
      authDiv.append(portalLink);

      final logoutBtn = document.createElement('button');
      logoutBtn.textContent = 'Logout';
      logoutBtn.className = 'auth-button';
      logoutBtn.onClick.listen((event) {
        event.preventDefault();
        _handleLogout();
      });
      authDiv.append(logoutBtn);
    } else {
      // Show login button
      final loginBtn = document.createElement('button');
      loginBtn.textContent = 'Login';
      loginBtn.className = 'auth-button';
      loginBtn.onClick.listen((event) {
        event.preventDefault();
        _showLoginModal();
      });
      authDiv.append(loginBtn);
    }

    header.append(authDiv);
  }

  TendrilMeshLogger.sectionInteraction('header', 'rendered');
  return header;
}

/// Cart link with a live item-count badge. One CartStore listener is
/// registered process-wide and updates every `.header-cart-badge` on the
/// page, so SPA re-renders don't accumulate listeners.
Element _renderCartLink() {
  _registerCartBadgeSync();

  final link = document.createElement('a') as HTMLAnchorElement
    ..className = 'header-cart'
    ..href = '/cart'
    ..title = 'Cart'
    ..setAttribute('aria-label', 'Cart');
  link.innerHTML =
      ('<svg viewBox="0 0 24 24" width="20" height="20" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/></svg>').toJS;

  final badge = document.createElement('span') as HTMLElement
    ..className = 'header-cart-badge';
  link.append(badge);
  _syncCartBadges();
  return link;
}

bool _cartBadgeSyncRegistered = false;

void _registerCartBadgeSync() {
  if (_cartBadgeSyncRegistered) return;
  _cartBadgeSyncRegistered = true;
  CartStore.instance.addListener(_syncCartBadges);
}

void _syncCartBadges() {
  final count = CartStore.instance.count;
  final label = count > 99 ? '99+' : '$count';
  for (final badge in queryAllElements(document, '.header-cart-badge')) {
    badge.textContent = label;
    if (badge.isA<HTMLElement>()) {
      (badge as HTMLElement).style.display = count > 0 ? '' : 'none';
    }
  }
}

void _showLoginModal() {
  // Remove existing modal if present
  final existingModal = document.getElementById('login-modal');
  if (existingModal != null) {
    existingModal.remove();
  }

  // Create and append login modal
  final modal = renderLoginModalSection();
  document.body?.append(modal);
}

/// Display name of the signed-in user from localStorage `current_user`,
/// or null when absent/unparseable.
String? _currentUserName() {
  try {
    final raw = window.localStorage.getItem('current_user');
    if (raw == null) return null;
    final user = jsonDecode(raw);
    if (user is Map && user['name'] is String) {
      final name = (user['name'] as String).trim();
      if (name.isNotEmpty) return name;
    }
  } catch (_) {}
  return null;
}

/// Role of the signed-in user from localStorage `current_user`, or null
/// when absent/unparseable (treated as staff for back-compat).
String? _currentUserRole() {
  try {
    final raw = window.localStorage.getItem('current_user');
    if (raw == null) return null;
    final user = jsonDecode(raw);
    if (user is Map && user['role'] is String) {
      return user['role'] as String;
    }
  } catch (_) {}
  return null;
}

void _handleLogout() {
  TendrilMeshLogger.userAction('header_logout_click');
  // Revoke the access token server-side, then clear the FULL session —
  // including the refresh token. Leaving refresh_token behind lets the
  // 401 interceptor silently sign the user back in on the next visit.
  try {
    final client = locator.get<ApiClient>();
    unawaited(client.post('/auth/logout').catchError((_) => ''));
  } catch (_) {}
  final storage = window.localStorage;
  storage.removeItem('auth_token');
  storage.removeItem('refresh_token');
  storage.removeItem('current_user');
  storage.removeItem('p2p_token');
  // Redirect to home
  window.location.href = '/';
}
