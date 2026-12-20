library tendrilmesh_shared.presentation.sections.feed_list;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart';
import '../../application/services/realtime_service.dart';
import '../../application/services/service_locator.dart';
import '../../domain/entities/section.dart';
import '../../domain/value_objects/design_tokens.dart';
import '../../infrastructure/api_client.dart';
import '../../infrastructure/logger.dart';
import '../../widgets/widget_lifecycle.dart';
import 'client_portal_common.dart' show nodeApiClient;
import 'comments_section.dart';

/// Unified content feed — faithful port of PerilRavine's FeedIndex.vue.
/// Fetches every configured collection, renders type-filterable tile
/// cards (aspect-video media, type badge, mono meta/title/excerpt,
/// "Read →"), and appends the LiveStats telemetry box.
///
/// Content options:
///   title       — optional heading above the filters
///   collections — map of collection → {label, path, plural} overrides;
///                 defaults cover blog/gallery/events/songs/projects/merch.
Element renderFeedListSection(
    Section section, DesignTokens? designTokens) {
  final container = document.createElement('div');
  container.className = 'feed-list';

  final content = section.content is Map
      ? (section.content as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  final client = nodeApiClient();
  if (client == null) return container;

  // collection → presentation metadata (mirrors getTypeLabel/getTypeColor/
  // getTypeIcon in FeedIndex.vue).
  final defaults = <String, _FeedType>{
    'blog': const _FeedType(
        label: 'Blog Post', chip: 'Blogs', icon: '📝', path: '/blog'),
    'gallery': const _FeedType(
        label: 'Gallery', chip: 'Galleries', icon: '🖼️', path: '/gallery'),
    'events': const _FeedType(
        label: 'Event', chip: 'Events', icon: '📅', path: '/events'),
    'songs': const _FeedType(
        label: 'Song', chip: 'Songs', icon: '🎵', path: '/songs'),
    'projects': const _FeedType(
        label: 'Project', chip: 'Projects', icon: '🚀', path: '/projects'),
    'merch': const _FeedType(
        label: 'Merch', chip: 'Merch', icon: '🛍️', path: '/merch'),
    'statuses': const _FeedType(
        label: 'Status', chip: 'Statuses', icon: '💬', path: ''),
  };

  final configured = content['collections'] is Map
      ? (content['collections'] as Map).cast<String, dynamic>()
      : <String, dynamic>{};

  final sources = <String, _FeedType>{
    for (final entry in defaults.entries)
      entry.key: configured[entry.key] is Map
          ? _FeedType(
              label: '${(configured[entry.key] as Map)['label'] ?? entry.value.label}',
              chip: '${(configured[entry.key] as Map)['chip'] ?? entry.value.chip}',
              icon: '${(configured[entry.key] as Map)['icon'] ?? entry.value.icon}',
              path: '${(configured[entry.key] as Map)['path'] ?? entry.value.path}',
            )
          : entry.value,
  };

  final title = (content['title'] ?? '').toString();
  if (title.isNotEmpty) {
    final heading = document.createElement('h2') as HTMLElement
      ..className = 'feed-title'
      ..textContent = title;
    container.appendChild(heading);
  }

  // Filter chips — "All" plus one per collection.
  final filters = document.createElement('div') as HTMLElement
    ..className = 'feed-filters';
  container.appendChild(filters);

  final grid = document.createElement('div') as HTMLElement
    ..className = 'feed-grid';
  container.appendChild(grid);

  String? activeFilter;

  final items = <_FeedItem>[];

  /// 'loading' | 'ready' | 'error' — drives the empty-state copy so a
  /// total fetch failure doesn't masquerade as "still loading".
  String feedStatus = 'loading';

  // Reconcile state: rendered tiles are kept by 'type:slug' so live
  // updates reposition/insert/remove individual tiles instead of
  // repainting the whole grid (preserves open comment panels etc.).
  final rendered = <String, Element>{};
  final signatures = <String, String>{};
  List<String> lastOrder = const [];
  Element? emptyNote;

  // Roll-in animation is for live updates only — the first paint must
  // not animate every tile (that's the flash on page load / re-render).
  var hasLoaded = false;

  String itemKey(_FeedItem i) => '${i.type}:${i.slug}';
  String itemSignature(_FeedItem i) =>
      '${i.title}|${i.excerpt}|${i.date}|${i.image}|${i.url}|'
      '${i.context}|${i.sortKey}';

  // Optional avatar floated on status tiles — site-configured via the
  // `statusAvatar` content key; omitted entirely when unset so nodes
  // without a brand avatar don't 404 a hardcoded path.
  final statusAvatar = (content['statusAvatar'] ?? '').toString();

  Element buildTile(_FeedItem item) => item.type == 'statuses'
      ? _statusTile(item, statusAvatar)
      : _tile(item, sources[item.type]!);

  void syncGrid() {
    emptyNote?.remove();
    emptyNote = null;

    // Newest first.
    final visible = (activeFilter == null
            ? List<_FeedItem>.of(items)
            : items.where((i) => i.type == activeFilter).toList())
      ..sort((a, b) => b.sortKey.compareTo(a.sortKey));

    if (items.isEmpty) {
      for (final el in rendered.values) {
        el.remove();
      }
      rendered.clear();
      signatures.clear();
      lastOrder = const [];
      emptyNote = document.createElement('p') as HTMLElement
        ..className = 'feed-empty'
        ..textContent = switch (feedStatus) {
          'error' => 'Feed unavailable — please try again later.',
          'ready' => 'No posts yet.',
          _ => 'Loading feed...',
        };
      grid.appendChild(emptyNote!);
      return;
    }
    if (visible.isEmpty) {
      // Filtered to nothing — detach tiles but keep them (and their
      // state) so switching filters restores them instantly.
      for (final el in rendered.values) {
        el.remove();
      }
      lastOrder = const [];
      emptyNote = document.createElement('p') as HTMLElement
        ..className = 'feed-empty'
        ..textContent = 'No content found.';
      grid.appendChild(emptyNote!);
      return;
    }

    // Drop tiles whose item was deleted.
    final keys = visible.map(itemKey).toSet();
    for (final k in rendered.keys.where((k) => !keys.contains(k)).toList()) {
      rendered.remove(k)!.remove();
      signatures.remove(k);
    }

    // Rebuild only tiles whose content signature changed — unchanged
    // tiles keep their DOM node (and any in-flight animation state).
    var rebuilt = false;
    for (final item in visible) {
      final k = itemKey(item);
      final sig = itemSignature(item);
      final el = rendered[k];
      if (el == null || signatures[k] != sig) {
        el?.remove();
        final fresh = buildTile(item);
        if (hasLoaded) {
          fresh.classList.add('live-update');
          // The class must not linger — reparenting a node re-triggers
          // the animation, which is what made the feed glitch on poll.
          fresh.addEventListener(
              'animationend',
              ((Event _) => fresh.classList.remove('live-update')).toJS,
              {'once': true}.jsify() as JSAny);
        }
        rendered[k] = fresh;
        signatures[k] = sig;
        rebuilt = true;
      }
    }

    // Touch the DOM only when order or content actually changed —
    // appendChild re-parents (and re-animates) every tile it touches.
    final order = [for (final i in visible) itemKey(i)];
    final orderChanged = order.length != lastOrder.length ||
        [for (var i = 0; i < order.length; i++) order[i] != lastOrder[i]]
            .contains(true);
    if (orderChanged || rebuilt) {
      for (final item in visible) {
        grid.appendChild(rendered[itemKey(item)]!);
      }
      lastOrder = order;
    }
    hasLoaded = true;
  }

  void paintFilters() {
    filters.textContent = '';
    void chip(String? key, String label) {
      final btn = document.createElement('button') as HTMLButtonElement
        ..className =
            'feed-chip${activeFilter == key ? ' feed-chip-active' : ''}'
        ..textContent = label;
      btn.onClick.listen((_) {
        activeFilter = key;
        paintFilters();
        syncGrid();
      });
      filters.appendChild(btn);
    }

    chip(null, 'All');
    for (final source in sources.entries) {
      chip(source.key, source.value.chip);
    }
  }

  /// Refetch every feed collection and reconcile the grid — used for the
  /// initial load, live-update broadcasts, and the no-socket poll fallback.
  Future<void> refreshFeed() async {
    final next = <_FeedItem>[];
    var succeeded = 0;
    await Future.wait(sources.entries.map((source) async {
      try {
        final data = await client.getJson('/content/${source.key}');
        final list = data['items'] ?? data['data'] ?? data['list'];
        if (list is! List) return;
        succeeded++;
        for (final raw in list) {
          if (raw is! Map) continue;
          final item = _FeedItem.fromJson(
              raw.cast<String, dynamic>(), source.key, source.value);
          if (item != null) next.add(item);
        }
      } catch (e) {
        TendrilMeshLogger.error('feed fetch failed: ${source.key}', e);
      }
    }));
    items
      ..clear()
      ..addAll(next);
    feedStatus =
        (next.isEmpty && succeeded == 0) ? 'error' : 'ready';
    syncGrid();
  }

  unawaited(refreshFeed());

  // Live updates: matching content.updated broadcasts refetch the feed
  // and the reconciler slides new/edited tiles into sorted position.
  // Poll fallback keeps it fresh when no Reverb socket is live.
  liveUpdateWidget(container as HTMLElement, 'feed-live',
      livePrefixes: {'/api/content/', ...sources.keys},
      tick: refreshFeed);
  try {
    final realtime = locator.get<RealtimeService>();
    // Always armed but dormant while the socket is live — broadcasts
    // already refresh the feed; the timer only fires when the
    // realtime transport is down (or drops mid-session).
    late final Timer pollTimer;
    pollTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!container.isConnected) {
        pollTimer.cancel();
        return;
      }
      if (realtime.isLive || document.hidden) return;
      unawaited(refreshFeed());
    });
    onWidgetRemoved(container, pollTimer.cancel);
  } catch (_) {
    // No RealtimeService registered (isolated tests) — initial load only.
  }

  // LiveStats telemetry box — port of LiveStats.vue.
  final stats = _liveStats(client);
  container.appendChild(stats);

  paintFilters();
  syncGrid();
  return container;
}

