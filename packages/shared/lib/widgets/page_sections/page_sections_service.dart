import 'package:trellis_shared/trellis_shared.dart';

/// Backs the dashboard "Page Sections" widget: edits the content
/// sections (e.g. body HTML blocks) of a site-definition page via the
/// site-admin sections API. Requires an admin/superAdmin account.
///
/// Widget config: { page: 'policies', editableTypes: ['body'] }
class PageSectionsService {
  final String page;
  final List<String> editableTypes;

  PageSectionsService({this.page = 'policies', this.editableTypes = const ['body']}) {
    refresh();
  }

  List<Map<String, dynamic>> sections = [];
  String error = '';
  bool loading = false;

  final List<void Function()> _listeners = [];

  void addListener(void Function() listener) => _listeners.add(listener);

  void _notify() {
    for (final l in List.of(_listeners)) {
      l();
    }
  }

  bool _editable(Map<String, dynamic> s) {
    final type = s['type']?.toString() ?? '';
    return editableTypes.isEmpty || editableTypes.contains(type);
  }

  Future<void> refresh() async {
    loading = true;
    error = '';
    _notify();
    try {
      final api = locator.get<ApiClient>();
      final data = await api.getJson('/admin/pages/$page/sections');
      sections = [
        for (final s in data['sections'] as List? ?? const [])
          if (s is Map && _editable(s.cast<String, dynamic>()))
            s.cast<String, dynamic>(),
      ];
    } catch (e) {
      error = 'Failed to load sections (admin access required)';
      TrellisLogger.error('PageSectionsService.refresh failed', e);
    } finally {
      loading = false;
      _notify();
    }
  }

  /// Update a section's content (merges into existing content map).
  Future<bool> updateSection(Map<String, dynamic> section,
      {String? html, Map<String, dynamic>? content}) async {
    try {
      final api = locator.get<ApiClient>();
      final merged = <String, dynamic>{
        ...(section['content'] is Map
            ? (section['content'] as Map).cast<String, dynamic>()
            : <String, dynamic>{}),
        ...?content,
        if (html != null) 'html': html,
      };
      await api.putJson('/admin/pages/$page/sections/${section['id']}',
          body: {'content': merged});
      return true;
    } catch (e) {
      TrellisLogger.error('section update failed', e);
      return false;
    }
  }

  /// Create a new body section appended to the page.
  Future<bool> createSection(String id, String html) async {
    try {
      await locator.get<ApiClient>().postJson(
          '/admin/pages/$page/sections',
          body: {
            'id': id,
            'type': 'body',
            'config': {'layout': 'narrow'},
            'content': {'html': html},
          });
      return true;
    } catch (e) {
      TrellisLogger.error('section create failed', e);
      return false;
    }
  }

  Future<bool> deleteSection(String id) async {
    try {
      await locator.get<ApiClient>().delete('/admin/pages/$page/sections/$id');
      return true;
    } catch (e) {
      TrellisLogger.error('section delete failed', e);
      return false;
    }
  }
}
