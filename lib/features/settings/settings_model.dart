import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum MapProviderPreference {
  auto,
  google,
  osm;

  String get key => name;

  String get label {
    switch (this) {
      case MapProviderPreference.auto:
        return 'Auto (Google → Leaflet/OSM)';
      case MapProviderPreference.google:
        return 'Google (auto-fallback to Leaflet/OSM)';
      case MapProviderPreference.osm:
        return 'Leaflet / OpenStreetMap';
    }
  }

  static MapProviderPreference fromString(String? value) {
    return MapProviderPreference.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MapProviderPreference.auto,
    );
  }
}

final settingsProvider = ChangeNotifierProvider<AppSettings>(
  (_) => AppSettings(),
);

class AppSettings extends ChangeNotifier {
  // Stamp & overlay
  bool showMap = true;
  bool showAddress = true;
  bool showBadge = true;
  bool use24Hour = false;
  String note = '';
  String datePattern = 'dd/MM/yyyy';
  String stampScale = 'medium';

  // Camera
  String flashMode = 'off'; // off | auto | always | torch
  String defaultCamera = 'rear'; // rear | front
  String cameraQuality = 'high'; // medium | high | veryHigh

  // Map
  String mapProvider = 'auto'; // auto | google | osm
  String googleMapsApiKey = '';

  // Appearance
  String themeMode = 'system'; // system | light | dark

  ThemeMode get flutterThemeMode {
    switch (themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  MapProviderPreference get mapProviderPreference =>
      MapProviderPreference.fromString(mapProvider);

  FlashMode get cameraFlashMode {
    switch (flashMode) {
      case 'auto':
        return FlashMode.auto;
      case 'always':
        return FlashMode.always;
      case 'torch':
        return FlashMode.torch;
      default:
        return FlashMode.off;
    }
  }

  ResolutionPreset get resolutionPreset {
    switch (cameraQuality) {
      case 'medium':
        return ResolutionPreset.medium;
      case 'veryHigh':
        return ResolutionPreset.veryHigh;
      default:
        return ResolutionPreset.high;
    }
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    showMap = p.getBool('showMap') ?? true;
    showAddress = p.getBool('showAddress') ?? true;
    showBadge = p.getBool('showBadge') ?? true;
    use24Hour = p.getBool('use24Hour') ?? false;
    note = p.getString('note') ?? '';
    datePattern = p.getString('datePattern') ?? datePattern;
    stampScale = p.getString('stampScale') ?? stampScale;
    flashMode = p.getString('flashMode') ?? flashMode;
    defaultCamera = p.getString('defaultCamera') ?? defaultCamera;
    cameraQuality = p.getString('cameraQuality') ?? cameraQuality;
    mapProvider = p.getString('mapProvider') ?? mapProvider;
    googleMapsApiKey = p.getString('googleMapsApiKey') ?? '';
    themeMode = p.getString('themeMode') ?? themeMode;
    notifyListeners();
  }

  Future<void> setValue(String key, Object value) async {
    final p = await SharedPreferences.getInstance();
    if (value is bool) {
      await p.setBool(key, value);
    } else {
      await p.setString(key, '$value');
    }

    switch (key) {
      case 'showMap':
        showMap = value as bool;
      case 'showAddress':
        showAddress = value as bool;
      case 'showBadge':
        showBadge = value as bool;
      case 'use24Hour':
        use24Hour = value as bool;
      case 'note':
        note = value as String;
      case 'datePattern':
        datePattern = value as String;
      case 'stampScale':
        stampScale = value as String;
      case 'flashMode':
        flashMode = value as String;
      case 'defaultCamera':
        defaultCamera = value as String;
      case 'cameraQuality':
        cameraQuality = value as String;
      case 'mapProvider':
        mapProvider = value as String;
      case 'googleMapsApiKey':
        googleMapsApiKey = value as String;
      case 'themeMode':
        themeMode = value as String;
    }
    notifyListeners();
  }
}
