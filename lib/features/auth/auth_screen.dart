import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../controllers/auth_controller.dart';
import '../../core/theme/app_animations.dart';
import '../../core/theme/app_themes.dart';

/// Modern, brand-cohesive welcome & authentication entry screen for Math Guru.
///
/// Key UX improvements:
/// - Unified Deep-Purple / Indigo brand palette replacing the clashing blue wave.
/// - Crisp high-contrast white typography & frosted emblem over the hero header.
/// - Top-anchored theme toggle with frosted backdrop for legibility in both themes.
/// - Responsive flex spacing (no hardcoded `SizedBox(height: 140)` voids).
/// - Full-width "Continue with Google" button with live loading spinner state.
class AuthScreen extends ConsumerWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final bool isDark = AppThemes.isDark(context, ref);

    final Color surfaceColor =
    isDark ? AppThemes.darkBackground : const Color(0xFFF9F8FF);
    final Color cardColor = isDark ? AppThemes.darkCard : Colors.white;
    final Color primaryText = isDark ? Colors.white : const Color(0xFF1E1338);
    final Color secondaryText =
    isDark ? Colors.white70 : const Color(0xFF5E5873);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: surfaceColor,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final double heroHeight =
            math.max(330.0, math.min(constraints.maxHeight * 0.47, 420.0));

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // =========================================================
                    // 1. BRANDED DEEP-PURPLE HERO HEADER WITH MATH MOTIFS
                    // =========================================================
                    SizedBox(
                      height: heroHeight,
                      width: double.infinity,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _MathHeroBackgroundPainter(
                                isDark: isDark,
                                surfaceColor: surfaceColor,
                              ),
                            ),
                          ),
                          SafeArea(
                            bottom: false,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 10,
                              ),
                              child: Column(
                                children: [
                                  // Top Utility Row: Brand Pill + Theme Toggle
                                  SleekEntranceItem(
                                    index: 0,
                                    child: Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.white
                                                .withValues(alpha: 0.14),
                                            borderRadius:
                                            BorderRadius.circular(20),
                                            border: Border.all(
                                              color: Colors.white
                                                  .withValues(alpha: 0.24),
                                            ),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.auto_awesome_rounded,
                                                size: 14,
                                                color: Colors.amberAccent,
                                              ),
                                              SizedBox(width: 6),
                                              Text(
                                                'JSS1–SS3 • WAEC',
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 0.4,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Frosted backdrop guarantees crisp legibility
                                        // of FloatingThemeTogglePill in both themes.
                                        Container(
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? Colors.white
                                                .withValues(alpha: 0.12)
                                                : Colors.white
                                                .withValues(alpha: 0.92),
                                            borderRadius:
                                            BorderRadius.circular(24),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withValues(alpha: 0.14),
                                                blurRadius: 10,
                                                offset: const Offset(0, 3),
                                              ),
                                            ],
                                          ),
                                          child:
                                          const FloatingThemeTogglePill(),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const Spacer(),

                                  // Glowing Frosted Logo Emblem
                                  SleekEntranceItem(
                                    index: 1,
                                    child: Container(
                                      width: 118,
                                      height: 118,
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Colors.white
                                                .withValues(alpha: 0.22),
                                            Colors.white
                                                .withValues(alpha: 0.07),
                                          ],
                                        ),
                                        border: Border.all(
                                          color: Colors.white
                                              .withValues(alpha: 0.32),
                                          width: 1.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF1A083E)
                                                .withValues(alpha: 0.35),
                                            blurRadius: 24,
                                            offset: const Offset(0, 10),
                                          ),
                                        ],
                                      ),
                                      child: Image.asset(
                                        'assets/images/Math Guru Logo_white.png',
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) =>
                                            Image.asset(
                                              'assets/images/math_guru_logo.png',
                                              fit: BoxFit.contain,
                                              errorBuilder: (_, __, ___) =>
                                              const Icon(
                                                Icons.functions_rounded,
                                                size: 56,
                                                color: Colors.white,
                                              ),
                                            ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  // Crisp High-Contrast Tagline
                                  SleekEntranceItem(
                                    index: 2,
                                    child: Column(
                                      children: [
                                        const Text(
                                          'Unlock your math potential.',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 21,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -0.3,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        // Feature Highlights Strip
                                        Wrap(
                                          alignment: WrapAlignment.center,
                                          spacing: 8,
                                          runSpacing: 6,
                                          children: const [
                                            _HeroFeatureBadge(
                                              icon: Icons.camera_alt_outlined,
                                              label: 'AI Solver',
                                            ),
                                            _HeroFeatureBadge(
                                              icon: Icons.format_list_numbered,
                                              label: 'Step-by-Step',
                                            ),
                                            _HeroFeatureBadge(
                                              icon: Icons.show_chart_rounded,
                                              label: 'Visual Graphs',
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                  const Spacer(flex: 2),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // =========================================================
                    // 2. ELEVATED AUTHENTICATION ACTION CARD
                    // =========================================================
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.08)
                                : const Color(0xFFE9E4F7),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isDark
                                  ? Colors.black.withValues(alpha: 0.35)
                                  : const Color(0xFF4C1D95)
                                  .withValues(alpha: 0.08),
                              blurRadius: 26,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Card Header
                            SleekEntranceItem(
                              index: 3,
                              child: Column(
                                children: [
                                  Text(
                                    'Welcome to Math Guru',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: primaryText,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Sign in to continue learning or create a free account.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      color: secondaryText,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Primary Gradient Sign In Button
                            SleekEntranceItem(
                              index: 4,
                              child: _GradientAuthButton(
                                label: 'Sign In',
                                icon: Icons.arrow_forward_rounded,
                                onPressed: authState.isLoading
                                    ? null
                                    : () => context.push('/sign-in'),
                              ),
                            ),

                            const SizedBox(height: 14),

                            // Secondary Outlined Sign Up Button
                            SleekEntranceItem(
                              index: 5,
                              child: SizedBox(
                                height: 54,
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: authState.isLoading
                                      ? null
                                      : () => context.push('/sign-up'),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: isDark
                                        ? Colors.amberAccent
                                        .withValues(alpha: 0.06)
                                        : const Color(0xFFF5F2FF),
                                    side: BorderSide(
                                      color: isDark
                                          ? Colors.amberAccent
                                          : const Color(0xFF5B21B6),
                                      width: 1.8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: Text(
                                    'Create Account',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? Colors.amberAccent
                                          : const Color(0xFF5B21B6),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Divider with Text
                            SleekEntranceItem(
                              index: 6,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      thickness: 1,
                                      color: isDark
                                          ? Colors.white24
                                          : const Color(0xFFE4E0F0),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                    ),
                                    child: Text(
                                      'Or continue with',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: secondaryText,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      thickness: 1,
                                      color: isDark
                                          ? Colors.white24
                                          : const Color(0xFFE4E0F0),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Full-Width Google Sign-In Button with Live Spinner
                            SleekEntranceItem(
                              index: 7,
                              child: _GoogleContinueButton(
                                assetPath: 'assets/images/google.png',
                                isDark: isDark,
                                isLoading: authState.isLoading,
                                onTap: authState.isLoading
                                    ? null
                                    : () => ref
                                    .read(authControllerProvider.notifier)
                                    .signInWithGoogle(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Subtle Footer Trust Line
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Text(
                          'Interactive Maths • Built for Senior Secondary Excellence',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: secondaryText.withValues(alpha: 0.78),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Compact frosted badge displayed in the hero header.
class _HeroFeatureBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroFeatureBadge({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.5, color: Colors.amberAccent),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Primary deep-purple gradient CTA button with soft brand glow shadow.
class _GradientAuthButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  const _GradientAuthButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bool disabled = onPressed == null;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: disabled
              ? [Colors.deepPurple.shade200, Colors.deepPurple.shade300]
              : const [Color(0xFF4C1D95), Color(0xFF7C3AED)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: disabled
            ? const []
            : [
          BoxShadow(
            color: const Color(0xFF6D28D9).withValues(alpha: 0.34),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 54,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(icon, color: Colors.white, size: 19),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-width modern "Continue with Google" pill button with loading spinner.
class _GoogleContinueButton extends StatelessWidget {
  final String assetPath;
  final bool isDark;
  final bool isLoading;
  final VoidCallback? onTap;

  const _GoogleContinueButton({
    required this.assetPath,
    required this.isDark,
    required this.isLoading,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? Colors.white24 : const Color(0xFFDCD6EC),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.3,
                    color: isDark ? Colors.amberAccent : Colors.deepPurple,
                  ),
                )
              else
                Image.asset(
                  assetPath,
                  width: 22,
                  height: 22,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.g_mobiledata_rounded,
                    size: 28,
                    color: Colors.deepPurple,
                  ),
                ),
              const SizedBox(width: 12),
              Text(
                isLoading ? 'Signing in…' : 'Continue with Google',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF2B2440),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// CustomPainter rendering the rich Deep-Purple → Indigo hero header with
/// subtle glowing orbs, faint mathematical symbols (`π`, `∑`, `√`, `θ`, `∫`),
/// a smooth sine curve accent, and a crisp double-layered wave transition.
class _MathHeroBackgroundPainter extends CustomPainter {
  final bool isDark;
  final Color surfaceColor;

  const _MathHeroBackgroundPainter({
    required this.isDark,
    required this.surfaceColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Rect fullRect = Offset.zero & size;

    // 1. Rich Brand Deep-Purple → Indigo Gradient
    final Paint bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [
          Color(0xFF160B33),
          Color(0xFF2B1366),
          Color(0xFF421C8C),
        ]
            : const [
          Color(0xFF3B137E),
          Color(0xFF5B21B6),
          Color(0xFF6D28D9),
        ],
      ).createShader(fullRect);
    canvas.drawRect(fullRect, bgPaint);

    // 2. Soft Ambient Glow Orbs
    canvas.drawCircle(
      Offset(size.width * 0.14, size.height * 0.22),
      size.width * 0.38,
      Paint()
        ..color = const Color(0xFFA78BFA).withValues(alpha: isDark ? 0.10 : 0.16),
    );
    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.14),
      size.width * 0.30,
      Paint()
        ..color = const Color(0xFF38BDF8).withValues(alpha: isDark ? 0.08 : 0.13),
    );

    // 3. Subtle Sine Wave Curve Accent Across Hero Backdrop
    final Path sinePath = Path();
    final double midY = size.height * 0.54;
    for (double x = 0; x <= size.width; x += 4) {
      final double y =
          midY + math.sin((x / size.width) * 2.2 * math.pi) * 24.0;
      if (x == 0) {
        sinePath.moveTo(x, y);
      } else {
        sinePath.lineTo(x, y);
      }
    }
    canvas.drawPath(
      sinePath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // 4. Faint Floating Mathematical Symbols (Subtle EdTech Texture)
    const List<({String sym, double fx, double fy, double fs})> motifs = [
      (sym: 'π', fx: 0.11, fy: 0.34, fs: 28),
      (sym: '∑', fx: 0.87, fy: 0.38, fs: 26),
      (sym: '√x', fx: 0.16, fy: 0.68, fs: 22),
      (sym: 'θ', fx: 0.84, fy: 0.66, fs: 24),
      (sym: '∫', fx: 0.72, fy: 0.22, fs: 22),
      (sym: '∞', fx: 0.28, fy: 0.20, fs: 22),
    ];
    for (final m in motifs) {
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: m.sym,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.09),
            fontSize: m.fs,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(
          size.width * m.fx - tp.width / 2,
          size.height * m.fy - tp.height / 2,
        ),
      );
    }

    // 5. Layered Organic Bottom Wave Transition Into Surface Background
    final Path backWave = Path()
      ..moveTo(0, size.height - 46)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height - 80,
        size.width * 0.56,
        size.height - 44,
      )
      ..quadraticBezierTo(
        size.width * 0.82,
        size.height - 14,
        size.width,
        size.height - 42,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      backWave,
      Paint()..color = surfaceColor.withValues(alpha: 0.28),
    );

    final Path frontWave = Path()
      ..moveTo(0, size.height - 26)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height + 12,
        size.width * 0.70,
        size.height - 24,
      )
      ..quadraticBezierTo(
        size.width * 0.88,
        size.height - 42,
        size.width,
        size.height - 20,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(frontWave, Paint()..color = surfaceColor);
  }

  @override
  bool shouldRepaint(covariant _MathHeroBackgroundPainter oldDelegate) =>
      oldDelegate.isDark != isDark || oldDelegate.surfaceColor != surfaceColor;
}

/// Retained for backwards compatibility if referenced elsewhere in the app.
class SocialAuthButton extends StatelessWidget {
  final String assetPath;
  final VoidCallback onTap;
  final bool isDark;

  const SocialAuthButton({
    super.key,
    required this.assetPath,
    required this.onTap,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Ink(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isDark ? Colors.white24 : Colors.grey.shade300,
          ),
          color: isDark ? AppThemes.darkCard : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withValues(alpha: isDark ? 0.25 : 0.05),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Image.asset(
            assetPath,
            width: 24,
            height: 24,
          ),
        ),
      ),
    );
  }
}