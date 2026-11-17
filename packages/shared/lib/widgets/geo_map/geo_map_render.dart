import 'package:trellis_shared/trellis_shared.dart';
import 'package:web/web.dart';

/// `geo_map` dashboard widget (H.3 primitive 8, client half).
///
/// Fetches `/api/geo/features` (optionally `?collection=` from the
/// widget config) and renders an equirectangular SVG: points as
/// dots, LineString/MultiLineString as strokes, Polygon/MultiPolygon
/// rings as outlines. Marker labels come from `properties.name` or
/// `properties.label` when present.
HTMLDivElement initializeGeoMapRenderer(Map<String, dynamic> config) {
  final width = config['width'] != null ? '${config['width']}px' : '100%';
  final height = config['height'] != null ? '${config['height']}px' : '320px';
  final collection = config['collection']?.toString();

  final styleResolver = locator.get<StyleResolver>();
  final resolvedStyles =
      styleResolver.resolveStyles(config['styles'] as Map<String, dynamic>?);
  final styleClassName = styleResolver.generateClassName(resolvedStyles);

  final card = document.createElement('div') as HTMLDivElement;
  card.className = 'trellis-widget-card geo-map-card $styleClassName';
  card.style.width = width;
  card.style.height = height;
  card.style.position = 'relative';
  card.style.overflow = 'hidden';

  final svgNs = 'http://www.w3.org/2000/svg';
  final svg = SVGSVGElement();
  svg.setAttribute('width', '100%');
  svg.setAttribute('height', '100%');
  svg.setAttribute('viewBox', '0 0 100 100');
  svg.setAttribute('preserveAspectRatio', 'xMidYMid meet');
  svg.style.display = 'block';
  card.appendChild(svg);

  final status = document.createElement('div') as HTMLDivElement;
  status.className = 'content-item-meta';
  status.style.position = 'absolute';
  status.style.inset = '0';
  status.style.display = 'flex';
  status.style.alignItems = 'center';
  status.style.justifyContent = 'center';
  status.textContent = 'Loading map…';
  card.appendChild(status);

  _load(svg, svgNs, status, collection);

  return card;
}

Future<void> _load(SVGSVGElement svg, String svgNs, HTMLDivElement status,
    String? collection) async {
  try {
    final client = locator.get<ApiClient>();
    final endpoint = collection != null && collection.isNotEmpty
        ? '/api/geo/features?collection=${Uri.encodeComponent(collection)}'
        : '/api/geo/features';
    final body = await client.getJson(endpoint);
    final features = (body['features'] as List? ?? [])
        .cast<Map<String, dynamic>>();
    if (features.isEmpty) {
      status.textContent = 'No geo features.';
      return;
    }
    status.remove();
    _draw(svg, svgNs, features);
  } catch (e) {
    status.textContent = 'Map unavailable.';
  }
}

void _draw(SVGSVGElement svg, String svgNs, List<Map<String, dynamic>> features) {
  // Collect all coordinate samples for the bounding box.
  final samples = <List<double>>[];
  for (final f in features) {
    _collect((f['geojson'] as Map?)?['coordinates'], samples);
  }
  if (samples.isEmpty) {
    return;
  }
  var minLng = 180.0, maxLng = -180.0, minLat = 90.0, maxLat = -90.0;
  for (final s in samples) {
    if (s[0] < minLng) minLng = s[0];
    if (s[0] > maxLng) maxLng = s[0];
    if (s[1] < minLat) minLat = s[1];
    if (s[1] > maxLat) maxLat = s[1];
  }
  // Guard degenerate bboxes (single point / vertical line).
  if ((maxLng - minLng).abs() < 1e-9) {
    minLng -= 0.01;
    maxLng += 0.01;
  }
  if ((maxLat - minLat).abs() < 1e-9) {
    minLat -= 0.01;
    maxLat += 0.01;
  }
  final spanLng = maxLng - minLng;
  final spanLat = maxLat - minLat;
  // Uniform equirectangular scale fitted into the padded viewBox.
  final scale = spanLng >= spanLat ? 92 / spanLng : 92 / spanLat;
  final offX = (100 - spanLng * scale) / 2;
  final offY = (100 - spanLat * scale) / 2;
  double X(double lng) => offX + (lng - minLng) * scale;
  double Y(double lat) => 100 - offY - (lat - minLat) * scale;

  void append(SVGElement el) => svg.appendChild(el);

  for (final f in features) {
    final geo = (f['geojson'] as Map?) ?? const {};
    final type = geo['type']?.toString() ?? '';
    final props = (f['properties'] as Map?)?.cast<String, dynamic>() ?? const {};
    final label = (props['name'] ?? props['label'])?.toString();

    switch (type) {
      case 'Point':
        final c = _coord(geo['coordinates']);
        if (c == null) continue;
        final dot = SVGCircleElement();
        dot.setAttribute('cx', '${X(c[0])}');
        dot.setAttribute('cy', '${Y(c[1])}');
        dot.setAttribute('r', '1.6');
        dot.setAttribute('fill', '#4af626');
        append(dot);
        if (label != null) {
          append(_text(svgNs, X(c[0]) + 2, Y(c[1]), label));
        }
      case 'LineString' || 'MultiLineString':
        final pts = _lines(geo['coordinates'], X, Y);
        for (final line in pts) {
          append(_polyline(svgNs, line));
        }
      case 'Polygon' || 'MultiPolygon':
        final rings = _rings(geo['coordinates'], X, Y);
        for (final ring in rings) {
          append(_polyline(svgNs, ring, closed: true));
        }
    }
  }
}

