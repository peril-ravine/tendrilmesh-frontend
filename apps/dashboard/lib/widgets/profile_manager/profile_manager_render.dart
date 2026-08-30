import 'dart:js_interop';
import 'package:trellis_dashboard/widgets/notification_service.dart';
import 'package:web/web.dart';
import 'package:trellis_shared/trellis_shared.dart';
import 'package:trellis_shared/application/services/style_resolver.dart';
import 'profile_manager_service.dart';
import '../notification_service.dart';

HTMLDivElement initializeProfileManagerRenderer(Map<String, dynamic> config) {
  final String w = config['width'] != null ? '${config['width']}px' : '600px';
  final String h = config['height'] != null ? '${config['height']}px' : '400px';
  final String title =
      config['title'] != null ? config['title'].toString() : 'MY PROFILE';
  final String headerIcon = config['icon'] != null
      ? "<i class='${config['icon'].toString()}'></i>"
      : '';

  final ProfileManagerService service = ProfileManagerService();
  service.initialize();
  locator.register<ProfileManagerService>(service);

  // Notifications
  final notify = locator.get<NotificationService>();

  // Resolve StyleResolver
  final styleResolver = locator.get<StyleResolver>();

  // Resolve styles from config
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  // Main UI Card Element Frame Container
  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card profile-manager $styleClassName';
  card.style.width = w;
  card.style.height = h;

  // Content container
  final contentContainer = document.createElement('div') as HTMLDivElement;
  contentContainer.className = 'trellis-widget-content';
  contentContainer.style.padding = resolvedStyles['padding'] ?? '12px';
  card.appendChild(contentContainer);

  // Load profile field definitions from site config
  final profileFields = service.getProfileFields();

  // Load current user data
  service.getCurrentUser().then((userData) {
    // Render each field dynamically based on its type
    for (final field in profileFields) {
      final fieldName = field['name'] as String;
      final fieldType = field['type'] as String;
      final fieldLabel = field['label'] as String? ?? fieldName;
      final fieldDescription = field['description'] as String? ?? '';
      final isRequired = field['required'] as bool? ?? false;

      final fieldElement = _renderFieldByType(fieldType, field, userData);
      contentContainer.appendChild(fieldElement);
    }

    // Add standard fields (name, email)
    final nameField = _renderTextField({
      'name': 'name',
      'label': 'Name',
      'required': true,
    }, userData);
    contentContainer.appendChild(nameField);

    final emailField = _renderEmailField({
      'name': 'email',
      'label': 'Email',
      'required': true,
    }, userData);
    contentContainer.appendChild(emailField);

    // Password change field
    final passwordField = _renderPasswordField();
    contentContainer.appendChild(passwordField);

    // Save button
    final saveButton = document.createElement('button') as HTMLButtonElement;
    saveButton.textContent = 'Save Profile';
    saveButton.className = 'btn-primary';
    saveButton.style.marginTop = '12px';

    saveButton.addEventListener(
        'click',
        ((Event event) {
          final profileData = <String, dynamic>{};

          // Collect dynamic field values
          for (final field in profileFields) {
            final fieldName = field['name'] as String;
            final input = document.getElementById('field-$fieldName')
                as HTMLInputElement?;
            if (input != null) {
              profileData[fieldName] = input.value;
            }
          }

          // Collect standard field values
          final nameInput =
              document.getElementById('field-name') as HTMLInputElement?;
          final emailInput =
              document.getElementById('field-email') as HTMLInputElement?;
          final passwordInput =
              document.getElementById('field-password') as HTMLInputElement?;
          final passwordConfirmInput = document
              .getElementById('field-password-confirm') as HTMLInputElement?;

          if (nameInput != null) {
            profileData['name'] = nameInput.value;
          }
          if (emailInput != null) {
            profileData['email'] = emailInput.value;
          }
          if (passwordInput != null && passwordInput.value.isNotEmpty) {
            if (passwordInput.value == passwordConfirmInput?.value) {
              profileData['password'] = passwordInput.value;
              profileData['password_confirmation'] =
                  passwordConfirmInput?.value;
            } else {
              notify.announce('Passwords do not match');
              return;
            }
          }

          service.updateProfile(profileData).then((_) {
            notify.announce('Profile updated successfully');
          }, onError: (e) {
            notify.announce('Failed to update profile');
          });
        }).toJS);

    contentContainer.appendChild(saveButton);
  }, onError: (e) {
    TrellisLogger.error('Failed to load user data', e);
    contentContainer.textContent = 'Failed to load profile data';
  });

  return card;
}

