library tendrilmesh_shared.presentation.sections.login_modal;

import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:web/web.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';

/// Render mode for login section
enum LoginRenderMode {
  modal,
  fullPage,
}

/// Login section renderer with support for both modal and full-page modes
Element renderLoginSection({LoginRenderMode mode = LoginRenderMode.modal}) {
  if (mode == LoginRenderMode.modal) {
    return _renderLoginModal();
  } else {
    return _renderFullPageLogin();
  }
}

/// Render login modal
Element _renderLoginModal() {
  final modalOverlay = document.createElement('div');
  modalOverlay.className = 'login-modal-overlay';
  modalOverlay.id = 'login-modal';

  final modal = document.createElement('div');
  modal.className = 'login-modal';

  final modalHeader = document.createElement('div');
  modalHeader.className = 'login-modal-header';

  final title = document.createElement('h2');
  title.textContent = 'Login to TendrilMesh';
  modalHeader.append(title);

  final closeButton = document.createElement('button');
  closeButton.className = 'login-modal-close';
  closeButton.textContent = '×';
  closeButton.setAttribute('aria-label', 'Close');
  closeButton.onClick.listen((event) {
    event.preventDefault();
    _closeModal(modalOverlay);
  });
  modalHeader.append(closeButton);

  modal.append(modalHeader);

  final modalBody = document.createElement('div');
  modalBody.className = 'login-modal-body';

  final form = _createLoginForm(false);
  modalBody.append(form);
  modal.append(modalBody);

  modalOverlay.append(modal);

  // Close on overlay click
  modalOverlay.onClick.listen((event) {
    if (event.target == modalOverlay) {
      _closeModal(modalOverlay);
    }
  });

  return modalOverlay;
}

/// Render full-page login
Element _renderFullPageLogin() {
  final container = document.createElement('div');
  container.className = 'login-container';

  final header = document.createElement('div');
  header.className = 'login-header';

  final title = document.createElement('h1');
  title.textContent = 'TendrilMesh Dashboard';
  header.append(title);

  container.append(header);

  final form = _createLoginForm(true);
  container.append(form);

  return container;
}

/// Arm an input against browser/password-manager autofill: starts readonly
/// (autofill won't fill readonly fields) with autocomplete="off", and
/// unlocks on first focus. Mirrors the template_widget seed-pass guard.
void _armAntiAutofill(HTMLInputElement input) {
  input.setAttribute('autocomplete', 'off');
  input.readOnly = true;
  input.addEventListener(
      'focusin',
      ((Event e) {
        if (input.readOnly) input.readOnly = false;
      }).toJS);
}

/// Create login form
Element _createLoginForm(bool isFullPage) {
  final form = document.createElement('form');
  form.id = isFullPage ? 'login-page-form' : 'login-form';

  final emailGroup = document.createElement('div');
  emailGroup.className = 'form-group';

  final emailLabel = document.createElement('label') as HTMLLabelElement;
  emailLabel.textContent = 'Email';
  emailLabel.htmlFor = isFullPage ? 'login-page-email' : 'login-email';
  emailGroup.append(emailLabel);

  final emailInput = document.createElement('input') as HTMLInputElement;
  emailInput.type = 'email';
  emailInput.id = isFullPage ? 'login-page-email' : 'login-email';
  emailInput.name = 'email';
  emailInput.required = true;
  _armAntiAutofill(emailInput);
  emailGroup.append(emailInput);

  form.append(emailGroup);

  final passwordGroup = document.createElement('div');
  passwordGroup.className = 'form-group';

  final passwordLabel = document.createElement('label') as HTMLLabelElement;
  passwordLabel.textContent = 'Password';
  passwordLabel.htmlFor = isFullPage ? 'login-page-password' : 'login-password';
  passwordGroup.append(passwordLabel);

  final passwordInput = document.createElement('input') as HTMLInputElement;
  passwordInput.type = 'password';
  passwordInput.id = isFullPage ? 'login-page-password' : 'login-password';
  passwordInput.name = 'password';
  passwordInput.required = true;
  _armAntiAutofill(passwordInput);
  passwordGroup.append(passwordInput);

  form.append(passwordGroup);

  final errorMessage = document.createElement('div');
  errorMessage.className = 'login-error-message';
  errorMessage.id = isFullPage ? 'login-page-error' : 'login-error';
  (errorMessage as HTMLElement).style.display = 'none';
  form.append(errorMessage);

  final submitButton = document.createElement('button') as HTMLButtonElement;
  submitButton.type = 'submit';
  submitButton.className = 'login-submit-button';
  submitButton.textContent = 'Login';
  form.append(submitButton);

  final toggleLink = document.createElement('a') as HTMLAnchorElement;
  toggleLink.href = '#';
  toggleLink.textContent = "Don't have an account? Register";
  toggleLink.className = 'login-toggle-link';
  toggleLink.onClick.listen((event) {
    event.preventDefault();
    _toggleForm(form, isFullPage, 'register');
  });
  form.append(toggleLink);

  final magicLink = document.createElement('a') as HTMLAnchorElement;
  magicLink.href = '#';
  magicLink.textContent = 'Email me a sign-in link';
  magicLink.className = 'login-toggle-link';
  magicLink.onClick.listen((event) {
    event.preventDefault();
    _toggleForm(form, isFullPage, 'magic');
  });
  form.append(magicLink);

  form.onSubmit.listen((event) {
    event.preventDefault();
    _handleLogin(emailInput.value, passwordInput.value, errorMessage,
        isFullPage, submitButton);
  });

  return form;
}

