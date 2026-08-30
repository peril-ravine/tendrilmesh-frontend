# Trellis Frontend

Dart applications for the Trellis content management system, compiled to WebAssembly/JavaScript.

## Structure

```
trellis-frontend/
├── packages/
│   └── shared/          # Shared DDD layers (domain, application, infrastructure, presentation)
├── apps/
│   ├── frontend/        # Page generation app
│   └── admin/           # Admin dashboard app (Phase 2)
├── build.sh             # Build script
└── build.yaml           # Build configuration
```

## Architecture

The project follows Domain-Driven Design (DDD) principles:

### Shared Package

- **Domain Layer**: Entities (SiteConfig, Page, Module) and Value Objects (ColorScheme)
- **Application Layer**: Services (ConfigService) for business logic
- **Infrastructure Layer**: External services (ApiClient, WebSocketClient)
- **Presentation Layer**: Module registry and UI component renderers

### Apps

- **Frontend**: Renders pages based on JSON configuration from Laravel backend
- **Admin**: Dashboard for content management (to be implemented in Phase 2)

## Building

Run the build script to compile Dart to JavaScript and copy assets to the Laravel control server:

```bash
./build.sh
```

This will:
1. Build the shared package
2. Compile the frontend app to JavaScript
3. Compile the admin app to JavaScript
4. Copy all assets to `../trellis-control/public/wasm/`

## Development

For development, you can run individual apps:

```bash
# Frontend
cd apps/frontend
dart pub get
dart run build_runner serve

# Admin
cd apps/admin
dart pub get
dart run build_runner serve
```

## WASM Compilation

Currently using dart2js for JavaScript compilation. WASM compilation can be added in the future using `dart compile wasm` when the ecosystem matures.
