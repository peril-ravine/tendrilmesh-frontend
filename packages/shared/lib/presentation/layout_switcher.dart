library tendrilmesh_shared.presentation.layout_switcher;

import 'dart:js_interop';
import 'package:web/web.dart';
import '../application/services/dashboard_layout_service.dart';
import '../application/services/dashboard_theme_service.dart';
import '../application/services/service_locator.dart';
import '../infrastructure/logger.dart';
import 'widget_visibility_picker.dart';

/// Build the dashboard layout switcher (3D / 2D / Cockpit buttons) plus
/// the light/dark theme toggle.
///
/// Rendered inside every control bar so the user can switch layout and
/// theme from whichever layout is active. Reads the current state from
/// the locator-registered services and marks the active button. The
/// theme toggle renders even on single-layout sites — it is chrome,
/// not a layout concern.
Element buildDashboardLayoutSwitcher(DashboardLayoutService? service) {
  final DashboardLayoutService? resolved = service ?? _serviceOrNull();
  final multiLayout =
      resolved == null || resolved.allowedLayouts().length > 1;
  final active = resolved?.layout ?? DashboardLayoutService.defaultLayout;

  final wrap = document.createElement('div') as HTMLDivElement;
  wrap.className = 'dashboard-layout-switcher';

  if (multiLayout) {
    final label = document.createElement('span') as HTMLSpanElement;
    label.className = 'layout-switcher-label';
    label.textContent = 'Layout:';
    wrap.appendChild(label);

    for (final layout
        in resolved?.allowedLayouts() ?? DashboardLayout.values) {
      final button = document.createElement('button') as HTMLButtonElement;
      button.className =
          'layout-switch-btn${layout == active ? ' active' : ''}';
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
              TendrilMeshLogger.warn('DashboardLayoutService not registered');
              return;
            }
            svc.setLayout(layout);
          }).toJS);

      wrap.appendChild(button);
    }
  }

  final themeLabel = document.createElement('span') as HTMLSpanElement;
  themeLabel.className = 'layout-switcher-label';
  themeLabel.textContent = 'Theme:';
  wrap.appendChild(themeLabel);
  wrap.appendChild(_buildThemeToggle());

  // Per-user widget visibility picker — sits beside the layout buttons
  // in every control bar (multi-layout sites only, as before).
  if (multiLayout) {
    final widgetsLabel = document.createElement('span') as HTMLSpanElement;
    widgetsLabel.className = 'layout-switcher-label';
    widgetsLabel.textContent = 'Widgets:';
    wrap.appendChild(widgetsLabel);
    wrap.appendChild(buildWidgetVisibilityPicker());
  }

  return wrap;
}

/// Sun/moon toggle for the dashboard chrome theme. The icon shows the
/// theme the click would switch *to*. Only the visible control bar's
/// toggle exists at a time per layout — switching layouts rebuilds the
/// bar, so no cross-instance sync is needed.
Element _buildThemeToggle() {
  DashboardThemeService? service() => _themeServiceOrNull();

  void paint(HTMLButtonElement button, DashboardTheme target) {
    button.title = 'Switch to ${target.label.toLowerCase()} theme';
    button.dataset['theme'] = target.name;
    (button.firstChild as HTMLElement?)?.className =
        'layout-switch-icon ${target.icon}';
    (button.lastChild as HTMLElement?)?.textContent = target.label;
  }

  final target = service()?.toggleTarget ?? DashboardTheme.dark;

  final button = document.createElement('button') as HTMLButtonElement;
  button.className = 'layout-switch-btn dashboard-theme-toggle';

  final icon = document.createElement('i') as HTMLElement;
  icon.className = 'layout-switch-icon ${target.icon}';
  button.appendChild(icon);

  final text = document.createElement('span') as HTMLSpanElement;
  text.className = 'layout-switch-text';
  text.textContent = target.label;
  button.appendChild(text);

  button.addEventListener(
      'click',
      ((Event e) {
        e.stopPropagation();
        final svc = service();
        if (svc == null) {
          TendrilMeshLogger.warn('DashboardThemeService not registered');
          return;
        }
        svc.setTheme(svc.toggleTarget);
        paint(button, svc.toggleTarget);
      }).toJS);

  return button;
}

DashboardLayoutService? _serviceOrNull() {
  try {
    return locator.get<DashboardLayoutService>();
  } catch (_) {
    return null;
  }
}

DashboardThemeService? _themeServiceOrNull() {
  try {
    return locator.get<DashboardThemeService>();
  } catch (_) {
    return null;
  }
}