class _FeedType {
  final String label;
  final String chip;
  final String icon;
  final String path;
  const _FeedType(
      {required this.label,
      required this.chip,
      required this.icon,
      required this.path});
}

class _FeedItem {
  final String type;
  final String slug;
  final String title;
  final String excerpt;
  final String date;
  final String? image;
  final String? url;
  final String context;
  final int sortKey;

  const _FeedItem({
    required this.type,
    required this.slug,
    required this.title,
    required this.excerpt,
    required this.date,
    required this.image,
    required this.url,
    required this.context,
    required this.sortKey,
  });

  static _FeedItem? fromJson(
      Map<String, dynamic> item, String type, _FeedType meta) {
    final m = item['metadata'] is Map
        ? (item['metadata'] as Map).cast<String, dynamic>()
        : <String, dynamic>{};

    String pick(List<String> keys) {
      for (final k in keys) {
        final v = item[k] ?? m[k];
        if (v != null && '$v'.isNotEmpty) return '$v';
      }
      return '';
    }

    final title = pick(['title', 'name']);
    final slug = pick(['slug', 'id']);
    final date = pick(['date', 'start_date', 'published_at', 'year', 'created_at']);
    final body = pick(['body']);

    // Status posts have no title — first body line, capped at 100 chars,
    // matching StatusPost::getTitleAttribute in the original app.
    var displayTitle = title;
    if (displayTitle.isEmpty && body.isNotEmpty) {
      final firstLine = body.split('\n').first;
      displayTitle =
          firstLine.length <= 100 ? firstLine : firstLine.substring(0, 100);
    }
    if (displayTitle.isEmpty) return null;
    final imageKeys = [
      'image', 'imageUrl', 'image_url', 'featured_image', 'thumbnail',
      'cover', 'artwork',
    ];
    final image = pick(imageKeys).isNotEmpty
        ? pick(imageKeys)
        : (m['image']?.toString() ?? '');

    // Meta-row context (left side) — mirrors the Vue meta logic loosely:
    // venue for events, artist/album for songs, price for merch.
    final context = switch (type) {
      'events' => pick(['venue']),
      'songs' => pick(['artist', 'album']),
      'merch' => pick(['price']),
      _ => '',
    };

    return _FeedItem(
      type: type,
      slug: slug,
      title: displayTitle,
      excerpt: pick(['excerpt', 'description', 'tagline', 'body']),
      date: date,
      image: image.isEmpty ? null : image,
      url: slug.isEmpty ? null : '${meta.path}/$slug',
      context: context,
      // Most-recently-modified wins: the server stamps updated_at on every
      // write; fall back to parsing the display date for older payloads.
      sortKey: _modifiedKey(item) ?? _dateSortKey(date),
    );
  }
}

