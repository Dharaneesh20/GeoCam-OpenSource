import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocam/core/theme/neo_theme.dart';
import 'package:geocam/core/widgets/neo_widgets.dart';
import 'package:geocam/features/location/location_service.dart';
import 'package:geocam/features/location/map_thumbnail_service.dart';
import 'package:geocam/features/settings/settings_model.dart';
import 'package:intl/intl.dart';

class GeoStamp {
  const GeoStamp({
    this.lat,
    this.lng,
    required this.address,
    this.shortTitle = '',
    required this.timestamp,
    this.accuracyMeters,
    this.isApproximate = false,
    this.note,
  });

  final double? lat;
  final double? lng;
  final String address;
  final String shortTitle;
  final DateTime timestamp;
  final double? accuracyMeters;
  final bool isApproximate;
  final String? note;

  bool get hasCoordinates => lat != null && lng != null;

  String formattedCoordinates() {
    if (lat == null || lng == null) return 'LOCATION UNAVAILABLE';
    return 'Lat ${lat!.toStringAsFixed(6)}°  Long ${lng!.toStringAsFixed(6)}°';
  }

  String effectiveHeadline() {
    if (!hasCoordinates) return 'Location unavailable';
    if (shortTitle.trim().isNotEmpty) return shortTitle.trim();
    if (address.trim().isNotEmpty && address != 'Address unavailable') {
      final parts = address
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (parts.length >= 3) {
        return parts.sublist(parts.length - 3).join(', ');
      }
      return address;
    }
    return 'Location acquired';
  }
}

/// Top-bar GPS status indicator (Neo-Brutalist app chrome, outside photo overlay).
class GPSStatusIndicator extends StatelessWidget {
  const GPSStatusIndicator({
    super.key,
    required this.snapshot,
    this.onTap,
    this.onLongPress,
  });

  final LocationSnapshot snapshot;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  Color _indicatorColor() {
    switch (snapshot.status) {
      case GpsStatus.fixed:
        return NeoColors.success;
      case GpsStatus.acquiring:
      case GpsStatus.approximate:
        return NeoColors.electricYellow;
      case GpsStatus.permissionDenied:
      case GpsStatus.serviceDisabled:
        return NeoColors.error;
      case GpsStatus.unavailable:
        return NeoColors.neutralGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: NeoStatusBadge(
        key: ValueKey('${snapshot.status.name}:${snapshot.statusLabel}'),
        label: snapshot.statusLabel,
        indicatorColor: _indicatorColor(),
        onTap: onTap,
        onLongPress: onLongPress,
      ),
    );
  }
}

/// Clean rounded-square map thumbnail matching the reference photo overlay (no brutalism).
class MapThumbnail extends ConsumerStatefulWidget {
  const MapThumbnail({
    super.key,
    required this.lat,
    required this.lng,
    required this.providerPreference,
    this.googleApiKey = '',
    this.size = 96,
    this.forCapture = false,
  });

  final double? lat;
  final double? lng;
  final MapProviderPreference providerPreference;
  final String googleApiKey;
  final double size;
  final bool forCapture;

  @override
  ConsumerState<MapThumbnail> createState() => _MapThumbnailState();
}

class _MapThumbnailState extends ConsumerState<MapThumbnail> {
  Uint8List? _bytes;
  bool _loading = false;
  String? _loadedKey;

  @override
  void initState() {
    super.initState();
    _loadIfNeeded();
  }

