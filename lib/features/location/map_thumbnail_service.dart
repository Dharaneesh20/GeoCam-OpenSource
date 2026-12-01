import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocam/features/settings/settings_model.dart';

final mapThumbnailServiceProvider = Provider<MapThumbnailService>(
  (_) => MapThumbnailService(),
);

class MapThumbnailResult {
  const MapThumbnailResult({
    required this.bytes,
    required this.providerUsed,
  });

  final Uint8List bytes;
  final String providerUsed;
}

class MapThumbnailService {
  static const String _googleMapsKey = String.fromEnvironment(
    'GOOGLE_STATIC_MAPS_KEY',
  );
  static const int _zoom = 16;
  static const int _maxCacheEntries = 24;

  final Map<String, MapThumbnailResult> _cache =
      <String, MapThumbnailResult>{};
  final Map<String, Future<MapThumbnailResult?>> _inFlight =
      <String, Future<MapThumbnailResult?>>{};

  int get cacheCount => _cache.length;

  bool hasGoogleKey(String? userKey) => _effectiveGoogleKey(userKey).isNotEmpty;

  String _effectiveGoogleKey(String? userKey) {
    final trimmed = userKey?.trim() ?? '';
    return trimmed.isNotEmpty ? trimmed : _googleMapsKey.trim();
  }

  /// Rounds coordinates to ~35m bucket so minor GPS jitter reuses cached map.
  String _bucketKey(
    double lat,
    double lng,
    MapProviderPreference pref,
    String? userKey,
  ) {
    final bLat = (lat * 3000).round() / 3000;
    final bLng = (lng * 3000).round() / 3000;
    final keyHash = _effectiveGoogleKey(userKey).isEmpty ? 'nokey' : 'key';
    return '${pref.name}:$keyHash:${bLat.toStringAsFixed(4)},${bLng.toStringAsFixed(4)}';
  }

  void clearCache() {
    _cache.clear();
  }

  MapThumbnailResult? getCached(
    double lat,
    double lng,
    MapProviderPreference pref, {
    String? googleApiKey,
  }) {
    return _cache[_bucketKey(lat, lng, pref, googleApiKey)];
  }

  Future<MapThumbnailResult?> fetchThumbnail({
    required double lat,
    required double lng,
    required MapProviderPreference preference,
    String? googleApiKey,
  }) {
    final key = _bucketKey(lat, lng, preference, googleApiKey);
    final cached = _cache[key];
    if (cached != null) return Future.value(cached);

    final existingFuture = _inFlight[key];
    if (existingFuture != null) return existingFuture;

    final future = _fetchInternal(
      lat: lat,
      lng: lng,
      preference: preference,
      googleApiKey: _effectiveGoogleKey(googleApiKey),
      cacheKey: key,
    ).whenComplete(() => _inFlight.remove(key));

    _inFlight[key] = future;
    return future;
  }

  Future<MapThumbnailResult?> _fetchInternal({
    required double lat,
    required double lng,
    required MapProviderPreference preference,
    required String googleApiKey,
    required String cacheKey,
  }) async {
    MapThumbnailResult? result;

    switch (preference) {
      case MapProviderPreference.auto:
        if (googleApiKey.isNotEmpty) {
          result = await _fetchGoogleStaticMap(lat, lng, googleApiKey);
        }
        result ??= await _fetchOsmTile(lat, lng);
      case MapProviderPreference.google:
        if (googleApiKey.isNotEmpty) {
          result = await _fetchGoogleStaticMap(lat, lng, googleApiKey);
        }
      case MapProviderPreference.osm:
        result = await _fetchOsmTile(lat, lng);
    }

    if (result != null) {
      if (_cache.length >= _maxCacheEntries) {
        _cache.remove(_cache.keys.first);
      }
      _cache[cacheKey] = result;
    }

    return result;
  }

  Future<MapThumbnailResult?> _fetchGoogleStaticMap(
    double lat,
    double lng,
    String apiKey,
  ) async {
    final uri = Uri.https('maps.googleapis.com', '/maps/api/staticmap', {
      'center': '$lat,$lng',
      'zoom': '$_zoom',
      'size': '180x180',
      'scale': '2',
      'maptype': 'hybrid',
      'markers': 'color:red|$lat,$lng',
      'key': apiKey,
    });
    final bytes = await _downloadBytes(uri);
    if (bytes == null) return null;
    return MapThumbnailResult(bytes: bytes, providerUsed: 'Google');
  }

  Future<MapThumbnailResult?> _fetchOsmTile(double lat, double lng) async {
    final tile = _latLngToOsmTile(lat, lng, _zoom);
    final uri = Uri.https(
      'tile.openstreetmap.org',
      '/$_zoom/${tile.$1}/${tile.$2}.png',
    );
    final bytes = await _downloadBytes(uri);
    if (bytes == null) return null;
    return MapThumbnailResult(bytes: bytes, providerUsed: 'OSM');
  }

  (int, int) _latLngToOsmTile(double lat, double lng, int zoom) {
    final n = math.pow(2.0, zoom).toDouble();
    final x = ((lng + 180.0) / 360.0 * n).floor().clamp(0, n.toInt() - 1);
    final latRad = lat * math.pi / 180.0;
    final y =
        ((1.0 - math.log(math.tan(latRad) + 1.0 / math.cos(latRad)) / math.pi) /
                2.0 *
                n)
            .floor()
            .clamp(0, n.toInt() - 1);
    return (x, y);
  }

  Future<Uint8List?> _downloadBytes(Uri uri) async {
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 5);
    try {
      final request = await client
          .getUrl(uri)
          .timeout(const Duration(seconds: 5));
      request.headers.set(
        HttpHeaders.userAgentHeader,
        'GeoCam-OpenSource/1.0 (+https://github.com/Dharaneesh20)',
      );
      final response = await request.close().timeout(
        const Duration(seconds: 6),
      );
      if (response.statusCode != HttpStatus.ok) return null;
      final builder = BytesBuilder(copy: false);
      await for (final chunk in response) {
        builder.add(chunk);
      }
      final data = builder.takeBytes();
      return data.isEmpty ? null : data;
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