/// Timestamp of last modification when the API exposes it (content_items
/// columns surface as top-level `updated_at`). Returns null when absent.
int? _modifiedKey(Map<String, dynamic> item) {
  for (final k in ['updated_at', 'modified_at', 'edited_at']) {
    final v = item[k];
    if (v is String && v.isNotEmpty) {
      final t = DateTime.tryParse(v.replaceFirst(' ', 'T'));
      if (t != null) return t.millisecondsSinceEpoch;
    }
  }
  return null;
}

/// Parse the human date formats content actually uses ("Nov 2026",
/// "Mar 15 2024", "15 Mar 2024", "2024", ISO) into a sortable timestamp.
/// Unparseable/missing dates sort last (0).
int _dateSortKey(String raw) {
  var s = raw.trim();
  if (s.isEmpty) return 0;

  // "Nov 9, 2026, 1:49 AM" → drop the trailing time; the date part
  // matches the patterns below.
  final timed = RegExp(r'^(.*?),\s*\d{1,2}:\d{2}\s*(?:[AaPp][Mm])?$')
      .firstMatch(s);
  if (timed != null) s = timed.group(1)!.trim();

  final direct = DateTime.tryParse(s);
  if (direct != null) return direct.millisecondsSinceEpoch;

  const months = {
    'jan': 1, 'january': 1, 'feb': 2, 'february': 2, 'mar': 3, 'march': 3,
    'apr': 4, 'april': 4, 'may': 5, 'jun': 6, 'june': 6, 'jul': 7,
    'july': 7, 'aug': 8, 'august': 8, 'sep': 9, 'sept': 9, 'september': 9,
    'oct': 10, 'october': 10, 'nov': 11, 'november': 11, 'dec': 12,
    'december': 12,
  };

  // "Nov 2026" / "November 2024"
  var m = RegExp(r'^([A-Za-z]+)\s+(\d{4})$').firstMatch(s);
  if (m != null) {
    final mo = months[m.group(1)!.toLowerCase()];
    if (mo != null) {
      return DateTime(int.parse(m.group(2)!), mo).millisecondsSinceEpoch;
    }
  }
  // "Mar 15 2024" / "March 15, 2024"
  m = RegExp(r'^([A-Za-z]+)\s+(\d{1,2}),?\s+(\d{4})$').firstMatch(s);
  if (m != null) {
    final mo = months[m.group(1)!.toLowerCase()];
    if (mo != null) {
      return DateTime(int.parse(m.group(3)!), mo, int.parse(m.group(2)!))
          .millisecondsSinceEpoch;
    }
  }
  // "15 Mar 2024"
  m = RegExp(r'^(\d{1,2})\s+([A-Za-z]+)\s+(\d{4})$').firstMatch(s);
  if (m != null) {
    final mo = months[m.group(2)!.toLowerCase()];
    if (mo != null) {
      return DateTime(int.parse(m.group(3)!), mo, int.parse(m.group(1)!))
          .millisecondsSinceEpoch;
    }
  }
  // "2024" / "2024-03" / "2024/03"
  m = RegExp(r'^(\d{4})(?:[/\-.](\d{1,2}))?$').firstMatch(s);
  if (m != null) {
    return DateTime(int.parse(m.group(1)!), int.parse(m.group(2) ?? '1'))
        .millisecondsSinceEpoch;
  }
  return 0;
}

