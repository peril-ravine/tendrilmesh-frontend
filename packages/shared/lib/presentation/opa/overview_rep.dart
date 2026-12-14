library tendrilmesh_shared.presentation.opa.overview_rep;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../../application/services/auth_service.dart';
import '../../application/services/config_service.dart';
import '../../application/services/permission_service.dart';
import '../../application/services/service_locator.dart';
import '../../application/services/widget_visibility_service.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import 'ui_kit.dart';

/// Declarative "overview representative" for a dashboard app.
///
/// Each `dashboard.apps.<id>.overview` entry in the site config describes a
/// small live widget that appears on the OPA Overview tab. Apps without an
/// `overview` block simply don't get a representative. Specs are maps or a
/// list of maps when an app wants several cards.
///
/// Supported types:
/// - `stat`     — a single number pulled from [field]
/// - `sparkline`— an SVG trend line from a numeric array ([field] or
///               [historyEndpoint]+[historyField])
/// - `dial`     — a semicircle gauge, [field] as numerator and [max] or
///               [maxField] as denominator
/// - `bars`     — horizontal bars from a map or list of labelled values
class OpaOverviewRep {
  final String appId;
  final String appTitle;
  final String? specId;
  final String type;
  final String endpoint;
  final String field;
  final String? historyEndpoint;
  final String? historyField;
  final String? maxField;
  final double? max;
  final String label;
  final String icon;
  final String? target;
  final int refreshSeconds;

  /// Workstream L chart options (site-def `overview` spec):
  /// `color` tints the sparkline/dial/bars, `format` shapes the value
  /// readout (number|compact|percent|currency), `aggregate` reduces a
  /// list value to a scalar (last|sum|avg|min|max), `height` sets the
  /// viz area height in px (sparkline/dial/bars stretch to fit).
  final String? color;
  final String format;
  final String? aggregate;
  final int? height;

  /// Disambiguates multiple reps from the same app in the DOM.
  int slot = 0;

  /// Stable toggle key for per-user visibility: the spec's `id` when
  /// declared, otherwise `appId#slot`.
  String get repId => specId ?? '${appId}#$slot';

  /// Last fetched payload (unresolved) — [value] holds the extracted data.
  dynamic value;
  List<num>? series;
  String? error;

  /// Endpoint doesn't exist or the user can't read it — the card hides
  /// entirely rather than showing a permanent error state.
  bool unavailable = false;

  OpaOverviewRep._({
    required this.appId,
    required this.appTitle,
    this.specId,
    required this.type,
    required this.endpoint,
    required this.field,
    this.historyEndpoint,
    this.historyField,
    this.maxField,
    this.max,
    required this.label,
    required this.icon,
    this.target,
    required this.refreshSeconds,
    this.color,
    this.format = 'number',
    this.aggregate,
    this.height,
  });

  /// Parse an `overview` block (map or list of maps) into reps.
  static List<OpaOverviewRep> parse(
      String appId, String appTitle, String appIcon, dynamic overview) {
    final specs = overview is List
        ? overview.whereType<Map>().toList()
        : overview is Map
            ? [overview]
            : <Map>[];
    final reps = <OpaOverviewRep>[];
    for (final spec in specs) {
      final m = spec.cast<String, dynamic>();
      final endpoint = m['endpoint']?.toString() ?? '';
      if (endpoint.isEmpty) continue;
      reps.add(OpaOverviewRep._(
        appId: appId,
        appTitle: appTitle,
        specId: m['id']?.toString(),
        type: m['type']?.toString() ?? 'stat',
        endpoint: endpoint,
        field: m['field']?.toString() ?? '',
        historyEndpoint: m['historyEndpoint']?.toString(),
        historyField: m['historyField']?.toString(),
        maxField: m['maxField']?.toString(),
        max: m['max'] is num ? (m['max'] as num).toDouble() : null,
        label: m['label']?.toString() ?? appTitle,
        icon: m['icon']?.toString() ?? appIcon,
        target: m['target']?.toString(),
        refreshSeconds: m['refreshSeconds'] is num
            ? (m['refreshSeconds'] as num).toInt().clamp(5, 3600)
            : 30,
        color: m['color']?.toString(),
        format: m['format']?.toString() ?? 'number',
        aggregate: m['aggregate']?.toString(),
        height: m['height'] is num
            ? (m['height'] as num).toInt().clamp(16, 2000)
            : null,
      ));
    }
    return reps;
  }

