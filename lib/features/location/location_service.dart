import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

enum GpsStatus {
  acquiring,
  fixed,
  approximate,
  serviceDisabled,
  permissionDenied,
  unavailable,
}

class LocationSnapshot {
  const LocationSnapshot({
    this.position,
    this.address = 'Address unavailable',
    this.shortTitle = '',
    this.status = GpsStatus.acquiring,
    this.permission,
    this.serviceEnabled = true,
    this.isApproximate = false,
    this.lastUpdated,
    this.errorDetail,
  });

  final Position? position;
  final String address;
  final String shortTitle;
  final GpsStatus status;
  final LocationPermission? permission;
  final bool serviceEnabled;
  final bool isApproximate;
  final DateTime? lastUpdated;
  final String? errorDetail;

  double? get accuracyMeters => position?.accuracy;

  String get statusLabel {
    switch (status) {
      case GpsStatus.fixed:
        final acc = accuracyMeters;
        if (acc != null) return 'GPS ±${acc.toStringAsFixed(0)} m';
        return 'GPS fixed';
      case GpsStatus.approximate:
        final acc = accuracyMeters;
        if (acc != null) return 'Approximate ±${acc.toStringAsFixed(0)} m';
        return 'Approximate GPS';
      case GpsStatus.acquiring:
        return 'Acquiring GPS…';
      case GpsStatus.serviceDisabled:
        return 'Location off';
      case GpsStatus.permissionDenied:
        return 'Permission denied';
      case GpsStatus.unavailable:
        return 'Location unavailable';
    }
  }

  LocationSnapshot copyWith({
    Position? position,
    String? address,
    String? shortTitle,
    GpsStatus? status,
    LocationPermission? permission,
    bool? serviceEnabled,
    bool? isApproximate,
    DateTime? lastUpdated,
    String? errorDetail,
    bool clearPosition = false,
  }) {
    return LocationSnapshot(
      position: clearPosition ? null : (position ?? this.position),
      address: address ?? this.address,
      shortTitle: shortTitle ?? this.shortTitle,
      status: status ?? this.status,
      permission: permission ?? this.permission,
      serviceEnabled: serviceEnabled ?? this.serviceEnabled,
      isApproximate: isApproximate ?? this.isApproximate,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      errorDetail: errorDetail ?? this.errorDetail,
    );
  }
}

class CaptureLocationResult {
  const CaptureLocationResult({
    this.position,
    required this.address,
    this.shortTitle = '',
    this.isApproximate = false,
  });

  final Position? position;
  final String address;
  final String shortTitle;
  final bool isApproximate;
}

final locationControllerProvider =
    StateNotifierProvider<LocationController, LocationSnapshot>(
      (ref) => LocationController(),
    );

class LocationController extends StateNotifier<LocationSnapshot> {
  LocationController() : super(const LocationSnapshot());

  StreamSubscription<Position>? _positionSub;
  StreamSubscription<ServiceStatus>? _serviceSub;
  final Map<String, ({String address, String shortTitle})> _addressCache =
      <String, ({String address, String shortTitle})>{};
  final List<String> _diagnosticsLog = <String>[];
  bool _initialized = false;
  bool _geocodingInFlight = false;
  String? _lastGeocodedBucket;

  List<String> get diagnosticsLog => List.unmodifiable(_diagnosticsLog);

  int get addressCacheCount => _addressCache.length;

