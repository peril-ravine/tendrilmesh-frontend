library trellis_shared.presentation.opa.views;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../../infrastructure/logger.dart';
import '../../opa/opa_view.dart';
import '../../opa/overview_rep.dart';
import '../../opa/ui_kit.dart';

/// Overview tab — port of PerilRavine's overview_view: quick-action tiles,
/// stat cards summarizing site activity, and the status-post composer.
class OpaOverviewView extends OpaView {
  Map<String, dynamic> _stats = {};
  Map<String, int> _collectionCounts = {};
  int _pendingComments = 0;
  int _fanCount = 0;
  int _orderCount = 0;
  String _statusError = '';
  String _statusSuccess = '';
  bool _posting = false;

  /// Live widget representatives declared via `dashboard.apps.*.overview`.
  List<OpaOverviewRep> _reps = [];
  Timer? _repTimer;
  bool _repFetching = false;

  static const _collections = [
    'blog', 'gallery', 'events', 'songs', 'projects', 'merch', 'statuses',
  ];

  @override
  Future<void> load() async {
    await Future.wait([
      _loadStats(),
      _loadCollectionCounts(),
      _loadPendingComments(),
      _loadFans(),
      _loadOrders(),
      _loadReps(),
    ]);
  }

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

  Future<void> _loadStats() async {
    try {
      _stats = await api.getJson('/stats');
    } catch (_) {}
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

  Future<void> _loadPendingComments() async {
    try {
      final data = await api.getJson('/admin/comments?status=pending&per_page=1');
      _pendingComments = _totalOf(data);
    } catch (_) {}
  }

  Future<void> _loadFans() async {
    try {
      final data = await api.getJson('/admin/fans?per_page=1');
      _fanCount = _totalOf(data);
    } catch (_) {}
  }

  Future<void> _loadOrders() async {
    try {
      final data = await api.getJson('/admin/merch-sales?per_page=1');
      _orderCount = _totalOf(data);
    } catch (_) {}
  }

  int _totalOf(Map<String, dynamic> data) {
    final t = data['total'] ?? data['total_count'] ?? data['count'];
    if (t is num) return t.toInt();
    final items = data['items'] ?? data['data'];
    return items is List ? items.length : 0;
  }

  @override
  String render() {
    final buf = StringBuffer();
    buf.write(OpaWidgets.pageHeader('Overview',
        subtitle: 'Site activity at a glance'));

    // Quick actions — the PerilRavine overview tile row.
    buf.write('''<div class="opa-quick-grid">
      ${OpaWidgets.quickAction(label: 'Projects', icon: '🚀', target: 'projects')}
      ${OpaWidgets.quickAction(label: 'Blogs', icon: '📝', target: 'blogs')}
      ${OpaWidgets.quickAction(label: 'Series', icon: '🗂️', target: 'series')}
      ${OpaWidgets.quickAction(label: 'Events', icon: '📅', target: 'events')}
      ${OpaWidgets.quickAction(label: 'Media', icon: '🖼️', target: 'media')}
      ${OpaWidgets.quickAction(label: 'Merch', icon: '🛍️', target: 'merch')}
      ${OpaWidgets.quickAction(label: 'Fanbase', icon: '🧑‍🤝‍🧑', target: 'fanbase')}
    </div>''');

    // Stat cards.
    final hits = _stats['total_hits'] ?? _stats['hits'] ?? 0;
    buf.write('''<div class="opa-stat-grid">
      ${OpaWidgets.statCard('Content Items', '${_totalItems()}', target: 'blogs')}
      ${OpaWidgets.statCard('Page Hits', '$hits', target: 'site')}
      ${OpaWidgets.statCard('Pending Comments', '$_pendingComments', color: 'opa-stat-warn', target: 'comments')}
      ${OpaWidgets.statCard('Fans', '$_fanCount', target: 'fanbase')}
      ${OpaWidgets.statCard('Orders', '$_orderCount', target: 'merch')}
    </div>''');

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

    // Status composer — posts into the statuses collection like the
    // original dashboard's "what's on your mind" box.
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

    // Collection breakdown.
    final counts = _collectionCounts.entries
        .map((e) => '<span class="opa-chip">${OpaDom.esc(e.key)}: ${e.value}</span>')
        .join(' ');
    buf.write(OpaWidgets.card('''
      <h3 class="opa-card-title">Collections</h3>
      <div class="opa-chip-row">$counts</div>'''));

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
      await api.post('/content/statuses', body: {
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