  /// Fetch the endpoint and extract [field]; sparkline reps also resolve
  /// their series (from [field] when it is a numeric array, otherwise via
  /// [historyEndpoint]).
  Future<void> fetch(ApiClient api) async {
    try {
      final data = await api.getJson(endpoint);
      value = extractField(data, field);
      unavailable = false;
      if (maxField != null) {
        final raw = extractField(data, maxField!);
        _maxValue = raw is num ? raw.toDouble() : null;
      }
      error = null;

      if (type == 'sparkline') {
        final direct = value is List ? _nums(value as List) : null;
        if (direct != null) {
          series = direct;
        } else if (historyEndpoint != null) {
          final hist = await api.getJson(historyEndpoint!);
          final raw = extractField(hist, historyField ?? field);
          series = raw is List ? _nums(raw) : null;
        }
      }
    } catch (e) {
      error = e.toString();
      final m = RegExp(r'HTTP (\d{3})').firstMatch(error!);
      final status = m == null ? null : int.tryParse(m.group(1)!);
      unavailable = status == 404 || status == 403;
      TendrilMeshLogger.debug('Overview rep $appId fetch failed: $e');
    }
  }

  /// Last HTML written per card region — comparing against the
  /// last-*written* string (not live innerHTML, which the browser
  /// normalizes) means a quiet poll produces zero DOM writes.
  final Map<web.Element, String> _written = {};

  /// Re-render just this card's volatile regions inside [root].
  void updateDom(web.Element root) {
    _written.removeWhere((el, _) => !el.isConnected);
    final card = root.querySelector('[data-rep="${_domKey()}"]');
    if (card == null) return;
    final viz = card.querySelector('.opa-rep-viz');
    if (viz != null) _writeRegion(viz, _vizHtml());
    final valueEl = card.querySelector('.opa-rep-value');
    if (valueEl != null) _writeRegion(valueEl, _valueHtml());
    final sub = card.querySelector('.opa-rep-sub');
    if (sub != null) _writeRegion(sub, _subHtml());
  }

  void _writeRegion(web.Element el, String html) {
    if (_written[el] == html) return;
    el.innerHTML = html.toJS;
    _written[el] = html;
  }

  String _cssEscape(String s) =>
      s.replaceAll('"', '\\"').replaceAll("'", "\\'");

  String _domKey() => '${_cssEscape(appId)}-$slot';

  /// Full card markup used by the overview grid.
  String renderCard() {
    if (unavailable) return '';
    final nav = target != null
        ? ' data-action="navigate" data-target="${_cssEscape(target!)}"'
        : '';
    final cursor = target != null ? ' opa-rep-link' : '';
    return '''
      <div class="opa-rep-card$cursor" data-rep="${_domKey()}"$nav>
        <div class="opa-rep-head">
          <span class="opa-rep-icon">${icon.isEmpty ? '📊' : icon}</span>
          <span class="opa-rep-label">${OpaDom.esc(label)}</span>
        </div>
        <div class="opa-rep-viz"${_vizStyleAttr()}>${_vizHtml()}</div>
        <div class="opa-rep-value">${_valueHtml()}</div>
        <div class="opa-rep-sub">${_subHtml()}</div>
      </div>''';
  }

  String _vizHtml() {
    if (error != null) return '<div class="opa-rep-error">⚠</div>';
    switch (type) {
      case 'sparkline':
        return _sparkline(series ?? const []);
      case 'dial':
        return _dial();
      case 'bars':
        return _bars();
      default:
        return '';
    }
  }

  /// `chrome.color` cascades through `var(--primary)` — every rep viz
  /// (sparkline/dial/bars) already reads it, so one inline custom
  /// property tints the whole card. `height` sets the viz area height.
  /// Color is sanitized to CSS-safe chars; height is an int clamp.
  String _vizStyleAttr() {
    final parts = <String>[];
    final c = color;
    if (c != null && RegExp(r'^[#a-zA-Z0-9(),.%\s-]+$').hasMatch(c)) {
      parts.add('--primary:$c');
    }
    if (height != null) parts.add('min-height:${height}px');
    return parts.isEmpty ? '' : ' style="${parts.join(';')}"';
  }

  /// Scalar for the value readout: [aggregate] reduces a list value
  /// (field returning an array), otherwise the raw num.
  num? _scalarValue() {
    final v = value;
    if (v is List && aggregate != null) {
      final nums = _nums(v);
      if (nums != null && nums.isNotEmpty) {
        return switch (aggregate) {
          'sum' => nums.reduce((a, b) => a + b),
          'avg' => nums.reduce((a, b) => a + b) / nums.length,
          'min' => nums.reduce((a, b) => a < b ? a : b),
          'max' => nums.reduce((a, b) => a > b ? a : b),
          _ => nums.last, // 'last' and anything unrecognized
        };
      }
      return null;
    }
    return v is num ? v : null;
  }