HTMLDivElement _renderFieldByType(String fieldType,
    Map<String, dynamic> fieldConfig, Map<String, dynamic> userData) {
  switch (fieldType) {
    case 'text':
      return _renderTextField(fieldConfig, userData);
    case 'textarea':
      return _renderTextareaField(fieldConfig, userData);
    case 'url':
      return _renderUrlField(fieldConfig, userData);
    case 'email':
      return _renderEmailField(fieldConfig, userData);
    case 'image':
      return _renderImageField(fieldConfig, userData);
    default:
      return _renderTextField(fieldConfig, userData);
  }
}

HTMLDivElement _renderTextField(
    Map<String, dynamic> fieldConfig, Map<String, dynamic> userData) {
  final fieldName = fieldConfig['name'] as String;
  final fieldLabel = fieldConfig['label'] as String? ?? fieldName;
  final isRequired = fieldConfig['required'] as bool? ?? false;
  final notify = locator.get<NotificationService>();

  final container = document.createElement('div') as HTMLDivElement;
  container.style.marginBottom = '12px';

  final label = document.createElement('label') as HTMLLabelElement;
  label.textContent = '$fieldLabel${isRequired ? ' *' : ''}';
  label.style.display = 'block';
  label.style.color = '#4AF626';
  label.style.fontFamily = 'monospace';
  label.style.fontSize = '14px';
  label.style.marginBottom = '4px';
  container.appendChild(label);

  final input = document.createElement('input') as HTMLInputElement;
  input.id = 'field-$fieldName';
  input.type = 'text';
  input.value = userData[fieldName]?.toString() ?? '';
  input.style.width = '100%';
  input.className = 'form-input';
  container.appendChild(input);

  return container;
}

HTMLDivElement _renderTextareaField(
    Map<String, dynamic> fieldConfig, Map<String, dynamic> userData) {
  final fieldName = fieldConfig['name'] as String;
  final fieldLabel = fieldConfig['label'] as String? ?? fieldName;
  final maxLength = fieldConfig['maxLength'] as int?;
  final isRequired = fieldConfig['required'] as bool? ?? false;
  final notify = locator.get<NotificationService>();

  final container = document.createElement('div') as HTMLDivElement;
  container.style.marginBottom = '12px';

  final label = document.createElement('label') as HTMLLabelElement;
  label.textContent = '$fieldLabel${isRequired ? ' *' : ''}';
  label.style.display = 'block';
  label.style.color = '#4AF626';
  label.style.fontFamily = 'monospace';
  label.style.fontSize = '14px';
  label.style.marginBottom = '4px';
  container.appendChild(label);

  final textarea = document.createElement('textarea') as HTMLTextAreaElement;
  textarea.id = 'field-$fieldName';
  textarea.value = userData[fieldName]?.toString() ?? '';
  textarea.style.width = '100%';
  textarea.className = 'form-input';
  textarea.style.minHeight = '80px';
  if (maxLength != null) {
    textarea.maxLength = maxLength;
  }
  container.appendChild(textarea);

  return container;
}

HTMLDivElement _renderUrlField(
    Map<String, dynamic> fieldConfig, Map<String, dynamic> userData) {
  final fieldName = fieldConfig['name'] as String;
  final fieldLabel = fieldConfig['label'] as String? ?? fieldName;
  final isRequired = fieldConfig['required'] as bool? ?? false;

  final container = document.createElement('div') as HTMLDivElement;
  container.style.marginBottom = '12px';
  final notify = locator.get<NotificationService>();

  final label = document.createElement('label') as HTMLLabelElement;
  label.textContent = '$fieldLabel${isRequired ? ' *' : ''}';
  label.style.display = 'block';
  label.style.color = '#4AF626';
  label.style.fontFamily = 'monospace';
  label.style.fontSize = '14px';
  label.style.marginBottom = '4px';
  container.appendChild(label);

  final input = document.createElement('input') as HTMLInputElement;
  input.id = 'field-$fieldName';
  input.type = 'url';
  input.value = userData[fieldName]?.toString() ?? '';
  input.style.width = '100%';
  input.className = 'form-input';
  container.appendChild(input);

  return container;
}

