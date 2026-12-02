#!/usr/bin/env bash
#
# Prepare a checkout for a NOOP+ build. Run from the repository root BEFORE `xcodegen generate`.
#
# NOOP+ is a private variant of the iOS app that installs beside the official NOOP. Everything
# NOOP+-specific lives in NOOPPlus/ and is applied here at build time, so upstream merges into this
# fork never conflict with it. The working-tree changes this script makes are not meant to be
# committed.

set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

# 1. Identity: de.feige bundle-id prefix (app, App Group, background task ids).
cp NOOPPlus/BundleIdSecrets.xcconfig Config/BundleIdSecrets.xcconfig

# 2. Icon: replace the primary iOS app icon. The alternate "AppIcon-Navy" set stays as it is.
cp NOOPPlus/icon_1024.png StrandiOS/Resources/Assets.xcassets/AppIcon.appiconset/icon_1024.png

echo "NOOP+ applied: prefix $(grep -E '^BUNDLE_ID_PREFIX' Config/BundleIdSecrets.xcconfig | cut -d= -f2 | xargs), icon replaced"
