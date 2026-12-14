library tendrilmesh_shared.presentation.sections.business_info;

import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';

Element renderBusinessInfoSection(Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'business-info';

  final content = section.content as Map<String, dynamic>?;
  if (content == null) {
    return container;
  }

  final name = content['name'] as String? ?? '';
  final address = content['address'] as String? ?? '';
  final phone = content['phone'] as String? ?? '';
  final email = content['email'] as String? ?? '';
  final hours = content['hours'] as String? ?? '';

  if (name.isNotEmpty) {
    final nameEl = document.createElement('h3');
    nameEl.className = 'business-name';
    nameEl.textContent = name;
    container.appendChild(nameEl);
  }

  if (address.isNotEmpty) {
    final addressEl = document.createElement('div');
    addressEl.className = 'business-address';
    addressEl.textContent = address;
    container.appendChild(addressEl);
  }

  if (phone.isNotEmpty) {
    final phoneEl = document.createElement('div');
    phoneEl.className = 'business-phone';
    final phoneLink = document.createElement('a') as HTMLAnchorElement;
    phoneLink.href = 'tel:${phone.replaceAll(RegExp(r'[^\d+]'), '')}';
    phoneLink.textContent = phone;
    phoneEl.appendChild(phoneLink);
    container.appendChild(phoneEl);
  }

  if (email.isNotEmpty) {
    final emailEl = document.createElement('div');
    emailEl.className = 'business-email';
    final emailLink = document.createElement('a') as HTMLAnchorElement;
    emailLink.href = "mailto:$email";
    emailLink.textContent = email;
    emailEl.appendChild(emailLink);
    container.appendChild(emailEl);
  }

  if (hours.isNotEmpty) {
    final hoursEl = document.createElement('div');
    hoursEl.className = 'business-hours';
    hoursEl.textContent = hours;
    container.appendChild(hoursEl);
  }

  return container;
}
