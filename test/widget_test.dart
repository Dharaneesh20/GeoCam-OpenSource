import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geocam/core/theme/neo_theme.dart';
import 'package:geocam/features/landing/landing_page.dart';
import 'package:geocam/features/location/location_service.dart';
import 'package:geocam/features/overlay/location_stamp.dart';
import 'package:geocam/features/settings/settings_model.dart';
import 'package:geocam/features/settings/settings_page.dart';
import 'package:geocam/features/splash/splash_page.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('GeoStamp formats coordinates to six decimal places and handles null', () {
    final stamp = GeoStamp(
      lat: 28.54159,
      lng: 77.182223,
      address: 'B4, Block A, Qutab Institutional Area, New Delhi, Delhi 110016, India',
      shortTitle: 'New Delhi, Delhi, India',
      timestamp: DateTime(2024, 9, 18, 13, 5),
      accuracyMeters: 8,
    );
    expect(stamp.formattedCoordinates(), 'Lat 28.541590°  Long 77.182223°');
    expect(stamp.effectiveHeadline(), 'New Delhi, Delhi, India');

    final unavailable = GeoStamp(
      address: 'Location unavailable',
      timestamp: DateTime(2026, 12, 1),
    );
    expect(unavailable.formattedCoordinates(), 'LOCATION UNAVAILABLE');
  });

  test('AppSettings persists mapProvider, googleMapsApiKey, themeMode, and camera settings', () async {
    final settings = AppSettings();
    await settings.load();
    expect(settings.mapProviderPreference, MapProviderPreference.auto);
    expect(settings.flutterThemeMode, ThemeMode.system);
    expect(settings.googleMapsApiKey, '');

    await settings.setValue('mapProvider', 'osm');
    await settings.setValue('googleMapsApiKey', 'AIzaTestKey123');
    await settings.setValue('themeMode', 'dark');
    await settings.setValue('flashMode', 'auto');
    await settings.setValue('cameraQuality', 'veryHigh');

    final reloaded = AppSettings();
    await reloaded.load();
    expect(reloaded.mapProviderPreference, MapProviderPreference.osm);
    expect(reloaded.googleMapsApiKey, 'AIzaTestKey123');
    expect(reloaded.flutterThemeMode, ThemeMode.dark);
    expect(reloaded.flashMode, 'auto');
    expect(reloaded.cameraQuality, 'veryHigh');

    await reloaded.setValue('googleMapsApiKey', '');
    final cleared = AppSettings();
    await cleared.load();
    expect(cleared.googleMapsApiKey, '');
  });

  testWidgets('SplashPage displays branding and developer credit', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: NeoTheme.light(),
          home: const SplashPage(autoNavigate: false),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 950));

    expect(find.text('GEO CAM'), findsOneWidget);
    expect(find.text('Capture. Locate. Remember.'), findsOneWidget);
    expect(find.text('DEVELOPED BY DHARANEESH20'), findsOneWidget);
    expect(find.text('github.com/Dharaneesh20'), findsOneWidget);
  });

  testWidgets('LocationStamp shows unavailable state cleanly', (tester) async {
    final settings = AppSettings()..showMap = true;
    final stamp = GeoStamp(
      address: 'Address unavailable',
      timestamp: DateTime(2026, 12, 1, 21, 30, 42),
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: NeoTheme.light(),
          home: Scaffold(
            body: LocationStamp(stamp: stamp, settings: settings),
          ),
        ),
      ),
    );

    expect(find.text('LOCATION UNAVAILABLE'), findsOneWidget);
    expect(find.text('Map\nunavailable'), findsOneWidget);
  });

  testWidgets('GPSStatusIndicator supports long-press diagnostics callback', (
    tester,
  ) async {
    var longPressed = false;
    final pos = Position(
      longitude: 76.9558,
      latitude: 11.0168,
      timestamp: DateTime(2026, 12, 1),
      accuracy: 8.0,
      altitude: 0.0,
      altitudeAccuracy: 0.0,
      heading: 0.0,
      headingAccuracy: 0.0,
      speed: 0.0,
      speedAccuracy: 0.0,
    );
    final snapshot = LocationSnapshot(
      position: pos,
      status: GpsStatus.fixed,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: NeoTheme.light(),
        home: Scaffold(
          body: GPSStatusIndicator(
            snapshot: snapshot,
            onLongPress: () => longPressed = true,
          ),
        ),
      ),
    );

    expect(find.text('GPS ±8 m'), findsOneWidget);
    await tester.longPress(find.text('GPS ±8 m'));
    expect(longPressed, isTrue);
  });

  testWidgets('SettingsPage renders all sections and updates map provider', (
    tester,
  ) async {
    final settings = AppSettings();
    await settings.load();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [settingsProvider.overrideWith((_) => settings)],
        child: MaterialApp(
          theme: NeoTheme.light(),
          darkTheme: NeoTheme.dark(),
          themeMode: settings.flutterThemeMode,
          home: const SettingsPage(),
        ),
      ),
    );

    expect(find.text('CAMERA'), findsOneWidget);
    expect(find.text('LOCATION'), findsOneWidget);

    final mainScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('MAP'),
      200,
      scrollable: mainScrollable,
    );
    expect(find.text('MAP'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Leaflet / OpenStreetMap'),
      200,
      scrollable: mainScrollable,
    );
    await tester.ensureVisible(find.text('Leaflet / OpenStreetMap'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leaflet / OpenStreetMap'));
    await tester.pump();
    expect(settings.mapProviderPreference, MapProviderPreference.osm);

    await tester.scrollUntilVisible(
      find.text('github.com/Dharaneesh20'),
      250,
      scrollable: mainScrollable,
    );
    expect(find.text('Dharaneesh20'), findsOneWidget);
    expect(find.text('github.com/Dharaneesh20'), findsOneWidget);
  });

  testWidgets('LandingPage renders app overview, metrics, and developer footer', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: NeoTheme.light(),
          home: const LandingPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('GEOCAM'), findsOneWidget);
    expect(find.text('OPEN CAMERA →'), findsOneWidget);

    final mainScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('DEVELOPED BY DHARANEESH20'),
      200,
      scrollable: mainScrollable,
    );
    expect(find.text('DEVELOPED BY DHARANEESH20'), findsOneWidget);
    expect(find.text('github.com/Dharaneesh20'), findsOneWidget);
  });
}
