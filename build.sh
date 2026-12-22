#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
app="dist/Kettlebell Workout.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" .build/module-cache
/usr/bin/plutil -lint Resources/Info.plist
cp Resources/Info.plist "$app/Contents/Info.plist"
rm -rf "$app/Contents/Resources/ExerciseFrames"
cp -R Resources/ExerciseFrames "$app/Contents/Resources/"
cp -R Resources/WorkoutSounds "$app/Contents/Resources/"
for localization in Resources/*.lproj; do
  /usr/bin/plutil -lint "$localization/Localizable.strings"
  cp -R "$localization" "$app/Contents/Resources/"
done
xcrun swiftc -parse-as-library -module-cache-path "$PWD/.build/module-cache" \
  -target "$(uname -m)-apple-macos13.0" Sources/*.swift \
  -o "$app/Contents/MacOS/KettlebellWorkout"
/usr/bin/codesign --force --sign - "$app"
/usr/bin/codesign --verify --strict "$app"
printf 'Built: %s\n' "$app"
