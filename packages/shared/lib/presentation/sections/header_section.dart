library trellis_shared.presentation.sections.header;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/logger.dart';
import 'login_modal_section.dart' show renderLoginModalSection;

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
    final nav = document.createElement('nav');
    nav.className = 'header-navigation';

    final navItems = content['navigation'] as List<dynamic>;
    for (final item in navItems) {
      final link = document.createElement('a') as HTMLAnchorElement;
      link.href = item['link'] as String;
      link.textContent = item['text'] as String;
      link.className = 'nav-link';
      nav.append(link);
    }

    header.append(nav);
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
      // Show logout button and dashboard link
      final dashboardLink = document.createElement('a') as HTMLAnchorElement;
      dashboardLink.href = '/dashboard';
      dashboardLink.textContent = 'Dashboard';
      dashboardLink.className = 'auth-link';
      authDiv.append(dashboardLink);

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

  TrellisLogger.sectionInteraction('header', 'rendered');
  return header;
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

void _handleLogout() {
  TrellisLogger.userAction('header_logout_click');
  // Clear auth token
  final storage = window.localStorage;
  storage.removeItem('auth_token');
  storage.removeItem('current_user');
  // Redirect to home
  window.location.href = '/';
}
