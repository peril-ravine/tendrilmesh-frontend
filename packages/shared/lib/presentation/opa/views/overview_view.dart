library trellis_shared.presentation.opa.views;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../application/services/config_service.dart';
import '../../../application/services/service_locator.dart';
import '../../../infrastructure/logger.dart';
import '../../opa/capabilities.dart';
import '../../opa/opa_view.dart';
import '../../opa/overview_rep.dart';
import '../../opa/ui_kit.dart';

/// Overview tab — everything on it is driven by the site config's
/// `dashboard.overview` block so each server only shows what it can serve:
///
/// ```json
/// "overview": {
///   "stats":    [{"label": "...", "endpoint": "/stats", "field": "total_hits", "target": "site"}],
///   "actions":  [{"label": "...", "icon": "...", "target": "projects"}],   // optional override
///   "statusComposer": true,
///   "statusCollection": "statuses",
///   "collections": ["blog", "gallery"]
/// }
/// ```
///
/// Quick actions default to every available OPA tab when `actions` is not
/// declared; tab availability comes from [OpaCapabilities] probes.
class OpaOverviewView extends OpaView {
  Map<String, dynamic> _overviewCfg = {};
  List<Map<String, dynamic>> _statSpecs = [];
  final Map<String, String> _statValues = {};
  List<Map<String, dynamic>> _actionSpecs = [];
  bool _statusComposer = false;
  String _statusCollection = 'statuses';
  List<String> _collections = [];
  Map<String, int> _collectionCounts = {};
  String _statusError = '';
  String _statusSuccess = '';
  bool _posting = false;

  /// Live widget representatives declared via `dashboard.apps.*.overview`.
  List<OpaOverviewRep> _reps = [];
  Timer? _repTimer;
  bool _repFetching = false;
  StreamSubscription<Set<String>>? _capSub;

  @override
  Future<void> load() async {
    _readOverviewConfig();
    await Future.wait([
      _loadStats(),
      _loadCollectionCounts(),
      _loadReps(),
    ]);
  }

  void _readOverviewConfig() {
    try {
      final dashboard =
          locator.get<ConfigService>().cachedConfig.dashboard;
      final ov = dashboard['overview'];
      _overviewCfg = ov is Map ? ov.cast<String, dynamic>() : {};
    } catch (_) {
      _overviewCfg = {};
    }

    final stats = _overviewCfg['stats'];
    _statSpecs = stats is List
        ? stats.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
        : [];

    final actions = _overviewCfg['actions'];
    _actionSpecs = actions is List
        ? actions.whereType<Map>().map((e) => e.cast<String, dynamic>()).toList()
        : [];

    _statusComposer = _overviewCfg['statusComposer'] == true;
    _statusCollection =
        _overviewCfg['statusCollection']?.toString() ?? 'statuses';

    final cols = _overviewCfg['collections'];
    _collections = cols is List ? cols.map((e) => e.toString()).toList() : [];
  }

  Future<void> _loadStats() async {
    await Future.wait(_statSpecs.map((spec) async {
      final label = spec['label']?.toString() ?? '';
      final endpoint = spec['endpoint']?.toString() ?? '';
      final field = spec['field']?.toString() ?? '';
      if (label.isEmpty || endpoint.isEmpty) return;
      try {
        final data = await api.getJson(endpoint);
        _statValues[label] = _fmtStat(OpaOverviewRep.extractField(data, field));
      } catch (_) {
        _statValues[label] = '—';
      }
    }));
  }

  static String _fmtStat(dynamic v) {
    if (v is num) {
      if (v is int || v == v.roundToDouble()) return v.toInt().toString();
      return v.toStringAsPrecision(3);
    }
    return v?.toString() ?? '—';
  }

  Future<void> _loadCollectionCounts() async {
    for (final c in _collections) {
      try {
        final data = await api.getJson('/content/$c?all=1');
        final items = data['items'];
        _collectionCounts[c] = items is List ? items.length : 0;
      } catch (_) {
        _collectionCounts[c] = 0;
      }
    }
  }

  int _totalItems() =>
      _collectionCounts.values.fold(0, (a, b) => a + b);

  /// Collect `overview` specs from the site config (role + per-user
  /// visibility already applied) and fetch each representative once.
  Future<void> _loadReps() async {
    _reps = collectOverviewReps();
    if (_reps.isEmpty) return;
    await Future.wait(_reps.map((r) => r.fetch(api)));
  }

  /// Poll all representatives and patch their cards in place — no full
  /// repaint, so the page doesn't jump while data refreshes.
  Future<void> _refreshReps() async {
    if (_repFetching || _reps.isEmpty) return;
    _repFetching = true;
    try {
      await Future.wait(_reps.map((r) => r.fetch(api)));
      for (final rep in _reps) {
        rep.updateDom(root);
      }
    } finally {
      _repFetching = false;
    }
  }

