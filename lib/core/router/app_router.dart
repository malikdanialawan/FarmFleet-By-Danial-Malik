import 'package:farmfleet/core/router/app_mode_provider.dart';
import 'package:farmfleet/core/router/placeholder_screens.dart';
import 'package:farmfleet/core/router/role_shells.dart';
import 'package:farmfleet/core/widgets/dev_components_screen.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/auth/presentation/forgot_password_screen.dart';
import 'package:farmfleet/features/auth/presentation/language_pick_screen.dart';
import 'package:farmfleet/features/auth/presentation/login_screen.dart';
import 'package:farmfleet/features/auth/presentation/onboarding_provider.dart';
import 'package:farmfleet/features/auth/presentation/profile_setup_screen.dart';
import 'package:farmfleet/features/auth/presentation/splash_screen.dart';
import 'package:farmfleet/features/auth/presentation/suspended_account_screen.dart';
import 'package:farmfleet/features/auth/presentation/welcome_screen.dart';
import 'package:farmfleet/features/bookings/presentation/booking_detail_screen.dart';
import 'package:farmfleet/features/bookings/presentation/booking_form_screen.dart';
import 'package:farmfleet/features/discovery/presentation/equipment_detail_screen.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/listings/presentation/machine_wizard_screen.dart';
import 'package:farmfleet/features/plans/domain/payment_request.dart';
import 'package:farmfleet/features/plans/presentation/plans_screen.dart';
import 'package:farmfleet/features/profile/presentation/owner_public_profile_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String languagePick = '/language';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String profileSetup = '/profile-setup';
  static const String suspended = '/suspended';
  static const String renterHome = '/renter';
  static const String ownerHome = '/owner';
  static const String ownerAddMachine = '/owner/machines/new';
  static const String ownerEditMachine = '/owner/machines/:id/edit';
  static const String equipmentDetail = '/equipment/:id';
  static const String ownerPublicProfile = '/owners/:uid';
  static const String bookEquipment = '/book/:equipmentId';
  static const String bookingDetail = '/bookings/:id';
  static const String plans = '/plans';
  static const String adminHome = '/admin';
  static const String devComponents = '/dev/components';
}

/// Backwards-compatible alias to [authStateProvider].
final authStateChangesProvider = authStateProvider;

