import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocam/core/theme/neo_theme.dart';
import 'package:geocam/core/widgets/neo_widgets.dart';
import 'package:geocam/features/camera/camera_control_panel.dart';
import 'package:geocam/features/compose/compose_page.dart';
import 'package:geocam/features/gallery/gallery_page.dart';
import 'package:geocam/features/location/diagnostics_page.dart';
import 'package:geocam/features/location/location_service.dart';
import 'package:geocam/features/overlay/location_stamp.dart';
import 'package:geocam/features/settings/settings_model.dart';
import 'package:geocam/features/settings/settings_page.dart';
import 'package:geolocator/geolocator.dart';

/// Shared session list of saved photo paths so GalleryPage can preview them.
final sessionPhotosProvider = StateProvider<List<String>>((_) => const []);

class CameraPage extends ConsumerStatefulWidget {
  const CameraPage({super.key});

  @override
  ConsumerState<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends ConsumerState<CameraPage>
    with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  int _cameraIndex = 0;
  bool _initializing = true;
  bool _capturing = false;
  String? _cameraError;
  bool _permissionDenied = false;
  bool _showCaptureFlash = false;
  Offset? _focusPoint;
  Timer? _focusTimer;
  String? _lastResolutionKey;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(() {
      ref.read(locationControllerProvider.notifier).initialize();
      _initCamera();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      final old = _controller;
      _controller = null;
      old?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      ref
          .read(locationControllerProvider.notifier)
          .refreshLocation(requestPermissionIfDenied: false);
      if (_controller == null && !_initializing) {
        _initCamera();
      }
    }
  }

