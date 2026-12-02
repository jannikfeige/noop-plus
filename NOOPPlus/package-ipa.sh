#!/usr/bin/env bash
#
# Package a built NOOPiOS .app as an unsigned NOOP+ sideload .ipa (macOS only: needs PlistBuddy
# and codesign).
#
# Usage:
#   NOOPPlus/package-ipa.sh path/to/NOOP.app output.ipa
#
# What it changes compared with the upstream sideload package:
#   - display name "NOOP+" so the home screen tells the two apps apart;
#   - no embedded watch app and no widget extension. Each extension needs its own App ID, and a
#     free Apple ID allows only 10 new App IDs per 7 days, so NOOP+ ships as a single App ID.
#     Home/Lock-Screen widgets and Live Activities are therefore not available in NOOP+.
# The ad-hoc signature only carries the requested entitlements (HealthKit, App Group) so the
# sideloader (Sideloadly / AltStore) provisions them; it is replaced when the app is installed.

set -euo pipefail

APP="${1:?usage: $0 path/to/NOOP.app output.ipa}"
OUT="${2:?usage: $0 path/to/NOOP.app output.ipa}"
[ -d "$APP" ] || { echo "no such app bundle: $APP" >&2; exit 1; }

INFO="$APP/Info.plist"
PB=/usr/libexec/PlistBuddy

BUNDLE_ID=$("$PB" -c 'Print :CFBundleIdentifier' "$INFO")
case "$BUNDLE_ID" in
  de.feige.*) ;;
  *) echo "unexpected bundle id '$BUNDLE_ID' (was NOOPPlus/apply.sh run before the build?)" >&2; exit 1 ;;
esac

"$PB" -c 'Set :CFBundleDisplayName NOOP+' "$INFO"
"$PB" -c 'Set :CFBundleName NOOP+' "$INFO"

rm -rf "$APP/Watch" "$APP/PlugIns"

APP_GROUP=$("$PB" -c 'Print :AppGroupIdentifier' "$INFO")
[ -n "$APP_GROUP" ] || { echo "AppGroupIdentifier is empty" >&2; exit 1; }

ENT=$(mktemp /tmp/noopplus-entitlements.XXXXXX)
trap 'rm -f "$ENT"' EXIT
plutil -create xml1 "$ENT"
plutil -insert 'com\.apple\.developer\.healthkit' -bool YES "$ENT"
plutil -insert 'com\.apple\.developer\.healthkit\.access' -array "$ENT"
plutil -insert 'com\.apple\.security\.application-groups' -array "$ENT"
plutil -insert 'com\.apple\.security\.application-groups.0' -string "$APP_GROUP" "$ENT"

codesign --force --deep --sign - "$APP"
codesign --force --sign - --entitlements "$ENT" "$APP"

echo "bundle id:    $BUNDLE_ID"
echo "display name: $("$PB" -c 'Print :CFBundleDisplayName' "$INFO")"
echo "app group:    $APP_GROUP"
echo "extensions:   $(ls "$APP" | grep -cE '^(PlugIns|Watch)$' || true) (expected 0)"

WORK=$(mktemp -d /tmp/noopplus-ipa.XXXXXX)
mkdir "$WORK/Payload"
cp -R "$APP" "$WORK/Payload/"
OUT_ABS="$(cd "$(dirname "$OUT")" && pwd)/$(basename "$OUT")"
rm -f "$OUT_ABS"
(cd "$WORK" && zip -qr "$OUT_ABS" Payload)
rm -rf "$WORK"
echo "wrote $OUT_ABS"
