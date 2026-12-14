# Frontend Dart audit — standards & checklist

Working spec for the upcoming Dart audit. Every widget, section, and OPA
screen is checked against this list; findings get fixed or ticketed.

## Architectural standards

1. **Layered structure** — `domain/` (entities, value objects, pure
   logic), `application/` (services, ports), `infrastructure/` (HTTP, WS,
   storage adapters), `presentation/` (widgets, sections). No
   infrastructure imports in domain; no `package:web` outside
   infrastructure/presentation.
2. **HTML lives in templates, not Dart.** Widgets render server-fetched
   (or bundled-fallback) templates — see `widgets/templates/`
   (`TemplateWidget`, `TemplateService`, `bundled_templates.dart`).
   *New expectation:* services that produce display fragments (e.g. a
   village journal entry injected as a new line) should render through
   cached **mini-templates** — fetch once, cache, inject data — rather
   than building DOM strings in Dart.
3. **No gratuitous redraws.** Re-render only on data change or layout
   change. Polling updates mutate the DOM/targeted nodes; full section
   re-renders are for structural changes only. **Lists append**: a feed
   that gains an item inserts the new row — it does not rebuild the
   list (see `village_journal_section` for the diff-by-key pattern).
4. **Standardized transports.** All network I/O goes through the shared
   clients (`ApiClient`, `WebSocketClient`/`ReverbClient`,
   `service_locator.dart` services). No ad-hoc `HttpRequest`/`webSocket`
   calls inside widgets.
5. **No overlapping responsibilities.** A widget renders its template
   and wires its declared hooks; it does not also fetch, transform, and
   re-render data that a service should own. One function, one job.
6. **Documentation.** Public classes/methods carry doc comments
   explaining contract and layer; non-obvious decisions get a why-note.

## Per-surface checklist

For each section renderer, OPA view, and shared widget:

- [ ] Serves its declared purpose only (no smuggled extra behavior)
- [ ] Renders correctly end-to-end against a live node
- [ ] Template-driven where it produces markup (or justified exception)
- [ ] Subscribes only to the channels it needs; unsubscribes on dispose
- [ ] Handles missing/failed data gracefully (empty state, not crash)
- [ ] Stylistically uniform with siblings (tendrilmesh.css classes, ui_kit)
- [ ] No dead code, no duplicated helpers that exist elsewhere

## Inventory

Sections: `presentation/sections/` (~85 renderers, registered in
`section_registry.dart`). OPA views: `presentation/opa/views/`.
Shared widgets: `widgets/` (templates/, social/, village/, log_viewer/…).
Dashboard surfaces: `apps/{frontend,dashboard,domicile,office}/lib/`.

## Inventory scan (first pass)

~85 section renderers, 15 OPA views, ~20 shared widget modules,
~20k lines in `presentation/sections/` alone. Largest files:
`village_render.dart` (3.6k), `template_widget.dart` (1.4k),
`village_map_section.dart` (1.3k), `site_view.dart` (1.3k),
`availability_view.dart` (1k), `village_service.dart` (1k).

Automated flags:

- **RAW-NET — FIXED**: `village_social_widget.dart` no longer owns
  transport. The session + XHR + refresh-replay logic moved to
  `infrastructure/village_node_client.dart` (`VillageNodeClient` +
  `VillageApiError`), one instance per selected village node. The
  widget keeps node discovery (`/admin/village/nodes` via locator
  `ApiClient`) and rendering only. This was the last raw-XHR
  offender in `lib/`.
- **innerHTML**: 19 sections + several widgets build HTML strings in
  Dart. Legitimate where the string comes from `TemplateRenderer`
  (template output); violations where markup literals live in Dart —
  each needs case-by-case review (bio_page, body, tabbed_content,
  price_tiers, retro_desktop, content_view, opa_view_render…).
- **Redraws — template_widget**: `initializeTemplateWidget` now caches
  the last rendered HTML string; when a poll tick produces identical
  output the `pane.innerHTML` write, action rewiring, and tab/focus
  restoration are all skipped — steady-state polls cost zero DOM
  work. A genuine content or template-version change still re-renders
  (that *is* a layout change). Remaining limitation: intra-template
  list diffs are not yet granular — a changed list rebuilds that
  template's pane once per actual change, which is acceptable per the
  standard (redraw only on real change).
