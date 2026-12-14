library tendrilmesh_shared.presentation.opa.views;

import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../infrastructure/logger.dart';
import '../../opa/opa_view.dart';
import '../../opa/ui_kit.dart';

/// Developer tab — admin/superAdmin diagnostics hub: support-ticket
/// triage, server logs, and runtime summaries. Visible on both
/// tendrilmesh-control and node kernels; ticket endpoints prefer the
/// control aggregate and fall back to node-local /support/tickets.
class OpaDeveloperView extends OpaView {
  String _tab = 'tickets';
  // 'server_logs'/'ui_logs' replaced the standalone log-viewer tabs.
  List<Map<String, dynamic>> _tickets = [];
  Map<String, dynamic>? _summary;
  List<Map<String, dynamic>> _logs = [];
  Map<String, List<Map<String, dynamic>>> _diag = {};
  String? _error;
  String? _diagError;
  final Map<String, String> _logLevel = {
    'server_logs': 'all',
    'ui_logs': 'all',
  };
  final Map<String, String> _logQuery = {
    'server_logs': '',
    'ui_logs': '',
  };

  static const _statuses = ['open', 'in_progress', 'resolved', 'closed'];
  static const _logLevels = ['all', 'error', 'warn', 'info', 'debug'];

  @override
  Future<void> load() async {
    await Future.wait([_loadTickets(), _loadLogs(), _loadDiagnostics()]);
  }

  // Resolved ticket/summary endpoints, cached after first success so the
  // kernel that lacks /admin/support/* doesn't 404 on every poll.
  String? _ticketsPath;
  String? _supportSummaryPath;

  Future<void> _loadTickets() async {
    try {
      // Prefer the control-plane aggregate; fall back to the node-local
      // tickets endpoint (same pattern as SupportAdminService). The winner
      // is cached — probing both every load spams 404s in the log.
      Map<String, dynamic> data;
      final cached = _ticketsPath;
      if (cached != null) {
        data = await api.getJson('$cached?per_page=100');
      } else {
        try {
          data = await api.getJson('/admin/support/tickets?per_page=100');
          _ticketsPath = '/admin/support/tickets';
        } catch (_) {
          data = await api.getJson('/support/tickets?per_page=100');
          _ticketsPath = '/support/tickets';
        }
      }
      final raw = data['data'];
      _tickets = raw is List
          ? raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
          : [];
      _summary = data['summary'] is Map
          ? (data['summary'] as Map).cast<String, dynamic>()
          : null;
      _error = null;
    } catch (e) {
      _error = 'Failed to load tickets: $e';
      TendrilMeshLogger.warn(_error!);
    }
  }

  Future<void> _loadLogs() async {
    try {
      final data = await api.getJson('/dashboard/logs?limit=150');
      final raw = data['logs'] ?? data['data'];
      _logs = raw is List
          ? raw.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
          : [];
    } catch (e) {
      TendrilMeshLogger.warn('Developer logs failed: $e');
      _logs = [];
    }
  }

  Future<void> _loadDiagnostics() async {
    _diag = {};
    _diagError = null;
    final endpoints = {
      'nodes': '/admin/nodes/metrics/summary',
      'analytics': '/admin/analytics/summary?days=7',
      'site': '/admin/site-config',
      // Node kernel only — 404s on control, skipped there.
      'node': '/admin/diagnostics',
    };
    // Support summary: control aggregate first, else derive from the
    // node-local tickets payload (its `summary` key). Cached per kernel.
    try {
      final s = await _supportSummary();
      if (s != null) _diag['support'] = [s];
    } catch (err) {
      TendrilMeshLogger.warn('Diagnostics support failed: $err');
    }
    await Future.wait(endpoints.entries.map((e) async {
      try {
        final data = await api.getJson(e.value);
        _diag[e.key] = [data];
      } catch (err) {
        TendrilMeshLogger.warn('Diagnostics ${e.key} failed: $err');
      }
    }));
    if (_diag.isEmpty) {
      _diagError = 'No diagnostic endpoints responded.';
    }
  }

