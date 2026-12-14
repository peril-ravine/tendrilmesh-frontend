library tendrilmesh_shared.presentation.date_format;

/// Shared display-date formatting for API timestamps.
///
/// Node APIs return UTC stamps like `2026-11-20 21:10:15` or ISO-8601
/// with offsets; content collections may also carry already-human
/// strings ("Nov 2026"). [formatApiDate] renders "Nov 20, 2026" and
/// [formatApiDateTime] "Nov 20, 2026, 9:10 PM" — both local time.
/// Unparseable input is returned trimmed so callers never show raw
/// ISO fragments.

const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// Parse an API timestamp as UTC (naive stamps are assumed UTC, matching
/// the node's storage format). Returns null on unparseable input.
DateTime? parseApiTimestamp(String raw) {
  var v = raw.trim().replaceFirst(' ', 'T');
  if (v.isEmpty) return null;
  final hasZone = v.endsWith('Z') || RegExp(r'[+-]\d{2}:?\d{2}$').hasMatch(v);
  if (!hasZone) v += 'Z';
  return DateTime.tryParse(v)?.toUtc();
}

/// "Nov 20, 2026" — date only.
String formatApiDate(String? raw, {String fallback = ''}) {
  if (raw == null) return fallback;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return fallback;
  // Already-human strings ("Nov 2026", "Nov 9, 2026") pass through.
  if (!RegExp(r'^\d{4}[-/]\d{1,2}').hasMatch(trimmed)) return trimmed;
  final d = parseApiTimestamp(trimmed);
  if (d == null) return trimmed;
  final local = d.toLocal();
  return '${_months[local.month - 1]} ${local.day}, ${local.year}';
}

/// "Nov 20, 2026, 9:10 PM" — date + local time.
String formatApiDateTime(String? raw, {String fallback = ''}) {
  if (raw == null) return fallback;
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return fallback;
  final d = parseApiTimestamp(trimmed);
  if (d == null) return trimmed;
  final local = d.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour < 12 ? 'AM' : 'PM';
  return '${_months[local.month - 1]} ${local.day}, ${local.year}, '
      '$hour:$minute $period';
}
