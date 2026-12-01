import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocam/core/theme/neo_theme.dart';
import 'package:geocam/core/widgets/neo_widgets.dart';
import 'package:geocam/features/location/location_service.dart';
import 'package:geocam/features/location/map_thumbnail_service.dart';
import 'package:geocam/features/settings/settings_model.dart';
import 'package:geolocator/geolocator.dart';

/// Location diagnostics screen accessible by long-pressing the GPS status text.
class LocationDiagnosticsPage extends ConsumerWidget {
  const LocationDiagnosticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final location = ref.watch(locationControllerProvider);
    final controller = ref.read(locationControllerProvider.notifier);
    final settings = ref.watch(settingsProvider);
    final mapService = ref.watch(mapThumbnailServiceProvider);
    final pos = location.position;

    return Scaffold(
      backgroundColor: neo.background,
      appBar: AppBar(
        title: const Text('GPS DIAGNOSTICS'),
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: NeoIconButton(
            icon: Icons.arrow_back_sharp,
            onPressed: () => Navigator.pop(context),
            withShadow: false,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: NeoIconButton(
              icon: Icons.refresh_sharp,
              tooltip: 'Refresh GPS',
              onPressed: () => controller.refreshLocation(
                requestPermissionIfDenied: true,
              ),
              withShadow: false,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const NeoSectionHeader(title: 'Signal & Permission'),
          NeoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _DiagRow(
                  label: 'GPS Status',
                  value: location.statusLabel,
                ),
                _DiagRow(
                  label: 'Location Service',
                  value: location.serviceEnabled ? 'ENABLED' : 'DISABLED',
                ),
                _DiagRow(
                  label: 'Permission',
                  value: location.permission?.name.toUpperCase() ?? 'UNKNOWN',
                ),
                _DiagRow(
                  label: 'Accuracy Mode',
                  value: location.isApproximate ? 'APPROXIMATE' : 'PRECISE',
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const NeoSectionHeader(title: 'Coordinates & Geocoding'),
          NeoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _DiagRow(
                  label: 'Latitude',
                  value: pos != null ? pos.latitude.toStringAsFixed(6) : '—',
                ),
                _DiagRow(
                  label: 'Longitude',
                  value: pos != null ? pos.longitude.toStringAsFixed(6) : '—',
                ),
                _DiagRow(
                  label: 'Accuracy',
                  value: pos != null
                      ? '±${pos.accuracy.toStringAsFixed(1)} m'
                      : '—',
                ),
                _DiagRow(
                  label: 'Altitude',
                  value: pos != null
                      ? '${pos.altitude.toStringAsFixed(1)} m'
                      : '—',
                ),
                _DiagRow(
                  label: 'Address Cache',
                  value: '${controller.addressCacheCount} entries',
                ),
                _DiagRow(
                  label: 'Resolved Address',
                  value: location.address,
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const NeoSectionHeader(title: 'Map Pipeline'),
          NeoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _DiagRow(
                  label: 'Selected Provider',
                  value: settings.mapProviderPreference.label,
                ),
                _DiagRow(
                  label: 'Google Key Configured',
                  value: mapService.hasGoogleKey(settings.googleMapsApiKey)
                      ? 'YES'
                      : 'NO (OSM FALLBACK)',
                ),
                _DiagRow(
                  label: 'Map Cache Entries',
                  value: '${mapService.cacheCount}',
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: NeoButton(
                  label: 'Location Settings',
                  icon: Icons.location_on_outlined,
                  variant: NeoButtonVariant.surface,
                  isExpanded: true,
                  onPressed: Geolocator.openLocationSettings,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NeoButton(
                  label: 'App Permissions',
                  icon: Icons.security_sharp,
                  variant: NeoButtonVariant.secondary,
                  isExpanded: true,
                  onPressed: Geolocator.openAppSettings,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const NeoSectionHeader(title: 'Event Log'),
          NeoCard(
            color: neo.surfaceAlt,
            child: controller.diagnosticsLog.isEmpty
                ? Text(
                    'No diagnostic events recorded yet.',
                    style: NeoTypography.mono(neo.textSecondary, size: 11),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: controller.diagnosticsLog
                        .take(25)
                        .map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              entry,
                              style: NeoTypography.mono(
                                neo.textPrimary,
                                size: 10.5,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DiagRow extends StatelessWidget {
  const _DiagRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(bottom: BorderSide(color: neo.border, width: 1.5))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(
              label.toUpperCase(),
              style: NeoTypography.label(neo.textSecondary, size: 10.5),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: NeoTypography.mono(neo.textPrimary, size: 11.5),
            ),
          ),
        ],
      ),
    );
  }
}
