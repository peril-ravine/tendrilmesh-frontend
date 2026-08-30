#!/bin/bash

# Exit immediately if any command fails
set -e

echo "Upgrading Packages Folder: $PWD"
cd packages/shared/
dart pub outdated
dart pub upgrade --major-versions
rm -rf .dart_tool/
rm -f pubspec.lock
dart pub get

echo "Upgrading Frontend Folder: $PWD"
# Adjusting path to go back to root, then into apps/frontend
cd ../../apps/frontend/
dart pub outdated
dart pub upgrade --major-versions
rm -rf .dart_tool/
rm -f pubspec.lock
dart pub get

echo "Upgrading Dashboard Folder: $PWD"
# Moving from apps/frontend/ up to apps/, then into dashboard/
cd ../dashboard/
dart pub outdated
dart pub upgrade --major-versions
rm -rf .dart_tool/
rm -f pubspec.lock
dart pub get

echo "✅ All packages upgraded and caches cleared cleanly!"