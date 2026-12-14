/// Display helpers shared by community surfaces (bulletin board,
/// organizations) and the tendrilmesh_village social widgets — kept in
/// tendrilmesh_shared so non-village surfaces don't depend on the village
/// package (Workstream X.3).

/// Display name for a user map (`{id, name, avatar_path, bio}`).
String socialUserName(Map<String, dynamic> user) =>
    (user['name'] as String?)?.trim().isNotEmpty == true
        ? user['name'] as String
        : 'Villager';

/// Server timestamps are 'YYYY-MM-DD HH:MM:SS' UTC → epoch seconds.
int socialParseTs(String raw) {
  final dt = DateTime.tryParse(raw.replaceFirst(' ', 'T') + 'Z');
  return (dt?.millisecondsSinceEpoch ?? 0) ~/ 1000;
}

/// "2h" / "3d" / date — compact relative timestamp.
String socialWhen(int ts, [int? nowSec]) {
  final now = nowSec ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final d = now - ts;
  if (d < 60) return 'now';
  if (d < 3600) return '${d ~/ 60}m';
  if (d < 86400) return '${d ~/ 3600}h';
  if (d < 86400 * 14) return '${d ~/ 86400}d';
  final dt = DateTime.fromMillisecondsSinceEpoch(ts * 1000);
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${months[dt.month - 1]} ${dt.day}';
}