void _collect(dynamic node, List<List<double>> out) {
  if (node is! List) return;
  if (node.length >= 2 && node[0] is num && node[1] is num) {
    out.add([(node[0] as num).toDouble(), (node[1] as num).toDouble()]);
    return;
  }
  for (final child in node) {
    _collect(child, out);
  }
}

/// GeoJSON coords are [lng, lat]; returns [lng, lat] pairs.
List<List<double>>? _coordList(dynamic node) {
  if (node is! List) return null;
  final out = <List<double>>[];
  void walk(dynamic n) {
    if (n is! List) return;
    if (n.length >= 2 && n[0] is num && n[1] is num) {
      out.add([(n[0] as num).toDouble(), (n[1] as num).toDouble()]);
      return;
    }
    for (final c in n) {
      walk(c);
    }
  }
  walk(node);
  return out;
}

List<double>? _coord(dynamic c) {
  if (c is! List || c.length < 2) return null;
  return [(c[0] as num).toDouble(), (c[1] as num).toDouble()];
}

List<List<List<double>>> _lines(
    dynamic coords, double Function(double) X, double Function(double) Y) {
  final flat = _coordList(coords) ?? [];
  // MultiLineString nests arrays; flatten treats each contiguous run —
  // for rendering purposes a single path per top-level line is fine,
  // so we just return the flat path when coords is a LineString.
  if (coords is List && coords.isNotEmpty && coords[0] is List && coords[0].isNotEmpty && coords[0][0] is num) {
    return [flat.map((p) => [X(p[0]), Y(p[1])]).toList()];
  }
  // MultiLineString: split on nesting depth — approximate by returning
  // all points as one path is wrong; instead group by sub-array length.
  final groups = <List<List<double>>>[];
  for (final part in (coords as List)) {
    final g = _coordList(part) ?? [];
    if (g.isNotEmpty) {
      groups.add(g.map((p) => [X(p[0]), Y(p[1])]).toList());
    }
  }
  return groups.isEmpty && flat.isNotEmpty
      ? [flat.map((p) => [X(p[0]), Y(p[1])]).toList()]
      : groups;
}

List<List<List<double>>> _rings(
    dynamic coords, double Function(double) X, double Function(double) Y) {
  // Polygon: [ring, hole...]; MultiPolygon: [[ring...],[ring...]]
  final rings = <List<List<double>>>[];
  void addRing(dynamic ringCoords) {
    final pts = _coordList(ringCoords) ?? [];
    if (pts.isNotEmpty) {
      rings.add(pts.map((p) => [X(p[0]), Y(p[1])]).toList());
    }
  }

  if (coords is! List || coords.isEmpty) return rings;
  final first = coords[0];
  final isMulti = first is List && first.isNotEmpty && first[0] is List;
  if (isMulti) {
    for (final poly in coords) {
      if (poly is! List) continue;
      for (final ring in poly) {
        addRing(ring);
      }
    }
  } else {
    for (final ring in coords) {
      addRing(ring);
    }
  }
  return rings;
}

SVGPolylineElement _polyline(String svgNs, List<List<double>> points,
    {bool closed = false}) {
  final pl = SVGPolylineElement();
  final pts = points.map((p) => '${p[0]},${p[1]}').join(' ');
  pl.setAttribute('points', closed && points.isNotEmpty
      ? '$pts ${points.first[0]},${points.first[1]}'
      : pts);
  pl.setAttribute('fill', 'none');
  pl.setAttribute('stroke', '#58a6ff');
  pl.setAttribute('stroke-width', '0.4');
  pl.setAttribute('stroke-linejoin', 'round');
  return pl;
}

SVGTextElement _text(String svgNs, double x, double y, String label) {
  final t = SVGTextElement();
  t.setAttribute('x', '$x');
  t.setAttribute('y', '$y');
  t.setAttribute('font-size', '3');
  t.setAttribute('fill', '#e6edf3');
  t.textContent = label;
  return t;
}
