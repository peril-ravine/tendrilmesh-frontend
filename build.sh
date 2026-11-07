#!/bin/bash

# Trellis Frontend Build Script
# Compiles Dart apps to JavaScript/WASM and copies assets to Laravel server

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FRONTEND_DIR="$SCRIPT_DIR/apps/frontend"
DASHBOARD_DIR="$SCRIPT_DIR/apps/dashboard"
CONTROL_SERVER_DIR="$SCRIPT_DIR/../trellis-control"
PUBLIC_WASM_DIR="$CONTROL_SERVER_DIR/public/wasm"

echo "🔨 Building Trellis Frontend Applications..."

# Create wasm directory in control server if it doesn't exist
mkdir -p "$PUBLIC_WASM_DIR"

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
cp "$SCRIPT_DIR/packages/shared/lib/presentation/styles/trellis.css" "$PUBLIC_WASM_DIR/frontend/"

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

echo "✅ Build complete!"
echo "📁 Frontend assets: $PUBLIC_WASM_DIR/frontend"
echo "📁 Dashboard assets: $PUBLIC_WASM_DIR/dashboard"