class _RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier();
  ref.onDispose(refreshNotifier.dispose);

  ref.listen<OnboardingState>(onboardingProvider, (_, _) {
    refreshNotifier.notify();
  });
  ref.listen<AsyncValue<User?>>(authStateProvider, (_, _) {
    refreshNotifier.notify();
  });
  ref.listen<AsyncValue<AppUser?>>(currentUserDocProvider, (_, _) {
    refreshNotifier.notify();
  });

  const authGateRoutes = <String>{
    AppRoutes.splash,
    AppRoutes.languagePick,
    AppRoutes.welcome,
    AppRoutes.login,
    AppRoutes.forgotPassword,
    AppRoutes.profileSetup,
    AppRoutes.suspended,
  };

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final authState = ref.read(authStateProvider);
      final userDocState = ref.read(currentUserDocProvider);
      final onboarding = ref.read(onboardingProvider);

      // Suspended lock overrides every route, including dev preview routes.
      if (authState.value != null &&
          userDocState.value != null &&
          !userDocState.value!.isActive) {
        return location == AppRoutes.suspended ? null : AppRoutes.suspended;
      }

      if (location == AppRoutes.devComponents) {
        return null;
      }

      if (authState.isLoading || authState.hasError) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final firebaseUser = authState.value;

      // Signed out: check first-launch onboarding -> language -> welcome -> login.
      if (firebaseUser == null) {
        if (!onboarding.hasPickedLanguage) {
          return location == AppRoutes.languagePick
              ? null
              : AppRoutes.languagePick;
        }
        if (!onboarding.hasCompletedWelcome) {
          return location == AppRoutes.welcome ? null : AppRoutes.welcome;
        }
        if (location == AppRoutes.login ||
            location == AppRoutes.forgotPassword) {
          return null;
        }
        return AppRoutes.login;
      }

      // Signed in: wait for user document snapshot or error handling.
      if (userDocState.isLoading) {
        if (location == AppRoutes.login || location == AppRoutes.splash) {
          return null;
        }
        return AppRoutes.splash;
      }

      if (userDocState.hasError) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final appUser = userDocState.value;
      if (appUser == null) {
        // Transient window during initial user doc batch write, or orphaned user recovery on splash.
        if (location == AppRoutes.login || location == AppRoutes.splash) {
          return null;
        }
        return AppRoutes.splash;
      }

      // Suspended check (nothing else is reachable).
      if (!appUser.isActive) {
        return location == AppRoutes.suspended ? null : AppRoutes.suspended;
      }

      // Profile incomplete check (name or city empty).
      if (!appUser.isProfileComplete) {
        return location == AppRoutes.profileSetup
            ? null
            : AppRoutes.profileSetup;
      }

      // Role routing: admin -> admin home; otherwise -> active mode shell.
      if (appUser.role == UserRole.admin) {
        if (authGateRoutes.contains(location) ||
            location == AppRoutes.renterHome ||
            location == AppRoutes.ownerHome) {
          return AppRoutes.adminHome;
        }
        return null;
      }

      if (authGateRoutes.contains(location) ||
          location == AppRoutes.adminHome) {
        final activeMode = ref.read(appModeProvider);
        return activeMode == ActiveAppMode.owner
            ? AppRoutes.ownerHome
            : AppRoutes.renterHome;
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.languagePick,
        builder: (context, state) => const LanguagePickScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(
          forgotPasswordRoute: AppRoutes.forgotPassword,
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) {
          final methodParam = state.uri.queryParameters['method'];
          return ForgotPasswordScreen(
            initialMethod: AuthMethod.fromString(methodParam),
            loginRoute: AppRoutes.login,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.profileSetup,
        builder: (context, state) => const ProfileSetupScreen(
          renterHomeRoute: AppRoutes.renterHome,
        ),
      ),
      GoRoute(
        path: AppRoutes.suspended,
        builder: (context, state) => const SuspendedAccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.renterHome,
        builder: (context, state) {
          final tabParam = state.uri.queryParameters['tab'];
          final initialTab = switch (tabParam) {
            'search' => 1,
            'bookings' => 2,
            'notifications' => 3,
            'profile' => 4,
            _ => 0,
          };
          return RenterShellScreen(initialTab: initialTab);
        },
      ),
      GoRoute(
        path: AppRoutes.ownerHome,
        builder: (context, state) {
          final tabParam = state.uri.queryParameters['tab'];
          final initialTab = switch (tabParam) {
            'requests' => 0,
            'machines' => 1,
            'dashboard' => 2,
            'notifications' => 3,
            'profile' => 4,
            _ => 0,
          };
          return OwnerShellScreen(initialTab: initialTab);
        },
      ),
      GoRoute(
        path: AppRoutes.ownerAddMachine,
        builder: (context, state) {
          final args = state.extra is MachineWizardArgs
              ? state.extra as MachineWizardArgs
              : null;
          return MachineWizardScreen(
            mode: args?.mode ?? MachineWizardMode.create,
            initialEquipment: args?.equipment,
            plansRoute: AppRoutes.plans,
            fallbackExitRoute: '${AppRoutes.ownerHome}?tab=machines',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.ownerEditMachine,
        builder: (context, state) {
          final id = state.pathParameters['id'];
          final args = state.extra is MachineWizardArgs
              ? state.extra as MachineWizardArgs
              : null;
          return MachineWizardScreen(
            mode: MachineWizardMode.edit,
            editEquipmentId: id,
            initialEquipment: args?.equipment,
            plansRoute: AppRoutes.plans,
            fallbackExitRoute: '${AppRoutes.ownerHome}?tab=machines',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.equipmentDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          final initialEq = state.extra is Equipment
              ? state.extra as Equipment
              : null;
          return EquipmentDetailScreen(
            equipmentId: id,
            initialEquipment: initialEq,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.ownerPublicProfile,
        builder: (context, state) {
          final uid = state.pathParameters['uid'] ?? '';
          return OwnerPublicProfileScreen(ownerId: uid);
        },
      ),
      GoRoute(
        path: AppRoutes.bookEquipment,
        builder: (context, state) {
          final eqId = state.pathParameters['equipmentId'] ?? '';
          final initialEq = state.extra is Equipment
              ? state.extra as Equipment
              : null;
          return BookingFormScreen(
            equipmentId: eqId,
            initialEquipment: initialEq,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.bookingDetail,
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return BookingDetailScreen(bookingId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.plans,
        builder: (context, state) => const PlansScreen(),
      ),
      GoRoute(
        path: '/plans/proof',
        builder: (context, state) => PlanProofScreen(
          plan: RequestedPlan.values.firstWhere(
            (p) => p.name == state.uri.queryParameters['plan'],
            orElse: () => RequestedPlan.plus,
          ),
          equipmentId: state.uri.queryParameters['equipmentId'],
        ),
      ),
      GoRoute(
        path: '/plans/requests',
        builder: (context, state) => const PlanRequestsScreen(),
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
