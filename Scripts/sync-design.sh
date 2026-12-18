#!/usr/bin/env bash
set -euo pipefail

# Syncs latest verified app icons from sebastienrousseau/TwoofyDesign releases.
TAG="${1:-v0.0.2}"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

cd "$(dirname "$0")/.."
gh release download "$TAG" --repo sebastienrousseau/TwoofyDesign --pattern "twoofy-design-*.tar.gz" --dir "$TMP_DIR"
tar -xzf "$TMP_DIR"/twoofy-design-*.tar.gz -C "$TMP_DIR"
cp "$TMP_DIR/Master/twoofy-icon-1024.png" Sources/PumkinRaidApp/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png
cp "$TMP_DIR/Platforms/Linux/hicolor/256x256/apps/twoofy.png" Platforms/Linux/Packaging/twoofy.png
cp "$TMP_DIR"/Platforms/Web/* Platforms/Web/Web/
if [ -d "$TMP_DIR/Sprites" ]; then
  cp "$TMP_DIR"/Sprites/*.png Sources/PumkinRaidApp/Resources/Images/HD/
fi
echo "Synced TwoofyDesign $TAG icons into TwoofyApp."
