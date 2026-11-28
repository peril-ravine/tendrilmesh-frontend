library trellis_shared.presentation.sections.cockpitControlBar;

import 'dart:js_interop';
import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../widgets/widget_lifecycle.dart';
import '../layout_switcher.dart';

/// Render the cockpit dashboard control bar.
///
/// Mirrors [renderDiv2DControlBarSection] but uses `cockpit` CSS classes and
/// mounts the layout switcher so the user can move between 3D / 2D / Cockpit.
/// It listens on the `trellis:canvas_orchestration` channel: category and
/// widget buttons broadcast `focus` / `focus-item` actions that the paired
/// `cockpit` section consumes, and `notification` actions populate the drawer.
Element renderCockpitControlBarSection(
    Section section, DesignTokens? designTokens) {
  final controlBar = document.createElement('div') as HTMLDivElement;
  controlBar.className = 'cockpit-control-bar-section';
  controlBar.id = section.id;

  // Layout switcher: 3D / 2D / Cockpit
  controlBar.appendChild(buildDashboardLayoutSwitcher(null));

  final container = document.createElement('div') as HTMLDivElement;
  container.className = 'cockpit-actions-container';
  container.id = 'actions-container';
  controlBar.appendChild(container);

  // --- Notification area ---
  final notifications = document.createElement('div') as HTMLDivElement;
  notifications.className = 'cockpit-notification';

  final triggerButton = document.createElement('button') as HTMLButtonElement;
  triggerButton.className = 'notification-trigger';

  final buttonText = document.createElement('span');
  buttonText.textContent = ' ';
  triggerButton.appendChild(buttonText);
  notifications.appendChild(triggerButton);

  final dropdownDrawer = document.createElement('div') as HTMLDivElement;
  dropdownDrawer.className = 'cockpit-dropdown-drawer hidden';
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

  controlBar.appendChild(notifications);
  // --------------------------------

  final orchestratorChannel = BroadcastChannel('trellis:canvas_orchestration');
  onWidgetRemoved(controlBar, () {
    window.removeEventListener('click', onDocClick.toJS);
    orchestratorChannel.close();
  });

  orchestratorChannel.onmessage = ((MessageEvent event) {
    final dynamic jsData = event.data;
    if (jsData == null) return;

    if (jsData is JSObject) {
      final dynamic dartedData = jsData.dartify();
      if (dartedData is! Map) return;
      final data = dartedData.cast<String, dynamic>();
      final String? action = data['action']?.toString();

      if (action == 'sync-categories') {
        final List categories =
            data['categories'] is List ? data['categories'] as List : [];
        final List widgets =
            data['widgets'] is List ? data['widgets'] as List : [];

        // Use the local actions container (section ids differ per layout pair)
        final actionsContainer = container;

        // Scoped pages (e.g. /dashboard/administration) only mount a
        // subset of widgets — offer a way back to the full dashboard.
        if (data['scoped'] == true) {
          final backBtn =
              document.createElement('button') as HTMLButtonElement;
          backBtn.className = 'cockpit-btn group-btn';
          backBtn.textContent = '← All widgets';
          backBtn.title = 'Back to the full dashboard';
          backBtn.addEventListener(
              'click',
              ((Event e) {
                window.location.href = '/dashboard';
              }).toJS);
          actionsContainer.appendChild(backBtn);
        }

        // Categories
        final catLabel = document.createElement('span');
        catLabel.textContent = "Categories: ";
        actionsContainer.appendChild(catLabel);

        final allButton = document.createElement('button') as HTMLButtonElement;
        allButton.className = 'cockpit-btn group-btn';
        final allLabel = document.createElement('span');
        allLabel.textContent = 'All';
        allButton.appendChild(allLabel);
        allButton.addEventListener(
            'click',
            ((Event e) {
              orchestratorChannel.postMessage(Map<Object, Object?>.from({
                'action': 'focus',
                'category': 'all'
              }).jsify());
            }).toJS);
        actionsContainer.appendChild(allButton);

        for (var c in categories) {
          if (c is! Map) continue;
          final catData = c.cast<String, dynamic>();

          final button =
              document.createElement('button') as HTMLButtonElement;
          button.className = 'cockpit-btn group-btn';

          final String displayTitle = catData['title']?.toString() ??
              catData['id'].toString().toUpperCase();

          if (catData['icon'] != null &&
              catData['icon'].toString().isNotEmpty) {
            final iconElement = document.createElement('i') as HTMLElement;
            iconElement.className =
                'category-btn-icon ${catData['icon']}';
            button.title = displayTitle;
            button.appendChild(iconElement);
          } else {
            final labelSpan = document.createElement('span');
            labelSpan.textContent = displayTitle;
            button.appendChild(labelSpan);
          }

          button.addEventListener(
              'click',
              ((Event e) {
                orchestratorChannel.postMessage(Map<Object, Object?>.from({
                  'action': 'focus',
                  'category': catData['id'].toString()
                }).jsify());
              }).toJS);

          actionsContainer.appendChild(button);
        }

        final divider = document.createElement('span') as HTMLElement;
        divider.className = 'cockpit-divider';
        divider.textContent = '| ';
        actionsContainer.appendChild(divider);

        // Widgets
        final widgetsLabel = document.createElement('span');
        widgetsLabel.textContent = "Widgets: ";
        actionsContainer.appendChild(widgetsLabel);

        for (var w in widgets) {
          if (w is! Map) continue;
          final widgetData = w.cast<String, dynamic>();

          final button =
              document.createElement('button') as HTMLButtonElement;
          button.className = 'cockpit-btn widget-btn';

          final String titleText = widgetData['title']?.toString() ??
              widgetData['id'].toString().toUpperCase();

          if (widgetData['icon'] != null &&
              widgetData['icon'].toString().isNotEmpty) {
            final iconElement = document.createElement('i') as HTMLElement;
            iconElement.className =
                'widget-btn-icon ${widgetData['icon']}';
            button.title = titleText;
            button.appendChild(iconElement);
          } else {
            final labelSpan = document.createElement('span');
            labelSpan.textContent = titleText;
            button.appendChild(labelSpan);
          }

          button.addEventListener(
              'click',
              ((Event e) {
                orchestratorChannel.postMessage(Map<Object, Object?>.from({
                  'action': 'focus-item',
                  'id': widgetData['id'].toString()
                }).jsify());
              }).toJS);
          actionsContainer.appendChild(button);
        }
      }

      // --- Realtime stream notifications ---
      if (action == 'notification') {
        final String message =
            data['message']?.toString() ?? 'New System Event';

        buttonText.textContent = '$message';

        final item = document.createElement('div') as HTMLDivElement;
        item.className = 'cockpit-notification-item';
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
    }
  }).toJS;

  return controlBar;
}
