library trellis_shared.presentation.sections.village_journal;

import 'dart:async';

import 'package:web/web.dart' as web;
import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../widgets/widget_lifecycle.dart';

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
  Timer? _timer;

  late final HTMLDivElement _wrap;
  late final HTMLDivElement _list;
  late final HTMLParagraphElement _note;

  static const _icons = {
    'member': '🏡', 'petition': '📜', 'trade': '🤝',
    'construction': '🔨', 'roads': '🛤️', 'vitals': '🌾',
    'aid': '🆘', 'role': '🎖️', 'trust': '⭐', 'tavern': '🍺',
    'explore': '🧭', 'guild': '🛡️',
  };

  Element mount() {
    final apiMeta =
        document.querySelector('meta[name="api-url"]') as HTMLMetaElement?;
    if (apiMeta == null) return document.createElement('div');
    _client = ApiClient(baseUrl: apiMeta.content)..initializeFromStorage();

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

    unawaited(_refresh());
    _timer =
        Timer.periodic(const Duration(seconds: 30), (_) => _refresh());
    onWidgetRemoved(_wrap, () => _timer?.cancel());
    return _wrap;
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
    } catch (_) {
      // Keep the last good render on transient failures.
    }
  }

  void _renderError() {
    _note.textContent =
        'The journal is for villagers — sign in and join the village to read it.';
    _note.style.display = '';
    _list.textContent = '';
  }

  void _render(List<Map<String, dynamic>> items) {
    if (items.isEmpty) {
      _note.textContent = 'Nothing has been written yet.';
      _note.style.display = '';
      _list.textContent = '';
      return;
    }
    _note.style.display = 'none';
    _list.textContent = '';
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    for (final n in items) {
      final ts = (n['ts'] as num?)?.toInt() ?? 0;
      final row = document.createElement('div') as HTMLDivElement
        ..className = 'village-journal-row';
      row.append(document.createElement('span') as HTMLSpanElement
        ..className = 'village-journal-icon'
        ..textContent = _icons[n['kind']] ?? '•');
      row.append(document.createElement('span') as HTMLSpanElement
        ..className = 'village-journal-text'
        ..textContent = '${n['text']}');
      row.append(document.createElement('span') as HTMLSpanElement
        ..className = 'village-journal-when'
        ..textContent = _when(ts, now));
      _list.appendChild(row);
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
