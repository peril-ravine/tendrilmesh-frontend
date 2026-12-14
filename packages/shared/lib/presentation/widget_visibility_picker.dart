library tendrilmesh_shared.presentation.widget_visibility_picker;

import 'dart:js_interop';

import 'package:web/web.dart';

import '../application/services/service_locator.dart';
import '../application/services/widget_visibility_service.dart';
import '../infrastructure/logger.dart';

/// Gear button + modal for per-user widget visibility.
///
/// Rendered inside [buildDashboardLayoutSwitcher] so every dashboard
/// control bar (div3d / div2d / cockpit / opa) exposes it. The modal lists
/// every app the site config offers (role-permitted apps only — the
/// catalog is populated by `load_widgets`); toggling a checkbox calls
/// [WidgetVisibilityService.toggle], which persists the choice to the
/// user's `preferences.hidden_widgets` and triggers a dashboard re-render.
Element buildWidgetVisibilityPicker() {
  final button = document.createElement('button') as HTMLButtonElement;
  button.className = 'widget-visibility-btn';
  button.type = 'button';
  button.title = 'Choose visible widgets';
  button.textContent = '⚙';
  button.addEventListener('click', ((Event e) {
    e.stopPropagation();
    _openPicker();
  }).toJS);
  return button;
}

WidgetVisibilityService? _serviceOrNull() {
  try {
    return locator.get<WidgetVisibilityService>();
  } catch (_) {
    return null;
  }
}

void _openPicker() {
  final service = _serviceOrNull();
  if (service == null) {
    TendrilMeshLogger.warn('WidgetVisibilityService not registered');
    return;
  }

  _closePicker();

  final backdrop = document.createElement('div') as HTMLDivElement;
  backdrop.className = 'widget-picker-backdrop';
  backdrop.id = 'widget-picker-backdrop';

  final modal = document.createElement('div') as HTMLDivElement;
  modal.className = 'widget-picker';

  final header = document.createElement('div') as HTMLDivElement;
  header.className = 'widget-picker-header';
  final title = document.createElement('h3') as HTMLHeadingElement;
  title.textContent = 'Dashboard Widgets';
  header.appendChild(title);
  final closeBtn = document.createElement('button') as HTMLButtonElement;
  closeBtn.className = 'widget-picker-close';
  closeBtn.type = 'button';
  closeBtn.textContent = '×';
  closeBtn.addEventListener('click', ((Event _) => _closePicker()).toJS);
  header.appendChild(closeBtn);
  modal.appendChild(header);

  final hint = document.createElement('p') as HTMLParagraphElement;
  hint.className = 'widget-picker-hint';
  hint.textContent =
      'Uncheck widgets to hide them. Saved to your account.';
  modal.appendChild(hint);

  final list = document.createElement('div') as HTMLDivElement;
  list.className = 'widget-picker-list';

  final entries = service.catalog.entries.toList()
    ..sort((a, b) => a.value.toLowerCase().compareTo(b.value.toLowerCase()));

  if (entries.isEmpty) {
    final empty = document.createElement('p') as HTMLParagraphElement;
    empty.className = 'widget-picker-empty';
    empty.textContent = 'No widgets available for your role.';
    list.appendChild(empty);
  }

  for (final entry in entries) {
    final id = entry.key;
    final label = document.createElement('label') as HTMLLabelElement;
    label.className = 'widget-picker-item';

    final checkbox = document.createElement('input') as HTMLInputElement;
    checkbox.type = 'checkbox';
    checkbox.checked = !service.isHidden(id);
    checkbox.addEventListener('change', ((Event _) {
      service.toggle(id);
    }).toJS);
    label.appendChild(checkbox);

    final name = document.createElement('span') as HTMLSpanElement;
    name.className = 'widget-picker-name';
    name.textContent = entry.value;
    label.appendChild(name);

    final key = document.createElement('code') as HTMLElement;
    key.className = 'widget-picker-key';
    key.textContent = id;
    label.appendChild(key);

    list.appendChild(label);
  }
  modal.appendChild(list);

  backdrop.appendChild(modal);
  backdrop.addEventListener('click', ((Event e) {
    if (e.target == backdrop) _closePicker();
  }).toJS);

  (document.body ?? document.documentElement)!.appendChild(backdrop);
}

void _closePicker() {
  document.getElementById('widget-picker-backdrop')?.remove();
}
