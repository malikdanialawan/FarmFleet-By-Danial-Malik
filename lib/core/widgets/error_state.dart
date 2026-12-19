import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/app_button.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class ErrorState extends StatelessWidget {
  const ErrorState({
    required this.message,
    required this.onRetry,
    this.title,
    this.retryLabel,
    this.icon = Icons.error_outline_rounded,
    super.key,
  });

  final String? title;
  final String message;
  final VoidCallback onRetry;
  final String? retryLabel;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    return Align(
      alignment: AlignmentDirectional.center,
      child: Padding(
        padding: EdgeInsetsDirectional.all(spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.errorContainer,
                shape: BoxShape.circle,
                border: Border.all(
                  color: colors.errorBorder,
                  width: sizes.borderWidth,
                ),
              ),
              child: SizedBox(
                width: sizes.avatarLg,
                height: sizes.avatarLg,
                child: Align(
                  alignment: AlignmentDirectional.center,
                  child: Icon(
                    icon,
                    size: sizes.iconXl,
                    color: colors.error,
                  ),
                ),
              ),
            ),
            SizedBox(height: spacing.lg),
            if (title != null && title!.isNotEmpty) ...<Widget>[
              Text(
                title!,
                textAlign: TextAlign.center,
                style: textStyles.titleMedium,
              ),
              SizedBox(height: spacing.sm),
            ],
            Text(
              message,
              textAlign: TextAlign.center,
              style: textStyles.bodyMedium?.copyWith(color: colors.textMuted),
            ),
            SizedBox(height: spacing.xl),
            AppButton.secondary(
              label: retryLabel ?? l10n.retry,
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
