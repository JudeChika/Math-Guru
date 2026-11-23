import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../controllers/auth_controller.dart';
import '../../core/theme/app_animations.dart';
import '../../core/theme/app_themes.dart';

class AuthScreen extends ConsumerWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final bool isDark = AppThemes.isDark(context, ref);

    return Scaffold(
      backgroundColor: isDark ? AppThemes.darkBackground : Colors.white,
      body: Stack(
        children: [
          Positioned.fill(child: BackgroundWaves(isDark: isDark)),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Top Row with 1-Tap Floating Theme Pill
                            const SleekEntranceItem(
                              index: 0,
                              child: Padding(
                                padding: EdgeInsets.only(top: 12.0),
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: FloatingThemeTogglePill(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Logo (Automatically switches between White Logo and Standard Logo)
                            SleekEntranceItem(
                              index: 1,
                              child: Image.asset(
                                isDark
                                    ? 'assets/images/Math Guru Logo_white.png'
                                    : 'assets/images/Math Guru Logo_white.png',
                                width: 140,
                                height: 140,
                                errorBuilder: (_, __, ___) => Image.asset(
                                  'assets/images/math_guru_logo.png',
                                  width: 140,
                                  height: 140,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Tagline
                            SleekEntranceItem(
                              index: 2,
                              child: Text(
                                "Unlock your math potential.",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.grey[700],
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),

                            const SizedBox(height: 140),

                            // Sign In Button
                            SleekEntranceItem(
                              index: 3,
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () => context.push('/sign-in'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.deepPurple,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    "Sign In",
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Sign Up Button
                            SleekEntranceItem(
                              index: 4,
                              child: SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () => context.push('/sign-up'),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    side: BorderSide(
                                      color: isDark
                                          ? Colors.amberAccent
                                          : Colors.deepPurple,
                                      width: 2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Text(
                                    "Sign Up",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: isDark
                                          ? Colors.amberAccent
                                          : Colors.deepPurple,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 32),

                            // Divider with text
                            SleekEntranceItem(
                              index: 5,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      thickness: 1,
                                      color: isDark
                                          ? Colors.white24
                                          : Colors.grey.shade300,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    child: Text(
                                      "Or continue with",
                                      style: TextStyle(
                                        color: isDark
                                            ? Colors.white70
                                            : Colors.grey[600],
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      thickness: 1,
                                      color: isDark
                                          ? Colors.white24
                                          : Colors.grey.shade300,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Social Icon Buttons (Google)
                            SleekEntranceItem(
                              index: 6,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SocialAuthButton(
                                    assetPath: 'assets/images/google.png',
                                    isDark: isDark,
                                    onTap: authState.isLoading
                                        ? () {}
                                        : () => ref
                                        .read(
                                        authControllerProvider.notifier)
                                        .signInWithGoogle(),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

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

class BackgroundWaves extends StatelessWidget {
  final bool isDark;
  const BackgroundWaves({super.key, this.isDark = false});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          color: isDark ? AppThemes.darkBackground : const Color(0xFFFFFFFF),
        ),
        Positioned(
          top: -450,
          left: -330,
          child: CircleContainer(
            color: isDark ? const Color(0xFF1E2749) : const Color(0xFFB5C8FF),
            size: 1000,
          ),
        ),
        Positioned(
          top: -500,
          right: -200,
          child: CircleContainer(
            color: isDark ? const Color(0xFF281E54) : const Color(0xFF849DF9),
            size: 1000,
          ),
        ),
        Positioned(
          top: -500,
          left: -120,
          child: CircleContainer(
            color: isDark ? const Color(0xFF39237A) : const Color(0xFF3D79F4),
            size: 1000,
          ),
        ),
      ],
    );
  }
}