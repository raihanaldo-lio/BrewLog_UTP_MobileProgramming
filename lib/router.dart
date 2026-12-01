import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'providers/auth_provider.dart';
import 'screens/app_shell.dart';
import 'screens/auth/login_screen.dart';
import 'screens/coffee/coffee_detail_screen.dart';
import 'screens/explore/explore_screen.dart';
import 'screens/favorites/favorites_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/journal/journal_detail_screen.dart';
import 'screens/journal/journal_form_screen.dart';
import 'screens/journal/journal_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'widgets/common/empty_state.dart';

/// Fade + slight upward slide for secondary pages.
CustomTransitionPage<void> _page(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

Page<void> _tab(Widget child) => NoTransitionPage<void>(child: child);

GoRouter buildRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/',
    // Re-evaluate the redirect whenever the user logs in or out.
    refreshListenable: auth,
    redirect: (context, state) {
      final atLogin = state.matchedLocation == '/login';
      if (!auth.isAuthenticated) return atLogin ? null : '/login';
      if (atLogin) return '/';
      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      body: SafeArea(
        child: EmptyState(
          icon: Icons.explore_off_outlined,
          title: 'Page not found',
          message: 'That address does not lead anywhere in BREWLOG.',
          actionLabel: 'Back to home',
          onAction: () => context.go('/'),
        ),
      ),
    ),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                pageBuilder: (c, s) => _tab(const HomeScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                pageBuilder: (c, s) => _tab(const ExploreScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/journal',
                pageBuilder: (c, s) => _tab(const JournalScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favorites',
                pageBuilder: (c, s) => _tab(const FavoritesScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                pageBuilder: (c, s) => _tab(const ProfileScreen()),
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => _page(state, const LoginScreen()),
      ),

      // Secondary pages: no bottom navigation, clear Back button instead.
      GoRoute(
        path: '/coffee/:id',
        pageBuilder: (context, state) => _page(
          state,
          CoffeeDetailScreen(coffeeId: state.pathParameters['id'] ?? ''),
        ),
      ),
      // NOTE: '/journal/new' must be declared before '/journal/:id'.
      GoRoute(
        path: '/journal/new',
        pageBuilder: (context, state) => _page(
          state,
          JournalFormScreen(
            initialCoffeeName: state.uri.queryParameters['coffee'],
          ),
        ),
      ),
      GoRoute(
        path: '/journal/:id',
        pageBuilder: (context, state) => _page(
          state,
          JournalDetailScreen(entryId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/journal/:id/edit',
        pageBuilder: (context, state) => _page(
          state,
          JournalFormScreen(entryId: state.pathParameters['id']),
        ),
      ),
    ],
  );
}
