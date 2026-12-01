import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocam/core/theme/neo_theme.dart';
import 'package:geocam/core/widgets/neo_widgets.dart';

/// Bottom/side Neo-Brutalist camera control panel with gallery, shutter, and flip controls.
class CameraControlPanel extends StatelessWidget {
  const CameraControlPanel({
    super.key,
    required this.onCapture,
    required this.onOpenGallery,
    required this.onFlipCamera,
    required this.canFlip,
    this.isCapturing = false,
    this.lastPhotoPath,
    this.isLandscape = false,
  });

  final VoidCallback onCapture;
  final VoidCallback onOpenGallery;
  final VoidCallback? onFlipCamera;
  final bool canFlip;
  final bool isCapturing;
  final String? lastPhotoPath;
  final bool isLandscape;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final galleryButton = _GalleryThumbnailButton(
      photoPath: lastPhotoPath,
      onTap: onOpenGallery,
    );
    final shutterButton = _NeoShutterButton(
      onCapture: onCapture,
      isCapturing: isCapturing,
    );
    final flipButton = NeoIconButton(
      icon: Icons.flip_camera_android_sharp,
      tooltip: 'Switch camera',
      onPressed: canFlip ? onFlipCamera : null,
      size: 52,
      iconSize: 24,
      backgroundColor: neo.surface,
      iconColor: neo.textPrimary,
    );

    if (isLandscape) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: neo.background,
          border: Border(left: BorderSide(color: neo.border, width: 2.5)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [flipButton, shutterButton, galleryButton],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      decoration: BoxDecoration(
        color: neo.background,
        border: Border(top: BorderSide(color: neo.border, width: 2.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [galleryButton, shutterButton, flipButton],
      ),
    );
  }
}

class _GalleryThumbnailButton extends StatefulWidget {
  const _GalleryThumbnailButton({
    required this.photoPath,
    required this.onTap,
  });

  final String? photoPath;
  final VoidCallback onTap;

  @override
  State<_GalleryThumbnailButton> createState() =>
      _GalleryThumbnailButtonState();
}

class _GalleryThumbnailButtonState extends State<_GalleryThumbnailButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final hasFile =
        widget.photoPath != null && File(widget.photoPath!).existsSync();
    final translate = _pressed ? const Offset(3, 3) : Offset.zero;
    final shadow = _pressed ? Offset.zero : const Offset(3, 3);

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        transform: Matrix4.translationValues(translate.dx, translate.dy, 0),
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: neo.surface,
          border: Border.all(color: neo.border, width: 2),
          boxShadow: [
            BoxShadow(color: neo.shadowColor, offset: shadow, blurRadius: 0),
          ],
        ),
        child: hasFile
            ? Image.file(File(widget.photoPath!), fit: BoxFit.cover)
            : Icon(
                Icons.photo_library_outlined,
                size: 24,
                color: neo.textPrimary,
              ),
      ),
    );
  }
}

class _NeoShutterButton extends StatefulWidget {
  const _NeoShutterButton({
    required this.onCapture,
    required this.isCapturing,
  });

  final VoidCallback onCapture;
  final bool isCapturing;

  @override
  State<_NeoShutterButton> createState() => _NeoShutterButtonState();
}

class _NeoShutterButtonState extends State<_NeoShutterButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final active = !widget.isCapturing;
    final translate = _pressed && active ? const Offset(4, 4) : Offset.zero;
    final shadow = _pressed && active ? Offset.zero : const Offset(4, 4);

    return GestureDetector(
      onTapDown: active ? (_) => setState(() => _pressed = true) : null,
      onTapUp: active ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: active ? () => setState(() => _pressed = false) : null,
      onTap: active
          ? () {
              HapticFeedback.heavyImpact();
              widget.onCapture();
            }
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        transform: Matrix4.translationValues(translate.dx, translate.dy, 0),
        width: 76,
        height: 76,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: neo.surface,
          shape: BoxShape.circle,
          border: Border.all(color: NeoColors.black, width: 3),
          boxShadow: [
            BoxShadow(color: neo.shadowColor, offset: shadow, blurRadius: 0),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            color: active ? NeoColors.electricYellow : neo.surfaceAlt,
            shape: BoxShape.circle,
            border: Border.all(color: NeoColors.black, width: 2.5),
          ),
          child: Center(
            child: widget.isCapturing
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: NeoColors.black,
                    ),
                  )
                : Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: NeoColors.black,
                      border: Border.all(color: NeoColors.black, width: 1.5),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
