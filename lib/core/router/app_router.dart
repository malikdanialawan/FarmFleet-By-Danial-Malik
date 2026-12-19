import 'package:farmfleet/core/router/placeholder_screens.dart';
import 'package:farmfleet/core/widgets/dev_components_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String languagePick = '/language';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String renterHome = '/renter';
  static const String ownerHome = '/owner';
  static const String adminHome = '/admin';
  static const String devComponents = '/dev/components';
}

final authStateChangesProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

class _RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.onDispose(refreshNotifier.dispose);

  ref.listen<AsyncValue<User?>>(authStateChangesProvider, (_, _) {
    refreshNotifier.notify();
  });

  const publicRoutes = <String>{
    AppRoutes.languagePick,
    AppRoutes.welcome,
    AppRoutes.login,
    AppRoutes.devComponents,
  };

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (location == AppRoutes.devComponents) {
        return null;
      }

      final authState = ref.read(authStateChangesProvider);

      if (authState.isLoading) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final user = authState.value;

      if (user == null) {
        return publicRoutes.contains(location) ? null : AppRoutes.welcome;
      }

      // Placeholder signed-in redirect until Firestore user role lookup is added.
      if (location == AppRoutes.splash ||
          location == AppRoutes.welcome ||
          location == AppRoutes.login) {
        return AppRoutes.renterHome;
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashPlaceholderScreen(),
      ),
      GoRoute(
        path: AppRoutes.languagePick,
        builder: (context, state) => const LanguagePickPlaceholderScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomePlaceholderScreen(
          languageRoute: AppRoutes.languagePick,
          loginRoute: AppRoutes.login,
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPlaceholderScreen(),
      ),
      GoRoute(
        path: AppRoutes.renterHome,
        builder: (context, state) => const RenterHomePlaceholderScreen(),
      ),
      GoRoute(
        path: AppRoutes.ownerHome,
        builder: (context, state) => const OwnerHomePlaceholderScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminHome,
        builder: (context, state) => const AdminHomePlaceholderScreen(),
      ),
      GoRoute(
        path: AppRoutes.devComponents,
        builder: (context, state) => const DevComponentsScreen(),
      ),
    ],
  );
});
