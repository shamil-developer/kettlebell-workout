# kettlebell-workout
A native macOS app to plan and run kettlebell workouts.

[Design guide](docs/DESIGN.md)

## Languages

The interface and exercise instructions follow the macOS language preference automatically: English, Russian, Spanish, French, German, Portuguese, Japanese, and Simplified Chinese. English is the fallback.

## Run locally

Requires macOS 27.0 or later and full Xcode 27 or newer (the Command Line Tools alone do not include the SwiftData model macros). Install Xcode, then run:

```sh
make run
```

The catalog includes 32 single-kettlebell exercises with technique descriptions and movement animations, including swings, squats, deadlifts, presses and lunges.

Workouts are saved locally using SwiftData. Exercise animations use original generated contour illustrations; see [asset attribution](Resources/ExerciseFrames/ATTRIBUTION.md).
