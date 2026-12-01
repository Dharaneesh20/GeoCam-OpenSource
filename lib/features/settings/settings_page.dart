import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocam/core/theme/neo_theme.dart';
import 'package:geocam/core/widgets/neo_widgets.dart';
import 'package:geocam/features/location/diagnostics_page.dart';
import 'package:geocam/features/location/location_service.dart';
import 'package:geocam/features/location/map_thumbnail_service.dart';
import 'package:geocam/features/settings/settings_model.dart';
import 'package:geocam/features/splash/splash_page.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  static final Uri _githubUri = Uri.parse('https://github.com/Dharaneesh20');

  Future<void> _openGithub(BuildContext context) async {
    final launched = await launchUrl(
      _githubUri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open github.com/Dharaneesh20')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final s = ref.watch(settingsProvider);
    final location = ref.watch(locationControllerProvider);

    return Scaffold(
      backgroundColor: neo.background,
      appBar: AppBar(
        title: const Text('SETTINGS'),
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: NeoIconButton(
            icon: Icons.arrow_back_sharp,
            onPressed: () => Navigator.pop(context),
            withShadow: false,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          const NeoSectionHeader(title: 'Camera'),
          NeoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                NeoSettingsTile(
                  leading: Icons.flash_on_sharp,
                  title: 'Flash preference',
                  subtitle: s.flashMode.toUpperCase(),
                  trailing: _NeoChipSelector<String>(
                    value: s.flashMode,
                    items: const {
                      'off': 'Off',
                      'auto': 'Auto',
                      'always': 'On',
                      'torch': 'Torch',
                    },
                    onChanged: (v) => s.setValue('flashMode', v),
                  ),
                ),
                NeoSettingsTile(
                  leading: Icons.flip_camera_android_sharp,
                  title: 'Default camera',
                  subtitle: s.defaultCamera == 'front'
                      ? 'Front lens'
                      : 'Rear lens',
                  trailing: _NeoChipSelector<String>(
                    value: s.defaultCamera,
                    items: const {'rear': 'Rear', 'front': 'Front'},
                    onChanged: (v) => s.setValue('defaultCamera', v),
                  ),
                ),
                NeoSettingsTile(
                  leading: Icons.hd_outlined,
                  title: 'Camera quality',
                  subtitle: _qualityLabel(s.cameraQuality),
                  showDivider: false,
                  trailing: _NeoChipSelector<String>(
                    value: s.cameraQuality,
                    items: const {
                      'medium': 'Med',
                      'high': 'High',
                      'veryHigh': 'Max',
                    },
                    onChanged: (v) => s.setValue('cameraQuality', v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const NeoSectionHeader(title: 'Location'),
          NeoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                NeoSettingsTile(
                  leading: Icons.verified_user_outlined,
                  title: 'Permission status',
                  subtitle: location.permission?.name.toUpperCase() ?? 'CHECKING',
                  trailing: NeoStatusBadge(
                    label: location.permission == LocationPermission.always ||
                            location.permission == LocationPermission.whileInUse
                        ? 'GRANTED'
                        : 'CHECK',
                    indicatorColor:
                        location.permission == LocationPermission.always ||
                            location.permission == LocationPermission.whileInUse
                        ? NeoColors.success
                        : NeoColors.error,
                  ),
                ),
                NeoSettingsTile(
                  leading: Icons.gps_fixed_sharp,
                  title: 'Location service',
                  subtitle: location.serviceEnabled
                      ? 'Device GPS enabled'
                      : 'Location service turned off',
                  trailing: NeoStatusBadge(
                    label: location.serviceEnabled ? 'ON' : 'OFF',
                    indicatorColor: location.serviceEnabled
                        ? NeoColors.success
                        : NeoColors.error,
                  ),
                ),
                NeoSettingsTile(
                  leading: Icons.my_location_sharp,
                  title: 'GPS accuracy',
                  subtitle: location.statusLabel,
                  trailing: const Icon(Icons.chevron_right_sharp),
                  onTap: () => Navigator.push<void>(
                    context,
                    NeoPageRoute(
                      builder: (_) => const LocationDiagnosticsPage(),
                    ),
                  ),
                ),
                NeoSettingsTile(
                  leading: Icons.settings_input_antenna_sharp,
                  title: 'Open location settings',
                  subtitle: 'Enable or adjust device GPS mode',
                  trailing: const Icon(Icons.open_in_new_sharp, size: 18),
                  onTap: Geolocator.openLocationSettings,
                ),
                NeoSettingsTile(
                  leading: Icons.admin_panel_settings_outlined,
                  title: 'Open app permission settings',
                  subtitle: 'Manage camera & location permissions',
                  trailing: const Icon(Icons.open_in_new_sharp, size: 18),
                  showDivider: false,
                  onTap: Geolocator.openAppSettings,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const NeoSectionHeader(title: 'Map'),
          NeoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ...MapProviderPreference.values.map((pref) {
                  final selected = s.mapProviderPreference == pref;
                  return NeoSettingsTile(
                    leading: Icons.map_outlined,
                    title: pref.label,
                    subtitle: _mapSubtitle(pref),
                    showDivider: true,
                    trailing: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: selected ? neo.accent : neo.surfaceAlt,
                        border: Border.all(color: neo.border, width: 2),
                      ),
                      child: selected
                          ? const Icon(
                              Icons.check_sharp,
                              size: 14,
                              color: NeoColors.black,
                            )
                          : null,
                    ),
                    onTap: () => s.setValue('mapProvider', pref.key),
                  );
                }),
                _GoogleApiKeyTile(settings: s),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const NeoSectionHeader(title: 'Stamp & Overlay'),
          NeoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                NeoSettingsTile(
                  leading: Icons.grid_view_sharp,
                  title: 'Show map thumbnail',
                  trailing: NeoSwitch(
                    value: s.showMap,
                    onChanged: (v) => s.setValue('showMap', v),
                  ),
                ),
                NeoSettingsTile(
                  leading: Icons.place_outlined,
                  title: 'Show address',
                  trailing: NeoSwitch(
                    value: s.showAddress,
                    onChanged: (v) => s.setValue('showAddress', v),
                  ),
                ),
                NeoSettingsTile(
                  leading: Icons.verified_outlined,
                  title: 'Show GEO CAM badge',
                  trailing: NeoSwitch(
                    value: s.showBadge,
                    onChanged: (v) => s.setValue('showBadge', v),
                  ),
                ),
                NeoSettingsTile(
                  leading: Icons.schedule_sharp,
                  title: '24-hour time',
                  trailing: NeoSwitch(
                    value: s.use24Hour,
                    onChanged: (v) => s.setValue('use24Hour', v),
                  ),
                ),
                NeoSettingsTile(
                  leading: Icons.calendar_today_sharp,
                  title: 'Date format',
                  trailing: _NeoChipSelector<String>(
                    value: s.datePattern,
                    items: const {
                      'dd/MM/yyyy': 'DD/MM',
                      'MM/dd/yyyy': 'MM/DD',
                    },
                    onChanged: (v) => s.setValue('datePattern', v),
                  ),
                ),
                NeoSettingsTile(
                  leading: Icons.aspect_ratio_sharp,
                  title: 'Stamp scale',
                  trailing: _NeoChipSelector<String>(
                    value: s.stampScale,
                    items: const {
                      'small': 'S',
                      'medium': 'M',
                      'large': 'L',
                    },
                    onChanged: (v) => s.setValue('stampScale', v),
                  ),
                ),
                NeoSettingsTile(
                  leading: Icons.edit_note_sharp,
                  title: 'Custom note',
                  subtitle: s.note.isEmpty ? 'None' : s.note,
                  trailing: const Icon(Icons.edit_sharp, size: 18),
                  showDivider: false,
                  onTap: () => _editNoteDialog(context, s),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const NeoSectionHeader(title: 'Appearance'),
          NeoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _themeOptionTile(
                  context,
                  s,
                  keyValue: 'light',
                  title: 'Light mode',
                  icon: Icons.light_mode_sharp,
                ),
                _themeOptionTile(
                  context,
                  s,
                  keyValue: 'dark',
                  title: 'Dark mode',
                  icon: Icons.dark_mode_sharp,
                ),
                _themeOptionTile(
                  context,
                  s,
                  keyValue: 'system',
                  title: 'System default',
                  icon: Icons.brightness_auto_sharp,
                  showDivider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const NeoSectionHeader(title: 'About'),
          NeoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                const NeoSettingsTile(
                  leading: Icons.camera_alt_outlined,
                  title: 'Application',
                  subtitle: 'GeoCam — Neo-Brutalist Geotag Camera',
                ),
                const NeoSettingsTile(
                  leading: Icons.tag_sharp,
                  title: 'Version',
                  subtitle: '1.0.0+1',
                ),
                const NeoSettingsTile(
                  leading: Icons.person_outline_sharp,
                  title: 'Developer',
                  subtitle: 'Dharaneesh20',
                ),
                NeoSettingsTile(
                  leading: Icons.code_sharp,
                  title: 'GitHub',
                  subtitle: 'github.com/Dharaneesh20',
                  showDivider: false,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GitHubMarkIcon(size: 16, color: neo.secondaryAccent),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.open_in_new_sharp,
                        size: 16,
                        color: neo.secondaryAccent,
                      ),
                    ],
                  ),
                  onTap: () => _openGithub(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _themeOptionTile(
    BuildContext context,
    AppSettings s, {
    required String keyValue,
    required String title,
    required IconData icon,
    bool showDivider = true,
  }) {
    final neo = context.neo;
    final selected = s.themeMode == keyValue;
    return NeoSettingsTile(
      leading: icon,
      title: title,
      showDivider: showDivider,
      trailing: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: selected ? neo.accent : neo.surfaceAlt,
          border: Border.all(color: neo.border, width: 2),
        ),
        child: selected
            ? const Icon(Icons.check_sharp, size: 14, color: NeoColors.black)
            : null,
      ),
      onTap: () => s.setValue('themeMode', keyValue),
    );
  }

  String _qualityLabel(String q) {
    switch (q) {
      case 'medium':
        return 'Medium (720p)';
      case 'veryHigh':
        return 'Very High (Max)';
      default:
        return 'High (1080p)';
    }
  }

  String _mapSubtitle(MapProviderPreference pref) {
    switch (pref) {
      case MapProviderPreference.auto:
        return 'Tries Google Static Maps, falls back to OpenStreetMap';
      case MapProviderPreference.google:
        return 'Uses Google Static Maps when API key is configured';
      case MapProviderPreference.osm:
        return 'Uses OpenStreetMap tiles directly';
    }
  }

  Future<void> _editNoteDialog(BuildContext context, AppSettings s) async {
    final controller = TextEditingController(text: s.note);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('CUSTOM NOTE'),
        content: TextField(
          controller: controller,
          maxLength: 80,
          decoration: const InputDecoration(
            hintText: 'Add a short tag or project note…',
            border: OutlineInputBorder(borderRadius: BorderRadius.zero),
          ),
        ),
        actions: [
          NeoButton(
            label: 'Cancel',
            variant: NeoButtonVariant.surface,
            onPressed: () => Navigator.pop(dialogContext),
          ),
          NeoButton(
            label: 'Save',
            variant: NeoButtonVariant.primary,
            onPressed: () => Navigator.pop(dialogContext, controller.text),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) {
      await s.setValue('note', result.trim());
    }
  }
}

class _NeoChipSelector<T> extends StatelessWidget {
  const _NeoChipSelector({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: items.entries.map((entry) {
        final selected = entry.key == value;
        return GestureDetector(
          onTap: () => onChanged(entry.key),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: selected ? neo.accent : neo.surfaceAlt,
              border: Border.all(color: neo.border, width: 1.5),
            ),
            child: Text(
              entry.value.toUpperCase(),
              style: NeoTypography.label(
                selected ? NeoColors.black : neo.textPrimary,
                size: 10,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _GoogleApiKeyTile extends ConsumerStatefulWidget {
  const _GoogleApiKeyTile({required this.settings});

  final AppSettings settings;

  @override
  ConsumerState<_GoogleApiKeyTile> createState() => _GoogleApiKeyTileState();
}

class _GoogleApiKeyTileState extends ConsumerState<_GoogleApiKeyTile> {
  late final TextEditingController _controller;
  bool _obscured = true;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.settings.googleMapsApiKey);
  }

  @override
  void didUpdateWidget(covariant _GoogleApiKeyTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.settings.googleMapsApiKey != _controller.text &&
        widget.settings.googleMapsApiKey.isEmpty) {
      _controller.text = '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveKey() async {
    final trimmed = _controller.text.trim();
    await widget.settings.setValue('googleMapsApiKey', trimmed);
    ref.read(mapThumbnailServiceProvider).clearCache();
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          trimmed.isEmpty
              ? 'GOOGLE API KEY REMOVED'
              : 'GOOGLE API KEY SAVED',
        ),
      ),
    );
  }

  Future<void> _deleteKey() async {
    _controller.clear();
    await widget.settings.setValue('googleMapsApiKey', '');
    ref.read(mapThumbnailServiceProvider).clearCache();
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('GOOGLE API KEY DELETED')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final hasSavedKey = widget.settings.googleMapsApiKey.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: neo.surfaceAlt,
                  border: Border.all(color: neo.border, width: 1.5),
                ),
                child: Icon(Icons.key_sharp, size: 17, color: neo.textPrimary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Google Static Maps API Key',
                      style: NeoTypography.body(
                        neo.textPrimary,
                        size: 14,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasSavedKey
                          ? 'Saved on device — replace or delete anytime'
                          : 'Optional: enter your own key for Google satellite maps',
                      style: NeoTypography.body(neo.textSecondary, size: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            obscureText: _obscured,
            autocorrect: false,
            enableSuggestions: false,
            style: NeoTypography.mono(neo.textPrimary, size: 12),
            decoration: InputDecoration(
              hintText: 'AIzaSy...',
              hintStyle: NeoTypography.mono(neo.textSecondary, size: 12),
              filled: true,
              fillColor: neo.surfaceAlt,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(color: neo.border, width: 1.5),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(color: neo.border, width: 1.5),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.zero,
                borderSide: BorderSide(color: neo.secondaryAccent, width: 2),
              ),
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscured = !_obscured),
                icon: Icon(
                  _obscured
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 18,
                  color: neo.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: NeoButton(
                  label: hasSavedKey ? 'Replace Key' : 'Save Key',
                  icon: Icons.save_sharp,
                  variant: NeoButtonVariant.primary,
                  isExpanded: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  onPressed: _saveKey,
                ),
              ),
              if (hasSavedKey) ...[
                const SizedBox(width: 10),
                NeoButton(
                  label: 'Delete',
                  icon: Icons.delete_outline_sharp,
                  variant: NeoButtonVariant.danger,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  onPressed: _deleteKey,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
