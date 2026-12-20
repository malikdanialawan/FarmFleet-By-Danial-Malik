import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/settings/presentation/settings_providers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class ForceUpdateScreen extends ConsumerWidget {
  const ForceUpdateScreen({super.key});

  Future<void> _openStore(String packageName) async {
    final uri = Uri.parse(
      'https://play.google.com/store/apps/details?id=$packageName',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final pkg = ref.watch(packageInfoProvider).value;
    final cfg = ref.watch(appConfigDocProvider).value;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsetsDirectional.all(spacing.xl),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Icon(
                      Icons.system_update_rounded,
                      size: sizes.avatarLg,
                      color: colors.primary,
                    ),
                    SizedBox(height: spacing.lg),
                    Text(
                      l10n.forceUpdateTitle,
                      textAlign: TextAlign.center,
                      style: textStyles.headlineMedium,
                    ),
                    SizedBox(height: spacing.sm),
                    Text(
                      l10n.forceUpdateSubtitle,
                      textAlign: TextAlign.center,
                      style: textStyles.bodyMedium?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                    if (pkg != null && cfg != null) ...<Widget>[
                      SizedBox(height: spacing.md),
                      Text(
                        l10n.forceUpdateVersionNote(
                          pkg.version,
                          cfg.minVersion,
                        ),
                        textAlign: TextAlign.center,
                        style: textStyles.bodySmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                    SizedBox(height: spacing.xl),
                    AppButton.primary(
                      label: l10n.forceUpdateAction,
                      icon: Icons.download_rounded,
                      isExpanded: true,
                      onPressed: () =>
                          _openStore(pkg?.packageName ?? 'com.farmfleet.app'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.notFoundTitle)),
      body: SafeArea(
        child: EmptyState(
          icon: Icons.explore_off_outlined,
          title: l10n.notFoundTitle,
          message: l10n.notFoundSubtitle,
          actionLabel: l10n.goHomeAction,
          onAction: () => context.go('/splash'),
        ),
      ),
    );
  }
}
