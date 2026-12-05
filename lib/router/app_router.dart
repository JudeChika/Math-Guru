import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controllers/auth_controller.dart';
import '../core/provider/auth_state_provider.dart';
import '../core/provider/onboarding_provider.dart';
import '../core/theme/app_animations.dart';
import '../features/auth/auth_screen.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/auth/sign_up_screen.dart';
import '../features/auth/success_screen.dart';
import '../features/auth/email_verification_screen.dart';
import '../features/auth/terms_and_conditions_screen.dart';
import '../features/home/edit_profile_screen.dart';
import '../features/home/home_page.dart';
import '../features/junior_secondary/jss1/jss1_topic_detail_screen.dart';
import '../features/junior_secondary/jss1/jss1_topics_screen.dart';
import '../features/junior_secondary/jss2/jss2_topic_detail_screen.dart';
import '../features/junior_secondary/jss2/jss2_topics_screen.dart';
import '../features/junior_secondary/jss3/jss3_topic_detail_screen.dart';
import '../features/junior_secondary/jss3/jss3_topics_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/senior_secondary/sss1/sss1_topic_detail_screen.dart';
import '../features/senior_secondary/sss1/sss1_topics_screen.dart';
import '../features/senior_secondary/sss2/sss2_topic_detail_screen.dart';
import '../features/senior_secondary/sss2/sss2_topics_screen.dart';
import '../features/senior_secondary/sss3/sss3_topic_detail_screen.dart';
import '../features/senior_secondary/sss3/sss3_topics_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/subscription/subscription_paywall_screen.dart';

