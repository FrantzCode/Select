#!/bin/sh
# Compiles the UI-free parts of Viz with the checks in main.swift and runs them.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
logic="$root/Select/Logic"
xcrun swiftc -swift-version 5 -o "$out/checks" "$root/Tests/main.swift" \
  "$logic/AppState.swift" "$logic/HistoryStore.swift" "$logic/PostProcessing.swift" \
  "$logic/ScreenCapture.swift" "$logic/Support.swift" "$logic/WebLink.swift"
"$out/checks"
