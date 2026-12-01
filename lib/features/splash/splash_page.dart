import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geocam/core/theme/neo_theme.dart';
import 'package:geocam/features/landing/landing_page.dart';

/// Animated Neo-Brutalist splash screen transitioning smoothly to [CameraPage].
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, this.autoNavigate = true});

  final bool autoNavigate;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late final AnimationController _bgController;
  late final AnimationController _introController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _textOpacity;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _logoScale = Tween<double>(begin: 0.86, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutBack),
      ),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
      ),
    );
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.35, 1.0, curve: Curves.easeOut),
      ),
    );

    _introController.forward();

    if (widget.autoNavigate) {
      _navTimer = Timer(const Duration(milliseconds: 1550), _goToLanding);
    }
  }

  void _goToLanding() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, animation, _) => FadeTransition(
          opacity: animation,
          child: const LandingPage(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _bgController.dispose();
    _introController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Scaffold(
      backgroundColor: neo.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _bgController,
            builder: (context, _) => CustomPaint(
              painter: _GeometricGridPainter(
                progress: _bgController.value,
                lineColor: neo.border.withOpacity(0.10),
                accentColor: neo.secondaryAccent.withOpacity(0.18),
                highlightColor: neo.accent.withOpacity(0.35),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  FadeTransition(
                    opacity: _logoOpacity,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: const _GeoCamLogoMark(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FadeTransition(
                    opacity: _textOpacity,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 8,
                          ),
                          decoration: neo.boxDecoration(
                            color: neo.accent,
                            shadowOffset: const Offset(4, 4),
                          ),
                          child: Text(
                            'GEO CAM',
                            style: NeoTypography.display(
                              NeoColors.black,
                              size: 30,
                            ).copyWith(letterSpacing: 3.0),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Capture. Locate. Remember.',
                          style: NeoTypography.body(
                            neo.textPrimary,
                            size: 15,
                          ).copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(flex: 3),
                  FadeTransition(
                    opacity: _textOpacity,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: neo.boxDecoration(
                        color: neo.surface,
                        shadowOffset: const Offset(3, 3),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'DEVELOPED BY DHARANEESH20',
                            style: NeoTypography.label(
                              neo.textPrimary,
                              size: 10.5,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GitHubMarkIcon(
                                size: 13,
                                color: neo.secondaryAccent,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'github.com/Dharaneesh20',
                                style: NeoTypography.mono(
                                  neo.textSecondary,
                                  size: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GeoCamLogoMark extends StatelessWidget {
  const _GeoCamLogoMark();

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Container(
      width: 96,
      height: 96,
      decoration: neo.boxDecoration(
        color: neo.surface,
        borderWidth: 3,
        shadowOffset: const Offset(6, 6),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: neo.secondaryAccent,
              border: Border.all(color: neo.border, width: 2.5),
            ),
          ),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: neo.accent,
              border: Border.all(color: neo.border, width: 2.5),
            ),
            child: Center(
              child: Container(
                width: 10,
                height: 10,
                color: NeoColors.black,
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: NeoColors.error,
                border: Border.all(color: neo.border, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Crisp vector GitHub mark icon (no emoji or external asset required).
class GitHubMarkIcon extends StatelessWidget {
  const GitHubMarkIcon({
    super.key,
    this.size = 16,
    this.color = NeoColors.black,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GitHubMarkPainter(color),
    );
  }
}

class _GitHubMarkPainter extends CustomPainter {
  const _GitHubMarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final s = size.width / 24.0;
    final path = Path()
      ..moveTo(12 * s, 1.5 * s)
      ..cubicTo(
        6.2 * s,
        1.5 * s,
        1.5 * s,
        6.2 * s,
        1.5 * s,
        12 * s,
      )
      ..cubicTo(
        1.5 * s,
        16.6 * s,
        4.5 * s,
        20.5 * s,
        8.7 * s,
        21.9 * s,
      )
      ..cubicTo(9.2 * s, 22 * s, 9.4 * s, 21.7 * s, 9.4 * s, 21.4 * s)
      ..lineTo(9.4 * s, 19.6 * s)
      ..cubicTo(6.5 * s, 20.2 * s, 5.9 * s, 18.4 * s, 5.9 * s, 18.4 * s)
      ..cubicTo(5.4 * s, 17.2 * s, 4.7 * s, 16.9 * s, 4.7 * s, 16.9 * s)
      ..cubicTo(3.8 * s, 16.3 * s, 4.8 * s, 16.3 * s, 4.8 * s, 16.3 * s)
      ..cubicTo(5.8 * s, 16.4 * s, 6.4 * s, 17.4 * s, 6.4 * s, 17.4 * s)
      ..cubicTo(7.3 * s, 19.0 * s, 8.8 * s, 18.5 * s, 9.4 * s, 18.2 * s)
      ..cubicTo(9.5 * s, 17.5 * s, 9.8 * s, 17.1 * s, 10.1 * s, 16.8 * s)
      ..cubicTo(7.8 * s, 16.5 * s, 5.3 * s, 15.6 * s, 5.3 * s, 11.7 * s)
      ..cubicTo(5.3 * s, 10.6 * s, 5.7 * s, 9.7 * s, 6.4 * s, 9.0 * s)
      ..cubicTo(6.3 * s, 8.7 * s, 5.9 * s, 7.6 * s, 6.5 * s, 6.1 * s)
      ..cubicTo(6.5 * s, 6.1 * s, 7.4 * s, 5.8 * s, 9.4 * s, 7.2 * s)
      ..cubicTo(10.3 * s, 6.9 * s, 11.1 * s, 6.8 * s, 12.0 * s, 6.8 * s)
      ..cubicTo(12.9 * s, 6.8 * s, 13.7 * s, 6.9 * s, 14.6 * s, 7.2 * s)
      ..cubicTo(16.6 * s, 5.8 * s, 17.5 * s, 6.1 * s, 17.5 * s, 6.1 * s)
      ..cubicTo(18.1 * s, 7.6 * s, 17.7 * s, 8.7 * s, 17.6 * s, 9.0 * s)
      ..cubicTo(18.3 * s, 9.7 * s, 18.7 * s, 10.6 * s, 18.7 * s, 11.7 * s)
      ..cubicTo(18.7 * s, 15.6 * s, 16.2 * s, 16.5 * s, 13.9 * s, 16.8 * s)
      ..cubicTo(14.3 * s, 17.1 * s, 14.6 * s, 17.8 * s, 14.6 * s, 18.8 * s)
      ..lineTo(14.6 * s, 21.4 * s)
      ..cubicTo(14.6 * s, 21.7 * s, 14.8 * s, 22.0 * s, 15.3 * s, 21.9 * s)
      ..cubicTo(19.5 * s, 20.5 * s, 22.5 * s, 16.6 * s, 22.5 * s, 12 * s)
      ..cubicTo(22.5 * s, 6.2 * s, 17.8 * s, 1.5 * s, 12 * s, 1.5 * s)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _GitHubMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _GeometricGridPainter extends CustomPainter {
  const _GeometricGridPainter({
    required this.progress,
    required this.lineColor,
    required this.accentColor,
    required this.highlightColor,
  });

  final double progress;
  final Color lineColor;
  final Color accentColor;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const cell = 44.0;
    final shift = progress * cell;

    for (double x = -cell + shift; x < size.width + cell; x += cell) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = -cell + shift; y < size.height + cell; y += cell) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final outlinePaint = Paint()
      ..color = accentColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final dy = (progress * 36) - 18;
    canvas.drawRect(
      Rect.fromLTWH(24, 90 + dy, 88, 88),
      outlinePaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width - 124, size.height - 210 - dy, 96, 96),
      Paint()
        ..color = highlightColor
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _GeometricGridPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
