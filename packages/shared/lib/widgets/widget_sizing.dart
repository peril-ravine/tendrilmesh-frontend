/// Shared widget dimension parsing.
///
/// Bare numbers get px; '%', 'px', and 'em' values pass through raw so
/// hosts (OPA tabs, office widget modules) can size widgets to fill
/// their container.
String widgetDim(dynamic v, String fallback) {
  final s = v?.toString();
  if (s == null || s.isEmpty) return fallback;
  return s.endsWith('%') || s.endsWith('px') || s.endsWith('em')
      ? s
      : '${s}px';
}
