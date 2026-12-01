import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocam/core/theme/neo_theme.dart';
import 'package:geocam/core/widgets/neo_widgets.dart';
import 'package:geocam/features/camera/camera_page.dart';
import 'package:geocam/features/gallery/gallery_page.dart';
import 'package:geocam/features/settings/settings_page.dart';
import 'package:geocam/features/splash/splash_page.dart';
import 'package:url_launcher/url_launcher.dart';

class LandingPage extends ConsumerStatefulWidget {
  const LandingPage({super.key});

  @override
  ConsumerState<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends ConsumerState<LandingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  static final Uri _githubUri = Uri.parse('https://github.com/Dharaneesh20');

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Animation<double> _stagger(double start, double end) => CurvedAnimation(
    parent: _animController,
    curve: Interval(start, end, curve: Curves.easeOutCubic),
  );

  void _openCamera() {
    Navigator.push<void>(
      context,
      NeoPageRoute(builder: (_) => const CameraPage()),
    );
  }

  void _openSettings() {
    Navigator.push<void>(
      context,
      NeoPageRoute(builder: (_) => const SettingsPage()),
    );
  }

  void _openGallery() {
    Navigator.push<void>(
      context,
      NeoPageRoute(builder: (_) => const GalleryPage()),
    );
  }

