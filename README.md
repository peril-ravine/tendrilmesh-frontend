# Trellis Frontend

Dart applications for the Trellis content management system, compiled to WebAssembly/JavaScript.

## Structure

```
trellis-frontend/
├── packages/
│   └── shared/          # Shared DDD layers (domain, application, infrastructure, presentation)
├── apps/
│   ├── frontend/        # Public page-generation renderer
│   └── dashboard/       # Authenticated dashboard app
├── build.sh             # Build script (dart compile wasm → trellis-control/public/wasm)
├── dart_update.sh       # Upgrades + refreshes pub deps across shared/frontend/dashboard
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

- **Frontend** (`apps/frontend`): Renders public pages from JSON site configuration served by the control server.
- **Dashboard** (`apps/dashboard`): Authenticated management UI (user/admin/superAdmin — superAdmin is the network administrator, admin manages the Control website, user sees member surfaces only). Handles its own auth via the API (401 interceptor → refresh → login) and switches between a desktop 3D widget layout and a flat mobile layout at runtime.
- **Domicile** (`apps/domicile`): Member self-service app — account profile, village standing, and the member's Trellis site/request status.

## Building

Run the build script to compile Dart to JavaScript and copy assets to the Laravel control server:

```bash
./build.sh
```

This will:
1. Fetch deps for the shared package
2. Compile the frontend app to WASM (`dart compile wasm`)
3. Compile the dashboard app to WASM (`dart compile wasm`)
4. Copy both bundles to `../trellis-control/public/wasm/{frontend,dashboard}/`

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

To refresh/upgrade pub dependencies across all three packages at once, use
`./dart_update.sh`.

## WASM Compilation

Production builds compile to WebAssembly via `dart compile wasm` (driven by
`build.sh`), emitting `main.wasm` + `main.mjs` + `main.support.js` into
`trellis-control/public/wasm/{frontend,dashboard}/`. The `build.yaml` dart2js
config is used only for `build_runner serve` during local development.

## Standing documentation

The platform-wide code guide — paradigms, repo map, conventions, site
generation, P2P mesh, dashboard architecture — lives at:

`/home/bruce/Documents/Trellis/04 PROJECTS/01 TRELLIS/docs/Manuals/Trellis-Code-Guide.md`

Consult it before structural changes; update it when the architecture moves.
