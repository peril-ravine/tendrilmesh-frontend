library trellis_shared.presentation.sections.village_journal;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;
import 'package:web/web.dart';

import '../../application/services/realtime_service.dart';
import '../../application/services/service_locator.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../widgets/templates/template_service.dart';
import '../../widgets/widget_lifecycle.dart';
import 'client_portal_common.dart';

/// The Village journal — the settlement's happening feed as a
/// dedicated page: joins, petitions, trade, caravans, construction,
/// roads, vitals crises, aid shipments, role changes, trust
/// milestones, tavern stories and expeditions, newest first.
/// Member-readable; visitors see a sign-in nudge instead.
Element renderVillageJournalSection(
    Section section, DesignTokens? designTokens) {
  return _VillageJournal(section).mount();
}

class _VillageJournal {
  _VillageJournal(this.section);

  final Section section;
  late final ApiClient _client;
  late final TemplateService _templates;
  Timer? _timer;
  StreamSubscription<Map<String, dynamic>>? _liveSub;
  StreamSubscription<String>? _templateSub;

  late final HTMLDivElement _wrap;
  late final HTMLDivElement _list;
  late final HTMLParagraphElement _note;

  /// Rendered rows keyed by item identity (`ts|kind|text`) — the diff
  /// state that lets polls and live events append/remove single rows
  /// instead of rebuilding the list.
  final Map<String, Element> _rows = {};
  static const _rowTemplate = 'village_journal_row';

  static const _icons = {
    'member': '🏡', 'petition': '📜', 'trade': '🤝',
    'construction': '🔨', 'roads': '🛤️', 'vitals': '🌾',
    'aid': '🆘', 'role': '🎖️', 'trust': '⭐', 'tavern': '🍺',
    'explore': '🧭', 'guild': '🛡️',
  };

