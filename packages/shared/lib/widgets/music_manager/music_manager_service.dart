import 'package:trellis_shared/trellis_shared.dart';

/// Backs the dashboard "Music" widget: song tracks, project milestones,
/// and song-project links via /admin/{song-tracks,milestones,song-projects}.
class MusicManagerService {
  List<Map<String, dynamic>> tracks = [];
  List<Map<String, dynamic>> milestones = [];
  List<Map<String, dynamic>> links = [];
  String error = '';

  final List<void Function()> _listeners = [];

  void addListener(void Function() listener) => _listeners.add(listener);

  void _notify() {
    for (final l in List.of(_listeners)) {
      l();
    }
  }

  static List<Map<String, dynamic>> _rows(Map<String, dynamic> data) {
    final raw = data['data'];
    if (raw is! List) return const [];
    return [
      for (final r in raw)
        if (r is Map) r.cast<String, dynamic>(),
    ];
  }

  Future<void> refresh() async {
    error = '';
    try {
      final api = locator.get<ApiClient>();
      final results = await Future.wait([
        api.getJson('/admin/song-tracks?per_page=200'),
        api.getJson('/admin/milestones?per_page=200'),
        api.getJson('/admin/song-projects'),
      ]);
      tracks = _rows(results[0]);
      milestones = _rows(results[1]);
      links = _rows(results[2]);
    } catch (e) {
      error = 'Failed to load music data';
      TrellisLogger.error('MusicManagerService.refresh failed', e);
    }
    _notify();
  }

  Future<bool> _post(String endpoint, Map<String, dynamic> fields) async {
    try {
      await locator.get<ApiClient>().postJson(endpoint, body: fields);
      return true;
    } catch (e) {
      TrellisLogger.error('music create failed: $endpoint', e);
      return false;
    }
  }

  Future<bool> _put(String endpoint, Map<String, dynamic> fields) async {
    try {
      await locator.get<ApiClient>().putJson(endpoint, body: fields);
      return true;
    } catch (e) {
      TrellisLogger.error('music update failed: $endpoint', e);
      return false;
    }
  }

  Future<bool> _delete(String endpoint) async {
    try {
      await locator.get<ApiClient>().delete(endpoint);
      return true;
    } catch (e) {
      TrellisLogger.error('music delete failed: $endpoint', e);
      return false;
    }
  }

  Future<bool> createTrack(Map<String, dynamic> f) =>
      _post('/admin/song-tracks', f);
  Future<bool> updateTrack(int id, Map<String, dynamic> f) =>
      _put('/admin/song-tracks/$id', f);
  Future<bool> deleteTrack(int id) => _delete('/admin/song-tracks/$id');

  Future<bool> createMilestone(Map<String, dynamic> f) =>
      _post('/admin/milestones', f);
  Future<bool> updateMilestone(int id, Map<String, dynamic> f) =>
      _put('/admin/milestones/$id', f);
  Future<bool> deleteMilestone(int id) => _delete('/admin/milestones/$id');

  Future<bool> linkProject(Map<String, dynamic> f) =>
      _post('/admin/song-projects', f);
  Future<bool> unlinkProject(String songSlug, String projectSlug) =>
      _delete('/admin/song-projects?song_slug=$songSlug&project_slug=$projectSlug');
}
