import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RenterHomePlaceholderScreen extends ConsumerStatefulWidget {
  const RenterHomePlaceholderScreen({super.key});

  @override
  ConsumerState<RenterHomePlaceholderScreen> createState() =>
      _RenterHomePlaceholderScreenState();
}

class _RenterHomePlaceholderScreenState
    extends ConsumerState<RenterHomePlaceholderScreen> {
  bool _isSigningOut = false;

  Future<void> _handleSignOut() async {
    setState(() {
      _isSigningOut = true;
    });
    try {
      await ref.read(authRepositoryProvider).signOut();
    } finally {
      if (mounted) {
        setState(() {
          _isSigningOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final appUser = ref.watch(currentUserDocProvider).value;

    final cityDisplay = appUser == null
        ? ''
        : (findSupportedCity(appUser.city)?.localizedName(locale) ??
              appUser.city);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.renterHomeTitle),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsetsDirectional.all(spacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const OfflineBanner(),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.center,
                  child: AppCard(
                    padding: EdgeInsetsDirectional.all(spacing.xl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        AppAvatar(
                          name: appUser?.name ?? '',
                          imageUrl: appUser?.photoUrl,
                          size: context.sizes.avatarLg,
                        ),
                        SizedBox(height: spacing.lg),
                        Text(
                          l10n.renterHomeTitle,
                          textAlign: TextAlign.center,
                          style: textStyles.headlineSmall,
                        ),
                        if (appUser != null &&
                            appUser.name.trim().isNotEmpty) ...<Widget>[
                          SizedBox(height: spacing.xs),
                          Text(
                            l10n.signedInAsSummary(
                              appUser.name.trim(),
                              cityDisplay,
                            ),
                            textAlign: TextAlign.center,
                            style: textStyles.bodyMedium?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                        ],
                        SizedBox(height: spacing.xl),
                        AppButton.secondary(
                          label: l10n.logoutAction,
                          icon: Icons.logout_rounded,
                          isExpanded: true,
                          isLoading: _isSigningOut,
                          onPressed: _handleSignOut,
                        ),
                      ],
                    ),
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

class OwnerHomePlaceholderScreen extends ConsumerWidget {
  const OwnerHomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.ownerHomeTitle)),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsetsDirectional.all(spacing.xl),
          child: Column(
            children: <Widget>[
              const OfflineBanner(),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.center,
                  child: Text(l10n.ownerHomeTitle),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminHomePlaceholderScreen extends ConsumerWidget {
  const AdminHomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.adminHomeTitle)),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsetsDirectional.all(spacing.xl),
          child: Column(
            children: <Widget>[
              const OfflineBanner(),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.center,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        l10n.adminHomeTitle,
                        style: context.textStyles.headlineSmall,
                      ),
                      SizedBox(height: spacing.xl),
                      AppButton.secondary(
                        label: l10n.logoutAction,
                        icon: Icons.logout_rounded,
                        onPressed: () {
                          ref.read(authRepositoryProvider).signOut();
                        },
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
