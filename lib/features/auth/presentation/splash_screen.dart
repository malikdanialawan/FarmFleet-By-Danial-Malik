import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  String? _ensuringUid;
  bool _hasEnsureError = false;

  Future<void> _ensureMissingUserDoc(User user) async {
    if (_ensuringUid == user.uid) {
      return;
    }
    setState(() {
      _ensuringUid = user.uid;
      _hasEnsureError = false;
    });
    try {
      await ref.read(authRepositoryProvider).ensureUserDocument(user);
    } catch (_) {
      if (mounted) {
        setState(() {
          _hasEnsureError = true;
        });
      }
    }
  }

  void _retry() {
    setState(() {
      _ensuringUid = null;
      _hasEnsureError = false;
    });
    ref.invalidate(authStateProvider);
    ref.invalidate(currentUserDocProvider);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    final authAsync = ref.watch(authStateProvider);
    final userDocAsync = ref.watch(currentUserDocProvider);

    final firebaseUser = authAsync.value;
    if (firebaseUser != null &&
        userDocAsync.hasValue &&
        userDocAsync.value == null &&
        !_hasEnsureError &&
        _ensuringUid != firebaseUser.uid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _ensureMissingUserDoc(firebaseUser);
        }
      });
    }

    final hasError =
        authAsync.hasError || userDocAsync.hasError || _hasEnsureError;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsetsDirectional.all(spacing.xl),
          child: Column(
            children: <Widget>[
              const OfflineBanner(),
              Expanded(
                child: hasError
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          ErrorState(
                            title: l10n.splashErrorTitle,
                            message: l10n.splashErrorMessage,
                            onRetry: _retry,
                          ),
                          if (firebaseUser != null) ...<Widget>[
                            SizedBox(height: spacing.md),
                            AppButton.text(
                              label: l10n.logoutAction,
                              icon: Icons.logout_rounded,
                              onPressed: () {
                                ref.read(authRepositoryProvider).signOut();
                              },
                            ),
                          ],
                        ],
                      )
                    : Align(
                        alignment: AlignmentDirectional.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.primaryContainer,
                                borderRadius: sizes.cardBorderRadius,
                                border: Border.all(
                                  color: colors.border,
                                  width: sizes.borderWidth,
                                ),
                              ),
                              child: SizedBox(
                                width: sizes.avatarLg,
                                height: sizes.avatarLg,
                                child: Align(
                                  alignment: AlignmentDirectional.center,
                                  child: Icon(
                                    Icons.agriculture_outlined,
                                    size: sizes.iconXl,
                                    color: colors.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: spacing.lg),
                            Text(
                              l10n.appName,
                              textAlign: TextAlign.center,
                              style: textStyles.displayMedium?.copyWith(
                                color: colors.primary,
                              ),
                            ),
                            SizedBox(height: spacing.sm),
                            Text(
                              l10n.splashTagline,
                              textAlign: TextAlign.center,
                              style: textStyles.bodyMedium?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                            SizedBox(height: spacing.xxl),
                            Semantics(
                              label: l10n.loading,
                              child: SizedBox(
                                width: sizes.progressSize,
                                height: sizes.progressSize,
                                child: CircularProgressIndicator(
                                  strokeWidth: sizes.progressStroke,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    colors.primary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
