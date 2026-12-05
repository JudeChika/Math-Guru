import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/theme/app_animations.dart';
import '../../core/theme/app_themes.dart';
import '../settings/settings_screen.dart';
import 'junior_section.dart';
import 'senior_section.dart';
import 'profile_section.dart';
import 'widgets/trial_countdown_banner.dart';

// Riverpod provider to manage the current home tab index
final homeTabIndexProvider = StateProvider<int>((ref) => 0);

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static final List<Widget> _pages = [
    const _HomeSection(),
    const JuniorSection(),
    const SeniorSection(),
    const ProfileSection(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(homeTabIndexProvider);
    final bool isUnifiedScrollPage = currentIndex == 0 || currentIndex == 3;
    final bool isDark = AppThemes.isDark(context, ref);
    final Color surfaceColor =
    isDark ? AppThemes.darkBackground : const Color(0xFFF9F8FF);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Stack(
        children: [
          // Show fixed deep-purple BackgroundWaves on tabs that don't scroll their own header
          if (!isUnifiedScrollPage)
            Positioned.fill(
              child: BackgroundWaves(
                isDark: isDark,
                heroHeight: 340.0,
              ),
            ),
          Scaffold(
            backgroundColor:
            isUnifiedScrollPage ? surfaceColor : Colors.transparent,
            extendBody: true,
            body: SafeArea(
              top: !isUnifiedScrollPage,
              child: SleekAnimatedTabSwitcher(
                currentIndex: currentIndex,
                child: _pages[currentIndex],
              ),
            ),
            bottomNavigationBar: _ThemedNavBar(
              currentIndex: currentIndex,
              isDark: isDark,
              onTap: (idx) =>
              ref.read(homeTabIndexProvider.notifier).state = idx,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemedNavBar extends StatelessWidget {
  final int currentIndex;
  final bool isDark;
  final ValueChanged<int> onTap;

  const _ThemedNavBar({
    required this.currentIndex,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0, left: 16, right: 16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.35)
                  : const Color(0xFF3B137E).withValues(alpha: 0.12),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BottomNavigationBar(
            backgroundColor: isDark
                ? AppThemes.darkCard.withValues(alpha: 0.98)
                : Colors.white.withValues(alpha: 0.98),
            type: BottomNavigationBarType.fixed,
            showUnselectedLabels: true,
            selectedItemColor:
            isDark ? Colors.amberAccent : const Color(0xFF5B21B6),
            unselectedItemColor: isDark ? Colors.white60 : Colors.grey[500],
            currentIndex: currentIndex,
            onTap: onTap,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.school_rounded),
                label: 'Junior',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.school_outlined),
                label: 'Senior',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeSection extends ConsumerWidget {
  const _HomeSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid;
    final double topInset = MediaQuery.of(context).padding.top;
    final bool isDark = AppThemes.isDark(context, ref);

    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Stack(
        children: [
          // Synchronized scrolling deep-purple hero wave matching AuthScreen
          Positioned.fill(
            child: BackgroundWaves(
              isDark: isDark,
              heroHeight: topInset + 435.0,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(24.0, topInset + 8.0, 24.0, 4.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SleekEntranceItem(
                  index: 0,
                  child: _HomeAppBar(
                    isDark: isDark,
                    onSettingsTap: () {
                      Navigator.of(context).push(
                        SleekMaterialPageRoute(
                          builder: (_) => const SettingsScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                if (uid != null)
                  SleekEntranceItem(
                    index: 1,
                    child:
                    StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .doc(uid)
                          .snapshots(),
                      builder: (context, snapshot) {
                        final data = snapshot.data?.data() ?? {};
                        final String? profileImageUrl = data['profileImageUrl'];
                        final String fullName =
                        (data['name'] ?? user?.displayName ?? "User")
                            .toString();
                        final String roleLabel =
                        (data['role'] ?? 'student').toString().toUpperCase();

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.24),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.45),
                                  width: 1.5,
                                ),
                              ),
                              child: ClipOval(
                                child: Container(
                                  color: Colors.white,
                                  child: profileImageUrl != null &&
                                      profileImageUrl.isNotEmpty
                                      ? Image.network(
                                    profileImageUrl,
                                    fit: BoxFit.cover,
                                  )
                                      : Image.asset(
                                    'assets/images/profile_icon.png',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Welcome ($roleLabel)",
                                    style: textTheme.bodySmall?.copyWith(
                                      color: Colors.white70,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    fullName,
                                    style: textTheme.displayLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      fontSize: 24,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  )
                else
                  SleekEntranceItem(
                    index: 1,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.24),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.45),
                              width: 1.5,
                            ),
                          ),
                          child: ClipOval(
                            child: Container(
                              color: Colors.white,
                              child: Image.asset(
                                'assets/images/JAY_2589_transcpr_1.jpg',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Welcome",
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                "User",
                                style: textTheme.displayLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 24,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 18),

                // LIVE 7-DAY FREE TRIAL COUNTDOWN & SUBSCRIPTION STATUS BANNER
                const SleekEntranceItem(
                  index: 2,
                  child: TrialCountdownBanner(),
                ),

                const SizedBox(height: 28),
                SleekEntranceItem(
                  index: 3,
                  child: Text(
                    "Categories",
                    style: textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SleekEntranceItem(
                  index: 4,
                  child: _CategoryCard(
                    icon: Icons.school_rounded,
                    iconColor:
                    isDark ? Colors.amberAccent : const Color(0xFF5B21B6),
                    isDark: isDark,
                    title: "Junior Secondary",
                    subtitle: "Mathematics topics (JSS 1 – JSS 3)",
                    onTap: () =>
                    ref.read(homeTabIndexProvider.notifier).state = 1,
                  ),
                ),
                const SizedBox(height: 18),
                SleekEntranceItem(
                  index: 5,
                  child: _CategoryCard(
                    icon: Icons.school_rounded,
                    iconColor:
                    isDark ? Colors.amberAccent : const Color(0xFF5B21B6),
                    isDark: isDark,
                    title: "Senior Secondary",
                    subtitle: "Mathematics topics (SSS 1 – SSS 3)",
                    onTap: () =>
                    ref.read(homeTabIndexProvider.notifier).state = 2,
                  ),
                ),
                const SizedBox(height: 48),
                SleekEntranceItem(
                  index: 6,
                  child: Center(
                    child: Image.asset(
                      isDark
                          ? "assets/images/Math Guru Logo_white.png"
                          : "assets/images/math_guru_logo.png",
                      width: 180,
                      errorBuilder: (_, __, ___) => Image.asset(
                        "assets/images/math_guru_logo.png",
                        width: 180,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 90),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeAppBar extends StatelessWidget {
  final bool isDark;
  final VoidCallback? onSettingsTap;

  const _HomeAppBar({
    required this.isDark,
    this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          "Home",
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const Spacer(),
        // Frosted pill backdrop ensures crisp legibility over the dark purple hero
        Container(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.12)
                : Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const FloatingThemeTogglePill(),
        ),
        const SizedBox(width: 6),
        IconButton(
          icon: const Icon(
            Icons.settings_rounded,
            color: Colors.white,
            size: 28,
          ),
          tooltip: 'Settings & Preferences',
          onPressed: onSettingsTap,
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final bool isDark;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.icon,
    required this.iconColor,
    this.isDark = false,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SleekSpringTap(
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        elevation: 0,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppThemes.darkCard : Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : const Color(0xFFE9E4F7),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withValues(alpha: 0.32)
                      : const Color(0xFF3B137E).withValues(alpha: 0.10),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                )
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Icon(icon, color: iconColor, size: 36),
                ),
                const SizedBox(width: 18),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF1E1338),
                          fontSize: 21,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isDark
                              ? Colors.white70
                              : const Color(0xFF5B21B6),
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared Deep-Purple → Indigo Hero Background matching `AuthScreen`.
/// Renders the darker brand purple gradient, soft ambient glow orbs, faint
/// mathematical symbols (`π`, `∑`, `√x`, `θ`, `∫`, `∞`), subtle sine wave,
/// and a double-layered organic bottom wave transitioning into `surfaceColor`.
class BackgroundWaves extends StatelessWidget {
  final bool isDark;
  final double heroHeight;

  const BackgroundWaves({
    super.key,
    this.isDark = false,
    this.heroHeight = 475.0,
  });

  @override
  Widget build(BuildContext context) {
    final Color surfaceColor =
    isDark ? AppThemes.darkBackground : const Color(0xFFF9F8FF);

    return ColoredBox(
      color: surfaceColor,
      child: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          height: heroHeight,
          width: double.infinity,
          child: CustomPaint(
            painter: _HomeMathHeroPainter(
              isDark: isDark,
              surfaceColor: surfaceColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeMathHeroPainter extends CustomPainter {
  final bool isDark;
  final Color surfaceColor;

  const _HomeMathHeroPainter({
    required this.isDark,
    required this.surfaceColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Rect fullRect = Offset.zero & size;

    // 1. Darker Brand Deep-Purple → Indigo Gradient (matches AuthScreen)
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
        ..color =
        const Color(0xFFA78BFA).withValues(alpha: isDark ? 0.10 : 0.16),
    );
    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.14),
      size.width * 0.30,
      Paint()
        ..color =
        const Color(0xFF38BDF8).withValues(alpha: isDark ? 0.08 : 0.13),
    );

    // 3. Subtle Sine Wave Curve Accent
    final Path sinePath = Path();
    final double midY = size.height * 0.56;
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

    // 4. Faint Floating Mathematical Symbols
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

    // 5. Double-Layered Organic Bottom Wave Transition Into Surface Background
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
  bool shouldRepaint(covariant _HomeMathHeroPainter oldDelegate) =>
      oldDelegate.isDark != isDark || oldDelegate.surfaceColor != surfaceColor;
}

/// Retained for backwards compatibility if referenced by other screens.
class CircleContainer extends StatelessWidget {
  final Color color;
  final double size;
  const CircleContainer({required this.color, required this.size, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.7),
      ),
    );
  }
}