  Future<void> _initCamera({int? forcedIndex}) async {
    if (mounted) {
      setState(() {
        _initializing = true;
        _cameraError = null;
        _permissionDenied = false;
      });
    }

    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _initializing = false;
            _cameraError = 'No camera hardware detected on this device.';
          });
        }
        return;
      }

      final settings = ref.read(settingsProvider);
      if (forcedIndex != null) {
        _cameraIndex = forcedIndex % _cameras.length;
      } else {
        final desiredLens = settings.defaultCamera == 'front'
            ? CameraLensDirection.front
            : CameraLensDirection.back;
        final matchIdx = _cameras.indexWhere(
          (c) => c.lensDirection == desiredLens,
        );
        _cameraIndex = matchIdx >= 0 ? matchIdx : 0;
      }

      final old = _controller;
      _controller = null;
      await old?.dispose();

      final nextController = CameraController(
        _cameras[_cameraIndex],
        settings.resolutionPreset,
        enableAudio: false,
      );
      _lastResolutionKey = settings.cameraQuality;

      await nextController.initialize();
      try {
        await nextController.unlockCaptureOrientation();
      } catch (_) {}
      try {
        await nextController.setFlashMode(settings.cameraFlashMode);
      } catch (_) {
        // Front cameras or some devices do not support all flash modes.
      }

      if (!mounted) {
        await nextController.dispose();
        return;
      }
      setState(() {
        _controller = nextController;
        _initializing = false;
      });
    } on CameraException catch (e) {
      final denied =
          e.code == 'CameraAccessDenied' ||
          e.code == 'CameraAccessDeniedWithoutPrompt' ||
          e.code == 'CameraAccessRestricted';
      if (mounted) {
        setState(() {
          _initializing = false;
          _permissionDenied = denied;
          _cameraError = denied
              ? 'Camera access is required to take geotagged photos.'
              : (e.description ?? 'Unable to initialize camera.');
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _initializing = false;
          _cameraError = 'Camera unavailable: $e';
        });
      }
    }
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2 || _initializing) return;
    await _initCamera(forcedIndex: (_cameraIndex + 1) % _cameras.length);
  }

  Future<void> _cycleFlash() async {
    final settings = ref.read(settingsProvider);
    const order = ['off', 'auto', 'always', 'torch'];
    final nextIdx = (order.indexOf(settings.flashMode) + 1) % order.length;
    final nextMode = order[nextIdx];
    await settings.setValue('flashMode', nextMode);
    try {
      await _controller?.setFlashMode(settings.cameraFlashMode);
    } catch (_) {}
  }

  Future<void> _onTapFocus(
    TapDownDetails details,
    BoxConstraints constraints,
  ) async {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return;

    final local = details.localPosition;
    final dx = (local.dx / constraints.maxWidth).clamp(0.0, 1.0);
    final dy = (local.dy / constraints.maxHeight).clamp(0.0, 1.0);

    setState(() => _focusPoint = local);
    _focusTimer?.cancel();
    _focusTimer = Timer(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _focusPoint = null);
    });

    try {
      await c.setFocusPoint(Offset(dx, dy));
      await c.setExposurePoint(Offset(dx, dy));
    } catch (_) {}
  }

  Future<void> _capture() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized || _capturing) return;

    setState(() {
      _capturing = true;
      _showCaptureFlash = true;
    });

    Future.delayed(const Duration(milliseconds: 110), () {
      if (mounted) setState(() => _showCaptureFlash = false);
    });

    try {
      final file = await c.takePicture();
      if (!mounted) return;
      final locationSnapshot = ref.read(locationControllerProvider);
      await Navigator.push<void>(
        context,
        NeoPageRoute(
          builder: (_) => ComposePage(
            path: file.path,
            initialLocation: locationSnapshot,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Capture failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  void _openDiagnostics() {
    Navigator.push<void>(
      context,
      NeoPageRoute(builder: (_) => const LocationDiagnosticsPage()),
    );
  }

  Future<void> _openSettings() async {
    await Navigator.push<void>(
      context,
      NeoPageRoute(builder: (_) => const SettingsPage()),
    );
    if (!mounted) return;
    final settings = ref.read(settingsProvider);
    if (_lastResolutionKey != settings.cameraQuality) {
      await _initCamera(forcedIndex: _cameraIndex);
    } else {
      try {
        await _controller?.setFlashMode(settings.cameraFlashMode);
      } catch (_) {}
    }
  }

  void _openGallery() {
    Navigator.push<void>(
      context,
      NeoPageRoute(builder: (_) => const GalleryPage()),
    );
  }

  IconData _flashIcon(String mode) {
    switch (mode) {
      case 'auto':
        return Icons.flash_auto_sharp;
      case 'always':
        return Icons.flash_on_sharp;
      case 'torch':
        return Icons.flashlight_on_sharp;
      default:
        return Icons.flash_off_sharp;
    }
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final settings = ref.watch(settingsProvider);
    final location = ref.watch(locationControllerProvider);
    final sessionPhotos = ref.watch(sessionPhotosProvider);
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    final topBar = _TopStatusBar(
      location: location,
      flashIcon: _flashIcon(settings.flashMode),
      flashModeLabel: settings.flashMode.toUpperCase(),
      onGpsTap: () {
        if (location.status == GpsStatus.serviceDisabled) {
          Geolocator.openLocationSettings();
        } else if (location.status == GpsStatus.permissionDenied) {
          Geolocator.openAppSettings();
        } else {
          ref
              .read(locationControllerProvider.notifier)
              .refreshLocation(requestPermissionIfDenied: true);
        }
      },
      onGpsLongPress: _openDiagnostics,
      onFlashTap: _cycleFlash,
      onSettingsTap: _openSettings,
    );

    final viewfinder = Expanded(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        child: Container(
          decoration: BoxDecoration(
            color: NeoColors.black,
            border: Border.all(color: neo.border, width: 2.5),
          ),
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildPreviewArea(),
                if (_controller != null && _controller!.value.isInitialized)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _CaptureReadyBadge(isCapturing: _capturing),
                  ),
                if (_focusPoint != null)
                  Positioned(
                    left: _focusPoint!.dx - 28,
                    top: _focusPoint!.dy - 28,
                    child: const _FocusReticle(),
                  ),
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 10,
                  child: _LiveStampClockWrapper(
                    location: location,
                    settings: settings,
                  ),
                ),
                IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _showCaptureFlash ? 0.88 : 0.0,
                    duration: const Duration(milliseconds: 90),
                    child: Container(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final controls = CameraControlPanel(
      onCapture: _capture,
      onOpenGallery: _openGallery,
      onFlipCamera: _flipCamera,
      canFlip: _cameras.length > 1,
      isCapturing: _capturing,
      lastPhotoPath: sessionPhotos.isNotEmpty ? sessionPhotos.first : null,
      isLandscape: isLandscape,
    );

    return Scaffold(
      backgroundColor: neo.background,
      body: SafeArea(
        child: isLandscape
            ? Row(
                children: [
                  Expanded(
                    child: Column(children: [topBar, viewfinder]),
                  ),
                  controls,
                ],
              )
            : Column(children: [topBar, viewfinder, controls]),
      ),
    );
  }

  Widget _buildPreviewArea() {
    final neo = context.neo;
    final c = _controller;

    if (_initializing) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: NeoColors.electricYellow),
            const SizedBox(height: 14),
            Text(
              'INITIALIZING CAMERA…',
              style: NeoTypography.label(NeoColors.white, size: 12),
            ),
          ],
        ),
      );
    }

    if (c == null || !c.value.isInitialized || _cameraError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: NeoCard(
            color: neo.surface,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _permissionDenied
                      ? Icons.no_photography_outlined
                      : Icons.videocam_off_outlined,
                  size: 36,
                  color: neo.error,
                ),
                const SizedBox(height: 12),
                Text(
                  _permissionDenied
                      ? 'CAMERA PERMISSION REQUIRED'
                      : 'CAMERA UNAVAILABLE',
                  textAlign: TextAlign.center,
                  style: NeoTypography.title(neo.textPrimary, size: 15),
                ),
                const SizedBox(height: 8),
                Text(
                  _cameraError ?? 'Unable to start camera preview.',
                  textAlign: TextAlign.center,
                  style: NeoTypography.body(neo.textSecondary, size: 13),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    NeoButton(
                      label: 'Retry',
                      icon: Icons.refresh_sharp,
                      onPressed: () => _initCamera(forcedIndex: _cameraIndex),
                    ),
                    if (_permissionDenied) ...[
                      const SizedBox(width: 10),
                      NeoButton(
                        label: 'Settings',
                        variant: NeoButtonVariant.secondary,
                        icon: Icons.settings_outlined,
                        onPressed: Geolocator.openAppSettings,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final previewSize = c.value.previewSize;
        final isPortrait =
            MediaQuery.orientationOf(context) == Orientation.portrait;

        Widget previewWidget;
        if (previewSize != null) {
          final width = isPortrait ? previewSize.height : previewSize.width;
          final height = isPortrait ? previewSize.width : previewSize.height;
          previewWidget = FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: width,
              height: height,
              child: CameraPreview(c),
            ),
          );
        } else {
          previewWidget = CameraPreview(c);
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) => _onTapFocus(details, constraints),
          child: previewWidget,
        );
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focusTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }
}

