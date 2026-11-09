library trellis_shared.presentation.opa.village_view;

import 'dart:async';

import '../../opa/opa_view.dart';

/// OPA "Village" view — the node's home village at a glance: name, theme,
/// membership roles, atlas neighbours, and a link into the first-person
/// scene. Backed by `/api/village/*` on the node kernel.
class OpaVillageView extends OpaView {
  Map<String, dynamic>? _info;
  Map<String, dynamic>? _atlas;
  String? _error;

  @override
  Future<void> load() async {
    try {
      _info = (await api.getJson('/village/info'))
          .cast<String, dynamic>();
    } catch (e) {
      _error = 'Village API unavailable: $e';
      return;
    }
    try {
      _atlas = (await api.getJson('/village/atlas')).cast<String, dynamic>();
    } catch (_) {}
  }

  @override
  String render() {
    final info = _info;
    if (info == null) {
      return '<div class="opa-empty">${_error ?? 'Loading…'}</div>';
    }
    final village = (info['village'] as Map?)?.cast<String, dynamic>() ?? {};
    final name = village['name']?.toString() ?? 'The Village';
    final slug = village['slug']?.toString() ?? '';
    final roles = (info['roles'] as Map?)?.cast<String, dynamic>() ?? {};
    final members = info['member_count'] ?? 0;

    final buf = StringBuffer()
      ..write('<div class="opa-panel">')
      ..write('<h2 class="opa-title">$name</h2>')
      ..write('<p class="opa-subtitle">'
          '${info['theme'] ?? 'meadow'} theme · $members villagers · '
          '<code>$slug</code></p>')
      ..write('<div class="opa-stats">');
    for (final e in roles.entries) {
      buf.write('<span class="opa-chip">${e.key}: ${e.value}</span>');
    }
    buf.write('</div>');

    // Atlas neighbours.
    final villages = (_atlas?['villages'] as List? ?? const [])
        .whereType<Map>()
        .map((v) => v.cast<String, dynamic>())
        .toList();
    if (villages.length > 1) {
      buf.write('<h3 class="opa-section-title">Village atlas</h3><ul class="opa-list">');
      for (final v in villages) {
        final geo = (v['geo'] as Map?)?.cast<String, dynamic>() ?? {};
        final self = v['self'] == true ? ' (you are here)' : '';
        buf.write('<li><strong>${v['name']}</strong> — '
            'grid (${geo['x'] ?? 0}, ${geo['y'] ?? 0})$self</li>');
      }
      buf.write('</ul>');
    }

    buf.write('<p><a class="opa-btn" href="/village">Enter the village →</a> '
        '<a class="opa-btn opa-btn-ghost" href="/dashboard/village">Dashboard village →</a></p>');
    buf.write('</div>');
    return buf.toString();
  }

  @override
  void mount() {
    // Links are plain anchors — nothing to wire.
  }
}
