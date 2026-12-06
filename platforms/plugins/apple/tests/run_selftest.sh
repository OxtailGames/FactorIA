#!/bin/sh
# Builds the pure parts of the Apple plugin (Integrity.swift, Ownership.swift and what they use) with a test main and runs it.
# Mac with Xcode only. Usage: run_selftest.sh [<work dir>]  (default: a temporary one, removed at the end)
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
PLUGIN=$HERE/..
ROOT=$(cd "$PLUGIN/../../.." && pwd)
WORK=${1:-$(mktemp -d)}
trap '[ -n "${1:-}" ] || rm -rf "$WORK"' EXIT
mkdir -p "$WORK/include"
cp "$PLUGIN/include/module.modulemap" "$WORK/include/"
cp "$ROOT/engine/runtime/include/fa/runtime/fa_plugin.h" "$WORK/include/"
SDK=$(xcrun --sdk macosx --show-sdk-path)
xcrun --sdk macosx swiftc -parse-as-library -swift-version 5 -sdk "$SDK" -I "$WORK/include" -o "$WORK/selftest" \
    "$PLUGIN/src/Common.swift" "$PLUGIN/src/Errors.swift" "$PLUGIN/src/Integrity.swift" "$PLUGIN/src/Ownership.swift" \
    "$HERE/integrity_selftest.swift"
"$WORK/selftest"
