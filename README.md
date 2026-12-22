<p align="center">
  <img src="docs/preview.jpg" width="900" alt="Kettlebell Workout — a native macOS trainer for single-kettlebell workouts.">
</p>

<p align="center">
  <a href="https://github.com/shamil-developer/kettlebell-workout/releases/latest"><img src="https://img.shields.io/github/v/release/shamil-developer/kettlebell-workout?label=release&amp;color=E95C25&amp;labelColor=222222" alt="Latest release"></a>
  <a href="#install-with-homebrew"><img src="https://img.shields.io/badge/macOS-27%2B-E95C25?logo=apple&amp;labelColor=222222" alt="macOS 27 or later"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-E95C25?labelColor=222222" alt="MIT license"></a>
</p>

# Kettlebell Workout

A native, offline macOS app for planning and running workouts with one kettlebell. Build a workout, follow movement demonstrations and a countdown, and save your routines on your Mac.

## Install with Homebrew

Requires **macOS 27 or later on Apple silicon** and [Homebrew](https://brew.sh/). The custom tap installs a versioned, SHA-256-verified app bundle. You do not need Xcode to install or run it. This is a third-party tap, not an official Homebrew/core package; the app is ad-hoc signed, not Apple-notarized.

```sh
brew tap shamil-developer/kettlebell-workout https://github.com/shamil-developer/kettlebell-workout.git
brew install shamil-developer/kettlebell-workout/kettlebell-workout
kettlebell-workout
```

The launcher opens the installed app. It is also available in the `libexec` directory under `brew --prefix kettlebell-workout`.

### Direct download

Download the Apple silicon DMG from the [latest GitHub release](https://github.com/shamil-developer/kettlebell-workout/releases/latest). Open it and drag Kettlebell Workout to Applications. Release builds are ad-hoc signed, not Apple-notarized; macOS may warn or block the first launch of a directly downloaded copy. Only approve software you trust. See [Apple's guidance](https://support.apple.com/guide/mac-help/open-a-mac-app-from-an-unidentified-developer-mh40616/mac). No global security settings need to be changed.

## Features

- **32 exercises** with original movement illustrations, technique notes and difficulty indicators.
- Create, edit and delete saved workouts; combine movements in one timed block and add explicit rest intervals.
- Live countdown, movement animations, pause/resume and optional transition sounds.
- Local SwiftData storage. No account, server or subscription required.
- English, Russian, Spanish, French, German, Portuguese, Japanese and Simplified Chinese; follows the macOS language preference.

Difficulty indicators describe relative technique and coordination, not weight, training intensity or a safety guarantee. Illustrations show phases of movement, not a prescribed training cadence.

<details>
<summary><strong>Update or uninstall</strong></summary>

Quit the app before updating or uninstalling.

```sh
brew update
brew upgrade kettlebell-workout
kettlebell-workout
```

```sh
brew uninstall kettlebell-workout
brew untap shamil-developer/kettlebell-workout
```

Uninstalling the package leaves saved workouts in the user's Application Support directory.

</details>

<details>
<summary><strong>Build from source</strong></summary>

Requires macOS 27.0 or later and **full Xcode 27 or newer**. The Command Line Tools alone do not include the SwiftData model macros.

```sh
make test
make run
```

`make build` creates a locally signed native app at `dist/Kettlebell Workout.app`.

</details>

---

[MIT](LICENSE) · [Releases](https://github.com/shamil-developer/kettlebell-workout/releases) · [Homebrew formula](Formula/kettlebell-workout.rb) · [Design guide](docs/DESIGN.md) · [Artwork attribution](Resources/ExerciseFrames/ATTRIBUTION.md)