- **Redraws — village_social_widget**: the app shell (header, error
  banner, composer, feed container) is now persistent; refreshes diff
  post rows by id + content signature — new posts insert at the top,
  edits rebuild only that card, "Load more" rows persist. The
  composer draft previously survived nothing: every 60s poll rebuilt
  the whole card.
- **Cleanup**: all 18 files with Timer/StreamSubscription have
  `onWidgetRemoved`/cancel paths — no leaks found in the scan.
- **Async sections** (poll+live): feed_list, social_chat,
  social_feed, village_map, village_scene, countdown, network_stats,
  node_showcase, series_detail — prime candidates for the
  mini-template incremental pattern proven by village_journal.

- `social_chat` — conversation rows diff by id+signature (preview/
  unread/active changes rebuild only that row); the new-message and
  new-group panels are now persistent elements instead of being
  recreated (and collapsed) every refresh. Thread shell builds once
  per conversation; incoming messages append bubbles, vanished ones
  drop, timestamps update in place, scroll follows only when near the
  bottom, and the composer survives syncs (drafts no longer wiped).
- `social_feed` / `social_bulletin` — post cards diff by id with a
  content signature; head page authoritative, load-more rows persist
  below the fold (previously every refresh wiped them).
- `social_community` — per-kind board diff state; cards re-attach to
  fresh tab shells without recreation.
- `network_stats` — `network_stat_card` mini-template, values update
  in place (was: 6 cards rebuilt every poll).
- `node_showcase` — cards diff by node key+signature; rotated-out
  nodes drop, unchanged cards keep their DOM.
- `countdown` — the 1s tick now rewrites four text nodes instead of
  rebuilding four cells every second.
- `village_social_widget` — transport extracted to
  `infrastructure/village_node_client.dart`; persistent app shell,
  post rows diff by id+signature, composer drafts survive the 60s
  poll (previously the whole card rebuilt every refresh).
- `village_scene` panel — five persistent slot containers
  (membership/petitions/roster/board/vitals) synced from a single
  `refreshPanelData()` fetch batch. Previously every `renderPanel()`
  — including space clicks — refetched all five endpoints AND rebuilt
  the whole panel, wiping the board compose form. Now clicks are a
  synchronous paint; member/vouch/petition rows diff by id, vital
  bars update width/text in place, the compose form persists.
- `village_map` overview card — signature-skip: the 30s atlas poll no
  longer rebuilds the visitor card when its data is unchanged.
- `feed_list` — already compliant (keyed tile diffing, self-cleaning
  timers); switched to `nodeApiClient()` like the other sections.
- `village_render` (3.6k, FP widget) — reviewed: canvas renderer with
  proper dispose/onWidgetRemoved paths. Style deep-dive done (see
  stylistic-uniformity section): static chrome moved to tendrilmesh.css,
  ~60 style sets → 11 legitimately dynamic ones.

### innerHTML sweep — resolved

Every `innerHTML` use in `lib/` is now classified:

- **Template output (intended)**: `template_widget` pane renders
  `TemplateRenderer` output; village_journal/stats/network_stats inject
  mini-template fragments. This IS the target architecture.
- **Authored content (legitimate)**: `body`, `bio_page`, `footer`,
  `post_detail`/`project_detail` bodies, `retro_desktop` window html —
  site-authored rich text, not chrome.
- **OPA kit templating**: `ui_kit`, `image_picker`, `overview_rep` —
  the OPA layer's own markup-string pattern with `OpaDom.esc`
  escaping; consistent, self-contained. Candidate for mini-template
  migration if OPA adopts server templates later.
- **Clears**: `innerHTML = ''` resets — fine.
- **Fixed this pass**: `price_tiers` feature rows (was an HTML literal
  AND unescaped interpolation — now DOM-built, injection closed);
  `post_detail` fact list (unescaped value — now DOM-built);
  `div3d` header icon (class-attr interpolation — now DOM-built);
  `booking_picker` summary (literal — now DOM-built, `_esc` helper
  removed); `header` hamburger spans (literal — now DOM-built; the
  cart SVG stays, SVG needs markup).
