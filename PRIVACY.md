# Privacy Policy

**Effective date:** December 2, 2026

GeoCam is a local-first geotagged camera application. It does not use advertising, analytics, account registration, or cloud synchronization.

## Information handled

- **Camera:** GeoCam captures photos using the device camera.
- **Location:** Fine or approximate location is used to stamp coordinates and addresses onto photos and to request map thumbnails.
- **Address data:** Address text is obtained by the geocoding service supplied with the app or Android platform.
- **Photos:** Captured and composed photos are saved to the device's GeoCam gallery or shared through Android app-sharing actions.
- **Preferences:** Camera, map, stamp, and appearance preferences are stored locally with Android SharedPreferences.
- **Google Static Maps API key:** If entered by the user, the key is stored locally on the device and sent only in requests to Google Static Maps.

## Network services

GeoCam may contact:

- Google Static Maps, if the user provides a Google API key and selects a Google-capable provider.
- OpenStreetMap tile servers when the app uses Leaflet/OpenStreetMap or falls back to it.

These requests receive network information such as the device IP address and approximate or exact coordinates needed to obtain a map image. Their use is subject to the applicable provider's privacy policy and terms.

The app does not send photos or custom notes to GeoCam-operated servers.

## Permissions

- **Camera:** needed to display the camera preview and capture photos.
- **Fine and approximate location:** needed to obtain GPS coordinates and address information.
- **Internet:** needed to download optional map thumbnails and open external project links.

Permissions can be changed in Android system settings. Some features may not work without them.

## Data retention and deletion

GeoCam stores preferences and photos on the user's device. Photos remain until the user deletes them. App preferences can be reset by clearing GeoCam's app data. Exported or shared photos remain wherever they were sent.

## Third parties

GeoCam's source code is MIT licensed and has no advertising or analytics SDK. The app uses Flutter and open-source Android/Dart dependencies. Optional external map providers are not required for core photo capture, because Leaflet/OpenStreetMap and built-in device location remain available.

## Contact

Privacy questions or requests can be sent through GitHub: https://github.com/Dharaneesh20.
