import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/branding.dart';
import '../../core/theme/app_colors.dart';

/// Animated brand splash shown on app start while Firebase starts,
/// then the router takes over (welcome / correct actor home / login).
/// Kept short: the entrance runs ~1.1s and never blocks beyond the
/// real startup work.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// Minimum time the splash stays so the animation can play; the
  /// app still opens immediately after if startup finished sooner.
  static const minDuration = Duration(milliseconds: 1100);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  late final Animation<double> _logoScale = Tween<double>(begin: 0.6, end: 1)
      .animate(CurvedAnimation(
          parent: _c,
          curve: const Interval(0, 0.65, curve: Curves.easeOutBack)));
  late final Animation<double> _logoFade = Tween<double>(begin: 0, end: 1)
      .animate(CurvedAnimation(
          parent: _c, curve: const Interval(0, 0.45, curve: Curves.easeOut)));
  late final Animation<double> _textFade = Tween<double>(begin: 0, end: 1)
      .animate(CurvedAnimation(
          parent: _c,
          curve: const Interval(0.35, 0.85, curve: Curves.easeOut)));
  late final Animation<Offset> _textSlide =
      Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero).animate(
          CurvedAnimation(
              parent: _c,
              curve: const Interval(0.35, 0.9, curve: Curves.easeOutCubic)));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _c.value = 1;
      } else {
        _c.forward();
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A5C35), AppColors.primary, Color(0xFF0B3D24)],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Soft decorative circles in brand tint/accent.
            Positioned(
              top: -70,
              right: -50,
              child: _circle(190, Colors.white.withValues(alpha: 0.07)),
            ),
            Positioned(
              bottom: -90,
              left: -60,
              child: _circle(230, AppColors.accent.withValues(alpha: 0.12)),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _c,
                      builder: (context, child) {
                        final pulse =
                            1 + 0.04 * math.sin(_c.value * math.pi * 2);
                        return FadeTransition(
                          opacity: _logoFade,
                          child: Transform.scale(
                            scale: _logoScale.value * pulse,
                            child: child,
                          ),
                        );
                      },
                      child: Container(
                        width: 132,
                        height: 132,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(36),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 28,
                              offset: const Offset(0, 14),
                            ),
                          ],
                        ),
                        child: const BrandingLogo(size: 104),
                      ),
                    ),
                    const SizedBox(height: 26),
                    SlideTransition(
                      position: _textSlide,
                      child: FadeTransition(
                        opacity: _textFade,
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BrandingAppName(
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Skilled help near you',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFFD7F0E1),
                                fontSize: 15.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 38),
                    FadeTransition(
                      opacity: _textFade,
                      child: const SizedBox(
                        width: 120,
                        child: LinearProgressIndicator(
                          minHeight: 4,
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                          backgroundColor: Color(0x33FFFFFF),
                          valueColor:
                              AlwaysStoppedAnimation<Color>(AppColors.accent),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
