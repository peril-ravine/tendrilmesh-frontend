library trellis_shared.presentation.layout_switcher;

import 'dart:js_interop';
import 'package:web/web.dart';
import '../application/services/dashboard_layout_service.dart';
import '../application/services/service_locator.dart';
import '../infrastructure/logger.dart';
import 'widget_visibility_picker.dart';

/// Build the dashboard layout switcher (3D / 2D / Cockpit buttons).
///
/// Rendered inside every control bar so the user can switch layout from
/// whichever layout is active. Reads the current layout from
/// [service] (falling back to the locator-registered instance) and marks
/// the active button.
Element buildDashboardLayoutSwitcher(DashboardLayoutService? service) {
  final DashboardLayoutService? resolved = service ?? _serviceOrNull();
  // Standardized sites declare a single layout (OPA) — no switcher needed.
  if (resolved != null && resolved.allowedLayouts().length <= 1) {
    return document.createElement('span') as HTMLElement;
  }
  final active = resolved?.layout ?? DashboardLayoutService.defaultLayout;

  final wrap = document.createElement('div') as HTMLDivElement;
  wrap.className = 'dashboard-layout-switcher';

  final label = document.createElement('span') as HTMLSpanElement;
  label.className = 'layout-switcher-label';
  label.textContent = 'Layout:';
  wrap.appendChild(label);

  for (final layout in resolved?.allowedLayouts() ?? DashboardLayout.values) {
    final button = document.createElement('button') as HTMLButtonElement;
    button.className = 'layout-switch-btn${layout == active ? ' active' : ''}';
    button.dataset['layout'] = layout.name;
    button.title = 'Switch to ${layout.label} layout';

    final icon = document.createElement('i') as HTMLElement;
    icon.className = 'layout-switch-icon ${layout.icon}';
    button.appendChild(icon);

    final text = document.createElement('span') as HTMLSpanElement;
    text.className = 'layout-switch-text';
    text.textContent = layout.label;
    button.appendChild(text);

    button.addEventListener(
        'click',
        ((Event e) {
          e.stopPropagation();
          final svc = resolved ?? _serviceOrNull();
          if (svc == null) {
            TrellisLogger.warn('DashboardLayoutService not registered');
            return;
          }
          svc.setLayout(layout);
        }).toJS);

    wrap.appendChild(button);
  }

  // Per-user widget visibility picker — sits beside the layout buttons in
  // every control bar.
  wrap.appendChild(buildWidgetVisibilityPicker());

  return wrap;
}

DashboardLayoutService? _serviceOrNull() {
  try {
    return locator.get<DashboardLayoutService>();
  } catch (_) {
    return null;
  }
}