  /// Support-ticket summary for the diagnostics card. Tries the control
  /// aggregate `/admin/support/summary`, then falls back to the `summary`
  /// key of the node-local `/support/tickets` payload. The working path is
  /// cached so non-support kernels don't 404 on every refresh.
  Future<Map<String, dynamic>?> _supportSummary() async {
    final cached = _supportSummaryPath;
    if (cached != null) {
      try {
        if (cached.endsWith('/summary')) {
          return await api.getJson(cached);
        }
        final data = await api.getJson(cached);
        final s = data['summary'];
        return s is Map ? s.cast<String, dynamic>() : null;
      } catch (_) {
        _supportSummaryPath = null;
      }
    }
    try {
      final data = await api.getJson('/admin/support/summary');
      _supportSummaryPath = '/admin/support/summary';
      return data;
    } catch (_) {}
    try {
      final data = await api.getJson('/support/tickets?per_page=1');
      _supportSummaryPath = '/support/tickets?per_page=1';
      final s = data['summary'];
      return s is Map ? s.cast<String, dynamic>() : null;
    } catch (_) {
      return null;
    }
  }

  String _statusBadge(String status) {
    final cls = switch (status) {
      'resolved' || 'closed' => 'opa-badge opa-badge-ok',
      'in_progress' => 'opa-badge opa-badge-warn',
      _ => 'opa-badge',
    };
    return '<span class="$cls">${OpaDom.esc(status.replaceAll('_', ' '))}</span>';
  }

  @override
  String render() {
    final buf = StringBuffer();
    buf.write(OpaWidgets.pageHeader('🛠️ Developer',
        subtitle: 'Issue tracking, logs and diagnostics'));

    buf.write('<div class="opa-subtabs">');
    for (final t in ['tickets', 'server logs', 'ui logs', 'diagnostics']) {
      final key = t.replaceAll(' ', '_');
      buf.write('<button type="button" class="opa-subtab ${_tab == key ? 'active' : ''}" data-action="subtab" data-tab="$key">${t[0].toUpperCase()}${t.substring(1)}</button>');
    }
    buf.write('</div>');

    switch (_tab) {
      case 'tickets':
        buf.write(_renderTickets());
      case 'server_logs':
        buf.write(_renderLogs());
      case 'ui_logs':
        buf.write(_renderUiLogs());
      default:
        buf.write(_renderDiagnostics());
    }
    return buf.toString();
  }

  String _renderTickets() {
    final buf = StringBuffer();
    if (_error != null) {
      buf.write(OpaWidgets.card('<p class="opa-error">${OpaDom.esc(_error!)}</p>'));
      return buf.toString();
    }
    if (_summary != null) {
      buf.write('<div class="opa-stat-grid">');
      for (final st in _statuses) {
        buf.write(OpaWidgets.statCard(
            'Tickets ${st.replaceAll('_', ' ')}', '${_summary?[st] ?? 0}'));
      }
      buf.write(OpaWidgets.statCard('Total', '${_summary?['total'] ?? _tickets.length}'));
      buf.write('</div>');
    }
    if (_tickets.isEmpty) {
      buf.write(OpaWidgets.emptyState('No support tickets.'));
      return buf.toString();
    }
    buf.write('<div class="opa-comment-list">');
    for (final t in _tickets) {
      final id = t['id'];
      final status = '${t['status'] ?? 'open'}';
      buf.write('''<div class="opa-comment" data-ticket="${OpaDom.esc('$id')}">
        <div class="opa-comment-head">
          <strong>#${OpaDom.esc('$id')} ${OpaDom.esc('${t['subject'] ?? ''}')}</strong>
          ${_statusBadge(status)}
          <span class="opa-badge">${OpaDom.esc('${t['priority'] ?? 'normal'}')}</span>
          ${t['node_domain'] != null ? '<span class="opa-comment-target">${OpaDom.esc('${t['node_domain']}')}</span>' : ''}
          <span class="opa-comment-date">${OpaDom.esc('${t['created_at'] ?? ''}')}</span>
        </div>
        <p class="opa-comment-body">${OpaDom.esc('${t['body'] ?? ''}')}</p>
        <div class="opa-comment-meta">${OpaDom.esc('${t['submitter_name'] ?? t['submitter_email'] ?? 'anonymous'}')}${t['assignee'] != null ? ' · assigned: ${OpaDom.esc('${t['assignee']}')}' : ''}</div>
        <div class="opa-comment-actions">
          <button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="ticket-detail" data-id="${OpaDom.esc('$id')}">Details</button>
          ${status != 'in_progress' ? '<button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="ticket-status" data-id="${OpaDom.esc('$id')}" data-status="in_progress">In progress</button>' : ''}
          ${status != 'resolved' ? '<button type="button" class="opa-btn opa-btn-success opa-btn-sm" data-action="ticket-status" data-id="${OpaDom.esc('$id')}" data-status="resolved">Resolve</button>' : ''}
          ${status != 'closed' ? '<button type="button" class="opa-btn opa-btn-ghost opa-btn-sm" data-action="ticket-status" data-id="${OpaDom.esc('$id')}" data-status="closed">Close</button>' : ''}
        </div>
      </div>''');
    }
    buf.write('</div>');
    return buf.toString();
  }