HTMLDivElement _renderEmailField(
    Map<String, dynamic> fieldConfig, Map<String, dynamic> userData) {
  final fieldName = fieldConfig['name'] as String;
  final fieldLabel = fieldConfig['label'] as String? ?? fieldName;
  final isRequired = fieldConfig['required'] as bool? ?? false;
  final notify = locator.get<NotificationService>();

  final container = document.createElement('div') as HTMLDivElement;
  container.style.marginBottom = '12px';

  final label = document.createElement('label') as HTMLLabelElement;
  label.textContent = '$fieldLabel${isRequired ? ' *' : ''}';
  label.style.display = 'block';
  label.style.color = '#4AF626';
  label.style.fontFamily = 'monospace';
  label.style.fontSize = '14px';
  label.style.marginBottom = '4px';
  container.appendChild(label);

  final input = document.createElement('input') as HTMLInputElement;
  input.id = 'field-$fieldName';
  input.type = 'email';
  input.value = userData[fieldName]?.toString() ?? '';
  input.style.width = '100%';
  input.className = 'form-input';
  container.appendChild(input);

  return container;
}

HTMLDivElement _renderImageField(
    Map<String, dynamic> fieldConfig, Map<String, dynamic> userData) {
  final fieldName = fieldConfig['name'] as String;
  final fieldLabel = fieldConfig['label'] as String? ?? fieldName;
  final isRequired = fieldConfig['required'] as bool? ?? false;
  final notify = locator.get<NotificationService>();
  final emptyAvatar = '/assets/user/blank_avatar.jpg';

  final container = document.createElement('div') as HTMLDivElement;
  container.style.marginBottom = '12px';

  final label = document.createElement('label') as HTMLLabelElement;
  label.textContent = '$fieldLabel${isRequired ? ' *' : ''}';
  label.style.display = 'block';
  label.style.color = '#4AF626';
  label.style.fontFamily = 'monospace';
  label.style.fontSize = '14px';
  label.style.marginBottom = '4px';
  label.style.display = 'block';
  label.style.marginLeft = 'auto';
  label.style.marginRight = 'auto';
  container.appendChild(label);
  final avatarBtnBar = document.createElement('div') as HTMLDivElement;
  avatarBtnBar.className = 'btn-bar';

  // Display current avatar if exists
  final currentAvatarUrl = userData['avatar'] as String?;
  final avatarImg = document.createElement('img') as HTMLImageElement;
  avatarImg.src = emptyAvatar;
  avatarImg.style.width = '100px';
  avatarImg.style.height = '100px';
  avatarImg.style.objectFit = 'cover';
  avatarImg.style.borderRadius = '4px';
  avatarImg.style.marginBottom = '8px';
  avatarImg.style.display = 'block';
  avatarImg.style.marginLeft = 'auto';
  avatarImg.style.marginRight = 'auto';
  avatarImg.id = 'current-avatar';
  container.appendChild(avatarImg);
  if (currentAvatarUrl != null && currentAvatarUrl.isNotEmpty) {
    avatarImg.src = currentAvatarUrl;

    final deleteButton = document.createElement('button') as HTMLButtonElement;
    deleteButton.textContent = 'Remove Avatar';
    deleteButton.className = 'btn-danger btn-small';
    deleteButton.style.marginBottom = '8px';

    deleteButton.addEventListener(
        'click',
        ((Event event) {
          final service = locator.get<ProfileManagerService>();
          service.deleteAvatar().then((_) {
            avatarImg.src = emptyAvatar;
            deleteButton.remove();
            notify.announce('Avatar removed successfully');
          }, onError: (e) {
            notify.announce('Failed to remove avatar');
          });
        }).toJS);

    avatarBtnBar.appendChild(deleteButton);
  }

  // Upload button
  final uploadButton = document.createElement('button') as HTMLButtonElement;
  uploadButton.textContent = 'Upload New Avatar';
  uploadButton.className = 'btn-primary btn-small';
  uploadButton.style.marginRight = '8px';

  uploadButton.addEventListener(
      'click',
      ((Event event) {
        final fileInput = document.createElement('input') as HTMLInputElement;
        fileInput.type = 'file';
        fileInput.accept = 'image/*';
        fileInput.style.display = 'none';

        fileInput.addEventListener(
            'change',
            ((Event event) {
              final files = (fileInput.files as FileList);
              if (files.length > 0) {
                final file = files.item(0);
                if (file != null) {
                  final service = locator.get<ProfileManagerService>();
                  service.uploadAvatar(file).then((avatarUrl) {
                    // Update avatar display
                    final existingAvatar = document
                        .getElementById('current-avatar') as HTMLImageElement?;
                    if (existingAvatar != null) {
                      existingAvatar.src = avatarUrl;
                    } else {
                      final avatarImg =
                          document.createElement('img') as HTMLImageElement;
                      avatarImg.src = avatarUrl;
                      avatarImg.style.width = '100px';
                      avatarImg.style.height = '100px';
                      avatarImg.style.objectFit = 'cover';
                      avatarImg.style.borderRadius = '4px';
                      avatarImg.style.marginBottom = '8px';
                      avatarImg.style.display = 'block';
                      avatarImg.style.marginLeft = 'auto';
                      avatarImg.style.marginRight = 'auto';
                      avatarImg.id = 'current-avatar';
                      container.insertBefore(avatarImg, uploadButton);
                    }

                    TrellisLogger.info('Avatar uploaded successfully');
                    notify.announce('Avatar uploaded successfully');
                  }, onError: (e) {
                    TrellisLogger.error('Failed to upload avatar');
                    notify.announce('Failed to upload avatar');
                  });
                }
              }
            }).toJS);

        final body = document.body;
        if (body != null) {
          body.appendChild(fileInput);
          fileInput.click();
          body.removeChild(fileInput);
        }
      }).toJS);

  avatarBtnBar.appendChild(uploadButton);

  // Choose from existing button
  final chooseButton = document.createElement('button') as HTMLButtonElement;
  chooseButton.textContent = 'Choose from Existing';
  chooseButton.className = 'btn-primary btn-small';

  chooseButton.addEventListener(
      'click',
      ((Event event) {
        final service = locator.get<ProfileManagerService>();
        service.loadImageAssets().then((assets) {
          if (assets.isEmpty) {
            notify.announce('No image assets found. Upload an image first.');
            return;
          }
          TrellisLogger.debug('Creating modal window');
          final modal = document.createElement('div') as HTMLDivElement;
          modal.style.position = 'fixed';
          modal.style.top = '0';
          modal.style.left = '0';
          modal.style.width = '100%';
          modal.style.height = '100%';
          modal.style.backgroundColor = 'rgba(0, 0, 0, 0.8)';
          modal.style.display = 'flex';
          modal.style.justifyContent = 'center';
          modal.style.alignItems = 'center';
          modal.style.zIndex = '1000000';

          final modalContent = document.createElement('div') as HTMLDivElement;
          modalContent.style.backgroundColor = '#1a1a1a';
          modalContent.style.padding = '20px';
          modalContent.style.borderRadius = '8px';
          modalContent.style.maxWidth = '600px';
          modalContent.style.maxHeight = '80vh';
          modalContent.style.overflowY = 'auto';

          final modalTitle = document.createElement('h3') as HTMLHeadingElement;
          modalTitle.textContent = 'Choose Avatar from Existing Images';
          modalTitle.style.color = '#4AF626';
          modalTitle.style.marginBottom = '16px';
          modalContent.appendChild(modalTitle);

          final grid = document.createElement('div') as HTMLDivElement;
          grid.style.display = 'grid';
          grid.style.gridTemplateColumns =
              'repeat(auto-fill, minmax(100px, 1fr))';
          grid.style.gap = '12px';

          TrellisLogger.debug('Populating assets');
          for (final asset in assets) {
            final item = document.createElement('div') as HTMLDivElement;
            item.style.cursor = 'pointer';
            item.style.border = '2px solid #333';
            item.style.borderRadius = '4px';
            item.style.overflow = 'hidden';

            final img = document.createElement('img') as HTMLImageElement;
            img.src = asset['url'] as String;
            img.style.width = '100%';
            img.style.height = '100px';
            img.style.objectFit = 'cover';
            item.appendChild(img);

            item.addEventListener(
                'click',
                ((Event event) {
                  service.setAvatar(asset['id'] as int).then((avatarUrl) {
                    // Update avatar display
                    final existingAvatar = document
                        .getElementById('current-avatar') as HTMLImageElement?;
                    if (existingAvatar != null) {
                      existingAvatar.src = avatarUrl;
                    } else {
                      final avatarImg =
                          document.createElement('img') as HTMLImageElement;
                      avatarImg.src = avatarUrl;
                      avatarImg.style.width = '100px';
                      avatarImg.style.height = '100px';
                      avatarImg.style.objectFit = 'cover';
                      avatarImg.style.borderRadius = '4px';
                      avatarImg.style.marginBottom = '8px';
                      avatarImg.style.display = 'block';
                      avatarImg.style.marginLeft = 'auto';
                      avatarImg.style.marginRight = 'auto';
                      avatarImg.id = 'current-avatar';
                      container.insertBefore(avatarImg, uploadButton);
                    }
                    notify.announce('Avatar set successfully');
                    final body = document.body;
                    if (body != null) {
                      body.removeChild(modal);
                    }
                  }, onError: (e) {
                    notify.announce('Failed to set avatar');
                  });
                }).toJS);

            grid.appendChild(item);
          }

          modalContent.appendChild(grid);

          final closeButton =
              document.createElement('button') as HTMLButtonElement;
          closeButton.textContent = 'Close';
          closeButton.className = 'btn-secondary';
          closeButton.style.marginTop = '16px';
          closeButton.style.width = '100%';

          closeButton.addEventListener(
              'click',
              ((Event event) {
                final body = document.body;
                if (body != null) {
                  body.removeChild(modal);
                }
              }).toJS);

          modalContent.appendChild(closeButton);
          modal.appendChild(modalContent);
          final body = document.body;
          if (body != null) {
            body.appendChild(modal);
          }
        }, onError: (e) {
          notify.announce('Failed to load image assets');
        });
      }).toJS);

  avatarBtnBar.appendChild(chooseButton);
  container.appendChild(avatarBtnBar);

  return container;
}

