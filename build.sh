#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
app="dist/Kettlebell Workout.app"
mkdir -p "$app/Contents/MacOS" .build/module-cache
/usr/bin/plutil -lint Resources/Info.plist
cp Resources/Info.plist "$app/Contents/Info.plist"
xcrun swiftc -parse-as-library -module-cache-path "$PWD/.build/module-cache" \
  -target "$(uname -m)-apple-macos13.0" Sources/KettlebellWorkout.swift \
  -o "$app/Contents/MacOS/KettlebellWorkout"
/usr/bin/codesign --force --sign - "$app"
/usr/bin/codesign --verify --strict "$app"
printf 'Built: %s\n' "$app"
