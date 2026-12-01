import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:geocam/core/theme/neo_theme.dart';
import 'package:geocam/core/widgets/neo_widgets.dart';
import 'package:geocam/features/camera/camera_page.dart';
import 'package:geocam/features/location/location_service.dart';
import 'package:geocam/features/overlay/location_stamp.dart';
import 'package:geocam/features/settings/settings_model.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ComposePage extends ConsumerStatefulWidget {
  const ComposePage({
    super.key,
    required this.path,
    this.initialLocation,
  });

  final String path;
  final LocationSnapshot? initialLocation;

  @override
  ConsumerState<ComposePage> createState() => _ComposePageState();
}

class _ComposePageState extends ConsumerState<ComposePage> {
  final _boundaryKey = GlobalKey();
  late final DateTime _capturedAt;
  Position? _position;
  String _address = 'Address unavailable';
  String _shortTitle = '';
  bool _isApproximate = false;
  bool _acquiringLocation = false;
  bool _saving = false;
  bool _sharing = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _capturedAt = DateTime.now();
    final initial = widget.initialLocation;
    if (initial?.position != null) {
      _position = initial!.position;
      _address = initial.address;
      _shortTitle = initial.shortTitle;
      _isApproximate = initial.isApproximate;
    } else {
      _acquireLocation();
    }
  }

  Future<void> _acquireLocation() async {
    setState(() => _acquiringLocation = true);
    final result = await ref
        .read(locationControllerProvider.notifier)
        .acquireForCapture();
    if (!mounted) return;
    setState(() {
      _position = result.position;
      _address = result.address;
      _shortTitle = result.shortTitle;
      _isApproximate = result.isApproximate;
      _acquiringLocation = false;
    });
  }

  Future<Uint8List?> _renderComposedPng() async {
    final ro =
        _boundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (ro == null) return null;
    final image = await ro.toImage(pixelRatio: 2.5);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final bytes = await _renderComposedPng();
      if (bytes == null) throw StateError('Unable to render image');
      await Gal.putImageBytes(bytes, album: 'GeoCam');
      final dir = await getTemporaryDirectory();
      final previewFile = File(
        '${dir.path}/geocam_${_capturedAt.millisecondsSinceEpoch}.png',
      );
      await previewFile.writeAsBytes(bytes, flush: true);

      final current = ref.read(sessionPhotosProvider);
      ref.read(sessionPhotosProvider.notifier).state = [
        previewFile.path,
        ...current,
      ];

      if (mounted) {
        setState(() => _saved = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('SAVED TO GEOCAM ALBUM')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save photo: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final bytes = await _renderComposedPng();
      if (bytes == null) throw StateError('Unable to render image');
      final dir = await getTemporaryDirectory();
      final shareFile = File(
        '${dir.path}/geocam_share_${_capturedAt.millisecondsSinceEpoch}.png',
      );
      await shareFile.writeAsBytes(bytes, flush: true);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(shareFile.path)],
          text: _position != null
              ? 'Captured with GeoCam (${_position!.latitude.toStringAsFixed(5)}, ${_position!.longitude.toStringAsFixed(5)})'
              : 'Captured with GeoCam',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not share photo: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final settings = ref.watch(settingsProvider);

    final stamp = GeoStamp(
      lat: _position?.latitude,
      lng: _position?.longitude,
      address: _position == null ? 'Location unavailable' : _address,
      shortTitle: _shortTitle,
      timestamp: _capturedAt,
      accuracyMeters: _position?.accuracy,
      isApproximate: _isApproximate,
      note: settings.note,
    );
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    final photoStage = Expanded(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Container(
          decoration: neo.boxDecoration(
            color: NeoColors.black,
            borderWidth: 2.5,
            shadowOffset: const Offset(3, 3),
          ),
          child: RepaintBoundary(
            key: _boundaryKey,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  color: NeoColors.black,
                  child: Image.file(
                    File(widget.path),
                    fit: BoxFit.contain,
                  ),
                ),
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 10,
                  child: LocationStamp(
                    stamp: stamp,
                    settings: settings,
                    forCapture: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final retakeBtn = NeoButton(
      label: 'Retake',
      icon: Icons.refresh_sharp,
      variant: NeoButtonVariant.surface,
      isExpanded: true,
      onPressed: (_saving || _sharing) ? null : () => Navigator.pop(context),
    );
    final saveBtn = NeoButton(
      label: _saving ? 'Saving…' : 'Save',
      icon: Icons.save_alt_sharp,
      variant: NeoButtonVariant.primary,
      isExpanded: true,
      onPressed: _saving ? null : _save,
    );
    final shareBtn = NeoButton(
      label: _sharing ? 'Sharing…' : 'Share',
      icon: Icons.share_sharp,
      variant: NeoButtonVariant.secondary,
      isExpanded: true,
      onPressed: _sharing ? null : _share,
    );

    final actionBar = isLandscape
        ? Container(
            width: 156,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: neo.background,
              border: Border(left: BorderSide(color: neo.border, width: 2.5)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                saveBtn,
                const SizedBox(height: 12),
                shareBtn,
                const SizedBox(height: 12),
                retakeBtn,
              ],
            ),
          )
        : Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
            decoration: BoxDecoration(
              color: neo.background,
              border: Border(top: BorderSide(color: neo.border, width: 2.5)),
            ),
            child: Row(
              children: [
                Expanded(child: retakeBtn),
                const SizedBox(width: 10),
                Expanded(child: saveBtn),
                const SizedBox(width: 10),
                Expanded(child: shareBtn),
              ],
            ),
          );

    return Scaffold(
      backgroundColor: neo.background,
      appBar: AppBar(
        title: const Text('REVIEW PHOTO'),
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: NeoIconButton(
            icon: Icons.arrow_back_sharp,
            onPressed: () => Navigator.pop(context),
            withShadow: false,
          ),
        ),
        actions: [
          if (_acquiringLocation)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Center(
                child: NeoStatusBadge(
                  label: 'LOCATING…',
                  indicatorColor: NeoColors.electricYellow,
                ),
              ),
            )
          else if (_saved)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: Center(
                child: NeoStatusBadge(
                  label: 'SAVED',
                  indicatorColor: NeoColors.success,
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.96, end: 1.0),
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          builder: (context, scale, child) => Transform.scale(
            scale: scale,
            child: child,
          ),
          child: isLandscape
              ? Row(children: [photoStage, actionBar])
              : Column(children: [photoStage, actionBar]),
        ),
      ),
    );
  }
}