  Future<void> _openGithub() async {
    final ok = await launchUrl(
      _githubUri,
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open github.com/Dharaneesh20')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;

    return Scaffold(
      backgroundColor: neo.background,
      body: SafeArea(
        child: Column(
          children: [
            _TopBrandBar(
              onOpenCamera: _openCamera,
              onOpenSettings: _openSettings,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                children: [
                  _AnimatedSection(
                    animation: _stagger(0.0, 0.45),
                    child: _HeroCard(
                      onOpenCamera: _openCamera,
                      onOpenGallery: _openGallery,
                      onOpenSettings: _openSettings,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _AnimatedSection(
                    animation: _stagger(0.15, 0.6),
                    child: _MapKeyBanner(onConfigure: _openSettings),
                  ),
                  const SizedBox(height: 18),
                  _AnimatedSection(
                    animation: _stagger(0.28, 0.75),
                    child: const _CapabilitiesGrid(),
                  ),
                  const SizedBox(height: 18),
                  _AnimatedSection(
                    animation: _stagger(0.42, 0.88),
                    child: const _MetricsStrip(),
                  ),
                  const SizedBox(height: 18),
                  _AnimatedSection(
                    animation: _stagger(0.55, 1.0),
                    child: _DeveloperFooter(onOpenGithub: _openGithub),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedSection extends StatelessWidget {
  const _AnimatedSection({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.05),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}

class _TopBrandBar extends StatelessWidget {
  const _TopBrandBar({
    required this.onOpenCamera,
    required this.onOpenSettings,
  });

  final VoidCallback onOpenCamera;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: neo.surface,
        border: Border(bottom: BorderSide(color: neo.border, width: 2)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: NeoColors.black,
              border: Border.all(color: neo.border, width: 1.5),
            ),
            child: const Icon(
              Icons.camera_alt_outlined,
              size: 18,
              color: NeoColors.electricYellow,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'GEOCAM',
                      style: NeoTypography.title(neo.textPrimary, size: 15),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      color: NeoColors.black,
                      child: Text(
                        'STUDIO',
                        style: NeoTypography.label(NeoColors.white, size: 8.5),
                      ),
                    ),
                  ],
                ),
                Text(
                  'GEOTAGGED PHOTOGRAPHY & MAP STAMPING',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NeoTypography.mono(neo.textSecondary, size: 9),
                ),
              ],
            ),
          ),
          NeoIconButton(
            icon: Icons.tune_sharp,
            tooltip: 'Settings',
            onPressed: onOpenSettings,
            size: 38,
            iconSize: 18,
            withShadow: false,
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.onOpenCamera,
    required this.onOpenGallery,
    required this.onOpenSettings,
  });

  final VoidCallback onOpenCamera;
  final VoidCallback onOpenGallery;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return NeoCard(
      padding: const EdgeInsets.all(18),
      shadowOffset: const Offset(4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: const [
              _TagPill(
                label: 'LIVE GPS LOCK',
                color: NeoColors.cobaltBlue,
                icon: Icons.gps_fixed_sharp,
              ),
              _TagPill(
                label: 'GOOGLE + LEAFLET FALLBACK',
                color: NeoColors.success,
                icon: Icons.map_outlined,
              ),
              _TagPill(
                label: '0% TRACKING',
                color: NeoColors.indigoPurple,
                icon: Icons.shield_outlined,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 4,
            children: [
              Text(
                'CAPTURE ',
                style: NeoTypography.display(neo.textPrimary, size: 24),
              ),
              _HighlightedWord('VERIFIED', NeoColors.electricYellow),
              Text(
                ' GEOTAGGED ',
                style: NeoTypography.display(neo.textPrimary, size: 24),
              ),
              _HighlightedWord('MOMENTS', NeoColors.electricYellow),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'GeoCam embeds real-time GPS coordinates, street addresses, timestamps, and live satellite or Leaflet map thumbnails directly onto your photographs. Works seamlessly in both portrait and landscape with zero ads or cloud tracking.',
            style: NeoTypography.body(neo.textSecondary, size: 13.5),
          ),
          const SizedBox(height: 18),
          NeoButton(
            label: 'Open Camera →',
            icon: Icons.camera_alt_sharp,
            variant: NeoButtonVariant.primary,
            isExpanded: true,
            onPressed: onOpenCamera,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: NeoButton(
                  label: 'Gallery',
                  icon: Icons.photo_library_outlined,
                  variant: NeoButtonVariant.surface,
                  isExpanded: true,
                  onPressed: onOpenGallery,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NeoButton(
                  label: 'Settings',
                  icon: Icons.tune_sharp,
                  variant: NeoButtonVariant.surface,
                  isExpanded: true,
                  onPressed: onOpenSettings,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HighlightedWord extends StatelessWidget {
  const _HighlightedWord(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: NeoColors.black, width: 1.5),
      ),
      child: Text(
        text,
        style: NeoTypography.display(NeoColors.black, size: 22),
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: NeoColors.white,
        border: Border.all(color: NeoColors.black, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: NeoTypography.label(color, size: 9.5),
          ),
        ],
      ),
    );
  }
}

class _MapKeyBanner extends StatelessWidget {
  const _MapKeyBanner({required this.onConfigure});

  final VoidCallback onConfigure;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: NeoColors.warmBanner,
        border: Border.all(color: NeoColors.black, width: 2),
        boxShadow: const [
          BoxShadow(
            color: NeoColors.black,
            offset: Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            color: NeoColors.black,
            child: const Icon(
              Icons.key_sharp,
              color: NeoColors.electricYellow,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BYO GOOGLE MAPS KEY OR FREE LEAFLET',
                  style: NeoTypography.label(NeoColors.black, size: 10.5),
                ),
                const SizedBox(height: 3),
                Text(
                  'Add your Google Static Maps key in Settings anytime, or rely on automatic Leaflet / OpenStreetMap fallback.',
                  style: NeoTypography.body(NeoColors.black, size: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          NeoIconButton(
            icon: Icons.arrow_forward_sharp,
            tooltip: 'Configure Map',
            backgroundColor: NeoColors.black,
            iconColor: NeoColors.white,
            size: 38,
            iconSize: 18,
            withShadow: false,
            onPressed: onConfigure,
          ),
        ],
      ),
    );
  }
}

class _CapabilitiesGrid extends StatelessWidget {
  const _CapabilitiesGrid();

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        phase: 'STEP 1',
        badge: 'GPS',
        color: NeoColors.cobaltBlue,
        title: 'LIVE GPS LOCK',
        desc: 'Fine & approximate location with 8s capture fallback.',
      ),
      (
        phase: 'STEP 2',
        badge: 'MAPS',
        color: NeoColors.success,
        title: 'SMART MAP FALLBACK',
        desc: 'Google Static Maps with instant Leaflet/OSM fallback.',
      ),
      (
        phase: 'STEP 3',
        badge: 'STAMP',
        color: NeoColors.indigoPurple,
        title: 'CLASSIC OVERLAY',
        desc: 'Clean GPS Map Camera stamp in portrait & landscape.',
      ),
      (
        phase: 'STEP 4',
        badge: 'EXPORT',
        color: NeoColors.error,
        title: 'SAVE & SHARE',
        desc: 'Exports directly to the GeoCam album or shares anywhere.',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final twoCols = constraints.maxWidth >= 540;
        final cardWidth = twoCols
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: items
              .map(
                (item) => SizedBox(
                  width: cardWidth,
                  child: NeoCard(
                    padding: const EdgeInsets.all(14),
                    shadowOffset: const Offset(3, 3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              color: NeoColors.black,
                              child: Text(
                                item.phase,
                                style: NeoTypography.label(
                                  NeoColors.white,
                                  size: 9.5,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: item.color, width: 1.5),
                              ),
                              child: Text(
                                item.badge,
                                style: NeoTypography.label(
                                  item.color,
                                  size: 9.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          item.title,
                          style: NeoTypography.title(
                            NeoColors.black,
                            size: 14,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.desc,
                          style: NeoTypography.body(
                            NeoColors.lightTextSecondary,
                            size: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _MetricsStrip extends StatelessWidget {
  const _MetricsStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: NeoColors.black,
        border: Border.all(color: NeoColors.black, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            offset: Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: const [
          _MetricItem(
            value: '100%',
            label: 'ON-DEVICE',
            color: Color(0xFF4ADE80),
          ),
          _MetricItem(
            value: '0',
            label: 'ADS / TRACKERS',
            color: Color(0xFFF6D96B),
          ),
          _MetricItem(
            value: 'AUTO',
            label: 'LEAFLET MAP',
            color: Color(0xFF60A5FA),
          ),
          _MetricItem(
            value: '±GPS',
            label: 'DIAGNOSTICS',
            color: Color(0xFFF87171),
          ),
        ],
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  const _MetricItem({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: NeoTypography.display(color, size: 18),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NeoTypography.label(NeoColors.white, size: 8.5),
          ),
        ],
      ),
    );
  }
}

class _DeveloperFooter extends StatelessWidget {
  const _DeveloperFooter({required this.onOpenGithub});

  final VoidCallback onOpenGithub;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return NeoCard(
      padding: const EdgeInsets.all(14),
      shadowOffset: const Offset(3, 3),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: neo.surfaceAlt,
              border: Border.all(color: neo.border, width: 1.5),
            ),
            child: const Center(
              child: GitHubMarkIcon(size: 20, color: NeoColors.black),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DEVELOPED BY DHARANEESH20',
                  style: NeoTypography.label(neo.textPrimary, size: 11),
                ),
                const SizedBox(height: 3),
                Text(
                  'github.com/Dharaneesh20',
                  style: NeoTypography.mono(
                    NeoColors.cobaltBlue,
                    size: 12,
                  ),
                ),
              ],
            ),
          ),
          NeoButton(
            label: 'GitHub',
            icon: Icons.open_in_new_sharp,
            variant: NeoButtonVariant.surface,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            onPressed: onOpenGithub,
          ),
        ],
      ),
    );
  }
}
