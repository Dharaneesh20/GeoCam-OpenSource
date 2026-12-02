<p align="center">
  <img src="assets/images/app_logo.png" alt="GeoCam Logo" width="110" />
</p>

<h1 align="center">GeoCam</h1>

<p align="center">
  <strong>Capture. Locate. Remember.</strong><br/>
  Open-source Android geotagged camera built with Flutter. No ads, no trackers, no lock-in.
</p>

<p align="center">
  <a href="https://github.com/Dharaneesh20/GeoCam-OpenSource/actions/workflows/flutter.yml">
    <img src="https://github.com/Dharaneesh20/GeoCam-OpenSource/actions/workflows/flutter.yml/badge.svg?branch=main" alt="Flutter CI/CD status" />
  </a>
  <a href="https://github.com/Dharaneesh20/GeoCam-OpenSource/releases/">
    <img src="https://img.shields.io/badge/Download-Latest%20APK-16A34A?style=for-the-badge&logo=android&logoColor=white" alt="Download Latest Release APK" />
  </a>
</p>

---

## What it does

GeoCam stamps real-time GPS coordinates, street addresses, timestamps, and a live map thumbnail directly onto your photos — in both portrait and landscape.

- **Live GPS & Geocoding** — Fine and approximate location support with an 8-second capture fallback and long-press GPS diagnostics.
- **Smart Map Thumbnails** — Bring your own Google Static Maps API key in Settings, or let it automatically fall back to **Leaflet / OpenStreetMap** tiles.
- **Classic Photo Stamp** — Clean `GPS Map Camera` style overlay on both the live viewfinder and saved/shared photos.
- **Save & Share** — Exports composed photos straight to the `GeoCam` album or shares anywhere.

---

## Quick Start

```bash
flutter pub get
flutter run
```

Build a release APK:

```bash
flutter build apk --release
```

Run checks:

```bash
flutter analyze
flutter test
flutter build apk --release
```

### CI/CD Status

The GitHub Actions workflow runs analysis, tests, and a release APK build on every push and pull request to `main`. The badge above shows the latest GitHub status automatically: **passing** (green) or **failing** (red).

A local verification performed on 2026-12-02 passed:

- `flutter analyze --fatal-infos`
- `flutter test`
- `flutter build apk --release`

Tagged releases (`v*`) are published to GitHub Releases with the generated APK.

---

## Maps Setup (Optional)

No API key is required out of the box — GeoCam defaults to **Auto (Google → Leaflet/OSM)** and automatically falls back to OpenStreetMap tiles.

If you want Google satellite thumbnails, open **Settings → Map** inside the app and paste your own **Google Static Maps API key**. It is stored locally on your device and can be replaced or deleted anytime.

---

## Stack

- **Flutter** + **Riverpod**
- `camera` · `geolocator` · `geocoding` · `gal` · `share_plus` · `shared_preferences` · `url_launcher`

---

## Project Policies

- [MIT License](LICENSE)
- [Security Policy](SECURITY.md)
- [Code of Conduct](CODE_OF_CONDUCT.md)
- [Privacy Policy](PRIVACY.md)
- [F-Droid Submission Guide](FDROID.md)

---

## Developer

Built by **Dharaneesh20** — [github.com/Dharaneesh20](https://github.com/Dharaneesh20)
