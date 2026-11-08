library trellis_shared.presentation.opa.views;

import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../infrastructure/logger.dart';
import '../../opa/opa_view.dart';
import '../../opa/ui_kit.dart';

/// Site tab — everything site-related on one long page (no subtabs):
/// site config summary, diagnostics health checks, analytics summary,
/// and recent request logs.
class OpaSiteView extends OpaView {
  Map<String, dynamic>? _siteConfig;
  Map<String, dynamic>? _diagnostics;
  Map<String, dynamic>? _analytics;
  List<dynamic> _logs = [];
  final Map<String, String?> _errors = {};

  /// Cards whose backing endpoint returned 404 — the server doesn't
  /// implement them, so they're hidden entirely (same idea as the OPA
  /// tab capability probes, one level down).
  final Set<String> _unavailable = {};

  @override
  Future<void> load() async {
    _unavailable.clear();
    await Future.wait([
      _fetch('/admin/site-config', 'siteConfig', (d) => _siteConfig = d),
      _fetch('/admin/diagnostics', 'diagnostics', (d) => _diagnostics = d),
      _fetch('/admin/analytics/summary?days=30', 'analytics', (d) => _analytics = d),
      _fetch('/dashboard/logs?limit=25', 'logs', (d) {
        final raw = d['logs'] ?? d['items'] ?? d['data'];
        _logs = raw is List ? raw : [];
      }),
    ]);
  }

  Future<void> _fetch(String path, String key,
      void Function(Map<String, dynamic>) apply) async {
    try {
      final data = await api.getJson(path);
      apply(data);
      _errors.remove(key);
    } catch (e) {
      final msg = '$e';
      final m = RegExp(r'HTTP (\d{3}):\s*(.*)$', dotAll: true)
          .firstMatch(msg);
      final status = m != null ? int.tryParse(m.group(1)!) : null;
      var body = m != null ? m.group(2)! : msg;

      if (status == 404) {
        _unavailable.add(key);
        _errors.remove(key);
      } else {
        // Surface the API's "message" field rather than the full
        // exception/stack payload.
        String detail = body;
        try {
          final decoded = jsonDecode(body);
          if (decoded is Map && decoded['message'] is String) {
            detail = decoded['message'] as String;
          }
        } catch (_) {}
        if (detail.length > 200) {
          detail = '${detail.substring(0, 200)}…';
        }
        _errors[key] =
            status != null ? 'HTTP $status — $detail' : detail;
      }
      TrellisLogger.warn('Site view fetch $path failed: $e');
    }
  }

