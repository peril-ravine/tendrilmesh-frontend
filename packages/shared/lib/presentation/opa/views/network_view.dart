library tendrilmesh_shared.presentation.opa.network_view;

import '../../opa/opa_view.dart';

/// OPA "Network" view — mesh/node status at a glance. Primary target is
/// TendrilMesh-Control (node registry + village gap-report collation); on
/// node kernels the village endpoints still render what exists.
class OpaNetworkView extends OpaView {
  List<dynamic>? _nodes;
  List<dynamic>? _gaps;
  String? _error;

  @override
  Future<void> load() async {
    try {
      final data = await api.getJson('/admin/nodes?per_page=50');
      _nodes = (data['nodes'] ?? data['data'] ?? const []) as List? ??
          const [];
    } catch (_) {
      _nodes = null; // endpoint absent on this server — degrade quietly
    }
    try {
      final data = await api.getJson('/village/gaps');
      _gaps = (data['gaps'] ?? const []) as List? ?? const [];
    } catch (_) {
      _gaps = null;
    }
    if (_nodes == null && _gaps == null) {
      _error = 'No network endpoints available on this server.';
    }
  }

  @override
  String render() {
    if (_error != null && _nodes == null && _gaps == null) {
      return '<div class="opa-empty">$_error</div>';
    }
    final buf = StringBuffer()..write('<div class="opa-panel">')
      ..write('<h2 class="opa-title">Network</h2>');

    if (_nodes != null) {
      buf.write('<h3 class="opa-section-title">Nodes (${_nodes!.length})</h3>'
          '<ul class="opa-list">');
      for (final n in _nodes!.take(20)) {
        if (n is! Map) continue;
        final name = n['name'] ?? n['display_name'] ?? n['id'] ?? '?';
        final addr = n['address'] ?? '';
        buf.write('<li><strong>$name</strong> <code>$addr</code></li>');
      }
      buf.write('</ul>');
    }

    if (_gaps != null) {
      buf.write('<h3 class="opa-section-title">Village gap reports '
          '(${_gaps!.length})</h3>');
      if (_gaps!.isEmpty) {
        buf.write('<p class="opa-subtitle">No reports — the mesh is clean.</p>');
      } else {
        buf.write('<ul class="opa-list">');
        for (final g in _gaps!.take(20)) {
          if (g is! Map) continue;
          final msg = g['msg'] ?? g['message'] ?? '';
          final village = g['village'] ?? '';
          buf.write('<li>[$village] $msg</li>');
        }
        buf.write('</ul>');
      }
    }

    buf.write('</div>');
    return buf.toString();
  }

  @override
  void mount() {}
}