/// One feed tile — mirrors the Vue card: media area with type badge,
/// meta row, mono title, clamped excerpt, "Read →".
Element _tile(_FeedItem item, _FeedType meta) {
  final Element tile;
  if (item.url != null) {
    tile = (document.createElement('a') as HTMLAnchorElement)
      ..href = item.url!;
  } else {
    tile = document.createElement('div');
  }
  tile.className = 'feed-tile';

  // Media: image or themed icon placeholder (aspect-video).
  final media = document.createElement('div') as HTMLElement
    ..className = 'feed-media';
  if (item.image != null) {
    final img = document.createElement('img') as HTMLImageElement
      ..src = item.image!
      ..alt = item.title
      ..loading = 'lazy';
    media.appendChild(img);
  } else {
    media.appendChild(document.createElement('span') as HTMLElement
      ..className = 'feed-type-icon feed-type-${item.type}'
      ..textContent = meta.icon);
  }
  media.appendChild(document.createElement('span') as HTMLElement
    ..className = 'feed-badge feed-badge-${item.type}'
    ..textContent = meta.label);
  tile.appendChild(media);

  final body = document.createElement('div') as HTMLElement
    ..className = 'feed-body';

  final metaRow = document.createElement('div') as HTMLElement
    ..className = 'feed-meta';
  metaRow.appendChild(document.createElement('span') as HTMLElement
    ..className = 'feed-meta-context'
    ..textContent = item.context);
  metaRow.appendChild(document.createElement('span') as HTMLElement
    ..textContent = item.date);
  body.appendChild(metaRow);

  body.appendChild(document.createElement('h3') as HTMLElement
    ..className = 'feed-title'
    ..textContent = item.title);

  if (item.excerpt.isNotEmpty) {
    body.appendChild(document.createElement('p') as HTMLElement
      ..className = 'feed-excerpt'
      ..textContent = item.excerpt);
  }

  if (item.url != null) {
    body.appendChild(document.createElement('span') as HTMLElement
      ..className = 'feed-read'
      ..textContent = 'Read →');
  }

  tile.appendChild(body);
  return tile;
}

