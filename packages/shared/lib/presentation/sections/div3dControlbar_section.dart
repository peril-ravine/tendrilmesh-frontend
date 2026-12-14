library tendrilmesh_shared.presentation.sections.div3dControlBar;

import 'dart:js_interop';
import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../widgets/widget_lifecycle.dart';
import '../dom.dart';
import '../layout_switcher.dart';

Element renderDiv3DControlBarSection(
    Section section, DesignTokens? designTokens) {
  final controlBar = document.createElement('div') as HTMLDivElement;
  controlBar.className = 'div3d-control-bar-section';
  controlBar.id = section.id;

  // Layout switcher: 3D / 2D / Cockpit
  controlBar.appendChild(buildDashboardLayoutSwitcher(null));

  final container = document.createElement('div') as HTMLDivElement;
  container.className = 'div3d-actions-container';
  container.id = 'actions-container';
  controlBar.appendChild(container);

  // --- Notification area (flash animation on notify) ---
  final notifications =
      ControlBarNotifications.attach(controlBar, prefix: 'div3d', flash: true);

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
      // No "All" button in the 3D bar — it only offers real categories.
      renderOrchestrationActions(
        container,
        orchestratorChannel,
        classPrefix: 'div3d',
        categories: data['categories'] is List
            ? data['categories'] as List
            : const [],
        widgets:
            data['widgets'] is List ? data['widgets'] as List : const [],
        scoped: data['scoped'] == true,
        showAllButton: false,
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