  /// Filter bar shared by the server/ui log tabs — level dropdown plus
  /// free-text search over the rendered fields.
  String _logFilterBar(String tab, int total, int shown) {
    final level = _logLevel[tab] ?? 'all';
    final query = _logQuery[tab] ?? '';
    final opts = StringBuffer();
    for (final l in _logLevels) {
      opts.write('<option value="$l"${l == level ? ' selected' : ''}>'
          '${l == 'all' ? 'All levels' : l[0].toUpperCase() + l.substring(1)}</option>');
    }
    return OpaWidgets.filterBar(
      placeholder: 'Filter logs…',
      value: query,
      countHtml: '$shown of $total',
      inputAttrs: {'data-log-tab': tab},
      extraHtml:
          '<select class="opa-input opa-input-sm" data-log-filter="level" data-log-tab="$tab">$opts</select>',
    );
  }

  bool _logMatches(String tab, String level, String haystack) {
    final want = (_logLevel[tab] ?? 'all').toLowerCase();
    if (want != 'all' && !level.toLowerCase().contains(want)) return false;
    final q = (_logQuery[tab] ?? '').trim().toLowerCase();
    return q.isEmpty || haystack.toLowerCase().contains(q);
  }

  String _renderLogs() {
    final buf = StringBuffer();
    if (_logs.isEmpty) {
      buf.write(OpaWidgets.emptyState('No log entries.'));
      return buf.toString();
    }
    final entries = _logs.reversed.take(100).toList();
    final filtered = <Map<String, dynamic>>[];
    for (final entry in entries) {
      final level = '${entry['level'] ?? entry['type'] ?? 'info'}';
      final ts = '${entry['timestamp'] ?? entry['time'] ?? entry['datetime'] ?? ''}';
      final msg = entry['message'] ?? entry['msg'] ?? entry['context'] ?? jsonEncode(entry);
      if (_logMatches('server_logs', level, '$ts $level $msg')) {
        filtered.add(entry);
      }
    }
    buf.write(_logFilterBar('server_logs', entries.length, filtered.length));
    if (filtered.isEmpty) {
      buf.write(OpaWidgets.emptyState('No entries match the filter.'));
      return buf.toString();
    }
    buf.write('<div class="opa-log-list">');
    for (final entry in filtered) {
      final level = '${entry['level'] ?? entry['type'] ?? 'info'}';
      final ts = '${entry['timestamp'] ?? entry['time'] ?? entry['datetime'] ?? ''}';
      final msg = entry['message'] ?? entry['msg'] ?? entry['context'] ?? jsonEncode(entry);
      final cls = level.toString().toLowerCase().contains('error')
          ? 'opa-log-line opa-log-error'
          : level.toString().toLowerCase().contains('warn')
              ? 'opa-log-line opa-log-warn'
              : 'opa-log-line';
      buf.write('<div class="$cls"><span class="opa-log-ts">${OpaDom.esc(ts)}</span> '
          '<span class="opa-log-level">${OpaDom.esc(level.toString().toUpperCase())}</span> '
          '${OpaDom.esc(msg.toString())}</div>');
    }
    buf.write('</div>');
    return buf.toString();
  }

