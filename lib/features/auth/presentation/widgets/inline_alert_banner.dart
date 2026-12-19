import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/app_card.dart';
import 'package:flutter/material.dart';

enum InlineAlertTone {
  error,
  success,
  info,
}

class InlineAlertBanner extends StatelessWidget {
  const InlineAlertBanner({
    required this.message,
    this.title,
    this.tone = InlineAlertTone.error,
    super.key,
  });

  final String? title;
  final String message;
  final InlineAlertTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final (Color bg, Color border, Color fg, IconData icon) = switch (tone) {
      InlineAlertTone.error => (
        colors.errorContainer,
        colors.errorBorder,
        colors.error,
        Icons.error_outline_rounded,
      ),
      InlineAlertTone.success => (
        colors.successContainer,
        colors.successBorder,
        colors.success,
        Icons.check_circle_outline_rounded,
      ),
      InlineAlertTone.info => (
        colors.infoContainer,
        colors.infoBorder,
        colors.info,
        Icons.info_outline_rounded,
      ),
    };

    return Semantics(
      liveRegion: true,
      child: AppCard(
        backgroundColor: bg,
        borderColor: border,
        padding: EdgeInsetsDirectional.all(spacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, size: sizes.iconMd, color: fg),
            SizedBox(width: spacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (title != null && title!.trim().isNotEmpty) ...<Widget>[
                    Text(
                      title!,
                      style: textStyles.titleSmall?.copyWith(color: fg),
                    ),
                    SizedBox(height: spacing.xs),
                  ],
                  Text(
                    message,
                    style: textStyles.bodyMedium?.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