  @override
  String render() {
    final buf = StringBuffer();
    buf.write(OpaWidgets.pageHeader('🌐 Site',
        subtitle: 'Configuration, diagnostics, analytics and logs',
        actions: OpaWidgets.button('↻ Refresh', action: 'refresh')));

    // ── Diagnostics ──
    if (!_unavailable.contains('diagnostics')) {
      buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Diagnostics</h3>
      ${_errors['diagnostics'] != null ? '<p class="opa-error">${OpaDom.esc(_errors['diagnostics']!)}</p>' : ''}
      ${_diagnostics == null ? OpaWidgets.emptyState('Running checks…') : _diagnosticsHtml()}
    '''));
    }

    // ── Analytics ──
    if (!_unavailable.contains('analytics')) {
      buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Analytics (30 days)</h3>
      ${_errors['analytics'] != null ? '<p class="opa-error">${OpaDom.esc(_errors['analytics']!)}</p>' : ''}
      ${_analytics == null ? OpaWidgets.emptyState('No data.') : _analyticsHtml()}
    '''));
    }

    // ── Site config ──
    if (!_unavailable.contains('siteConfig')) {
      buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Site Configuration</h3>
      ${_errors['siteConfig'] != null ? '<p class="opa-error">${OpaDom.esc(_errors['siteConfig']!)}</p>' : ''}
      ${_siteConfig == null ? OpaWidgets.emptyState('Unavailable.') : _siteConfigHtml()}
    '''));
    }

    // ── Logs ──
    if (!_unavailable.contains('logs')) {
      buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Recent Requests</h3>
      ${_errors['logs'] != null ? '<p class="opa-error">${OpaDom.esc(_errors['logs']!)}</p>' : ''}
      ${_logs.isEmpty ? OpaWidgets.emptyState('No logged requests.') : _logsHtml()}
    '''));
    }

    return buf.toString();
  }

  String _diagnosticsHtml() {
    final d = _diagnostics!;
    final checks = (d['checks'] as List?) ?? const [];
    final buf = StringBuffer('<div class="opa-diagnostics">');
    for (final raw in checks) {
      if (raw is! Map) continue;
      final c = raw.cast<String, dynamic>();
      final status = '${c['status'] ?? 'pass'}';
      buf.write('<div class="opa-diag-row opa-diag-$status">'
          '<span class="opa-diag-icon">${status == 'pass' ? '✓' : status == 'warn' ? '⚠' : '✗'}</span>'
          '<span class="opa-diag-name">${OpaDom.esc('${c['name']}')}</span>'
          '<span class="opa-diag-detail">${OpaDom.esc('${c['detail']}')}</span>'
          '</div>');
    }
    buf.write('</div>');
    return buf.toString();
  }

  String _analyticsHtml() {
    final a = _analytics!;
    final rows = <String>[];
    void row(String label, dynamic value) {
      if (value != null) rows.add('<div class="opa-kv"><span>$label</span><strong>${OpaDom.esc('$value')}</strong></div>');
    }

    final totals = a['totals'] is Map ? (a['totals'] as Map).cast<String, dynamic>() : a;
    row('Total hits', totals['total_hits'] ?? totals['hits'] ?? totals['requests']);
    row('Unique visitors', totals['unique_visitors'] ?? totals['unique']);
    row('Avg response ms', totals['avg_response_ms'] ?? totals['avg_ms']);
    row('Errors', totals['errors'] ?? totals['error_count']);
    return '<div class="opa-kv-grid">${rows.join()}</div>';
  }

  String _siteConfigHtml() {
    final site = _siteConfig?['site'];
    if (site is! Map) return OpaWidgets.emptyState('No site block.');
    final buf = StringBuffer('<div class="opa-kv-grid">');
    for (final e in site.entries) {
      final v = e.value;
      if (v is Map || v is List) continue;
      buf.write('<div class="opa-kv"><span>${OpaDom.esc(e.key)}</span><strong>${OpaDom.esc('$v')}</strong></div>');
    }
    buf.write('</div>');
    return buf.toString();
  }

  String _logsHtml() {
    final buf = StringBuffer('<div class="opa-table-wrap"><table class="opa-table"><thead><tr>'
        '<th>Time</th><th>Method</th><th>Path</th><th>Status</th><th>IP</th>'
        '</tr></thead><tbody>');
    for (final raw in _logs.take(25)) {
      if (raw is! Map) continue;
      final l = raw.cast<String, dynamic>();
      buf.write('<tr>'
          '<td>${OpaDom.esc('${l['created_at'] ?? l['timestamp'] ?? ''}')}</td>'
          '<td>${OpaDom.esc('${l['method'] ?? ''}')}</td>'
          '<td class="opa-log-path">${OpaDom.esc('${l['path'] ?? ''}')}</td>'
          '<td>${OpaDom.esc('${l['status'] ?? l['status_code'] ?? ''}')}</td>'
          '<td>${OpaDom.esc('${l['ip'] ?? ''}')}</td>'
          '</tr>');
    }
    buf.write('</tbody></table></div>');
    return buf.toString();
  }

  @override
  void mount() {
    root.addEventListener('click', ((web.Event e) {
      final t = e.target as web.Element?;
      if (t?.closest('[data-action="refresh"]') != null) {
        e.preventDefault();
        load().then((_) => rerender());
      }
    }).toJS);
  }
}
