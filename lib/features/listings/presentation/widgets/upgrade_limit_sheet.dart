import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

Future<void> showUpgradeLimitSheet({
  required BuildContext context,
  required UserPlan effectivePlan,
  required String plansRoute,
}) {
  final colors = context.colors;
  final spacing = context.spacing;
  final sizes = context.sizes;
  final textStyles = context.textStyles;
  final l10n = AppLocalizations.of(context);

  final limit = Equipment.slotLimitForPlan(effectivePlan);
  final planName = switch (effectivePlan) {
    UserPlan.free => l10n.planFree,
    UserPlan.plus => l10n.badgePlus,
    UserPlan.pro => l10n.badgePro,
  };

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: colors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(sizes.radius)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: EdgeInsetsDirectional.all(spacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.accentContainer,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colors.accentBorder,
                        width: sizes.borderWidth,
                      ),
                    ),
                    child: SizedBox(
                      width: sizes.avatarMd,
                      height: sizes.avatarMd,
                      child: Icon(
                        Icons.workspace_premium_outlined,
                        size: sizes.iconLg,
                        color: colors.onAccentContainer,
                      ),
                    ),
                  ),
                  SizedBox(width: spacing.md),
                  Expanded(
                    child: Text(
                      l10n.upgradeLimitTitle,
                      style: textStyles.titleLarge,
                    ),
                  ),
                ],
              ),
              SizedBox(height: spacing.md),
              Text(
                l10n.upgradeLimitMessage(limit, planName),
                style: textStyles.bodyMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              SizedBox(height: spacing.xl),
              AppButton.primary(
                label: l10n.managePlanAction,
                isExpanded: true,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  context.push(plansRoute);
                },
              ),
              SizedBox(height: spacing.sm),
              AppButton.text(
                label: l10n.cancelAction,
                isExpanded: true,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}
