library tendrilmesh_shared.presentation.sections.div2dControlBar;

import 'dart:js_interop';
import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../widgets/widget_lifecycle.dart';
import '../dom.dart';
import '../layout_switcher.dart';

/// Render the 2D dashboard control bar.
///
/// Mirrors [renderDiv3DControlBarSection] but uses `div2d` CSS classes. It
/// listens on the same `tendrilmesh:canvas_orchestration` channel: category and
/// widget buttons broadcast `focus` / `focus-item` actions that the paired
/// `div2d` section consumes, and `notification` actions populate the drawer.
Element renderDiv2DControlBarSection(
    Section section, DesignTokens? designTokens) {
  final controlBar = document.createElement('div') as HTMLDivElement;
  controlBar.className = 'div2d-control-bar-section';
  controlBar.id = section.id;

  // Layout switcher: 3D / 2D / Cockpit
  controlBar.appendChild(buildDashboardLayoutSwitcher(null));

  final container = document.createElement('div') as HTMLDivElement;
  container.className = 'div2d-actions-container';
  container.id = 'actions-container';
  controlBar.appendChild(container);

  // --- Notification area ---
  final notifications =
      ControlBarNotifications.attach(controlBar, prefix: 'div2d');

  final orchestratorChannel = BroadcastChannel('tendrilmesh:canvas_orchestration');
  onWidgetRemoved(controlBar, () {
    notifications.dispose();
    orchestratorChannel.close();
  });

  orchestratorChannel.onmessage = ((MessageEvent event) {
    final data = messageDataMap(event.data);
    if (data == null) return;
    final action = data['action']?.toString();

    if (action == 'sync-categories') {
      renderOrchestrationActions(
        container,
        orchestratorChannel,
        classPrefix: 'div2d',
        categories: data['categories'] is List
            ? data['categories'] as List
            : const [],
        widgets:
            data['widgets'] is List ? data['widgets'] as List : const [],
        scoped: data['scoped'] == true,
      );
    }

    // --- Realtime stream notifications ---
    if (action == 'notification') {
      notifications.showMessage(
          data['message']?.toString() ?? 'New System Event');
    }
  }).toJS;

  return controlBar;
}