  @override
  void didUpdateWidget(covariant MapThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lat != widget.lat ||
        oldWidget.lng != widget.lng ||
        oldWidget.providerPreference != widget.providerPreference ||
        oldWidget.googleApiKey != widget.googleApiKey) {
      _loadIfNeeded();
    }
  }

  Future<void> _loadIfNeeded() async {
    final lat = widget.lat;
    final lng = widget.lng;
    if (lat == null || lng == null) {
      if (mounted && _bytes != null) {
        setState(() {
          _bytes = null;
          _loadedKey = null;
        });
      }
      return;
    }

    final service = ref.read(mapThumbnailServiceProvider);
    final cached = service.getCached(
      lat,
      lng,
      widget.providerPreference,
      googleApiKey: widget.googleApiKey,
    );
    if (cached != null) {
      if (mounted) {
        setState(() {
          _bytes = cached.bytes;
          _loading = false;
          _loadedKey = '${lat.toStringAsFixed(4)},${lng.toStringAsFixed(4)}';
        });
      }
      return;
    }

    final requestKey =
        '${widget.providerPreference.name}:${widget.googleApiKey.hashCode}:'
        '${(lat * 3000).round()},${(lng * 3000).round()}';
    if (_loadedKey == requestKey && _loading) return;

    _loadedKey = requestKey;
    if (mounted) setState(() => _loading = true);

    final result = await service.fetchThumbnail(
      lat: lat,
      lng: lng,
      preference: widget.providerPreference,
      googleApiKey: widget.googleApiKey,
    );

    if (!mounted || _loadedKey != requestKey) return;
    setState(() {
      _bytes = result?.bytes;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasCoords = widget.lat != null && widget.lng != null;

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: widget.size,
        height: widget.size,
        color: const Color(0xFF424242),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (!hasCoords || (_bytes == null && !_loading))
              _MapUnavailablePlaceholder(size: widget.size),
            if (_loading && _bytes == null)
              const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white70,
                  ),
                ),
              ),
            if (_bytes != null)
              AnimatedOpacity(
                opacity: _bytes != null ? 1.0 : 0.0,
                duration: widget.forCapture
                    ? Duration.zero
                    : const Duration(milliseconds: 240),
                child: Image.memory(
                  _bytes!,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                ),
              ),
            if (_bytes != null)
              const Center(
                child: Icon(
                  Icons.location_on,
                  color: Color(0xFFE53935),
                  size: 26,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MapUnavailablePlaceholder extends StatelessWidget {
  const _MapUnavailablePlaceholder({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF525252),
      padding: const EdgeInsets.all(6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.map_outlined,
            size: size * 0.28,
            color: Colors.white70,
          ),
          const SizedBox(height: 4),
          const Text(
            'Map\nunavailable',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

/// Classic translucent GPS Map Camera overlay matching the reference image (no brutalism).
class LocationStamp extends StatelessWidget {
  const LocationStamp({
    super.key,
    required this.stamp,
    required this.settings,
    this.forCapture = false,
  });

  final GeoStamp stamp;
  final AppSettings settings;
  final bool forCapture;

  double _scaleFactor() {
    switch (settings.stampScale) {
      case 'small':
        return 0.85;
      case 'large':
        return 1.12;
      default:
        return 1.0;
    }
  }

  String _formatGmtOffset(DateTime dt) {
    final offset = dt.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final abs = offset.abs();
    final hh = abs.inHours.toString().padLeft(2, '0');
    final mm = (abs.inMinutes % 60).toString().padLeft(2, '0');
    return 'GMT $sign$hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final scale = _scaleFactor();
    final dateStr = DateFormat(settings.datePattern).format(stamp.timestamp);
    final timeStr = DateFormat(
      settings.use24Hour ? 'HH:mm' : 'hh:mm a',
    ).format(stamp.timestamp);
    final gmtStr = _formatGmtOffset(stamp.timestamp);
    final mapSize = 94.0 * scale;

    final latLine = stamp.hasCoordinates
        ? 'Lat ${stamp.lat!.toStringAsFixed(6)}°'
        : 'LOCATION UNAVAILABLE';
    final lngLine = stamp.hasCoordinates
        ? 'Long ${stamp.lng!.toStringAsFixed(6)}°'
        : null;

    final addressText = stamp.hasCoordinates
        ? (stamp.address.trim().isEmpty
              ? 'Address unavailable'
              : stamp.address)
        : 'Address unavailable';

    return AnimatedOpacity(
      opacity: 1,
      duration: forCapture
          ? Duration.zero
          : const Duration(milliseconds: 220),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (settings.showMap) ...[
            MapThumbnail(
              lat: stamp.lat,
              lng: stamp.lng,
              providerPreference: settings.mapProviderPreference,
              googleApiKey: settings.googleMapsApiKey,
              size: mapSize,
              forCapture: forCapture,
            ),
            SizedBox(width: 8 * scale),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (settings.showBadge)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8 * scale,
                      vertical: 3 * scale,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xA6000000),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(6),
                        topRight: Radius.circular(6),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 15 * scale,
                          height: 15 * scale,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A73E8),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Icon(
                            Icons.photo_camera,
                            size: 10 * scale,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 5 * scale),
                        Text(
                          'GPS Map Camera',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11 * scale,
                            fontWeight: FontWeight.w600,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 11 * scale,
                    vertical: 8 * scale,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x9E000000),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(6),
                      topRight: settings.showBadge
                          ? Radius.zero
                          : const Radius.circular(6),
                      bottomLeft: const Radius.circular(6),
                      bottomRight: const Radius.circular(6),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        stamp.effectiveHeadline(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15 * scale,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      if (settings.showAddress) ...[
                        SizedBox(height: 2 * scale),
                        Text(
                          addressText,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.95),
                            fontSize: 11.5 * scale,
                            fontWeight: FontWeight.w400,
                            height: 1.25,
                          ),
                        ),
                      ],
                      SizedBox(height: 3 * scale),
                      Text(
                        latLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5 * scale,
                          fontWeight: FontWeight.w400,
                          height: 1.25,
                        ),
                      ),
                      if (lngLine != null)
                        Text(
                          lngLine,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.5 * scale,
                            fontWeight: FontWeight.w400,
                            height: 1.25,
                          ),
                        ),
                      Text(
                        '$dateStr $timeStr $gmtStr',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5 * scale,
                          fontWeight: FontWeight.w400,
                          height: 1.25,
                        ),
                      ),
                      if (stamp.note?.trim().isNotEmpty == true) ...[
                        SizedBox(height: 2 * scale),
                        Text(
                          stamp.note!.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11 * scale,
                            fontWeight: FontWeight.w400,
                            height: 1.2,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