class _TopStatusBar extends StatelessWidget {
  const _TopStatusBar({
    required this.location,
    required this.flashIcon,
    required this.flashModeLabel,
    required this.onGpsTap,
    required this.onGpsLongPress,
    required this.onFlashTap,
    required this.onSettingsTap,
  });

  final LocationSnapshot location;
  final IconData flashIcon;
  final String flashModeLabel;
  final VoidCallback onGpsTap;
  final VoidCallback onGpsLongPress;
  final VoidCallback onFlashTap;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final canPop = Navigator.canPop(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: neo.background,
        border: Border(bottom: BorderSide(color: neo.border, width: 2.5)),
      ),
      child: Row(
        children: [
          if (canPop) ...[
            NeoIconButton(
              icon: Icons.arrow_back_sharp,
              tooltip: 'Back to Home',
              onPressed: () => Navigator.pop(context),
              size: 38,
              iconSize: 18,
              withShadow: false,
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: GPSStatusIndicator(
              snapshot: location,
              onTap: onGpsTap,
              onLongPress: onGpsLongPress,
            ),
          ),
          const SizedBox(width: 8),
          Tooltip(
            message: 'Flash: $flashModeLabel',
            child: NeoIconButton(
              icon: flashIcon,
              onPressed: onFlashTap,
              size: 38,
              iconSize: 18,
              withShadow: false,
              backgroundColor: flashModeLabel == 'OFF'
                  ? neo.surface
                  : neo.accent,
              iconColor: flashModeLabel == 'OFF'
                  ? neo.textPrimary
                  : NeoColors.black,
            ),
          ),
          const SizedBox(width: 8),
          NeoIconButton(
            icon: Icons.tune_sharp,
            tooltip: 'Settings',
            onPressed: onSettingsTap,
            size: 38,
            iconSize: 18,
            withShadow: false,
          ),
        ],
      ),
    );
  }
}

class _CaptureReadyBadge extends StatelessWidget {
  const _CaptureReadyBadge({required this.isCapturing});

  final bool isCapturing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: NeoColors.black.withOpacity(0.75),
        border: Border.all(color: NeoColors.white, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            color: isCapturing ? NeoColors.electricYellow : NeoColors.success,
          ),
          const SizedBox(width: 5),
          Text(
            isCapturing ? 'CAPTURING' : 'READY',
            style: NeoTypography.mono(NeoColors.white, size: 9.5),
          ),
        ],
      ),
    );
  }
}

class _FocusReticle extends StatelessWidget {
  const _FocusReticle();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1.25, end: 1.0),
      duration: const Duration(milliseconds: 180),
      builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          border: Border.all(color: NeoColors.electricYellow, width: 2.5),
        ),
        child: Center(
          child: Container(
            width: 6,
            height: 6,
            color: NeoColors.electricYellow,
          ),
        ),
      ),
    );
  }
}

/// Updates only the live stamp timestamp each second without rebuilding CameraPreview.
class _LiveStampClockWrapper extends StatefulWidget {
  const _LiveStampClockWrapper({
    required this.location,
    required this.settings,
  });

  final LocationSnapshot location;
  final AppSettings settings;

  @override
  State<_LiveStampClockWrapper> createState() => _LiveStampClockWrapperState();
}

class _LiveStampClockWrapperState extends State<_LiveStampClockWrapper> {
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pos = widget.location.position;
    final stamp = GeoStamp(
      lat: pos?.latitude,
      lng: pos?.longitude,
      address: widget.location.address,
      shortTitle: widget.location.shortTitle,
      timestamp: _now,
      accuracyMeters: pos?.accuracy,
      isApproximate: widget.location.isApproximate,
      note: widget.settings.note,
    );

    return LocationStamp(stamp: stamp, settings: widget.settings);
  }
}