  /// Quick-action tiles: config `actions` when declared, otherwise every
  /// OPA tab the server can serve (except Overview itself). Unavailable
  /// tabs are filtered out either way.
  List<Map<String, String>> _quickActions() {
    final caps = OpaCapabilities.instance;
    bool ok(String? target) =>
        target != null && target.isNotEmpty && caps.isAvailable(target);

    if (_actionSpecs.isNotEmpty) {
      return _actionSpecs
          .where((a) => ok(a['target']?.toString()))
          .map((a) => {
                'label': a['label']?.toString() ?? '',
                'icon': a['icon']?.toString() ?? '🔗',
                'target': a['target'].toString(),
              })
          .toList();
    }

    return [
      for (final item in opaNavItems)
        if (item.id != 'overview' && caps.isAvailable(item.id))
          {'label': item.label, 'icon': item.icon, 'target': item.id},
    ];
  }

  @override
  String render() {
    final buf = StringBuffer();
    buf.write(OpaWidgets.pageHeader('Overview',
        subtitle: 'Site activity at a glance'));

    // Quick actions — capability-filtered so they never point at tabs
    // this server doesn't serve.
    final actions = _quickActions();
    if (actions.isNotEmpty) {
      buf.write('<div class="opa-quick-grid">');
      for (final a in actions) {
        buf.write(OpaWidgets.quickAction(
            label: a['label']!, icon: a['icon']!, target: a['target']!));
      }
      buf.write('</div>');
    }

    // Stat cards — declarative per site; each fetches its own endpoint.
    if (_statSpecs.isNotEmpty) {
      buf.write('<div class="opa-stat-grid">');
      for (final spec in _statSpecs) {
        final label = spec['label']?.toString() ?? '';
        buf.write(OpaWidgets.statCard(label, _statValues[label] ?? '…',
            color: spec['color']?.toString() ?? '',
            target: spec['target']?.toString() ?? ''));
      }
      buf.write('</div>');
    }

    // Status composer — opt-in per site (`statusComposer: true`).
    // Sits directly below the stats grid.
    if (_statusComposer) {
      buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Post a status</h3>
      ${_statusError.isEmpty ? '' : '<p class="opa-error">${OpaDom.esc(_statusError)}</p>'}
      ${_statusSuccess.isEmpty ? '' : '<p class="opa-success">${OpaDom.esc(_statusSuccess)}</p>'}
      <form data-opa-status-form>
        <textarea name="body" class="opa-input opa-textarea" rows="3"
                  placeholder="What's happening?" ${_posting ? 'disabled' : ''}></textarea>
        <div class="opa-form-actions">
          <button type="submit" class="opa-btn opa-btn-primary" ${_posting ? 'disabled' : ''}>
            ${_posting ? 'Posting…' : 'Post status'}
          </button>
        </div>
      </form>'''));
    }

    // Widget representatives — small live visuals declared per dashboard
    // app in the site config (`overview` blocks). Apps without one, or
    // whose rep endpoint isn't served here, simply don't appear.
    if (_reps.isNotEmpty) {
      buf.write('<div class="opa-rep-grid">');
      for (final rep in _reps) {
        buf.write(rep.renderCard());
      }
      buf.write('</div>');
    }

    // Collection breakdown — only for sites that declare collections.
    if (_collections.isNotEmpty) {
      final total = _totalItems();
      final counts = _collectionCounts.entries
          .map((e) => '<span class="opa-chip">${OpaDom.esc(e.key)}: ${e.value}</span>')
          .join(' ');
      buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Collections <span class="opa-chip">$total total</span></h3>
      <div class="opa-chip-row">$counts</div>'''));
    }

    return buf.toString();
  }

  @override
  void mount() {
    // Live updates: poll representatives on their fastest declared cadence.
    // mount() runs on every paint, so guard against stacking timers.
    if (_reps.isNotEmpty &&
        (_repTimer == null || !_repTimer!.isActive)) {
      final seconds = _reps
          .map((r) => r.refreshSeconds)
          .reduce((a, b) => a < b ? a : b);
      _repTimer = Timer.periodic(
          Duration(seconds: seconds), (_) => unawaited(_refreshReps()));
    }

    // Repaint when capability probes resolve so quick actions drop tabs
    // this server can't serve.
    _capSub ??= OpaCapabilities.instance.changes.listen((_) => rerender());

    // Status composer submit.
    root.addEventListener('submit', ((web.Event e) {
      final form = e.target as web.Element?;
      if (form?.getAttribute('data-opa-status-form') == null) return;
      e.preventDefault();
      final body =
          OpaDom.readForm(form as web.Element)['body']?.trim() ?? '';
      if (body.isEmpty) return;
      _posting = true;
      _statusError = '';
      _statusSuccess = '';
      rerender();
      _postStatus(body);
    }).toJS);
  }

  Future<void> _postStatus(String body) async {
    try {
      final slug =
          'status-${DateTime.now().millisecondsSinceEpoch}';
      await api.post('/content/$_statusCollection', body: {
        'slug': slug,
        'body': body,
        'date': _todayLabel(),
        'status': 'published',
      });
      _statusSuccess = 'Posted!';
      _posting = false;
      await load();
      rerender();
    } catch (e) {
      _posting = false;
      _statusError = 'Could not post: $e';
      TrellisLogger.warn('Status post failed: $e');
      rerender();
    }
  }

  @override
  void destroy() {
    _repTimer?.cancel();
    _repTimer = null;
    _capSub?.cancel();
    _capSub = null;
  }

  String _todayLabel() {
    final now = DateTime.now();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[now.month - 1]} ${now.year}';
  }
}