/// Safely decodes a GoRouter path parameter without crashing on literal '%'
/// characters (since GoRouter already decodes `state.pathParameters` once).
String _safeDecodeParam(String? value) {
  if (value == null || value.isEmpty) return '';
  try {
    return Uri.decodeComponent(value);
  } on ArgumentError {
    // Already decoded by GoRouter and contains a literal '%' (e.g. "Percentages (%)")
    return value;
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final onboardingSeen = ref.watch(onboardingSeenNotifierProvider);
  final userAccountAsync = ref.watch(currentUserAccountProvider);

  return GoRouter(
    initialLocation: '/onboarding',
    refreshListenable: GoRouterRefreshStream(
      FirebaseAuth.instance.authStateChanges(),
    ),
    routes: [
      GoRoute(
        path: '/onboarding',
        pageBuilder: (_, state) => SleekRoutePage(
          key: state.pageKey,
          child: const OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: '/auth',
        pageBuilder: (_, state) => SleekRoutePage(
          key: state.pageKey,
          child: const AuthScreen(),
        ),
      ),
      GoRoute(
        path: '/sign-up',
        pageBuilder: (_, state) => SleekRoutePage(
          key: state.pageKey,
          child: const SignUpScreen(),
        ),
      ),
      GoRoute(
        path: '/signup',
        redirect: (_, __) => '/sign-up',
      ),
      GoRoute(
        path: '/verify-email',
        pageBuilder: (_, state) => SleekRoutePage(
          key: state.pageKey,
          child: const EmailVerificationScreen(),
        ),
      ),
      GoRoute(
        path: '/success',
        pageBuilder: (_, state) => SleekRoutePage(
          key: state.pageKey,
          child: const SuccessScreen(),
        ),
      ),
      GoRoute(
        path: '/sign-in',
        pageBuilder: (_, state) => SleekRoutePage(
          key: state.pageKey,
          child: const SignInScreen(),
        ),
      ),
      GoRoute(
        path: '/signin',
        redirect: (_, __) => '/sign-in',
      ),
      GoRoute(
        path: '/terms',
        pageBuilder: (_, state) => SleekRoutePage(
          key: state.pageKey,
          child: const TermsAndConditionsScreen(),
        ),
      ),
      GoRoute(
        path: '/paywall',
        pageBuilder: (_, state) {
          final bool forced =
              state.uri.queryParameters['expired'] == 'true';
          return SleekRoutePage(
            key: state.pageKey,
            child: SubscriptionPaywallScreen(
              isForcedByExpiredTrial: forced,
            ),
          );
        },
      ),
      GoRoute(
        path: '/edit-profile',
        pageBuilder: (_, state) => SleekRoutePage(
          key: state.pageKey,
          child: const EditProfileScreen(),
        ),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (_, state) => SleekRoutePage(
          key: state.pageKey,
          child: const SettingsScreen(),
        ),
      ),
      GoRoute(
        path: '/',
        redirect: (_, __) => '/home',
      ),
      GoRoute(
        path: '/home',
        pageBuilder: (_, state) => SleekRoutePage(
          key: state.pageKey,
          child: const HomeScreen(),
        ),
      ),
      GoRoute(
        path: '/jss1',
        pageBuilder: (_, state) => SleekRoutePage(
          key: state.pageKey,
          child: const Jss1TopicsScreen(),
        ),
      ),
      GoRoute(
        path: '/jss2',
        pageBuilder: (_, state) => SleekRoutePage(
          key: state.pageKey,
          child: const Jss2TopicsScreen(),
        ),
      ),
      GoRoute(
        path: '/jss3',
        pageBuilder: (_, state) => SleekRoutePage(
          key: state.pageKey,
          child: const Jss3TopicsScreen(),
        ),
      ),
      GoRoute(
        path: '/sss1',
        pageBuilder: (_, state) => SleekRoutePage(
          key: state.pageKey,
          child: const Sss1TopicsScreen(),
        ),
      ),
      GoRoute(
        path: '/sss2',
        pageBuilder: (_, state) => SleekRoutePage(
          key: state.pageKey,
          child: const Sss2TopicsScreen(),
        ),
      ),
      GoRoute(
        path: '/sss3',
        pageBuilder: (_, state) => SleekRoutePage(
          key: state.pageKey,
          child: const Sss3TopicsScreen(),
        ),
      ),
      GoRoute(
        path: '/jss1-topic/:topic/:subtopic',
        pageBuilder: (context, state) {
          final topic = _safeDecodeParam(state.pathParameters['topic']);
          final subtopic = _safeDecodeParam(state.pathParameters['subtopic']);
          return SleekRoutePage(
            key: state.pageKey,
            child: Jss1TopicDetailScreen(topic: topic, subtopic: subtopic),
          );
        },
      ),
      GoRoute(
        path: '/jss2-topic/:topic/:subtopic',
        pageBuilder: (context, state) {
          final topic = _safeDecodeParam(state.pathParameters['topic']);
          final subtopic = _safeDecodeParam(state.pathParameters['subtopic']);
          return SleekRoutePage(
            key: state.pageKey,
            child: Jss2TopicDetailScreen(topic: topic, subtopic: subtopic),
          );
        },
      ),
      GoRoute(
        path: '/jss3-topic/:topic/:subtopic',
        pageBuilder: (context, state) {
          final topic = _safeDecodeParam(state.pathParameters['topic']);
          final subtopic = _safeDecodeParam(state.pathParameters['subtopic']);
          return SleekRoutePage(
            key: state.pageKey,
            child: Jss3TopicDetailScreen(topic: topic, subtopic: subtopic),
          );
        },
      ),
      GoRoute(
        path: '/sss1-topic/:topic/:subtopic',
        pageBuilder: (context, state) {
          final topic = _safeDecodeParam(state.pathParameters['topic']);
          final subtopic = _safeDecodeParam(state.pathParameters['subtopic']);
          return SleekRoutePage(
            key: state.pageKey,
            child: Sss1TopicDetailScreen(topic: topic, subtopic: subtopic),
          );
        },
      ),
      GoRoute(
        path: '/sss2-topic/:topic/:subtopic',
        pageBuilder: (context, state) {
          final topic = _safeDecodeParam(state.pathParameters['topic']);
          final subtopic = _safeDecodeParam(state.pathParameters['subtopic']);
          return SleekRoutePage(
            key: state.pageKey,
            child: Sss2TopicDetailScreen(topic: topic, subtopic: subtopic),
          );
        },
      ),
      GoRoute(
        path: '/sss3-topic/:topic/:subtopic',
        pageBuilder: (context, state) {
          final topic = _safeDecodeParam(state.pathParameters['topic']);
          final subtopic = _safeDecodeParam(state.pathParameters['subtopic']);
          return SleekRoutePage(
            key: state.pageKey,
            child: Sss3TopicDetailScreen(topic: topic, subtopic: subtopic),
          );
        },
      ),
    ],
    redirect: (context, state) async {
      if (onboardingSeen == null) return null;

      final user = authState.asData?.value;
      final location = state.uri.path;

      // Always allow access to Legal Terms & Conditions
      if (location == '/terms') return null;

      final isAuthRoute = location == '/sign-in' ||
          location == '/signin' ||
          location == '/sign-up' ||
          location == '/signup' ||
          location == '/auth';

      // 1. Onboarding not seen
      if (!onboardingSeen && location != '/onboarding') {
        return '/onboarding';
      }

      // 2. Email verification step for signed-in, unverified users
      if (user != null && !user.emailVerified && location != '/verify-email') {
        return '/verify-email';
      }
      if (user != null && user.emailVerified && location == '/verify-email') {
        return '/success';
      }

      // 3. Show success screen for unauthenticated users if flag is set
      final prefs = await SharedPreferences.getInstance();
      final showSuccessScreen = prefs.getBool('show_success_screen') ?? false;
      if (showSuccessScreen) {
        if (location != '/success') {
          return '/success';
        }
        return null;
      }
      if (location == '/success' && !showSuccessScreen) {
        return '/sign-in';
      }

      // 4. Not authenticated
      if (onboardingSeen && user == null) {
        if (location == '/onboarding') return '/auth';
        if (isAuthRoute || location == '/onboarding') return null;
        return '/sign-in';
      }

      // 5. Authenticated & verified
      if (onboardingSeen && user != null && user.emailVerified) {
        if (location == '/onboarding' || isAuthRoute) {
          return '/home';
        }

        // 6. SUBSCRIPTION & 7-DAY FREE TRIAL GUARD FOR ALL JSS 1–3 & SSS 1–3 TOPICS
        final bool isProtectedCurriculumRoute = location.startsWith('/jss1') ||
            location.startsWith('/jss2') ||
            location.startsWith('/jss3') ||
            location.startsWith('/sss1') ||
            location.startsWith('/sss2') ||
            location.startsWith('/sss3');

        if (isProtectedCurriculumRoute) {
          final account = userAccountAsync.asData?.value;
          // If the user's 7-day trial has expired (or they are a returning deleted user)
          // and they do not have an active paid subscription, redirect them to the Paywall!
          if (account != null && !account.hasActiveAccess) {
            return '/paywall?expired=true';
          }
        }

        return null;
      }

      return null;
    },
  );
});

// Helper to notify GoRouter when auth changes
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}