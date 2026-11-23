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
   re-renders are for structural changes only.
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
- [ ] Stylistically uniform with siblings (trellis.css classes, ui_kit)
- [ ] No dead code, no duplicated helpers that exist elsewhere

## Inventory

Sections: `presentation/sections/` (~85 renderers, registered in
`section_registry.dart`). OPA views: `presentation/opa/views/`.
Shared widgets: `widgets/` (templates/, social/, village/, log_viewer/…).
Dashboard surfaces: `apps/{frontend,dashboard,domicile,office}/lib/`.

## Known removals

- `productConfigurator` section — removed (outdated, unreferenced by any
  site-def).