  /// Value readout honoring the spec's `format` option.
  String _fmtDisplay(num v) {
    return switch (format) {
      'compact' => _fmtCompact(v),
      'percent' => '${_fmtNum(v)}%',
      'currency' => '\$${v.toStringAsFixed(2)}',
      _ => _fmtNum(v),
    };
  }

  static String _fmtCompact(num v) {
    final abs = v.abs();
    if (abs >= 1000000) {
      return '${(v / 1000000).toStringAsPrecision(3)}M';
    }
    if (abs >= 1000) {
      return '${(v / 1000).toStringAsPrecision(3)}k';
    }
    return _fmtNum(v);
  }

  String _valueHtml() {
    if (error != null) return '—';
    if (type == 'bars') return '';
    final scalar = _scalarValue();
    if (scalar != null) return _fmtDisplay(scalar);
    final v = value;
    if (v is Map) {
      // e.g. {"active":1,"total":3} — surface a compact summary.
      final parts = v.entries
          .take(3)
          .map((e) => '${e.key}:${_fmtNum(e.value is num ? e.value as num : 0)}')
          .join(' ');
      return parts;
    }
    return v?.toString() ?? '—';
  }

  String _subHtml() {
    if (error != null) return OpaDom.esc(_shortError(error!));
    if (type == 'dial' && value is num) {
      final denom = _dialDenominator();
      if (denom != null && denom > 0) {
        return '${_fmtNum(value as num)} / ${_fmtNum(denom)}';
      }
    }
    return '';
  }

  double? _maxValue;

  double? _dialDenominator() {
    if (max != null) return max;
    return _maxValue;
  }

  String _sparkline(List<num> points) {
    if (points.isEmpty) return '<div class="opa-rep-empty">no data</div>';
    const w = 120.0, h = 36.0, pad = 2.0;
    var min = points.reduce((a, b) => a < b ? a : b);
    var max = points.reduce((a, b) => a > b ? a : b);
    if (max == min) {
      max = min + 1;
    }
    final step = points.length > 1 ? (w - pad * 2) / (points.length - 1) : 0.0;
    final coords = <String>[];
    for (var i = 0; i < points.length; i++) {
      final x = pad + i * step;
      final y = h - pad - ((points[i] - min) / (max - min)) * (h - pad * 2);
      coords.add('${x.toStringAsFixed(1)},${y.toStringAsFixed(1)}');
    }
    final line = coords.join(' ');
    final area = '$pad,${h - pad} $line ${w - pad},${h - pad}';
    final hpx = height != null ? ' style="height:${height}px"' : '';
    return '''<svg class="opa-spark"$hpx viewBox="0 0 $w $h" preserveAspectRatio="none">
      <polygon points="$area" class="opa-spark-area"/>
      <polyline points="$line" class="opa-spark-line"/>
    </svg>''';
  }

  String _dial() {
    final v = value;
    if (v is! num) return '<div class="opa-rep-empty">—</div>';
    final denom = _dialDenominator();
    if (denom == null || denom <= 0) {
      return '<div class="opa-rep-empty">—</div>';
    }
    var frac = (v / denom).clamp(0.0, 1.0);
    // Semicircle arc: circumference = π·r; show filled portion.
    const r = 34.0;
    final c = 3.14159265 * r;
    final filled = (frac * c).toStringAsFixed(1);
    return '''<svg class="opa-dial" viewBox="0 0 80 46">
      <path d="M 6 42 A $r $r 0 0 1 74 42" class="opa-dial-track"/>
      <path d="M 6 42 A $r $r 0 0 1 74 42" class="opa-dial-fill"
            stroke-dasharray="$filled ${c.toStringAsFixed(1)}"/>
    </svg>''';
  }

  String _bars() {
    final entries = _barEntries();
    if (entries.isEmpty) return '<div class="opa-rep-empty">no data</div>';
    final maxV = entries.first.$2 == 0
        ? 1.0
        : entries.first.$2.toDouble();
    final buf = StringBuffer('<div class="opa-bars">');
    for (final (label, v) in entries) {
      final pct = maxV == 0 ? 0.0 : (v / maxV * 100).clamp(0.0, 100.0);
      buf.write('''<div class="opa-bar-row">
        <span class="opa-bar-label">${OpaDom.esc(label)}</span>
        <span class="opa-bar-track"><span class="opa-bar-fill" style="width:${pct.toStringAsFixed(0)}%"></span></span>
        <span class="opa-bar-value">${_fmtNum(v)}</span>
      </div>''');
    }
    buf.write('</div>');
    return buf.toString();
  }

