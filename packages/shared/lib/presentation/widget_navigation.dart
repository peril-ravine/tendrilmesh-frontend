library trellis_shared.presentation.widget_navigation;

import 'package:web/web.dart';

/// Resolve a widget's navigation target from its canvas item payload.
///
/// Targets can be declared at the app entry's top level (`target`), inside
/// `content.target`, or inside `config.target` — the first non-empty string
/// wins. A target is a site route (e.g. `/blog/post-slug` or a nested
/// cockpit page like `/dashboard/content`).
String? widgetTargetOf(Map<dynamic, dynamic> itemRaw) {
  for (final candidate in [
    itemRaw['target'],
    itemRaw['content'] is Map ? (itemRaw['content'] as Map)['target'] : null,
    itemRaw['config'] is Map ? (itemRaw['config'] as Map)['target'] : null,
  ]) {
    final value = candidate?.toString();
    if (value != null && value.isNotEmpty) {
      return value;
    }
  }
  return null;
}

/// Navigate the browser to [target].
void navigateToWidgetTarget(String target) {
  window.location.href = target;
}