  /// Client-side UI log — same localStorage buffer the ui_log_viewer
  /// widget streamed, rendered as a read-only list.
  String _renderUiLogs() {
    final buf = StringBuffer();
    final entries = TendrilMeshLogger.getLogs();
    if (entries.isEmpty) {
      buf.write(OpaWidgets.emptyState('No UI log entries.'));
      return buf.toString();
    }
    final all = entries.reversed.take(200).toList();
    final filtered = <Map<String, dynamic>>[];
    for (final entry in all) {
      final level = '${entry['level'] ?? 'info'}';
      final ts = '${entry['timestamp'] ?? ''}';
      final msg = entry['message'] ?? jsonEncode(entry);
      if (_logMatches('ui_logs', level, '$ts $level $msg')) {
        filtered.add(entry);
      }
    }
    buf.write(_logFilterBar('ui_logs', all.length, filtered.length));
    if (filtered.isEmpty) {
      buf.write(OpaWidgets.emptyState('No entries match the filter.'));
      return buf.toString();
    }
    buf.write('<div class="opa-log-list">');
    for (final entry in filtered) {
      final level = '${entry['level'] ?? 'info'}';
      final ts = '${entry['timestamp'] ?? ''}';
      final msg = entry['message'] ?? jsonEncode(entry);
      final cls = level.toLowerCase().contains('error')
          ? 'opa-log-line opa-log-error'
          : level.toLowerCase().contains('warn')
              ? 'opa-log-line opa-log-warn'
              : 'opa-log-line';
      buf.write('<div class="$cls"><span class="opa-log-ts">${OpaDom.esc(ts)}</span> '
          '<span class="opa-log-level">${OpaDom.esc(level.toUpperCase())}</span> '
          '${OpaDom.esc(msg.toString())}</div>');
    }
    buf.write('</div>');
    return buf.toString();
  }

  String _renderDiagnostics() {
    final buf = StringBuffer();
    if (_diagError != null) {
      buf.write(OpaWidgets.card('<p class="opa-error">${OpaDom.esc(_diagError!)}</p>'));
    }
    for (final e in _diag.entries) {
      final data = e.value.first;
      final rows = StringBuffer();
      void walk(Map<String, dynamic> map, String prefix) {
        for (final kv in map.entries) {
          final v = kv.value;
          if (v is Map) {
            walk(v.cast<String, dynamic>(), '$prefix${kv.key}.');
          } else if (v is num || v is bool || v is String) {
            rows.write('<tr><td>${OpaDom.esc('$prefix${kv.key}')}</td><td>${OpaDom.esc('$v')}</td></tr>');
          }
        }
      }

      walk(data, '');
      buf.write(OpaWidgets.card(
          '<h3>${OpaDom.esc(e.key)}</h3><table class="opa-table">$rows</table>',
          className: 'opa-diag-card'));
    }
    return buf.toString();
  }

