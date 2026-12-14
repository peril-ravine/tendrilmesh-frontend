#!/bin/bash

# TendrilMesh Frontend Build Script
# Compiles Dart apps to JavaScript/WASM and copies assets to Laravel server

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FRONTEND_DIR="$SCRIPT_DIR/apps/frontend"
DASHBOARD_DIR="$SCRIPT_DIR/apps/dashboard"
DOMICILE_DIR="$SCRIPT_DIR/apps/domicile"
OFFICE_DIR="$SCRIPT_DIR/apps/office"
DESIGN_DIR="$SCRIPT_DIR/apps/design"
CONTROL_SERVER_DIR="$SCRIPT_DIR/../tendrilmesh-control"
# Canonical bundle home: tendrilmesh-node ships the compiled apps so every
# node serves identical WASM from the package — no per-node copies.
# tendrilmesh-control keeps its own public/wasm for its Laravel app.
NODE_WASM_DIR="$SCRIPT_DIR/../tendrilmesh-node/public/wasm"
PUBLIC_WASM_DIR="$CONTROL_SERVER_DIR/public/wasm"

echo "🔨 Building TendrilMesh Frontend Applications..."

# Create wasm directories if they don't exist
mkdir -p "$NODE_WASM_DIR" "$PUBLIC_WASM_DIR"

# Build shared package
echo "📦 Building shared package..."
cd "$SCRIPT_DIR/packages/shared"
dart pub get

# Build frontend app using dart compile wasm
echo "🚀 Building frontend app..."
cd "$FRONTEND_DIR"
dart pub get
dart compile wasm lib/main.dart -o web/main.wasm

# Copy frontend assets to control server
echo "📋 Copying frontend assets to control server..."
mkdir -p "$PUBLIC_WASM_DIR/frontend"
cp "$FRONTEND_DIR/web/main.wasm" "$PUBLIC_WASM_DIR/frontend/"
cp "$FRONTEND_DIR/web/main.mjs" "$PUBLIC_WASM_DIR/frontend/"
cp "$FRONTEND_DIR/web/main.support.js" "$PUBLIC_WASM_DIR/frontend/"
cp "$FRONTEND_DIR/web/styles.css" "$PUBLIC_WASM_DIR/frontend/"
cp "$SCRIPT_DIR/packages/shared/lib/presentation/styles/tendrilmesh.css" "$PUBLIC_WASM_DIR/frontend/"
cp -r "$PUBLIC_WASM_DIR/frontend" "$NODE_WASM_DIR/"

# Build dashboard app using dart compile wasm
echo "🔧 Building dashboard app..."
cd "$DASHBOARD_DIR"
dart pub get
dart compile wasm lib/main.dart -o web/main.wasm

# Copy dashboard assets to control server
echo "📋 Copying dashboard assets to control server..."
mkdir -p "$PUBLIC_WASM_DIR/dashboard"
cp "$DASHBOARD_DIR/web/main.wasm" "$PUBLIC_WASM_DIR/dashboard/"
cp "$DASHBOARD_DIR/web/main.mjs" "$PUBLIC_WASM_DIR/dashboard/"
cp "$DASHBOARD_DIR/web/main.support.js" "$PUBLIC_WASM_DIR/dashboard/"
cp "$DASHBOARD_DIR/web/dashboard.css" "$PUBLIC_WASM_DIR/dashboard/"
cp "$DASHBOARD_DIR/web/tendrilmeshbrand.png" "$PUBLIC_WASM_DIR/dashboard/"
cp -r "$PUBLIC_WASM_DIR/dashboard" "$NODE_WASM_DIR/"

# Build domicile app (member self-service area) using dart compile wasm
echo "🏠 Building domicile app..."
cd "$DOMICILE_DIR"
dart pub get
dart compile wasm lib/main.dart -o web/main.wasm

# Copy domicile assets to control server
echo "📋 Copying domicile assets to control server..."
mkdir -p "$PUBLIC_WASM_DIR/domicile"
cp "$DOMICILE_DIR/web/main.wasm" "$PUBLIC_WASM_DIR/domicile/"
cp "$DOMICILE_DIR/web/main.mjs" "$PUBLIC_WASM_DIR/domicile/"
cp "$DOMICILE_DIR/web/main.support.js" "$PUBLIC_WASM_DIR/domicile/"
cp -r "$PUBLIC_WASM_DIR/domicile" "$NODE_WASM_DIR/"

# Build office app (board workspace) using dart compile wasm
echo "📰 Building office app..."
cd "$OFFICE_DIR"
dart pub get
dart compile wasm lib/main.dart -o web/main.wasm

# Copy office assets to control server
echo "📋 Copying office assets to control server..."
mkdir -p "$PUBLIC_WASM_DIR/office"
cp "$OFFICE_DIR/web/main.wasm" "$PUBLIC_WASM_DIR/office/"
cp "$OFFICE_DIR/web/main.mjs" "$PUBLIC_WASM_DIR/office/"
cp "$OFFICE_DIR/web/main.support.js" "$PUBLIC_WASM_DIR/office/"
cp -r "$PUBLIC_WASM_DIR/office" "$NODE_WASM_DIR/"

# Build design app (flatplan layout workspace) using dart compile wasm
echo "🎨 Building design app..."
cd "$DESIGN_DIR"
dart pub get
dart compile wasm lib/main.dart -o web/main.wasm

# Copy design assets to control server
echo "📋 Copying design assets to control server..."
mkdir -p "$PUBLIC_WASM_DIR/design"
cp "$DESIGN_DIR/web/main.wasm" "$PUBLIC_WASM_DIR/design/"
cp "$DESIGN_DIR/web/main.mjs" "$PUBLIC_WASM_DIR/design/"
cp "$DESIGN_DIR/web/main.support.js" "$PUBLIC_WASM_DIR/design/"
cp -r "$PUBLIC_WASM_DIR/design" "$NODE_WASM_DIR/"

echo "✅ Build complete!"
echo "📁 Canonical bundles: $NODE_WASM_DIR/{frontend,dashboard,domicile,office,design}"
echo "📁 Control assets:    $PUBLIC_WASM_DIR/{frontend,dashboard,domicile,office,design}"
