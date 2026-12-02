# F-Droid Submission Preparation

## Submission details

- **Application:** GeoCam
- **Package ID:** `com.geocam.geocam`
- **License:** MIT
- **Source:** https://github.com/Dharaneesh20/GeoCam-OpenSource
- **Issue tracker:** https://github.com/Dharaneesh20/GeoCam-OpenSource/issues
- **Privacy policy:** https://github.com/Dharaneesh20/GeoCam-OpenSource/blob/main/PRIVACY.md
- **Latest release tag:** `v1.0.0`
- **Dependency lockfile:** `pubspec.lock`
- **Flutter SDK used:** 3.47.2 (also pinned in `.fvmrc`)

## Build

```bash
flutter pub get
flutter build apk --release
```

The release APK is written to:

```text
build/app/outputs/flutter-apk/app-release.apk
```

The repository does not contain a developer or F-Droid signing key. F-Droid should build and sign the APK using its own infrastructure.

## Maps and proprietary services

GeoCam has no advertising, analytics, billing, or Firebase SDK. Google Static Maps is optional and is only used when the user enters their own Google API key. The default and no-key behavior uses Leaflet/OpenStreetMap.

F-Droid maintainers may set or retain the app's OSM-only default. Google Static Maps integration is not a mandatory dependency: there is no compiled Google Maps SDK or proprietary map library.

## Verification

Before submission:

```bash
flutter analyze
flutter test
flutter build apk --release
```

Both `flutter analyze` and `flutter test` currently pass. The release build should be tested on Android 7.0 or newer (the configured minimum SDK is 24).

## Release process

1. Update `pubspec.yaml` and `android/app/build.gradle.kts` version values as needed.
2. Commit the release and create an annotated tag such as `v1.1.0`.
3. Push the tag to GitHub.
4. Keep the package ID and signing identity unchanged.
5. Submit the source repository and tag to F-Droid Data.
