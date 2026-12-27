import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/features/auth/data/auth_repository.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final firebaseAnalyticsProvider = Provider<FirebaseAnalytics>((ref) {
  return FirebaseAnalytics.instance;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    firebaseAuth: ref.watch(firebaseAuthProvider),
    firestore: ref.watch(firestoreProvider),
    analytics: ref.watch(firebaseAnalyticsProvider),
  );
});

/// Real-time Firebase Authentication state stream.
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

/// Real-time snapshot listener on `users/{uid}` for the signed-in user only.
final currentUserDocProvider = StreamProvider<AppUser?>((ref) {
  final authAsync = ref.watch(authStateProvider);
  final user = authAsync.value;
  if (user == null) {
    return Stream<AppUser?>.value(null);
  }
  return ref.watch(authRepositoryProvider).watchUserDoc(user.uid);
});

/// Derived effective subscription plan; returns [UserPlan.free] if
/// [AppUser.planExpiry] is in the past.
final effectivePlanProvider = Provider<UserPlan>((ref) {
  final appUser = ref.watch(currentUserDocProvider).value;
  if (appUser == null) {
    return UserPlan.free;
  }
  return appUser.effectivePlan();
});

class _AdminLoginInProgressNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setInProgress(bool value) {
    state = value;
  }
}

/// Prevents router redirect away from `/login` while verifying `role == 'admin'`.
final adminLoginInProgressProvider =
    NotifierProvider<_AdminLoginInProgressNotifier, bool>(
      _AdminLoginInProgressNotifier.new,
    );
