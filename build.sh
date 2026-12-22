#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
# SwiftData model macros require the full Xcode toolchain, not only Command Line Tools.
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
if [[ ! -d "$DEVELOPER_DIR" ]]; then
  echo "Install Xcode 27 or newer from Apple (full Xcode required)." >&2
  exit 1
fi
app="dist/Kettlebell Workout.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" .build/module-cache
/usr/bin/plutil -lint Resources/Info.plist
cp Resources/Info.plist "$app/Contents/Info.plist"
cp Resources/AppIcon.icns "$app/Contents/Resources/AppIcon.icns"
cp LICENSE "$app/Contents/Resources/LICENSE"
rm -rf "$app/Contents/Resources/ExerciseFrames"
cp -R Resources/ExerciseFrames "$app/Contents/Resources/"
cp -R Resources/WorkoutSounds "$app/Contents/Resources/"
for localization in Resources/*.lproj; do
  /usr/bin/plutil -lint "$localization/Localizable.strings"
  cp -R "$localization" "$app/Contents/Resources/"
done
xcrun swiftc -parse-as-library -module-cache-path "$PWD/.build/module-cache" \
  -target "$(uname -m)-apple-macos27.0" Sources/*.swift \
  -o "$app/Contents/MacOS/KettlebellWorkout"
/usr/bin/codesign --force --sign - "$app"
/usr/bin/codesign --verify --strict "$app"
printf 'Built: %s\n' "$app"
