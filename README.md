# MiniGlass

A 16-bit pixel hourglass timer for Android and iOS.

- Package: `ripe.mini.glass`
- Author: Ripaya <laren@tuta.io>
- Flutter: 3.47.9

## Features

- A pixel hourglass drawn from one fixed 4 px art cell. Swipe vertically to
  flip and start a fresh pour; tap to pause or resume. Sand volume scales with
  the configured duration and drains over exactly that duration.
- A 16-bit console look: 15-bit RGB colours, 4x4 ordered dithering, whole-cell
  navigation morphs and stepped sprite animation.
- `hh:mm:ss` time entry with normalisation, so 90 minutes becomes `01:30:00`.
- Glass, Stats and Settings tabs in a fixed-width floating capsule.
- Stats with today's total, a swipeable weekly bar chart, a monthly heatmap
  and recent history, including clearing today's records.
- Dark, light and system themes, an OLED pure-black toggle, monochrome and
  Nothing OS palettes, file backup/restore and a full data reset.

The original design brief is preserved in [`base_idea.md`](base_idea.md).

## Build

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.
GitHub Actions also builds a release APK on every push to `main` and exposes it
as the `miniglass-apk` artifact.