  Element mount() {
    final client = nodeApiClient();
    _templates = TemplateService();

    _wrap = document.createElement('div') as HTMLDivElement
      ..className = 'village-journal trellis-widget-content';
    _wrap.appendChild(document.createElement('h2') as HTMLHeadingElement
      ..className = 'village-journal-title'
      ..textContent = 'Village journal');
    _note = document.createElement('p') as HTMLParagraphElement
      ..className = 'village-journal-note';
    _list = document.createElement('div') as HTMLDivElement
      ..className = 'village-journal-list';
    _wrap.appendChild(_note);
    _wrap.appendChild(_list);

    if (client == null) {
      _note.textContent =
          'The journal is unavailable — no node connection.';
      _note.style.display = '';
      return _wrap;
    }
    _client = client;

    // Deferred: mount() runs before the element is attached, so an
    // immediate _refresh() would bail on the isConnected guard.
    scheduleMicrotask(() => unawaited(_refresh()));
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!web.document.hidden) unawaited(_refresh());
    });
    _connectLive();
    // Warm the row template, then listen for server-side template
    // updates — a new version is the only case that warrants a full
    // list re-render (a layout change, per the audit standard).
    unawaited(_templates.fetch(_rowTemplate));
    _templateSub = TemplateService.onTemplateUpdated.listen((key) {
      if (key != _rowTemplate || !_wrap.isConnected) return;
      _rows.clear();
      _list.textContent = '';
      unawaited(_refresh());
    });
    onWidgetRemoved(_wrap, () {
      _timer?.cancel();
      unawaited(_liveSub?.cancel() ?? Future.value());
      unawaited(_templateSub?.cancel() ?? Future.value());
    });
    return _wrap;
  }

  /// Live push: nodes broadcast `village-updated` (kind 'news') the
  /// moment recordNews writes — refetch instantly instead of waiting
  /// for the 30s poll. Polling remains the no-socket fallback.
  void _connectLive() {
    try {
      final realtime = locator.get<RealtimeService>();
      if (!realtime.isLive) return;
      final domainMeta = document
          .querySelector('meta[name="domain"]') as HTMLMetaElement?;
      final host = domainMeta?.content ?? window.location.hostname;
      realtime.subscribe('village-updates.$host');
      _liveSub = realtime.events.listen((event) {
        if (!_wrap.isConnected) return;
        final name =
            (event['event'] ?? event['type'])?.toString() ?? '';
        if (name != 'village-updated') return;
        final data = event['data'];
        final kind = data is Map ? data['kind']?.toString() : null;
        // News items are the journal's content; other kinds don't
        // change the feed. An unclassifiable payload still refetches —
        // village events are rare and the GET is cheap.
        if (kind == null || kind == 'news') unawaited(_refresh());
      });
    } catch (_) {
      // No realtime service — the poll below covers it.
    }
  }

  Future<void> _refresh() async {
    if (!_wrap.isConnected) return;
    try {
      final res = await _client.getJson('/village/news');
      final items = (res['news'] as List? ?? const [])
          .whereType<Map>()
          .map((n) => n.cast<String, dynamic>())
          .toList();
      _render(items);
    } on web.DOMException catch (e) {
      if (e.name == 'AbortError' || !_wrap.isConnected) return;
      _renderError();
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('HTTP 401') || msg.contains('HTTP 403')) {
        _renderError();
      } else if (!_loaded) {
        // First load failed transiently — say so rather than stay blank.
        _note.textContent =
            'The journal could not be loaded — try again.';
        _note.style.display = '';
      }
      // Otherwise keep the last good render on transient failures.
    }
  }

  bool _loaded = false;

  void _renderError() {
    _note.textContent =
        'The journal is for villagers — sign in and join the village to read it.';
    _note.style.display = '';
    _list.textContent = '';
    if (_client.token == null) {
      _note.append(document.createTextNode(' ') as Node);
      _note.appendChild(portalSignInButton(cls: 'social-btn'));
    } else {
      final join = document.createElement('a') as HTMLAnchorElement
        ..href = '/village'
        ..textContent = ' Enter the village →'
        ..className = 'social-btn';
      _note.appendChild(join);
    }
  }

  /// Incremental render: each news item becomes one row produced by the
  /// cached `village_journal_row` mini-template. Existing rows are kept
  /// (only their relative timestamp is refreshed); new items are
  /// inserted and stale ones removed — the list is never rebuilt unless
  /// the template itself changes.
  void _render(List<Map<String, dynamic>> items) {
    _loaded = true;
    if (items.isEmpty) {
      _note.textContent = 'Nothing has been written yet.';
      _note.style.display = '';
      _list.textContent = '';
      _rows.clear();
      return;
    }
    _note.style.display = 'none';

    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final wanted = <String>{};
    final orderedKeys = <String>[];
    // Identical items (same ts/kind/text) get an occurrence suffix so
    // each keeps its own row; order is stable because the feed is
    // prepend-only.
    final occurrences = <String, int>{};

    for (final n in items) {
      final ts = (n['ts'] as num?)?.toInt() ?? 0;
      final base = '$ts|${n['kind']}|${n['text']}';
      final occ = occurrences[base] ?? 0;
      occurrences[base] = occ + 1;
      final key = occ == 0 ? base : '$base#$occ';
      wanted.add(key);
      orderedKeys.add(key);

      final existing = _rows[key];
      if (existing != null) {
        // "now" → "5m" → "2h" drift is the only field that changes on
        // an already-rendered row.
        final when = existing
            .querySelector('.village-journal-when');
        if (when != null) {
          when.textContent = _when(ts, now);
        }
        continue;
      }

      final html = TemplateService.renderFragmentCached(_rowTemplate, {
        'icon': _icons[n['kind']] ?? '•',
        'text': '${n['text']}',
        'when': _when(ts, now),
      });
      if (html == null) {
        continue; // template not warm yet — next poll fills the gap
      }
      final holder = document.createElement('div');
      holder.innerHTML = html.toJS;
      final row = holder.firstElementChild;
      if (row == null) {
        continue;
      }
      _rows[key] = row;
    }

    // Drop rows that fell off the feed, then re-append in feed order —
    // appendChild moves existing nodes, so this reorders without
    // recreating any DOM.
    final stale = _rows.keys
        .where((k) => !wanted.contains(k))
        .toList();
    for (final k in stale) {
      _rows.remove(k)?.remove();
    }
    for (final key in orderedKeys) {
      final row = _rows[key];
      if (row != null) {
        _list.appendChild(row);
      }
    }
  }

  /// Compact relative stamp: "just now", "5m", "3h", "2d", else a date.
  static String _when(int ts, int now) {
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
}
