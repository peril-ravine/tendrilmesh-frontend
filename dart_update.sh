#!/bin/bash

# Exit immediately if any command fails
set -e

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

upgrade_pkg() {
  local dir="$1"
  local label="$2"
  echo "Upgrading $label: $dir"
  cd "$dir"
  dart pub outdated
  dart pub upgrade --major-versions
  rm -rf .dart_tool/
  rm -f pubspec.lock
  dart pub get
}

upgrade_pkg "$ROOT_DIR/packages/shared" "Shared Package"
upgrade_pkg "$ROOT_DIR/apps/frontend" "Frontend App"
upgrade_pkg "$ROOT_DIR/apps/dashboard" "Dashboard App"
upgrade_pkg "$ROOT_DIR/apps/domicile" "Domicile App"
upgrade_pkg "$ROOT_DIR/apps/office" "Office App"

echo "✅ All packages upgraded and caches cleared cleanly!"
