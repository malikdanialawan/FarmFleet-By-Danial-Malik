import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/admin/presentation/admin_providers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Wraps every `/admin/*` screen and re-checks the user's `role == 'admin'`
/// directly from Firestore on entry.
class AdminGuard extends ConsumerWidget {
  const AdminGuard({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verifyAsync = ref.watch(adminRoleVerifyProvider);
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;

    return verifyAsync.when(
      loading: () => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsetsDirectional.all(spacing.lg),
            child: const SkeletonLoader(itemCount: 3),
          ),
        ),
      ),
      error: (_, _) => Scaffold(
        body: SafeArea(
          child: ErrorState(
            message: l10n.adminAccessDenied,
            onRetry: () => ref.invalidate(adminRoleVerifyProvider),
          ),
        ),
      ),
      data: (isAdmin) {
        if (!isAdmin) {
          return Scaffold(
            body: SafeArea(
              child: EmptyState(
                icon: Icons.lock_outline_rounded,
                title: l10n.adminAccessDenied,
                message: l10n.adminAccessDeniedSubtitle,
                actionLabel: l10n.goHomeAction,
                onAction: () => context.go('/renter'),
              ),
            ),
          );
        }
        return child;
      },
    );
  }
}