/// Create magic-link (passwordless email) form
Element _createMagicLinkForm(bool isFullPage) {
  final form = document.createElement('form');
  form.id = isFullPage ? 'magic-page-form' : 'magic-form';

  final emailGroup = document.createElement('div');
  emailGroup.className = 'form-group';

  final emailLabel = document.createElement('label') as HTMLLabelElement;
  emailLabel.textContent = 'Email';
  emailLabel.htmlFor = isFullPage ? 'magic-page-email' : 'magic-email';
  emailGroup.append(emailLabel);

  final emailInput = document.createElement('input') as HTMLInputElement;
  emailInput.type = 'email';
  emailInput.id = isFullPage ? 'magic-page-email' : 'magic-email';
  emailInput.name = 'email';
  emailInput.required = true;
  _armAntiAutofill(emailInput);
  emailGroup.append(emailInput);

  form.append(emailGroup);

  final errorMessage = document.createElement('div');
  errorMessage.className = 'login-error-message';
  errorMessage.id = isFullPage ? 'magic-page-error' : 'magic-error';
  (errorMessage as HTMLElement).style.display = 'none';
  form.append(errorMessage);

  final statusMessage = document.createElement('div');
  statusMessage.className = 'login-error-message';
  statusMessage.id = isFullPage ? 'magic-page-status' : 'magic-status';
  (statusMessage as HTMLElement).style.display = 'none';
  form.append(statusMessage);

  final submitButton = document.createElement('button') as HTMLButtonElement;
  submitButton.type = 'submit';
  submitButton.className = 'login-submit-button';
  submitButton.textContent = 'Email me a sign-in link';
  form.append(submitButton);

  final toggleLink = document.createElement('a') as HTMLAnchorElement;
  toggleLink.href = '#';
  toggleLink.textContent = 'Use a password instead';
  toggleLink.className = 'login-toggle-link';
  toggleLink.onClick.listen((event) {
    event.preventDefault();
    _toggleForm(form, isFullPage, 'login');
  });
  form.append(toggleLink);

  form.onSubmit.listen((event) {
    event.preventDefault();
    _handleMagicLink(emailInput.value, errorMessage, statusMessage,
        isFullPage, submitButton);
  });

  return form;
}

