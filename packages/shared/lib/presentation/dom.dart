library tendrilmesh_shared.presentation.dom;

import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart';

/// Decode a BroadcastChannel / MessageEvent payload into a string-keyed
/// map, or null when the payload isn't a JS object.
///
/// package:web types erase to JSObject under dart2wasm, so `is` checks
/// can't discriminate them — use [JSAnyUtilityExtension.isA] + dartify.
Map<String, dynamic>? messageDataMap(JSAny? data) {
  if (data == null || !data.isA<JSObject>()) return null;
  final dynamic darted = (data as JSObject).dartify();
  return darted is Map ? darted.cast<String, dynamic>() : null;
}

/// Value of a text-entry form control (input/textarea/select), else null.
String? formFieldValue(Node? el) {
  if (el == null) return null;
  if (el.isA<HTMLInputElement>()) {
    return (el as HTMLInputElement).value;
  }
  if (el.isA<HTMLTextAreaElement>()) {
    return (el as HTMLTextAreaElement).value;
  }
  if (el.isA<HTMLSelectElement>()) {
    return (el as HTMLSelectElement).value;
  }
  return null;
}

/// Assign [value] to a text-entry form control; no-op for other elements.
void setFormFieldValue(Node el, String value) {
  if (el.isA<HTMLInputElement>()) {
    (el as HTMLInputElement).value = value;
  } else if (el.isA<HTMLTextAreaElement>()) {
    (el as HTMLTextAreaElement).value = value;
  } else if (el.isA<HTMLSelectElement>()) {
    (el as HTMLSelectElement).value = value;
  }
}

/// True when [el] is an input, textarea, or select element.
bool isFormField(Node? el) =>
    el != null &&
    (el.isA<HTMLInputElement>() ||
        el.isA<HTMLTextAreaElement>() ||
        el.isA<HTMLSelectElement>());

/// Typed `querySelectorAll` iteration — yields each match as [Element].
///
/// Replaces the `for (i...) { final el = list.item(i) as Element?; if (el ==
/// null) continue; ... }` idiom. Callers still discriminate concrete types
/// with `el.isA<T>()` — `isA` requires a compile-time type, so no generic.
Iterable<Element> queryAllElements(JSAny context, String selector) sync* {
  // package:web has no common ParentNode type — Document, DocumentFragment
  // and Element each declare querySelectorAll independently.
  final NodeList list;
  if (context.isA<Element>()) {
    list = (context as Element).querySelectorAll(selector);
  } else if (context.isA<Document>()) {
    list = (context as Document).querySelectorAll(selector);
  } else if (context.isA<DocumentFragment>()) {
    list = (context as DocumentFragment).querySelectorAll(selector);
  } else {
    return;
  }
  for (var i = 0; i < list.length; i++) {
    final el = list.item(i);
    // querySelectorAll only ever returns elements.
    if (el != null) yield el as Element;
  }
}

/// Click-outside-to-close notification drawer shared by the dashboard
/// control bars (div2d / div3d / cockpit / opa).
class ControlBarNotifications {
  ControlBarNotifications._(
    this.root,
    this.triggerButton,
    this.buttonText,
    this.drawer,
    this._itemClass,
    this._flash,
    this._iconTrigger,
    this._onDocClick,
  );

  /// Builds the notification area and appends it to [controlBar].
  ///
  /// [prefix] namespaces the drawer/item classes
  /// (`${prefix}-notification`, `${prefix}-dropdown-drawer`,
  /// `${prefix}-notification-item`). [triggerClass] defaults to the shared
  /// `notification-trigger` style; OPA passes `opa-notification-trigger`.
  /// [iconTrigger] renders a '🔔' trigger with no text span (OPA style);
  /// otherwise a text [buttonText] span is used. [flash] replays the
  /// `flash` animation on the trigger per notification (div3d style).
  factory ControlBarNotifications.attach(
    HTMLDivElement controlBar, {
    required String prefix,
    String triggerClass = 'notification-trigger',
    bool iconTrigger = false,
    bool flash = false,
  }) {
    final root = document.createElement('div') as HTMLDivElement;
    root.className = '$prefix-notification';

    final triggerButton = document.createElement('button') as HTMLButtonElement;
    triggerButton.className = triggerClass;
    HTMLSpanElement? buttonText;
    if (iconTrigger) {
      triggerButton.type = 'button';
      triggerButton.textContent = '🔔';
      triggerButton.setAttribute('aria-label', 'Notifications');
    } else {
      buttonText = document.createElement('span') as HTMLSpanElement;
      buttonText.textContent = ' ';
      triggerButton.appendChild(buttonText);
    }
    root.appendChild(triggerButton);

    final drawer = document.createElement('div') as HTMLDivElement;
    drawer.className = '$prefix-dropdown-drawer hidden';
    root.appendChild(drawer);

    void onDocClick(Event e) {
      final t = e.target;
      if (t.isA<Node>() && !root.contains(t as Node)) {
        drawer.classList.add('hidden');
      }
    }

    triggerButton.addEventListener(
        'click',
        ((Event e) {
          e.stopPropagation();
          drawer.classList.toggle('hidden');
        }).toJS);

    window.addEventListener('click', onDocClick.toJS);

    controlBar.appendChild(root);

    return ControlBarNotifications._(
      root,
      triggerButton,
      buttonText,
      drawer,
      '$prefix-notification-item',
      flash,
      iconTrigger,
      onDocClick,
    );
  }

