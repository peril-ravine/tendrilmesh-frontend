library tendrilmesh_shared.presentation.sections.countdown;

import 'dart:async';

import 'package:web/web.dart';

import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../widgets/widget_lifecycle.dart';
import 'client_portal_common.dart';

/// Issue countdown — counts down to the nearest future release date
/// published in the `releases` content collection
/// (`GET /api/content/releases`). Intended for surfaces with no other
/// public content: the timer is the whole page.
///
/// Content keys: title, subtitle, emptyText, collection (default
/// "releases"), dateField (default "date"), bare (hide the
/// "Issue X — date" meta line; timer cells only).
Element renderCountdownSection(Section section, DesignTokens? designTokens) {
  return _Countdown(section).mount();
}

class _Release {
  _Release(this.title, this.date);
  final String title;
  final DateTime date;
}

class _Countdown {
  _Countdown(this.section);

  final Section section;
  late final ApiClient _client;
  Timer? _ticker;
  Timer? _refreshTimer;
  List<_Release> _releases = [];
  late final HTMLDivElement _container;
  late final HTMLDivElement _grid;
  late final HTMLParagraphElement _meta;
  late final HTMLParagraphElement _status;

  /// The four countdown cells are built once; each tick only rewrites
  /// the value text nodes — no per-second DOM rebuild.
  final List<HTMLElement> _valueCells = [];
  bool _cellsBuilt = false;

  Element mount() {
    final content = _content();

    _container = document.createElement('div') as HTMLDivElement
      ..className = 'countdown-section tendrilmesh-widget-content';

    final title = content['title']?.toString() ?? '';
    if (title.isNotEmpty) {
      _container.appendChild(document.createElement('h1') as HTMLHeadingElement
        ..className = 'countdown-title'
        ..textContent = title);
    }

    _grid = document.createElement('div') as HTMLDivElement
      ..className = 'countdown-grid';
    _container.appendChild(_grid);

    _meta = document.createElement('p') as HTMLParagraphElement
      ..className = 'countdown-meta';
    // "bare" surfaces (e.g. BMH's no-online-presence front door) show
    // the timer cells only — no title/meta/subtitle text at all.
    if (content['bare'] != true) {
      _container.appendChild(_meta);
    }

    final subtitle = content['subtitle']?.toString() ?? '';
    if (subtitle.isNotEmpty) {
      _container.appendChild(document.createElement('p') as HTMLParagraphElement
        ..className = 'countdown-subtitle'
        ..textContent = subtitle);
    }

    _status = document.createElement('p') as HTMLParagraphElement
      ..className = 'countdown-status'
      ..textContent = 'Loading…';
    if (content['bare'] != true) {
      _container.appendChild(_status);
    }

    final client = nodeApiClient();
    if (client == null) {
      _status.textContent = '';
      return _container;
    }
    _client = client;

    unawaited(_load());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _refreshTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      if (!document.hidden) unawaited(_load());
    });
    onWidgetRemoved(_container, () {
      _ticker?.cancel();
      _refreshTimer?.cancel();
    });

    return _container;
  }

  Map<String, dynamic> _content() {
    return section.content is Map
        ? (section.content as Map).cast<String, dynamic>()
        : <String, dynamic>{};
  }

  Future<void> _load() async {
    try {
      final collection = _content()['collection']?.toString() ?? 'releases';
      final data = await _client.getJson('/content/$collection');
      final items = (data['items'] as List?) ?? const [];
      final dateField = _content()['dateField']?.toString() ?? 'date';
      final now = DateTime.now();
      final upcoming = <_Release>[];
      for (final raw in items) {
        if (raw is! Map) continue;
        // Collection items carry their fields at the top level; some
        // writers nest them under "fields" — accept either.
        final nested = raw['fields'];
        final fields = (nested is Map ? nested : raw).cast<String, dynamic>();
        final dateRaw = fields[dateField]?.toString() ?? '';
        final date = DateTime.tryParse(dateRaw);
        if (date == null) continue;
        if (date.isAfter(now)) {
          upcoming.add(_Release(
              fields['title']?.toString() ?? '', date));
        }
      }
      upcoming.sort((a, b) => a.date.compareTo(b.date));
      _releases = upcoming;
      if (_status.textContent != '') _status.textContent = '';
      if (_status.style.display != 'none') _status.style.display = 'none';
      _tick();
    } catch (_) {
      if (_status.textContent != '') _status.textContent = '';
      if (_status.style.display != 'none') _status.style.display = 'none';
      if (_meta.textContent != 'Next issue coming soon.') {
        _meta.textContent = 'Next issue coming soon.';
      }
    }
  }

  void _tick() {
    final now = DateTime.now();
    final next = _releases.isEmpty ? null : _releases.first;
    if (next == null) {
      if (_cellsBuilt) {
        _grid.textContent = '';
        _cellsBuilt = false;
        _valueCells.clear();
      }
      if ((_meta.textContent ?? '').isEmpty) {
        _meta.textContent = _content()['emptyText']?.toString() ??
            'Next issue coming soon.';
      }
      return;
    }

    var remaining = next.date.difference(now);
    if (remaining.isNegative) {
      // Date passed but list not yet refreshed — drop it and show the
      // following release if one exists.
      _releases.removeAt(0);
      _tick();
      return;
    }

    final days = remaining.inDays;
    remaining -= Duration(days: days);
    final hours = remaining.inHours;
    remaining -= Duration(hours: hours);
    final minutes = remaining.inMinutes;
    remaining -= Duration(minutes: minutes);
    final seconds = remaining.inSeconds;

    final parts = <(String, int)>[
      ('days', days),
      ('hours', hours),
      ('minutes', minutes),
      ('seconds', seconds),
    ];
    if (!_cellsBuilt) {
      _cellsBuilt = true;
      for (final (label, _) in parts) {
        final cell = document.createElement('div') as HTMLDivElement
          ..className = 'countdown-cell';
        final value = document.createElement('div') as HTMLDivElement
          ..className = 'countdown-value';
        _valueCells.add(value);
        cell.appendChild(value);
        cell.appendChild(document.createElement('div') as HTMLDivElement
          ..className = 'countdown-label'
          ..textContent = label);
        _grid.appendChild(cell);
      }
    }
    for (var i = 0; i < parts.length; i++) {
      final s = parts[i].$2.toString().padLeft(2, '0');
      // Only the seconds cell usually changes — write on diff so the
      // 1s tick doesn't touch three-quarters of the DOM every second.
      if (_valueCells[i].textContent != s) {
        _valueCells[i].textContent = s;
      }
    }

    final label = next.title.isNotEmpty ? next.title : 'Next issue';
    final meta = '$label — ${_fmtDate(next.date)}';
    if (_meta.textContent != meta) _meta.textContent = meta;
  }

  static String _fmtDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }
}