HTMLDivElement _renderPasswordField() {
  final container = document.createElement('div') as HTMLDivElement;
  container.style.marginBottom = '12px';
  container.style.paddingTop = '12px';
  container.style.borderTop = '1px solid rgba(74, 246, 38, 0.2)';
  final notify = locator.get<NotificationService>();

  final label = document.createElement('label') as HTMLLabelElement;
  label.textContent = 'Change Password';
  label.style.display = 'block';
  label.style.color = '#4AF626';
  label.style.fontFamily = 'monospace';
  label.style.fontSize = '14px';
  label.style.marginBottom = '4px';
  container.appendChild(label);

  final passwordInput = document.createElement('input') as HTMLInputElement;
  passwordInput.id = 'field-password';
  passwordInput.type = 'password';
  passwordInput.placeholder = 'New password';
  passwordInput.style.width = '100%';
  passwordInput.className = 'form-input';
  passwordInput.style.marginBottom = '8px';
  container.appendChild(passwordInput);

  final passwordConfirmInput =
      document.createElement('input') as HTMLInputElement;
  passwordConfirmInput.id = 'field-password-confirm';
  passwordConfirmInput.type = 'password';
  passwordConfirmInput.placeholder = 'Confirm new password';
  passwordConfirmInput.style.width = '100%';
  passwordConfirmInput.className = 'form-input';
  container.appendChild(passwordConfirmInput);

  return container;
}