  /// The `.x-notification` wrapper element.
  final HTMLDivElement root;

  /// The toggle button — callers may restyle its text per message.
  final HTMLButtonElement triggerButton;

  /// The trigger's text span (null for icon triggers).
  final HTMLSpanElement? buttonText;

  /// The hidden scrollable drawer.
  final HTMLDivElement drawer;

  final String _itemClass;
  final bool _flash;
  final bool _iconTrigger;
  final void Function(Event) _onDocClick;

  /// Show [message] on the trigger and prepend a drawer item that
  /// auto-expires after [ttl].
  void showMessage(String message,
      {Duration ttl = const Duration(minutes: 10)}) {
    if (_iconTrigger) {
      triggerButton.textContent = '🔔 $message';
    } else {
      buttonText?.textContent = message;
    }
    if (_flash) {
      triggerButton.classList.add('flash');
      triggerButton.addEventListener(
          'animationend',
          ((Event e) {
            triggerButton.classList.remove('flash');
          }).toJS,
          Map<String, Object?>.from({'once': true}).jsify()!);
    }
    final item = document.createElement('div') as HTMLDivElement;
    item.className = _itemClass;
    item.textContent = message;
    if (drawer.firstChild != null) {
      drawer.insertBefore(item, drawer.firstChild!);
    } else {
      drawer.appendChild(item);
    }
    Timer(ttl, () {
      if (drawer.contains(item)) {
        item.remove();
      }
    });
  }

  /// Remove the window click listener. The caller still owns closing
  /// any BroadcastChannel in its onWidgetRemoved hook.
  void dispose() {
    window.removeEventListener('click', _onDocClick.toJS);
  }
}

/// Render the category/widget focus buttons for a `sync-categories`
/// orchestration message into [container].
///
/// [classPrefix] produces the `${prefix}-btn` / `${prefix}-divider` CSS
/// classes (`div2d`, `div3d`, `cockpit`). [showAllButton] adds the
/// "All widgets" broadcast button (div2d/cockpit only).
void renderOrchestrationActions(
  HTMLDivElement container,
  BroadcastChannel channel, {
  required String classPrefix,
  required List<dynamic> categories,
  required List<dynamic> widgets,
  bool scoped = false,
  bool showAllButton = true,
}) {
  // Scoped pages (e.g. /dashboard/administration) only mount a subset of
  // widgets — offer a way back to the full dashboard.
  if (scoped) {
    final backBtn = document.createElement('button') as HTMLButtonElement;
    backBtn.className = '$classPrefix-btn group-btn';
    backBtn.textContent = '← All widgets';
    backBtn.title = 'Back to the full dashboard';
    backBtn.addEventListener(
        'click',
        ((Event e) {
          window.location.href = '/dashboard';
        }).toJS);
    container.appendChild(backBtn);
  }

  final catLabel = document.createElement('span');
  catLabel.textContent = 'Categories: ';
  container.appendChild(catLabel);

  if (showAllButton) {
    final allButton = document.createElement('button') as HTMLButtonElement;
    allButton.className = '$classPrefix-btn group-btn';
    final allLabel = document.createElement('span');
    allLabel.textContent = 'All';
    allButton.appendChild(allLabel);
    allButton.addEventListener(
        'click',
        ((Event e) {
          channel.postMessage(
              Map<Object, Object?>.from({'action': 'focus', 'category': 'all'})
                  .jsify());
        }).toJS);
    container.appendChild(allButton);
  }

  for (final c in categories) {
    if (c is! Map) continue;
    final catData = c.cast<String, dynamic>();

    final button = document.createElement('button') as HTMLButtonElement;
    button.className = '$classPrefix-btn group-btn';

    final displayTitle =
        catData['title']?.toString() ?? catData['id'].toString().toUpperCase();

    if (catData['icon'] != null && catData['icon'].toString().isNotEmpty) {
      final iconElement = document.createElement('i') as HTMLElement;
      iconElement.className = 'category-btn-icon ${catData['icon']}';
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
          channel.postMessage(Map<Object, Object?>.from(
                  {'action': 'focus', 'category': catData['id'].toString()})
              .jsify());
        }).toJS);

    container.appendChild(button);
  }

  final divider = document.createElement('span') as HTMLElement;
  divider.className = '$classPrefix-divider';
  divider.textContent = '| ';
  container.appendChild(divider);

  final widgetsLabel = document.createElement('span');
  widgetsLabel.textContent = 'Widgets: ';
  container.appendChild(widgetsLabel);

  for (final w in widgets) {
    if (w is! Map) continue;
    final widgetData = w.cast<String, dynamic>();

    final button = document.createElement('button') as HTMLButtonElement;
    button.className = '$classPrefix-btn widget-btn';

    final titleText = widgetData['title']?.toString() ??
        widgetData['id'].toString().toUpperCase();

    if (widgetData['icon'] != null &&
        widgetData['icon'].toString().isNotEmpty) {
      final iconElement = document.createElement('i') as HTMLElement;
      iconElement.className = 'widget-btn-icon ${widgetData['icon']}';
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
          channel.postMessage(Map<Object, Object?>.from(
                  {'action': 'focus-item', 'id': widgetData['id'].toString()})
              .jsify());
        }).toJS);
    container.appendChild(button);
  }
}