  void _log(String message) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final ss = now.second.toString().padLeft(2, '0');
    _diagnosticsLog.insert(0, '[$hh:$mm:$ss] $message');
    if (_diagnosticsLog.length > 80) {
      _diagnosticsLog.removeRange(80, _diagnosticsLog.length);
    }
  }

  Future<void> initialize({bool requestPermissionIfDenied = true}) async {
    if (_initialized) return;
    _initialized = true;
    _log('Initializing location pipeline');

    try {
      _serviceSub ??= Geolocator.getServiceStatusStream().listen((svc) {
        _log('Location service changed: ${svc.name}');
        if (svc == ServiceStatus.disabled) {
          state = state.copyWith(
            serviceEnabled: false,
            status: GpsStatus.serviceDisabled,
          );
        } else {
          state = state.copyWith(serviceEnabled: true);
          refreshLocation(requestPermissionIfDenied: false);
        }
      });
    } catch (e) {
      _log('Service status stream unavailable: $e');
    }

    await refreshLocation(
      requestPermissionIfDenied: requestPermissionIfDenied,
    );
  }

  Future<void> refreshLocation({bool requestPermissionIfDenied = false}) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _log('Location service is disabled');
        state = state.copyWith(
          serviceEnabled: false,
          status: GpsStatus.serviceDisabled,
        );
        return;
      }

      var permission = await Geolocator.checkPermission();
      _log('Checked permission: ${permission.name}');
      if (permission == LocationPermission.denied &&
          requestPermissionIfDenied) {
        permission = await Geolocator.requestPermission();
        _log('Requested permission -> ${permission.name}');
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        state = state.copyWith(
          serviceEnabled: true,
          permission: permission,
          status: GpsStatus.permissionDenied,
        );
        return;
      }

      bool isApproximate = false;
      try {
        final accStatus = await Geolocator.getLocationAccuracy();
        isApproximate = accStatus == LocationAccuracyStatus.reduced;
        _log('Location accuracy status: ${accStatus.name}');
      } catch (e) {
        _log('getLocationAccuracy unavailable: $e');
      }

      state = state.copyWith(
        serviceEnabled: true,
        permission: permission,
        isApproximate: isApproximate,
        status: state.position != null
            ? (isApproximate ? GpsStatus.approximate : GpsStatus.fixed)
            : GpsStatus.acquiring,
      );

      // Fast initial fix from last known position
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null && mounted) {
        _log(
          'Last known position: ${lastKnown.latitude.toStringAsFixed(5)}, '
          '${lastKnown.longitude.toStringAsFixed(5)} '
          '(±${lastKnown.accuracy.toStringAsFixed(0)}m)',
        );
        _onNewPosition(lastKnown, isApproximate: isApproximate);
      }

      await _startPositionStream();
    } catch (e) {
      _log('Location refresh error: $e');
      if (mounted) {
        state = state.copyWith(
          status: GpsStatus.unavailable,
          errorDetail: '$e',
        );
      }
    }
  }

  Future<void> _startPositionStream() async {
    await _positionSub?.cancel();
    _positionSub =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 5,
          ),
        ).listen(
          (pos) async {
            bool isApprox = state.isApproximate;
            try {
              final accStatus = await Geolocator.getLocationAccuracy();
              isApprox = accStatus == LocationAccuracyStatus.reduced;
            } catch (_) {}
            _onNewPosition(pos, isApproximate: isApprox);
          },
          onError: (Object error) {
            _log('Position stream error: $error');
            if (mounted && state.position == null) {
              state = state.copyWith(
                status: GpsStatus.unavailable,
                errorDetail: '$error',
              );
            }
          },
        );
  }

  void _onNewPosition(Position pos, {required bool isApproximate}) {
    if (!mounted) return;
    final approxByAccuracy = isApproximate || pos.accuracy > 100;
    state = state.copyWith(
      position: pos,
      isApproximate: approxByAccuracy,
      status: approxByAccuracy ? GpsStatus.approximate : GpsStatus.fixed,
      lastUpdated: DateTime.now(),
      errorDetail: null,
    );
    _resolveAddressFor(pos);
  }

  String _bucketKey(double lat, double lng) =>
      '${lat.toStringAsFixed(4)},${lng.toStringAsFixed(4)}';

  Future<({String address, String shortTitle})> _resolveAddressFor(
    Position pos,
  ) async {
    final bucket = _bucketKey(pos.latitude, pos.longitude);
    final cached = _addressCache[bucket];
    if (cached != null) {
      if (mounted &&
          (state.address != cached.address ||
              state.shortTitle != cached.shortTitle)) {
        state = state.copyWith(
          address: cached.address,
          shortTitle: cached.shortTitle,
        );
      }
      return cached;
    }

    if (_geocodingInFlight && _lastGeocodedBucket == bucket) {
      return (address: state.address, shortTitle: state.shortTitle);
    }

    _geocodingInFlight = true;
    _lastGeocodedBucket = bucket;

    try {
      final marks = await placemarkFromCoordinates(
        pos.latitude,
        pos.longitude,
      );
      if (marks.isNotEmpty) {
        final p = marks.first;
        final formatted = [
          p.name,
          p.street,
          p.subLocality,
          p.locality,
          p.administrativeArea,
          p.postalCode,
          p.country,
        ].where((x) => x?.trim().isNotEmpty == true).toSet().join(', ');

        final short = [
          p.locality,
          p.administrativeArea,
          p.country,
        ].where((x) => x?.trim().isNotEmpty == true).toSet().join(', ');

        if (formatted.isNotEmpty) {
          final entry = (address: formatted, shortTitle: short);
          _addressCache[bucket] = entry;
          _log('Geocoded address cached for $bucket');
          if (mounted) {
            state = state.copyWith(address: formatted, shortTitle: short);
          }
          return entry;
        }
      }
    } catch (e) {
      _log('Geocoding failed for $bucket: $e');
    } finally {
      _geocodingInFlight = false;
    }

    return (address: state.address, shortTitle: state.shortTitle);
  }

  /// Acquires position for photo capture with an 8-second timeout.
  Future<CaptureLocationResult> acquireForCapture() async {
    if (state.position != null) {
      final pos = state.position!;
      final resolved = await _resolveAddressFor(pos);
      return CaptureLocationResult(
        position: pos,
        address: resolved.address,
        shortTitle: resolved.shortTitle,
        isApproximate: state.isApproximate,
      );
    }

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      final permission = await Geolocator.checkPermission();
      if (!serviceEnabled ||
          permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const CaptureLocationResult(
          position: null,
          address: 'Location unavailable',
        );
      }

      _log('Acquiring GPS for capture (8s timeout)');
      final pos =
          await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              timeLimit: Duration(seconds: 8),
            ),
          );

      _onNewPosition(pos, isApproximate: state.isApproximate);
      final resolved = await _resolveAddressFor(pos);
      return CaptureLocationResult(
        position: pos,
        address: resolved.address,
        shortTitle: resolved.shortTitle,
        isApproximate: state.isApproximate || pos.accuracy > 100,
      );
    } catch (e) {
      _log('Capture GPS acquisition failed/timed out: $e');
      return const CaptureLocationResult(
        position: null,
        address: 'Location unavailable',
      );
    }
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _serviceSub?.cancel();
    super.dispose();
  }
}