/// Telemetry box — port of LiveStats.vue; GET /api/stats.
Element _liveStats(ApiClient client) {
  final box = document.createElement('div') as HTMLElement
    ..className = 'live-stats';
  box.appendChild(document.createElement('div') as HTMLElement
    ..className = 'live-stats-header'
    ..textContent = '// TELEMETRY_STREAM ACTIVE //');

  final rows = <String, HTMLElement>{};
  for (final label in [
    'TOTAL_LOGGED_HITS',
    'UNIQUE_RESOLVED_NODES',
    'ACTIVE_CONNECTIONS',
  ]) {
    final row = document.createElement('div') as HTMLElement
      ..className = 'live-stats-row';
    row.appendChild(document.createTextNode('$label: '));
    final value = document.createElement('span') as HTMLElement
      ..className = 'live-stats-value'
      ..textContent = 'LOADING...';
    row.appendChild(value);
    rows[label] = value;
    box.appendChild(row);
  }

  Future<void> fetch() async {
    try {
      final data = await client.getJson('/stats');
      void set(String label, Object? v) {
        final el = rows[label];
        final s = '${v ?? 0}';
        if (el != null && el.textContent != s) el.textContent = s;
      }

      set('TOTAL_LOGGED_HITS', data['total_hits']);
      set('UNIQUE_RESOLVED_NODES', data['unique_nodes']);
      set('ACTIVE_CONNECTIONS', data['active_connections']);
    } catch (e) {
      TendrilMeshLogger.error('live stats fetch failed', e);
      for (final v in rows.values) {
        if (v.textContent != 'OFFLINE') v.textContent = 'OFFLINE';
      }
    }
  }

  unawaited(fetch());

  // Self-cleaning refresh: the section has no destroy lifecycle, so the
  // timer cancels itself once the box leaves the DOM (page re-render).
  // /stats has no broadcast channel, so polling is the only transport —
  // but at a slow cadence that skips hidden tabs, keeping request volume
  // low on connection-sensitive hosts.
  late final Timer timer;
  timer = Timer.periodic(const Duration(seconds: 60), (_) {
    if (!box.isConnected) {
      timer.cancel();
      return;
    }
    if (document.hidden) return;
    unawaited(fetch());
  });

  return box;
}