  /// Normalize [value] into (label, number) pairs sorted descending, top 6.
  List<(String, num)> _barEntries() {
    final v = value;
    final out = <(String, num)>[];
    if (v is Map) {
      v.forEach((k, val) {
        if (val is num) out.add((k.toString(), val));
      });
    } else if (v is List) {
      for (final item in v) {
        if (item is Map) {
          final m = item.cast<String, dynamic>();
          final label = (m['label'] ??
                  m['name'] ??
                  m['slug'] ??
                  m['page_slug'] ??
                  m['key'] ??
                  m['title'])
              ?.toString();
          num? numVal;
          for (final k in ['value', 'views', 'count', 'total', 'hits']) {
            if (m[k] is num) {
              numVal = m[k] as num;
              break;
            }
          }
          if (label != null && numVal != null) out.add((label, numVal));
        } else if (item is num) {
          out.add(('#${out.length + 1}', item));
        }
      }
    }
    out.sort((a, b) => b.$2.compareTo(a.$2));
    return out.take(6).toList();
  }

  static List<num>? _nums(List<dynamic> list) {
    final out = <num>[];
    for (final e in list) {
      if (e is num) {
        out.add(e);
      } else {
        return null;
      }
    }
    return out.isEmpty ? null : out;
  }

  /// Dot-path extraction (public for overview stat specs) with `_total`/`_items`/`_count` conveniences for
  /// paginated and content-collection payloads.
  static dynamic extractField(Map<String, dynamic> data, String path) {
    if (path.isEmpty) return data;
    // Domain-named list keys — APIs return {instances}, {orders}, {items},
    // {data} depending on the resource.
    List<dynamic>? firstList() {
      for (final k in const [
        'items', 'data', 'instances', 'orders', 'appointments', 'clients',
        'documents', 'notes', 'services', 'providers', 'results', 'records',
        'entries', 'rows',
      ]) {
        final v = data[k];
        if (v is List) return v;
      }
      return null;
    }

    if (path == '_total' || path == '_count') {
      final t = data['total'] ?? data['total_count'] ?? data['count'];
      if (t is num) return t;
      return firstList()?.length ?? 0;
    }
    if (path == '_items') {
      return firstList()?.length ?? 0;
    }
    dynamic cur = data;
    for (final part in path.split('.')) {
      if (cur is Map && cur.containsKey(part)) {
        cur = cur[part];
      } else {
        return null;
      }
    }
    return cur;
  }

  static String _fmtNum(num v) {
    if (v is int || v == v.roundToDouble()) return v.toInt().toString();
    return v.toStringAsPrecision(3);
  }

  static String _shortError(String e) {
    final i = e.indexOf('HTTP');
    if (i >= 0) return e.substring(i).split('\n').first;
    return e.length > 40 ? '${e.substring(0, 40)}…' : e;
  }
}

/// Read `overview` specs for every permitted, non-hidden dashboard app
/// from the site config. Returns an empty list when the config service is
/// unavailable (e.g. tests).
List<OpaOverviewRep> collectOverviewReps() {
  try {
    final config = locator
        .get<ConfigService>()
        .cachedConfig
        .dashboard;
    final apps = config['apps'];
    if (apps is! Map) return const [];

    PermissionService? permissions;
    AuthService? auth;
    WidgetVisibilityService? visibility;
    try {
      permissions = locator.get<PermissionService>();
      auth = locator.get<AuthService>();
    } catch (_) {}
    try {
      visibility = locator.get<WidgetVisibilityService>();
    } catch (_) {}

    final reps = <OpaOverviewRep>[];
    apps.forEach((id, appData) {
      if (appData is! Map || appData['overview'] == null) return;
      final key = id.toString();

      // Role permissions gate first — same rule as widget mounting.
      if (permissions != null) {
        try {
          if (!permissions.canAccessSection(key, auth?.userRole)) return;
        } catch (_) {}
      }
      // Per-user hidden widgets hide their representative too.
      if (visibility != null && visibility.isHidden(key)) return;

      final content = appData['content'] is Map
          ? (appData['content'] as Map).cast<String, dynamic>()
          : <String, dynamic>{};
      final parsed = OpaOverviewRep.parse(
        key,
        content['title']?.toString() ?? key,
        content['icon']?.toString() ?? '',
        appData['overview'],
      );
      for (var i = 0; i < parsed.length; i++) {
        parsed[i].slot = i;
        // Register every rep for the customize picker, hidden or not.
        visibility?.registerRep(
            parsed[i].repId, '${parsed[i].appTitle} — ${parsed[i].label}');
      }
      // Hidden reps stay in the list — the view filters them at render
      // time and skips their fetches, so toggling takes effect without a
      // full reload.
      reps.addAll(parsed);
    });
    return reps;
  } catch (e) {
    TendrilMeshLogger.debug('Overview reps unavailable: $e');
    return const [];
  }
}
