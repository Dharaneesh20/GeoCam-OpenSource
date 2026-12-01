import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

final settingsProvider = ChangeNotifierProvider((_) => AppSettings());
final locationProvider = StreamProvider<Position>((ref) async* {
  if (!await Geolocator.isLocationServiceEnabled()) return;
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied)
    permission = await Geolocator.requestPermission();
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever)
    return;
  yield* Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5,
    ),
  );
});

class AppSettings extends ChangeNotifier {
  bool showMap = true, showAddress = true, showBadge = true, use24Hour = false;
  String note = '', datePattern = 'dd/MM/yyyy', stampScale = 'medium';
  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    showMap = p.getBool('showMap') ?? true;
    showAddress = p.getBool('showAddress') ?? true;
    showBadge = p.getBool('showBadge') ?? true;
    use24Hour = p.getBool('use24Hour') ?? false;
    note = p.getString('note') ?? '';
    datePattern = p.getString('datePattern') ?? datePattern;
    stampScale = p.getString('stampScale') ?? stampScale;
    notifyListeners();
  }

  Future<void> setValue(String key, Object value) async {
    final p = await SharedPreferences.getInstance();
    if (value is bool)
      await p.setBool(key, value);
    else
      await p.setString(key, '$value');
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
    }
    notifyListeners();
  }
}

class GeoStamp {
  const GeoStamp({
    this.lat,
    this.lng,
    required this.address,
    required this.timestamp,
    this.note,
  });
  final double? lat, lng;
  final String address;
  final DateTime timestamp;
  final String? note;
}

class OverlayWidget extends StatelessWidget {
  const OverlayWidget({super.key, required this.stamp, required this.settings});
  final GeoStamp stamp;
  final AppSettings settings;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    color: Colors.black.withOpacity(.62),
    child: DefaultTextStyle(
      style: const TextStyle(color: Colors.white, fontSize: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (settings.showAddress)
            Text(
              stamp.address,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          Text(
            'Lat ${stamp.lat?.toStringAsFixed(6) ?? '—'}°  Long ${stamp.lng?.toStringAsFixed(6) ?? '—'}°',
          ),
          Text(
            '${DateFormat(settings.datePattern).format(stamp.timestamp)}  ${DateFormat(settings.use24Hour ? 'HH:mm' : 'hh:mm a').format(stamp.timestamp)}',
          ),
          if (stamp.note?.isNotEmpty == true)
            Text(stamp.note!, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    ),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = AppSettings();
  await settings.load();
  runApp(
    ProviderScope(
      overrides: [settingsProvider.overrideWith((_) => settings)],
      child: const GeoCamApp(),
    ),
  );
}

class GeoCamApp extends StatelessWidget {
  const GeoCamApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: ThemeData(
      colorSchemeSeed: Colors.indigo,
      brightness: Brightness.dark,
      useMaterial3: true,
    ),
    home: const CameraPage(),
  );
}

class CameraPage extends ConsumerStatefulWidget {
  const CameraPage({super.key});
  @override
  ConsumerState<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends ConsumerState<CameraPage> {
  CameraController? controller;
  List<CameraDescription> cameras = [];
  int cameraIndex = 0;
  String gps = 'Acquiring GPS…';
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      cameras = await availableCameras();
      controller = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller!.initialize();
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) setState(() => gps = 'Camera unavailable');
    }
  }

  Future<void> _capture() async {
    if (controller == null) return;
    try {
      final file = await controller!.takePicture();
      if (mounted)
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ComposePage(path: file.path)),
        );
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Capture failed')));
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      locationProvider,
      (_, next) => next.whenData((p) {
        if (mounted)
          setState(() => gps = 'GPS ±${p.accuracy.toStringAsFixed(0)}m');
      }),
    );
    final c = controller;
    if (c == null || !c.value.isInitialized)
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(gps),
            ],
          ),
        ),
      );
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(c),
          SafeArea(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Chip(label: Text(gps)),
                    IconButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsPage()),
                      ),
                      icon: const Icon(Icons.settings),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const GalleryPage()),
                      ),
                      icon: const Icon(Icons.photo_library, size: 30),
                    ),
                    FloatingActionButton(
                      onPressed: _capture,
                      child: const Icon(Icons.camera_alt),
                    ),
                    IconButton(
                      onPressed: cameras.length < 2
                          ? null
                          : () async {
                              cameraIndex = (cameraIndex + 1) % cameras.length;
                              await controller?.dispose();
                              controller = CameraController(
                                cameras[cameraIndex],
                                ResolutionPreset.high,
                                enableAudio: false,
                              );
                              await controller!.initialize();
                              if (mounted) setState(() {});
                            },
                      icon: const Icon(Icons.flip_camera_android, size: 30),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }
}