/// Status card — port of the status branch in FeedIndex.vue: full-width
/// orange-bordered card, 💬 badge, optional site avatar floated in the
/// body, and an expandable comments panel.
Element _statusTile(_FeedItem item, [String avatarUrl = '']) {
  final card = document.createElement('div') as HTMLElement
    ..className = 'feed-status';

  final inner = document.createElement('div') as HTMLElement
    ..className = 'feed-status-inner';

  final head = document.createElement('div') as HTMLElement
    ..className = 'feed-status-head';
  head.appendChild(document.createElement('span') as HTMLElement
    ..className = 'feed-status-icon'
    ..textContent = '💬');
  head.appendChild(document.createElement('span') as HTMLElement
    ..className = 'feed-status-label'
    ..textContent = 'Status');
  head.appendChild(document.createElement('span') as HTMLElement
    ..className = 'feed-status-date'
    ..textContent = item.date);
  inner.appendChild(head);

  final body = document.createElement('p') as HTMLElement
    ..className = 'feed-status-body'
    ..textContent = item.excerpt;
  if (avatarUrl.isNotEmpty) {
    final avatar = document.createElement('img') as HTMLImageElement
      ..className = 'feed-status-avatar'
      ..src = avatarUrl
      ..alt = ''
      ..loading = 'lazy';
    // Avatar must precede the text node visually — prepend instead.
    body.insertBefore(avatar, body.firstChild);
  }
  inner.appendChild(body);

  // Attached media (statuses store it in the item `image` field).
  if (item.image != null && item.image!.isNotEmpty) {
    inner.appendChild(document.createElement('img') as HTMLImageElement
      ..className = 'feed-status-image'
      ..src = item.image!
      ..alt = ''
      ..loading = 'lazy');
  }

  final commentsHost = document.createElement('div') as HTMLElement
    ..className = 'feed-status-comments'
    ..style.display = 'none';
  final toggle = document.createElement('button') as HTMLButtonElement
    ..className = 'feed-status-toggle'
    ..type = 'button'
    ..textContent = '▸ Show comments';
  var open = false;
  toggle.onClick.listen((_) {
    open = !open;
    commentsHost.style.display = open ? '' : 'none';
    toggle.textContent = open ? '▾ Hide comments' : '▸ Show comments';
    if (open && commentsHost.children.length == 0 && item.slug.isNotEmpty) {
      commentsHost.appendChild(renderCommentsSection(
        Section.fromJson({
          'id': 'feed-status-comments-${item.slug}',
          'type': 'comments',
          'config': <String, dynamic>{},
          'content': <String, dynamic>{
            'collection': 'statuses',
            'slug': item.slug,
            'title': 'Comments',
          },
        }),
        null,
      ));
    }
  });
  inner.appendChild(toggle);
  card.appendChild(inner);
  card.appendChild(commentsHost);
  return card;
}