- **village_first_person satchel**: was a full `innerHTML` rebuild on
  every 2s HUD tick while open. Now signature-skips when displayed
  data is unchanged (keeps DOM + pack note draft). The sheet body
  renders via the `village_satchel` mini-template
  (`TemplateService.renderFragmentCached`, warmed on open) — all
  markup and escaping live in the template; only the interactive
  Pack block (item rows, note input) remains DOM-built.

### BindService (Workstream K) — the office binding layer

`application/services/bind_service.dart` is the prototype-derived
binding channel now used by all office studio views: `[data-bind]`
containers, batched `GET /api/studio/bind?keys=…`, diff-write apply
(last-*written* comparison — never live `innerHTML`), `registerRows`/
`registerMapHandler` for composite payloads, `onAction` delegation,
`invalidate()` for CRUD flows, 30s poll that no-ops with no targets
on screen. New dynamic UI in office should declare bindings rather
than add `_rerender`-on-poll paths; equivalent signature/last-written
gates remain the standard everywhere else (see the widget audit
above).

## Known removals

- `productConfigurator` section — removed (outdated, unreferenced by any
  site-def).

## Done

- `village_journal_section` — exemplar migration: rows render via the
  cached `village_journal_row` mini-template
  (`TemplateService.renderFragment`/`renderFragmentCached`), feed diffs
  by item key so polls/live events insert/remove single rows; only a
  template version change triggers a full re-render. Uses locator
  `ApiClient`/`TemplateService` (standardized transports).

## Stylistic-uniformity pass (inline styles → CSS)

Rule: static chrome lives in `tendrilmesh.css` (public surfaces) or
`apps/dashboard/web/dashboard.css` (dashboard surfaces); inline styles
are reserved for config/data-driven values (colors from site-def,
widths/heights, display toggles, per-frame transforms).

Migrated this pass:

- `village_social_widget` — ~35 cssText blocks → `.village-social-*`
  classes in tendrilmesh.css (the widget's entire chrome was inline).
- `village_map_section` — overview card, zoom controls, hint →
  `.village-map-overview-*` / `.village-map-controls` classes.
  Canvas `fillStyle`/`strokeStyle` hex values stay (canvas can't use
  CSS classes).
- `price_tiers_section` — the whole section was inline-styled with
  class names that had no CSS rules; now `.price-tiers-*` /
  `.price-tier-*` in tendrilmesh.css. Only config `backgroundColor` /
  `paddingY` overrides stay inline.
- `showcase_galleries_section` — same story; `.showcase-*` classes.
  JS mouseenter/leave hover handlers replaced by pure CSS `:hover`
  (`.showcase-item--hoverable`, `.showcase-item-cta:hover`).
- `hero_section` — overlay inset, text-layer position/z-index, CTA
  padding → `.hero-overlay`, `.hero-text`, `.hero-section .cta-button`.
- `animated_hero_section` — container/canvas/overlay chrome →
  `.animated-hero-section`, `.hero-content-overlay`.
- `village_scene_section` — FP landing + enter button →
  `.village-fp-landing`, `.village-fp-enter`.
- `footer_section` — newsletter status colors → `.is-ok`/`.is-error`
  state classes in dashboard.css.
- `div3d_section` — viewport box + widget-card chrome + header +
  control buttons → `.div3d-viewport-stage`, `.div3d-widget-card`,
  `.div3d-widget-header*`, `.div3d-widget-control-btn` in
  dashboard.css. NOTE: widget cards mount to `document.body` (3D
  space) so scoped viewport selectors can't reach them — the new
  rules are deliberately unscoped, like `.tendrilmesh-widget-header`.
  Per-frame RAF position/transform/zIndex stays inline.

Verified already-compliant: `div2d_section`/`cockpit_section` were
already class-driven; `social_feed`/`login_modal`/`client_intake`/
`retro_desktop` style sets are display toggles + dynamic px values;
`village_render` deep-dive completed: card/pane chrome was duplicating
`.tendrilmesh-widget-card`/`.tendrilmesh-widget-content` (removed); canvas
elements consolidated under `.village-walkthrough`/`.village-known-map`;
section micro-layout moved to utility classes (`.village-form-stack`,
`.village-actions`, `.village-inline-row`, `.village-petition-row`,
`.village-input--qty`/`--label`, `.village-grow`, `.village-pre-wrap`,
`.village-btn--compact`, `.village-mb-sm`, `.village-mt-lg`,
`.village-warn`). Remaining inline styles are all legitimately dynamic:
config width/height, data-driven colors/backgrounds, stat-bar width %,
and show/hide display toggles.

## Lifecycle sweep (window/document listeners, timers, channels)

Swept every `window`/`document.addEventListener`, `Timer.periodic`, and
`BroadcastChannel` in `packages/shared/lib`. Cleanup rule: listeners on
long-lived globals are named and removed via `onWidgetRemoved(el, …)`
when the owning element detaches.

Fixed (were leaking on every widget detach):

- `div3dControlbar`, `div2dControlbar`, `cockpitControlbar`,
  `opaControlbar` — window `click` (outside-click drawer close) now
  named + removed; each `BroadcastChannel('tendrilmesh:canvas_orchestration')`
  is `close()`d on detach.
- `animated_hero` — global `resize` removed on detach.
- `reading_progress` — global `scroll` + `resize` removed on detach.
- `paywall` — global `scroll` removed on detach.
- `series_detail` — global `keydown` + autoplay `Timer` cancelled on
  detach.
- `retro_desktop` — per-window `mousemove`/`mouseup`/`touchmove`/
  `touchend` drag listeners removed when the window element detaches.
- `zoom_viewer` — document `mousemove`/`mouseup` pan-drag listeners
  removed on detach.
- `waveform_player` — window `resize` removed **and `audio.pause()`**
  on detach (audio previously kept playing after the widget was gone).
- `opa_section` — window `hashchange` tab-switch listener removed on
  detach (registered outside the realtime `try` so it cleans up even
  when the socket service is absent).
- `template_widget` — paint-gesture window `mouseup` removed on detach.

Verified already-correct (no change):

- All `Timer.periodic` pollers audited earlier already cancel via
  `onWidgetRemoved`/`dispose` (network_stats, node_showcase,
  village_stats, village_avatar_agent, village_map, village_scene,
  template_widget, village_render, feed_list).
- Village `village_tavern` / `village_interior` /
  `village_first_person` document mouse listeners are paired with
  removals.
- `masonry_gallery` removes its lightbox `keydown` on close.
- `div3d` window `load` listener uses `once: true` — self-removing.
- `template_widget` `document` `click` delegate is intentionally
  once-per-app (`_globalActionsWired` guard).
- App-lifetime services: `NotificationService` (dashboard locator),
  `LayoutModeService` (has `dispose()` closing its channel),
  `UiLogViewerService` (exported but currently uninstantiated —
  candidate for removal or a `dispose()` if it gets used).

## OPA giants spot-check — resolved

Deep-checked the three largest views (`site_view` 1.3k,
`availability_view` 1k, `projects_view` 1k lines):

- **No polling** — zero `Timer`/`periodic`/`Future.delayed`/`setInterval`
  in any of them; `rerender()` fires only on user actions (clicks, form
  submits, tab navigation, explicit reloads). Satisfies repaint-on-change
  for admin surfaces.
- **No leaks** — zero stream subscriptions, timers, or window/document
  listeners; all `addEventListener` calls target elements inside the
  freshly-rendered `innerHTML` tree, which are GC'd on the next paint.
  `availability_view`'s `document.getElementById` lookups resolve inside
  its own markup (OPA shows one view at a time).
- **`destroy()` correctly a no-op** for all three — they hold no
  external resources. (`overview_view`/`widget_view` override it where
  needed.)
- **No `innerHTML` string-building in Dart** — `render()` returns the
  view HTML once per paint; that is the OPA pattern.

`paint()` (`container.innerHTML = render()` → `mount()`) remains the
single choke point if incremental OPA rendering is ever wanted; not
needed today since rerenders are user-triggered only.

## Audit status — complete

All checklist categories resolved: mini-templates, transport
standardization, append-only/diff rendering, innerHTML sweep, lifecycle
sweep, village surfaces, stylistic uniformity, OPA review. Standing
follow-ups (non-blocking): `UiLogViewerService` removal-or-dispose
decision; `.village-vouch-row` dead `grid-template-columns` rule (no
`display` — rows render as block divs today; fix deliberately if the
intended grid layout is wanted).