/// Create registration form
Element _createRegistrationForm(bool isFullPage) {
  final form = document.createElement('form');
  form.id = isFullPage ? 'register-page-form' : 'register-form';

  final nameGroup = document.createElement('div');
  nameGroup.className = 'form-group';

  final nameLabel = document.createElement('label') as HTMLLabelElement;
  nameLabel.textContent = 'Name';
  nameLabel.htmlFor = isFullPage ? 'register-page-name' : 'register-name';
  nameGroup.append(nameLabel);

  final nameInput = document.createElement('input') as HTMLInputElement;
  nameInput.type = 'text';
  nameInput.id = isFullPage ? 'register-page-name' : 'register-name';
  nameInput.name = 'name';
  nameInput.required = true;
  _armAntiAutofill(nameInput);
  nameGroup.append(nameInput);

  form.append(nameGroup);

  final emailGroup = document.createElement('div');
  emailGroup.className = 'form-group';

  final emailLabel = document.createElement('label') as HTMLLabelElement;
  emailLabel.textContent = 'Email';
  emailLabel.htmlFor = isFullPage ? 'register-page-email' : 'register-email';
  emailGroup.append(emailLabel);

  final emailInput = document.createElement('input') as HTMLInputElement;
  emailInput.type = 'email';
  emailInput.id = isFullPage ? 'register-page-email' : 'register-email';
  emailInput.name = 'email';
  emailInput.required = true;
  _armAntiAutofill(emailInput);
  emailGroup.append(emailInput);

  form.append(emailGroup);

  final passwordGroup = document.createElement('div');
  passwordGroup.className = 'form-group';

  final passwordLabel = document.createElement('label') as HTMLLabelElement;
  passwordLabel.textContent = 'Password';
  passwordLabel.htmlFor =
      isFullPage ? 'register-page-password' : 'register-password';
  passwordGroup.append(passwordLabel);

  final passwordInput = document.createElement('input') as HTMLInputElement;
  passwordInput.type = 'password';
  passwordInput.id =
      isFullPage ? 'register-page-password' : 'register-password';
  passwordInput.name = 'password';
  passwordInput.required = true;
  _armAntiAutofill(passwordInput);
  passwordGroup.append(passwordInput);

  form.append(passwordGroup);

  final passwordConfirmGroup = document.createElement('div');
  passwordConfirmGroup.className = 'form-group';

  final passwordConfirmLabel =
      document.createElement('label') as HTMLLabelElement;
  passwordConfirmLabel.textContent = 'Confirm Password';
  passwordConfirmLabel.htmlFor = isFullPage
      ? 'register-page-password-confirm'
      : 'register-password-confirm';
  passwordConfirmGroup.append(passwordConfirmLabel);

  final passwordConfirmInput =
      document.createElement('input') as HTMLInputElement;
  passwordConfirmInput.type = 'password';
  passwordConfirmInput.id = isFullPage
      ? 'register-page-password-confirm'
      : 'register-password-confirm';
  passwordConfirmInput.name = 'password_confirmation';
  passwordConfirmInput.required = true;
  _armAntiAutofill(passwordConfirmInput);
  passwordConfirmGroup.append(passwordConfirmInput);

  form.append(passwordConfirmGroup);

  final errorMessage = document.createElement('div');
  errorMessage.className = 'login-error-message';
  errorMessage.id = isFullPage ? 'register-page-error' : 'register-error';
  (errorMessage as HTMLElement).style.display = 'none';
  form.append(errorMessage);

  final submitButton = document.createElement('button') as HTMLButtonElement;
  submitButton.type = 'submit';
  submitButton.className = 'login-submit-button';
  submitButton.textContent = 'Register';
  form.append(submitButton);

  final toggleLink = document.createElement('a') as HTMLAnchorElement;
  toggleLink.href = '#';
  toggleLink.textContent = 'Already have an account? Login';
  toggleLink.className = 'login-toggle-link';
  toggleLink.onClick.listen((event) {
    event.preventDefault();
    _toggleForm(form, isFullPage, 'login');
  });
  form.append(toggleLink);

  form.onSubmit.listen((event) {
    event.preventDefault();
    _handleRegistration(nameInput.value, emailInput.value, passwordInput.value,
        passwordConfirmInput.value, errorMessage, isFullPage, submitButton);
  });

  return form;
}

/// Toggle between login, registration, and magic-link forms
void _toggleForm(Element currentForm, bool isFullPage, String target) {
  final parent = currentForm.parentNode;
  if (parent == null) return;

  currentForm.remove();
  final form = switch (target) {
    'register' => _createRegistrationForm(isFullPage),
    'magic' => _createMagicLinkForm(isFullPage),
    _ => _createLoginForm(isFullPage),
  };
  parent.appendChild(form);
}

/// Close modal
void _closeModal(Element modalOverlay) {
  modalOverlay.remove();
}

/// Post-auth landing: `?next=/path` wins (same-origin paths only),
/// otherwise the dashboard — preserves every existing site's flow
/// while letting village pages send new villagers to their domicile.
String _postAuthRedirect() {
  final next = Uri.base.queryParameters['next'];
  if (next != null && next.startsWith('/') && !next.startsWith('//')) {
    return next;
  }
  // Portal sections set this before opening the modal so clients return
  // to the page they were on instead of the practitioner dashboard.
  final w = window as JSObject;
  final override = w.getProperty<JSAny?>('__tendrilMeshPostAuthNext'.toJS);
  w.setProperty('__tendrilMeshPostAuthNext'.toJS, null);
  if (override is JSString) {
    final path = override.toDart;
    if (path.startsWith('/') && !path.startsWith('//')) return path;
  }
  return '/dashboard';
}

