import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/forgot_password_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/welcome_screen.dart';
import '../features/home/home_category_screen.dart';
import '../features/home/home_screen.dart';
import '../features/home/main_shell.dart';
import '../features/lists/custom_list_detail_screen.dart';
import '../features/lists/custom_lists_screen.dart';
import '../features/movie/movie_detail_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/search/search_screen.dart';
import '../features/series/episode_detail_screen.dart';
import '../features/series/season_detail_screen.dart';
import '../features/series/series_detail_screen.dart';
import '../features/stats/stats_screen.dart';
import '../features/watchlist/watchlist_screen.dart';
import '../providers/media_providers.dart';
import '../providers/providers.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final guestSession = ref.watch(guestSessionProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/welcome',
    refreshListenable: _RouterRefresh(ref),
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isAuthRoute = location.startsWith('/auth');
      final isWelcome = location == '/welcome';

      if (authState.isLoading) return null;

      final user = authState.valueOrNull;
      final pendingBiometric =
          user == null && ref.read(authRepositoryProvider).isBiometricEnabled();
      final hardProtected = ['/profile/edit'];
      final needsAuth = hardProtected.any(location.startsWith);

      if (needsAuth && user == null) {
        return '/auth/login?redirect=${Uri.encodeComponent(state.uri.toString())}';
      }

      if (user != null && (isWelcome || isAuthRoute)) {
        final redirect = state.uri.queryParameters['redirect'];
        if (redirect != null && redirect.isNotEmpty) return redirect;
        return '/home';
      }

      if (pendingBiometric && isWelcome) {
        return '/auth/login';
      }

      if (user == null && !guestSession && !isWelcome && !isAuthRoute) {
        return '/welcome';
      }

      return null;
    },
    routes: [
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
            routes: [
              GoRoute(
                path: 'category/:category',
                builder: (context, state) {
                  final name = state.pathParameters['category']!;
                  final category = HomeCategory.values.asNameMap()[name];
                  if (category == null) {
                    return const Scaffold(
                      body: Center(child: Text('دسته‌بندی یافت نشد.')),
                    );
                  }
                  return HomeCategoryScreen(category: category);
                },
              ),
            ],
          ),
          GoRoute(
            path: '/search',
            builder: (context, state) => const SearchScreen(),
          ),
          GoRoute(
            path: '/watchlist',
            builder: (context, state) => const WatchlistScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/auth/login',
        builder: (context, state) => LoginScreen(
          redirect: state.uri.queryParameters['redirect'],
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/auth/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/auth/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/movie/:id',
        builder: (context, state) =>
            MovieDetailScreen(id: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/series/:id',
        builder: (context, state) =>
            SeriesDetailScreen(id: int.parse(state.pathParameters['id']!)),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/series/:id/season/:season',
        builder: (context, state) => SeasonDetailScreen(
          seriesId: int.parse(state.pathParameters['id']!),
          seasonNumber: int.parse(state.pathParameters['season']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/series/:id/season/:season/episode/:episode',
        builder: (context, state) => EpisodeDetailScreen(
          seriesId: int.parse(state.pathParameters['id']!),
          seasonNumber: int.parse(state.pathParameters['season']!),
          episodeNumber: int.parse(state.pathParameters['episode']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/profile/edit',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/stats',
        builder: (context, state) => const StatsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/lists',
        builder: (context, state) => const CustomListsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/lists/:id',
        builder: (context, state) =>
            CustomListDetailScreen(listId: state.pathParameters['id']!),
      ),
    ],
  );
});

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(this._ref) {
    _ref.listen(authStateProvider, (_, __) => notifyListeners());
    _ref.listen(guestSessionProvider, (_, __) => notifyListeners());
  }

  final Ref _ref;
}