  @override
  void mount() {
    root.addEventListener('click', ((web.Event e) {
      final t = e.target as web.Element?;
      final el = t?.closest('[data-action="subtab"], [data-action="ticket-status"], [data-action="ticket-detail"]');
      if (el == null) return;
      e.preventDefault();
      final action = el.getAttribute('data-action');
      if (action == 'subtab') {
        _tab = el.getAttribute('data-tab') ?? 'tickets';
        rerender();
      } else if (action == 'ticket-status') {
        _setStatus(el.getAttribute('data-id') ?? '',
            el.getAttribute('data-status') ?? '');
      } else if (action == 'ticket-detail') {
        _showDetail(el.getAttribute('data-id') ?? '');
      }
    }).toJS);

    // Log level selects apply on change; the search box is handled by
    // the shared wireFilter helper (focus/caret restored across
    // rerenders). Both are keyed by data-log-tab.
    root.addEventListener('change', ((web.Event e) {
      final t = e.target as web.Element?;
      if (t == null || t.getAttribute('data-log-filter') != 'level') {
        return;
      }
      final tab = t.getAttribute('data-log-tab') ?? '';
      if (tab.isEmpty) return;
      _logLevel[tab] = t is web.HTMLSelectElement ? t.value : 'all';
      rerender();
    }).toJS);

    OpaWidgets.wireFilter(root, (value, input) {
      final tab = input.getAttribute('data-log-tab') ?? '';
      if (tab.isEmpty) return;
      _logQuery[tab] = value;
      rerender();
    });
  }

  void _showDetail(String id) {
    Map<String, dynamic>? t;
    for (final x in _tickets) {
      if ('${x['id']}' == id) {
        t = x;
        break;
      }
    }
    if (t == null) return;
    final notes = t['admin_notes'] ?? '';
    OpaModal.show(
      title: 'Ticket #$id — ${t['subject'] ?? ''}',
      contentHtml: '''
        <p><strong>Status:</strong> ${OpaDom.esc('${t['status']}')} ·
           <strong>Priority:</strong> ${OpaDom.esc('${t['priority']}')} ·
           <strong>Category:</strong> ${OpaDom.esc('${t['category']}')}</p>
        <p><strong>From:</strong> ${OpaDom.esc('${t['submitter_name'] ?? t['submitter_email'] ?? 'anonymous'}')}
           ${t['node_domain'] != null ? ' · <strong>Node:</strong> ${OpaDom.esc('${t['node_domain']}')}' : ''}</p>
        <p><strong>Submitted:</strong> ${OpaDom.esc('${t['created_at']}')}</p>
        <h4>Description</h4><p>${OpaDom.esc('${t['body']}')}</p>
        ${OpaFields.textarea('admin_notes', 'Admin notes', value: '$notes', rows: 5)}
        <div class="opa-form-row">
          ${OpaFields.select('assignee', 'Assignee', {'': '— unassigned —', 'bruce': 'bruce'}, value: '${t['assignee'] ?? ''}')}
        </div>
        <button type="button" class="opa-btn opa-btn-primary" id="opa-ticket-save">Save</button>''',
      onReady: (host) {
        host.querySelector('#opa-ticket-save')?.addEventListener('click', ((web.Event _) {
          _saveDetail(id, host);
        }).toJS);
      },
    );
  }

  Future<void> _saveDetail(String id, web.Element host) {
    final notesEl = host.querySelector('textarea[name="admin_notes"]') as web.HTMLTextAreaElement?;
    final assigneeEl = host.querySelector('select[name="assignee"]') as web.HTMLSelectElement?;
    final body = {
      'admin_notes': notesEl?.value ?? '',
      'assignee': assigneeEl?.value ?? '',
    };
    return api.put('/admin/support/tickets/$id', body: body).catchError((Object e) {
      return api.put('/support/tickets/$id', body: body);
    }).then((_) async {
      OpaModal.close();
      await _loadTickets();
      rerender();
    }).catchError((Object e) {
      web.window.alert('Save failed: $e');
    });
  }

  Future<void> _setStatus(String id, String status) async {
    if (id.isEmpty) return;
    try {
      await api.put('/admin/support/tickets/$id', body: {'status': status})
          .catchError((Object e) =>
              api.put('/support/tickets/$id', body: {'status': status}));
      await _loadTickets();
      rerender();
    } catch (e) {
      web.window.alert('Update failed: $e');
    }
  }
}
