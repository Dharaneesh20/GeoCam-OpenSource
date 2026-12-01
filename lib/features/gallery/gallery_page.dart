import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:geocam/core/theme/neo_theme.dart';
import 'package:geocam/core/widgets/neo_widgets.dart';
import 'package:geocam/features/camera/camera_page.dart';
import 'package:share_plus/share_plus.dart';

class GalleryPage extends ConsumerWidget {
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final photos = ref
        .watch(sessionPhotosProvider)
        .where((p) => File(p).existsSync())
        .toList();

    return Scaffold(
      backgroundColor: neo.background,
      appBar: AppBar(
        title: const Text('GEOCAM GALLERY'),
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
              icon: Icons.open_in_new_sharp,
              tooltip: 'Open system gallery',
              onPressed: () async {
                try {
                  await Gal.open();
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Photos are saved in the GeoCam album'),
                      ),
                    );
                  }
                }
              },
              withShadow: false,
            ),
          ),
        ],
      ),
      body: photos.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: NeoCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.photo_library_outlined,
                        size: 40,
                        color: neo.textPrimary,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'NO SESSION PHOTOS YET',
                        style: NeoTypography.title(neo.textPrimary, size: 16),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Photos you save are stored in the GeoCam album on your device.',
                        textAlign: TextAlign.center,
                        style: NeoTypography.body(neo.textSecondary, size: 13),
                      ),
                      const SizedBox(height: 16),
                      NeoButton(
                        label: 'Open GeoCam Album',
                        icon: Icons.photo_album_outlined,
                        onPressed: () async {
                          try {
                            await Gal.open();
                          } catch (_) {}
                        },
                      ),
                    ],
                  ),
                ),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: photos.length,
              itemBuilder: (context, index) {
                final path = photos[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push<void>(
                      context,
                      NeoPageRoute(
                        builder: (_) => _FullPhotoView(path: path),
                      ),
                    );
                  },
                  child: Container(
                    decoration: neo.boxDecoration(
                      color: NeoColors.black,
                      shadowOffset: const Offset(3, 3),
                    ),
                    child: Image.file(File(path), fit: BoxFit.cover),
                  ),
                );
              },
            ),
    );
  }
}

class _FullPhotoView extends StatelessWidget {
  const _FullPhotoView({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Scaffold(
      backgroundColor: neo.background,
      appBar: AppBar(
        title: const Text('CAPTURED PHOTO'),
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
              icon: Icons.share_sharp,
              tooltip: 'Share',
              onPressed: () => SharePlus.instance.share(
                ShareParams(files: [XFile(path)]),
              ),
              withShadow: false,
            ),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Container(
            decoration: neo.boxDecoration(color: NeoColors.black),
            child: Image.file(File(path), fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
