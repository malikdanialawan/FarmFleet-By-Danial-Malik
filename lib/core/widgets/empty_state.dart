import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/app_button.dart';
import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.message,
    this.title,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final IconData icon;
  final String? title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    return Align(
      alignment: AlignmentDirectional.center,
      child: Padding(
        padding: EdgeInsetsDirectional.all(spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceSubtle,
                shape: BoxShape.circle,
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
                    icon,
                    size: sizes.iconXl,
                    color: colors.textMuted,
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
            if (actionLabel != null && onAction != null) ...<Widget>[
              SizedBox(height: spacing.xl),
              AppButton.primary(
                label: actionLabel!,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
