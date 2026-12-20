import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PlansPlaceholderScreen extends ConsumerWidget {
  const PlansPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final colors = context.colors;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final effectivePlan = ref.watch(effectivePlanProvider);

    final planLabel = switch (effectivePlan) {
      UserPlan.free => l10n.planFree,
      UserPlan.plus => l10n.badgePlus,
      UserPlan.pro => l10n.badgePro,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.plansScreenTitle),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsetsDirectional.all(spacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const OfflineBanner(),
              SizedBox(height: spacing.lg),
              AppCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      l10n.currentPlanLabel,
                      style: textStyles.titleMedium,
                    ),
                    if (effectivePlan == UserPlan.pro)
                      const BadgePill(type: BadgePillType.pro)
                    else if (effectivePlan == UserPlan.plus)
                      const BadgePill(type: BadgePillType.plus)
                    else
                      StatusPill(
                        label: planLabel,
                        variant: StatusPillVariant.neutral,
                      ),
                  ],
                ),
              ),
              SizedBox(height: spacing.lg),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.center,
                  child: AppCard(
                    padding: EdgeInsetsDirectional.all(spacing.xl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.workspace_premium_outlined,
                          size: context.sizes.iconXl,
                          color: colors.primary,
                        ),
                        SizedBox(height: spacing.md),
                        Text(
                          l10n.plansScreenTitle,
                          textAlign: TextAlign.center,
                          style: textStyles.titleLarge,
                        ),
                        SizedBox(height: spacing.sm),
                        Text(
                          l10n.plansPlaceholderMessage,
                          textAlign: TextAlign.center,
                          style: textStyles.bodyMedium?.copyWith(
                            color: colors.textMuted,
                          ),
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
