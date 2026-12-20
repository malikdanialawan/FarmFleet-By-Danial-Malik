import 'package:farmfleet/features/admin/data/admin_repository.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepository(
    firestore: ref.watch(firestoreProvider),
  );
});

/// Re-checks the signed-in user's role directly from Firestore on entry.
final adminRoleVerifyProvider = FutureProvider.autoDispose<bool>((ref) async {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null || uid.isEmpty) {
    return false;
  }
  final freshUser = await ref.watch(authRepositoryProvider).getUserById(uid);
  return freshUser != null &&
      freshUser.isActive &&
      freshUser.role == UserRole.admin;
});
