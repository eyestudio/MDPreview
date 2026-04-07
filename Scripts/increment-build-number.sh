#!/bin/bash
set -euo pipefail

ROOT="${SRCROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
APP_PLIST="$ROOT/App/Info.plist"
EXT_PLIST="$ROOT/PreviewExtension/Info.plist"
PLISTBUDDY="/usr/libexec/PlistBuddy"

read_build_number() {
    "$PLISTBUDDY" -c "Print :CFBundleVersion" "$1" 2>/dev/null || echo "0"
}

write_build_number() {
    local plist="$1"
    local build="$2"
    "$PLISTBUDDY" -c "Set :CFBundleVersion $build" "$plist"
}

current_build="$(read_build_number "$APP_PLIST")"
next_build="$((current_build + 1))"

write_build_number "$APP_PLIST" "$next_build"
write_build_number "$EXT_PLIST" "$next_build"

echo "Incremented build number to $next_build"
