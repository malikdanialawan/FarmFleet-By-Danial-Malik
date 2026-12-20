import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/app_button.dart';
import 'package:farmfleet/core/widgets/furrow_pattern.dart';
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
    final textStyles = context.textStyles;

    return Align(
      alignment: AlignmentDirectional.center,
      child: Padding(
        padding: EdgeInsetsDirectional.all(spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const FurrowWheelIllustration(size: 108),
            SizedBox(height: spacing.md),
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
              AccentButton(
                label: actionLabel!,
                isExpanded: false,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
