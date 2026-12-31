import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/category_model.dart';
import '../../models/word_model.dart';
import '../../views/achievements/achievements_screen.dart';
import '../../views/auth/forgot_password_screen.dart';
import '../../views/auth/login_screen.dart';
import '../../views/auth/signup_screen.dart';
import '../../views/categories/categories_screen.dart';
import '../../views/categories/category_words_screen.dart';
import '../../views/daily_challenge/daily_challenge_screen.dart';
import '../../views/dictionary/dictionary_screen.dart';
import '../../views/dictionary/word_details_screen.dart';
import '../../views/favorites/favorites_screen.dart';
import '../../views/flashcards/flashcards_screen.dart';
import '../../views/home/home_screen.dart';
import '../../views/learning_modes/learning_modes_screen.dart';
import '../../views/onboarding/onboarding_screen.dart';
import '../../views/practice/practice_screen.dart';
import '../../views/profile/profile_screen.dart';
import '../../views/progress/progress_dashboard_screen.dart';
import '../../views/sentence_builder/sentence_builder_screen.dart';
import '../../views/settings/settings_screen.dart';
import '../../views/shell/main_shell_screen.dart';
import '../../views/splash/splash_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (BuildContext context, GoRouterState state) =>
            const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        pageBuilder: (BuildContext context, GoRouterState state) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: const OnboardingScreen(),
            transitionDuration: const Duration(milliseconds: 500),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOut,
                ),
                child: child,
              );
            },
          );
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: 'home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dictionary',
                name: 'dictionary',
                builder: (context, state) => const DictionaryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/flashcards',
                name: 'flashcards',
                builder: (context, state) => const FlashcardsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/practice',
                name: 'practice',
                builder: (context, state) => const PracticeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (BuildContext context, GoRouterState state) =>
            const SignUpScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (BuildContext context, GoRouterState state) =>
            const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (BuildContext context, GoRouterState state) =>
            const SettingsScreen(),
      ),
      GoRoute(
        path: '/word-details',
        name: 'word-details',
        builder: (BuildContext context, GoRouterState state) {
          final word = state.extra as WordModel;
          return WordDetailsScreen(word: word);
        },
      ),
      GoRoute(
        path: '/categories',
        name: 'categories',
        builder: (BuildContext context, GoRouterState state) =>
            const CategoriesScreen(),
      ),
      GoRoute(
        path: '/category-words',
        name: 'category-words',
        builder: (BuildContext context, GoRouterState state) {
          final category = state.extra as CategoryModel;
          return CategoryWordsScreen(category: category);
        },
      ),
      GoRoute(
        path: '/learning-modes',
        name: 'learning-modes',
        builder: (BuildContext context, GoRouterState state) =>
            const LearningModesScreen(),
      ),
      GoRoute(
        path: '/sentence-builder',
        name: 'sentence-builder',
        builder: (BuildContext context, GoRouterState state) =>
            const SentenceBuilderScreen(),
      ),
      GoRoute(
        path: '/daily-challenge',
        name: 'daily-challenge',
        builder: (BuildContext context, GoRouterState state) =>
            const DailyChallengeScreen(),
      ),
      GoRoute(
        path: '/favorites',
        name: 'favorites',
        builder: (BuildContext context, GoRouterState state) =>
            const FavoritesScreen(),
      ),
      GoRoute(
        path: '/progress',
        name: 'progress',
        builder: (BuildContext context, GoRouterState state) =>
            const ProgressDashboardScreen(),
      ),
      GoRoute(
        path: '/achievements',
        name: 'achievements',
        builder: (BuildContext context, GoRouterState state) =>
            const AchievementsScreen(),
      ),
    ],
  );
});
