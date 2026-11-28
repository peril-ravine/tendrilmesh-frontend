library trellis_shared.presentation.sections.opaControlBar;

import 'dart:js_interop';
import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../widgets/widget_lifecycle.dart';
import '../layout_switcher.dart';
import '../opa/opa_view.dart';

/// Render the OPA dashboard control bar.
///
/// Unlike the widget-oriented control bars (div3d / div2d / cockpit), the
/// OPA control bar is a navigation bar: the layout switcher plus one button
/// per [opaNavItems] destination (purpose-filtered via site config). Buttons broadcast `navigate` messages on
/// the `trellis:canvas_orchestration` channel which the paired `opa`
/// section consumes to switch tabs. A notification area mirrors the other
/// control bars so Reverb events still surface.
Element renderOpaControlBarSection(
    Section section, DesignTokens? designTokens) {
  final controlBar = document.createElement('div') as HTMLDivElement;
  controlBar.className = 'opa-control-bar-section';
  controlBar.id = section.id;

  // Layout switcher: 3D / 2D / Cockpit / OPA
  controlBar.appendChild(buildDashboardLayoutSwitcher(null));

  final orchestratorChannel = BroadcastChannel('trellis:canvas_orchestration');

  void broadcast(Map<String, Object?> data) {
    orchestratorChannel.postMessage(data.jsify());
  }

  // Nav buttons — one per OPA destination.
  final nav = document.createElement('nav') as HTMLElement;
  nav.className = 'opa-nav';
  nav.id = 'opa-nav';

  for (final item in opaNavItems()) {
    final btn = document.createElement('button') as HTMLButtonElement;
    btn.className = 'opa-nav-btn';
    btn.type = 'button';
    btn.dataset['opaNav'] = item.id;
    btn.title = item.label;

    final icon = document.createElement('span') as HTMLSpanElement;
    icon.className = 'opa-nav-icon';
    icon.textContent = item.icon;
    btn.appendChild(icon);

    final label = document.createElement('span') as HTMLSpanElement;
    label.className = 'opa-nav-label';
    label.textContent = item.label;
    btn.appendChild(label);

    btn.addEventListener(
        'click',
        ((Event e) {
          e.preventDefault();
          broadcast({'action': 'navigate', 'target': item.id});
        }).toJS);

    nav.appendChild(btn);
  }
  controlBar.appendChild(nav);

  // --- Notification area (same wire protocol as cockpit) ---
  final notifications = document.createElement('div') as HTMLDivElement;
  notifications.className = 'opa-notification';

  final triggerButton = document.createElement('button') as HTMLButtonElement;
  triggerButton.className = 'opa-notification-trigger';
  triggerButton.type = 'button';
  triggerButton.textContent = '🔔';
  triggerButton.setAttribute('aria-label', 'Notifications');
  notifications.appendChild(triggerButton);

  final dropdownDrawer = document.createElement('div') as HTMLDivElement;
  dropdownDrawer.className = 'opa-dropdown-drawer hidden';
  notifications.appendChild(dropdownDrawer);

  triggerButton.addEventListener(
      'click',
      ((Event e) {
        e.stopPropagation();
        dropdownDrawer.classList.toggle('hidden');
      }).toJS);

  void onDocClick(Event e) {
    if (e.target.isA<Node>() && !notifications.contains(e.target as Node)) {
      dropdownDrawer.classList.add('hidden');
    }
  }

  window.addEventListener('click', onDocClick.toJS);

  orchestratorChannel.onmessage = ((MessageEvent event) {
    final dynamic jsData = event.data;
    if (jsData == null) return;
    if (jsData is! JSObject) return;
    final dynamic darted = jsData.dartify();
    if (darted is! Map) return;
    final data = darted.cast<String, dynamic>();
    if (data['action']?.toString() == 'notification') {
      final message = data['message']?.toString() ?? 'New System Event';
      triggerButton.textContent = '🔔 $message';
      final item = document.createElement('div') as HTMLDivElement;
      item.className = 'opa-notification-item';
      item.textContent = message;
      if (dropdownDrawer.firstChild != null) {
        dropdownDrawer.insertBefore(item, dropdownDrawer.firstChild!);
      } else {
        dropdownDrawer.appendChild(item);
      }
      Future.delayed(const Duration(minutes: 10), () {
        if (dropdownDrawer.contains(item)) {
          item.remove();
        }
      });
    }
  }).toJS;

  controlBar.appendChild(notifications);

  onWidgetRemoved(controlBar, () {
    window.removeEventListener('click', onDocClick.toJS);
    orchestratorChannel.close();
  });

  return controlBar;
}
