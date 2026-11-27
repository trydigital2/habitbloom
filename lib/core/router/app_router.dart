import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/achievements/screens/achievements_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/reset_password_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/habits/screens/habit_detail_screen.dart';
import '../../features/habits/screens/habit_form_screen.dart';
import '../../features/habits/screens/habits_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/profile/screens/about_screen.dart';
import '../../features/profile/screens/privacy_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/profile/screens/settings_screen.dart';
import '../../features/statistics/screens/statistics_screen.dart';
import '../../providers/auth_provider.dart';
import '../../shared/widgets/app_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authAsync = ref.watch(authStateProvider);
  final profileAsync = ref.watch(userProfileProvider);

  const authRoutes = <String>{
    '/splash',
    '/onboarding',
    '/login',
    '/register',
    '/forgot-password',
    '/reset-password',
  };

  return GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final authLoading = authAsync.isLoading;
      final profileLoading = profileAsync.isLoading;
      final isAuthRoute = authRoutes.contains(location);

      if (authLoading || (authAsync.valueOrNull != null && profileLoading)) {
        return location == '/splash' ? null : '/splash';
      }

      final user = authAsync.valueOrNull;
      if (user == null) {
        return isAuthRoute ? null : '/login';
      }

      final needsOnboarding = profileAsync.valueOrNull?.onboardingComplete != true;
      if (needsOnboarding && location != '/onboarding') return '/onboarding';
      if (!needsOnboarding && isAuthRoute) return '/home';
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShellScreen(child: child),
        routes: <RouteBase>[
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/habits',
            builder: (context, state) => const HabitsScreen(),
            routes: <RouteBase>[
              GoRoute(
                path: 'new',
                builder: (context, state) => const HabitFormScreen(),
              ),
              GoRoute(
                path: ':id/edit',
                builder: (context, state) => HabitFormScreen(
                  habitId: state.pathParameters['id'],
                ),
              ),
              GoRoute(
                path: ':id',
                builder: (context, state) => HabitDetailScreen(
                  habitId: state.pathParameters['id'] ?? '',
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/statistics',
            builder: (context, state) => const StatisticsScreen(),
          ),
          GoRoute(
            path: '/achievements',
            builder: (context, state) => const AchievementsScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
            routes: <RouteBase>[
              GoRoute(
                path: 'settings',
                builder: (context, state) => const SettingsScreen(),
              ),
              GoRoute(
                path: 'privacy',
                builder: (context, state) => const PrivacyScreen(),
              ),
              GoRoute(
                path: 'about',
                builder: (context, state) => const AboutScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page not found')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.explore_off_rounded, size: 56),
              const SizedBox(height: 16),
              Text('We could not find ${state.uri}'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/home'),
                child: const Text('Back to today'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
});
