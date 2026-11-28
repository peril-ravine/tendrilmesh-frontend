library trellis_shared.presentation.sections.div3dControlBar;

import 'dart:js_interop';
import 'package:web/web.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/logger.dart';
import '../../widgets/widget_lifecycle.dart';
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

  // --- Initialize Notification Area Layout ---
  final notifications = document.createElement('div') as HTMLDivElement;
  notifications.className = 'div3d-notification';

  // The main triggering toggle button
  final triggerButton = document.createElement('button') as HTMLButtonElement;
  triggerButton.className = 'notification-trigger';

  final buttonText = document.createElement('span');
  buttonText.textContent = ' ';
  triggerButton.appendChild(buttonText);
  notifications.appendChild(triggerButton);

  // The hidden scrollable dropdown list drawer
  final dropdownDrawer = document.createElement('div') as HTMLDivElement;
  dropdownDrawer.className = 'div3d-dropdown-drawer hidden';
  notifications.appendChild(dropdownDrawer);

  // Interactivity: Toggle visibility on click
  triggerButton.addEventListener(
      'click',
      ((Event e) {
        e.stopPropagation();
        dropdownDrawer.classList.toggle('hidden');
      }).toJS);

  // Close the drawer if a user clicks outside the component bounds
  void onDocClick(Event e) {
    if (e.target.isA<Node>() && !notifications.contains(e.target as Node)) {
      dropdownDrawer.classList.add('hidden');
    }
  }

  window.addEventListener('click', onDocClick.toJS);

  controlBar.appendChild(notifications);
  // -------------------------------------------

  final orchestratorChannel = BroadcastChannel('trellis:canvas_orchestration');
  onWidgetRemoved(controlBar, () {
    window.removeEventListener('click', onDocClick.toJS);
    orchestratorChannel.close();
  });

  orchestratorChannel.onmessage = ((MessageEvent event) {
    final dynamic jsData = event.data;
    if (jsData == null) return;

    final dynamic dartedData = (jsData as JSObject).dartify();
    if (dartedData is Map) {
      final data = dartedData.cast<String, dynamic>();
      final String? action = data['action']?.toString();

      if (action == 'sync-categories') {
        final List categories =
            data['categories'] is List ? data['categories'] as List : [];
        final List widgets =
            data['widgets'] is List ? data['widgets'] as List : [];

        // The actions container is the local `container` element created
        // above — no DOM lookup needed (section ids differ per layout pair).
        {

          // Scoped pages (e.g. /dashboard/administration) only mount a
          // subset of widgets — offer a way back to the full dashboard.
          if (data['scoped'] == true) {
            final backBtn =
                document.createElement('button') as HTMLButtonElement;
            backBtn.className = 'div3d-btn group-btn';
            backBtn.textContent = '← All widgets';
            backBtn.title = 'Back to the full dashboard';
            backBtn.addEventListener(
                'click',
                ((Event e) {
                  window.location.href = '/dashboard';
                }).toJS);
            container.appendChild(backBtn);
          }

          // Add label for categories
          final catLabel = document.createElement('span');
          catLabel.textContent = "Categories: ";
          container.appendChild(catLabel);

          // 1. Render Group Category Buttons using Compact Icon Architecture
          for (var c in categories) {
            if (c is! Map) continue;
            final catData = c.cast<String, dynamic>();

            final button =
                document.createElement('button') as HTMLButtonElement;
            button.className = 'div3d-btn group-btn';

            final String displayTitle = catData['title']?.toString() ??
                catData['id'].toString().toUpperCase();

            if (catData.containsKey('icon') &&
                catData['icon'].toString().isNotEmpty) {
              TrellisLogger.debug(
                  'Adding compact category button for: ${catData['id']}');

              final iconElement = document.createElement('i') as HTMLElement;
              iconElement.className = 'category-btn-icon ${catData['icon']}';

              button.title = displayTitle; // Tooltip fallback definition
              button.appendChild(iconElement);
            } else {
              // Text rendering fallback configuration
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

            container.appendChild(button);
          }

          // Add visual structural divider pipe item
          final divider = document.createElement('span') as HTMLElement;
          divider.className = 'div3d-divider';
          divider.textContent = '| ';
          container.appendChild(divider);
          // Add label for widgets
          final widgetsLabel = document.createElement('span');
          widgetsLabel.textContent = "Widgets: ";
          container.appendChild(widgetsLabel);

          // Focused Item Buttons
          for (var w in widgets) {
            if (w is! Map) continue;
            final widgetData = w.cast<String, dynamic>();

            final button =
                document.createElement('button') as HTMLButtonElement;
            button.className = 'div3d-btn widget-btn';

            final String titleText = widgetData['title']?.toString() ??
                widgetData['id'].toString().toUpperCase();

            if (widgetData.containsKey('icon') &&
                widgetData['icon'].toString().isNotEmpty) {
              TrellisLogger.debug(
                  'Adding compact icon button for widget ${widgetData['id']}: ${widgetData['icon']}');

              final iconElement = document.createElement('i') as HTMLElement;
              iconElement.className = 'widget-btn-icon ${widgetData['icon']}';

              button.title = titleText;
              button.appendChild(iconElement);
            } else {
              TrellisLogger.debug(
                  'No icon payload string passed for widget ${widgetData['id']}, using text label');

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
            container.appendChild(button);
          }
        }
      }

      // --- Process Realtime Stream Notifications ---
      if (action == 'notification') {
        final String message =
            data['message']?.toString() ?? 'New System Event';

        // Update the trigger button's visible copy text instantly
        buttonText.textContent = '$message';

        // 1. Add the flash class to trigger the animation
        triggerButton.classList.add('flash');

        // 2. Listen for the animation to finish, then cleanly remove it
        triggerButton.addEventListener(
            'animationend',
            ((Event e) {
              triggerButton.classList.remove('flash');
            }).toJS,
            Map<String, Object?>.from({'once': true}).jsify()!);

        // Create the individual history item node
        final item = document.createElement('div') as HTMLDivElement;
        item.className = 'div3d-notification-item';
        item.textContent = message;

        // Prepend it to the top of the history list drawer
        if (dropdownDrawer.firstChild != null) {
          dropdownDrawer.insertBefore(item, dropdownDrawer.firstChild!);
        } else {
          dropdownDrawer.appendChild(item);
        }

        // Automatically remove this specific item node after 10 seconds
        Future.delayed(const Duration(minutes: 10), () {
          // Always good practice to check if it's still attached before deleting
          if (dropdownDrawer.contains(item)) {
            item.remove();
          }
        });
      }
    }
  }).toJS;

  return controlBar;
}