class ComposePage extends ConsumerStatefulWidget {
  const ComposePage({super.key, required this.path});
  final String path;
  @override
  ConsumerState<ComposePage> createState() => _ComposePageState();
}

class _ComposePageState extends ConsumerState<ComposePage> {
  final boundary = GlobalKey();
  Position? pos;
  String address = 'Address unavailable';
  bool saving = false;
  @override
  void initState() {
    super.initState();
    _location();
  }

  Future<void> _location() async {
    try {
      pos =
          await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            timeLimit: const Duration(seconds: 5),
          );
      final marks = await placemarkFromCoordinates(
        pos!.latitude,
        pos!.longitude,
      );
      if (marks.isNotEmpty) {
        final p = marks.first;
        address = [
          p.name,
          p.street,
          p.subLocality,
          p.locality,
          p.administrativeArea,
          p.postalCode,
          p.country,
        ].where((x) => x?.trim().isNotEmpty == true).join(', ');
      }
    } catch (_) {}
    if (mounted) setState(() {});
  }

  Future<void> _save() async {
    setState(() => saving = true);
    try {
      final ro =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await ro.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      await Gal.putImageBytes(data!.buffer.asUint8List(), album: 'GeoCam');
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Saved to GeoCam album')));
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Could not save photo')));
    }
    if (mounted) setState(() => saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final stamp = GeoStamp(
      lat: pos?.latitude,
      lng: pos?.longitude,
      address: pos == null ? 'Location unavailable' : address,
      timestamp: DateTime.now(),
      note: s.note,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Review photo')),
      body: Column(
        children: [
          Expanded(
            child: RepaintBoundary(
              key: boundary,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(File(widget.path), fit: BoxFit.contain),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: OverlayWidget(stamp: stamp, settings: s),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              onPressed: saving ? null : _save,
              icon: const Icon(Icons.save),
              label: Text(saving ? 'Saving…' : 'Save to GeoCam'),
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Show map thumbnail'),
            value: s.showMap,
            onChanged: (v) => s.setValue('showMap', v),
          ),
          SwitchListTile(
            title: const Text('Show address'),
            value: s.showAddress,
            onChanged: (v) => s.setValue('showAddress', v),
          ),
          SwitchListTile(
            title: const Text('Show GeoCam badge'),
            value: s.showBadge,
            onChanged: (v) => s.setValue('showBadge', v),
          ),
          SwitchListTile(
            title: const Text('24-hour time'),
            value: s.use24Hour,
            onChanged: (v) => s.setValue('use24Hour', v),
          ),
          ListTile(
            title: const Text('Date format'),
            trailing: DropdownButton<String>(
              value: s.datePattern,
              items: const [
                DropdownMenuItem(
                  value: 'dd/MM/yyyy',
                  child: Text('dd/MM/yyyy'),
                ),
                DropdownMenuItem(
                  value: 'MM/dd/yyyy',
                  child: Text('MM/dd/yyyy'),
                ),
              ],
              onChanged: (v) {
                if (v != null) s.setValue('datePattern', v);
              },
            ),
          ),
          ListTile(
            title: const Text('Stamp scale'),
            trailing: DropdownButton<String>(
              value: s.stampScale,
              items: const [
                DropdownMenuItem(value: 'small', child: Text('Small')),
                DropdownMenuItem(value: 'medium', child: Text('Medium')),
                DropdownMenuItem(value: 'large', child: Text('Large')),
              ],
              onChanged: (v) {
                if (v != null) s.setValue('stampScale', v);
              },
            ),
          ),
          ListTile(
            title: const Text('Custom note'),
            subtitle: Text(s.note.isEmpty ? 'None' : s.note),
            onTap: () async {
              final c = TextEditingController(text: s.note);
              final result = await showDialog<String>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Custom note'),
                  content: TextField(controller: c, maxLength: 80),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, c.text),
                      child: const Text('Save'),
                    ),
                  ],
                ),
              );
              if (result != null) s.setValue('note', result);
            },
          ),
        ],
      ),
    );
  }
}

class GalleryPage extends StatelessWidget {
  const GalleryPage({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: Text('Photos saved in the GeoCam album')),
  );
}
