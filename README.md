# GeoCam

GeoCam is an Android-only Flutter camera app that previews a captured photo with a geolocation stamp and saves the composed image to the `GeoCam` gallery album. It has no login, ads, analytics, or crash-reporting SDK.

## Run

1. Install Flutter stable and an Android device or emulator.
2. From this directory run `flutter pub get`.
3. Run `flutter run`.

The app requests camera and location permission at runtime. Location is optional: photos still save with `Location unavailable` when GPS is disabled or unavailable.

## Tests and checks

```text
flutter analyze
flutter test
```

## Current layout

```text
lib/main.dart
android/app/src/main/AndroidManifest.xml
test/widget_test.dart
```

The core UI is intentionally kept in one small entry point for this first runnable build. The next extraction step is to split the existing models, settings controller, camera page, compose page, gallery page, and settings page into `features/camera`, `features/location`, `features/overlay`, `features/compose`, `features/gallery`, and `features/settings`.

## Known limitations

- The saved composition is a PNG rendered from the review boundary, so native EXIF GPS tags and JPEG quality 90 encoding are not yet applied.
- Map providers and map tile caching are not yet wired; the map setting is retained for the overlay API.
- Gallery browsing currently points users to the GeoCam album; MediaStore enumeration and delete/share actions remain to be added.
- A Google Static Maps key is not needed by this build. When a provider is added, keep it in `android/local.properties` or a resource named `GOOGLE_STATIC_MAPS_KEY`; never place it in Dart source.