/// Handle login
void _handleLogin(String email, String password, Element errorMessage,
    bool isFullPage, HTMLButtonElement submitButton) {
  TendrilMeshLogger.userAction('login_attempt');

  submitButton.disabled = true;
  final apiUrl =
      document.querySelector('meta[name="api-url"]') as HTMLMetaElement;
  final apiClient = ApiClient(baseUrl: apiUrl.content);

  apiClient.post('/auth/login', body: {
    'email': email,
    'password': password,
  }).then((response) {
    final data = jsonDecode(response) as Map<String, dynamic>;
    if (data['token'] != null) {
      final storage = window.localStorage;
      storage.setItem('auth_token', data['token'] as String);
      if (data['refresh_token'] != null) {
        storage.setItem('refresh_token', data['refresh_token'] as String);
      }
      storage.setItem('current_user', jsonEncode(data['user']));

      TendrilMeshLogger.userAction('login_success');

      if (!isFullPage) {
        _closeModal(document.getElementById('login-modal')!);
      }

      // Redirect to dashboard (or ?next= target)
      window.location.href = _postAuthRedirect();
    } else {
      submitButton.disabled = false;
      errorMessage.textContent = (data['message'] as String?) ?? 'Login failed';
      (errorMessage as HTMLElement).style.display = 'block';
    }
  }).catchError((error) {
    submitButton.disabled = false;
    errorMessage.textContent = apiErrorMessage(error, 'An error occurred. Please try again.');
    (errorMessage as HTMLElement).style.display = 'block';
    TendrilMeshLogger.error('Login failed: $error');
  });
}

/// Handle magic-link request — emails a single-use sign-in URL when the
/// node has a real mail transport; otherwise surfaces the dev_url so
/// the flow stays testable without a mailbox.
void _handleMagicLink(String email, Element errorMessage,
    Element statusMessage, bool isFullPage, HTMLButtonElement submitButton) {
  TendrilMeshLogger.userAction('magic_link_request');

  submitButton.disabled = true;
  (errorMessage as HTMLElement).style.display = 'none';
  (statusMessage as HTMLElement).style.display = 'none';
  final apiUrl =
      document.querySelector('meta[name="api-url"]') as HTMLMetaElement;
  final apiClient = ApiClient(baseUrl: apiUrl.content);

  apiClient.post('/auth/magic-link', body: {'email': email}).then((response) {
    submitButton.disabled = false;
    final data = jsonDecode(response) as Map<String, dynamic>;
    final devUrl = data['dev_url'] as String?;
    if (devUrl != null && devUrl.isNotEmpty) {
      // No mail transport — show the link directly (dev/test mode).
      statusMessage.textContent = 'No mail transport configured — dev sign-in link: ';
      final link = document.createElement('a') as HTMLAnchorElement;
      link.href = devUrl;
      link.textContent = 'Sign in';
      statusMessage.appendChild(link);
    } else {
      statusMessage.textContent =
          'Check your email — the sign-in link works once and expires in 15 minutes.';
    }
    statusMessage.style.display = 'block';
    TendrilMeshLogger.userAction('magic_link_sent');
  }).catchError((error) {
    submitButton.disabled = false;
    errorMessage.textContent = apiErrorMessage(error, 'An error occurred. Please try again.');
    errorMessage.style.display = 'block';
    TendrilMeshLogger.error('Magic-link request failed: $error');
  });
}

/// Handle registration
void _handleRegistration(String name, String email, String password,
    String passwordConfirm, Element errorMessage, bool isFullPage,
    HTMLButtonElement submitButton) {
  TendrilMeshLogger.userAction('register_attempt');

  if (password != passwordConfirm) {
    errorMessage.textContent = 'Passwords do not match';
    (errorMessage as HTMLElement).style.display = 'block';
    return;
  }

  submitButton.disabled = true;
  final apiUrl =
      document.querySelector('meta[name="api-url"]') as HTMLMetaElement;
  final apiClient = ApiClient(baseUrl: apiUrl.content);

  apiClient.post('/auth/register', body: {
    'name': name,
    'email': email,
    'password': password,
    'password_confirmation': passwordConfirm,
  }).then((response) {
    final data = jsonDecode(response) as Map<String, dynamic>;
    if (data['token'] != null) {
      final storage = window.localStorage;
      storage.setItem('auth_token', data['token'] as String);
      if (data['refresh_token'] != null) {
        storage.setItem('refresh_token', data['refresh_token'] as String);
      }
      storage.setItem('current_user', jsonEncode(data['user']));

      TendrilMeshLogger.userAction('register_success');

      if (!isFullPage) {
        _closeModal(document.getElementById('login-modal')!);
      }

      // Redirect to dashboard (or ?next= target)
      window.location.href = _postAuthRedirect();
    } else {
      errorMessage.textContent =
          (data['message'] as String?) ?? 'Registration failed';
      (errorMessage as HTMLElement).style.display = 'block';
      submitButton.disabled = false;
    }
  }).catchError((error) {
    errorMessage.textContent = apiErrorMessage(error, 'An error occurred. Please try again.');
    (errorMessage as HTMLElement).style.display = 'block';
    submitButton.disabled = false;
    TendrilMeshLogger.error('Registration failed: $error');
  });
}

/// Backwards compatibility - render login modal
Element renderLoginModalSection() {
  return renderLoginSection(mode: LoginRenderMode.modal);
}
