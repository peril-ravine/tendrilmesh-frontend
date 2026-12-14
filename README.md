# TendrilMesh Frontend

Dart applications for the TendrilMesh content management system, compiled to WebAssembly/JavaScript.

## Structure

```
tendrilmesh-frontend/
├── packages/
│   └── shared/          # Shared DDD layers (domain, application, infrastructure, presentation)
├── apps/
│   ├── frontend/        # Public page-generation renderer
│   ├── dashboard/       # Authenticated dashboard app
│   ├── domicile/        # Member self-service app
│   └── office/          # Editorial workspace app
├── build.sh             # Build script (dart compile wasm → node + control public/wasm)
├── dart_update.sh       # Upgrades + refreshes pub deps across shared + all four apps
├── docs/
│   ├── frontend-audit.md  # Rendering/transport/lifecycle audit standards + findings
│   ├── mobile-apps.md     # Flutter mobile strategy (node apps + Control app)
│   └── milestones.md      # Shipped-milestone log
└── build.yaml           # dart2js build_runner config (used for dev/serve only)
```

## Architecture

The project follows Domain-Driven Design (DDD) principles:

### Shared Package

- **Domain Layer**: Entities (SiteConfig, Page, Module) and Value Objects (ColorScheme)
- **Application Layer**: Services (ConfigService) for business logic
- **Infrastructure Layer**: External services (ApiClient, WebSocketClient)
- **Presentation Layer**: Module registry and UI component renderers

### Apps

- **Frontend** (`apps/frontend`): Renders public pages from JSON site configuration served by the node.
- **Dashboard** (`apps/dashboard`): Authenticated management UI (user/admin/superAdmin — superAdmin is the network administrator, admin manages the Control website, user sees member surfaces only). Handles its own auth via the API (401 interceptor → refresh → login) and switches between a desktop 3D widget layout and a flat mobile layout at runtime.
- **Domicile** (`apps/domicile`): Member self-service app — account profile, village standing, and the member's TendrilMesh site/request status.
- **Office** (`apps/office`): Editorial workspace — issue picker, document editing/workflow, issue assembly, submission intake, chat, and video rooms for board members.

## Building

Run the build script to compile Dart to JavaScript and copy assets to the Laravel control server:

```bash
./build.sh
```

This will:
1. Fetch deps for the shared package
2. Compile all four apps to WASM (`dart compile wasm`)
3. Copy bundles to the canonical home `../tendrilmesh-node/public/wasm/{frontend,dashboard,domicile,office}/` and to `../tendrilmesh-control/public/wasm/{...}/`

## Development

For development, you can run individual apps:

```bash
# Frontend
cd apps/frontend
dart pub get
dart run build_runner serve

# Dashboard
cd apps/dashboard
dart pub get
dart run build_runner serve
```

To refresh/upgrade pub dependencies across the shared package and all four
apps at once, use `./dart_update.sh`.

## WASM Compilation

Production builds compile to WebAssembly via `dart compile wasm` (driven by
`build.sh`), emitting `main.wasm` + `main.mjs` + `main.support.js` into
`tendrilmesh-node/public/wasm/{frontend,dashboard,domicile,office}/` (canonical —
every node serves identical bundles) and mirrored into
`tendrilmesh-control/public/wasm/`. The `build.yaml` dart2js config is used only
for `build_runner serve` during local development.

## Rendering conventions

`docs/frontend-audit.md` is the authoritative checklist for how widgets,
sections, and OPA views are expected to render: markup lives in templates
(server `/api/templates/{key}` with bundled fallbacks — including
**mini-templates** for service-rendered fragments via
`TemplateService.renderFragment`/`renderFragmentCached`), lists append/diff
rather than rebuild, transports go through `nodeApiClient()`/locator
services, and global listeners/timers/channels clean up via
`onWidgetRemoved`.

## Standing documentation

The platform-wide code guide — paradigms, repo map, conventions, site
generation, P2P mesh, dashboard architecture — lives at:

`/home/bruce/Documents/TendrilMesh/04 PROJECTS/01 TENDRILMESH/docs/Manuals/TendrilMesh-Code-Guide.md`

Consult it before structural changes; update it when the architecture moves.
