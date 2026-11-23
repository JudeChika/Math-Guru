import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Option A: Silky Vertical Glide + Fade Route Transition for GoRouter.
/// Provides a flagship, distraction-free entrance across all screens (Onboarding, Auth,
/// Home, Class Topic Lists, and all 300+ JSS/SSS Topic Solvers) while respecting
/// system "Reduce Motion" accessibility settings.
class SleekRoutePage<T> extends CustomTransitionPage<T> {
  SleekRoutePage({
    required super.child,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
    Duration duration = const Duration(milliseconds: 320),
    Duration reverseDuration = const Duration(milliseconds: 250),
  }) : super(
    transitionDuration: duration,
    reverseTransitionDuration: reverseDuration,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) {
        return child;
      }

      final CurvedAnimation primaryCurve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      final CurvedAnimation secondaryCurve = CurvedAnimation(
        parent: secondaryAnimation,
        curve: Curves.easeOutCubic,
      );

      // Incoming page: silky upward glide (+3.5%) + smooth opacity fade
      final Animation<Offset> slideIn = Tween<Offset>(
        begin: const Offset(0.0, 0.035),
        end: Offset.zero,
      ).animate(primaryCurve);

      final Animation<double> fadeIn = Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(
        CurvedAnimation(
          parent: animation,
          curve: const Interval(0.0, 0.85, curve: Curves.easeOut),
        ),
      );

      // Outgoing page beneath: subtle depth scale-down (1.0 -> 0.985)
      final Animation<double> backgroundScale = Tween<double>(
        begin: 1.0,
        end: 0.985,
      ).animate(secondaryCurve);

      return ScaleTransition(
        scale: backgroundScale,
        child: FadeTransition(
          opacity: fadeIn,
          child: SlideTransition(
            position: slideIn,
            child: child,
          ),
        ),
      );
    },
  );
}

/// Helper for imperative `Navigator.of(context).push(SleekMaterialPageRoute(...))` calls.
class SleekMaterialPageRoute<T> extends PageRouteBuilder<T> {
  SleekMaterialPageRoute({
    required WidgetBuilder builder,
    super.settings,
  }) : super(
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    pageBuilder: (context, animation, secondaryAnimation) =>
        builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) {
        return child;
      }
      final CurvedAnimation curve = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curve,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.0, 0.035),
            end: Offset.zero,
          ).animate(curve),
          child: child,
        ),
      );
    },
  );
}

/// Staggered entrance widget that smoothly glides and fades cards/sections into view
/// when a screen or tab loads.
class SleekEntranceItem extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration staggerDelay;
  final Duration duration;
  final double verticalOffset;

  const SleekEntranceItem({
    super.key,
    required this.child,
    this.index = 0,
    this.staggerDelay = const Duration(milliseconds: 55),
    this.duration = const Duration(milliseconds: 420),
    this.verticalOffset = 18.0,
  });

  @override
  State<SleekEntranceItem> createState() => _SleekEntranceItemState();
}

class _SleekEntranceItemState extends State<SleekEntranceItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _translateY;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    final CurvedAnimation curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _translateY =
        Tween<double>(begin: widget.verticalOffset, end: 0.0).animate(curved);

    final int clampedIndex = widget.index.clamp(0, 10);
    final Duration delay = widget.staggerDelay * clampedIndex;

    Future<void>.delayed(delay, () {
      if (mounted && !_started) {
        _started = true;
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: Offset(0, _translateY.value),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Smooth cross-fade + micro-glide switcher for bottom navigation tab changes.
class SleekAnimatedTabSwitcher extends StatelessWidget {
  final int currentIndex;
  final Widget child;

  const SleekAnimatedTabSwitcher({
    super.key,
    required this.currentIndex,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (Widget targetChild, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 0.018),
              end: Offset.zero,
            ).animate(animation),
            child: targetChild,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<int>(currentIndex),
        child: child,
      ),
    );
  }
}

/// Tactile spring press micro-animation for interactive cards and buttons.
class SleekSpringTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  const SleekSpringTap({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.975,
  });

  @override
  State<SleekSpringTap> createState() => _SleekSpringTapState();
}

class _SleekSpringTapState extends State<SleekSpringTap> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return GestureDetector(onTap: widget.onTap, child: widget.child);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 130),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}