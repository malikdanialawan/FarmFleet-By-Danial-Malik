import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

enum AppButtonVariant {
  primary,
  secondary,
  text,
}

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.isExpanded = false,
    super.key,
  });

  const AppButton.primary({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.isExpanded = false,
    super.key,
  }) : variant = AppButtonVariant.primary;

  const AppButton.secondary({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.isExpanded = false,
    super.key,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.text({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.isExpanded = false,
    super.key,
  }) : variant = AppButtonVariant.text;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final l10n = AppLocalizations.of(context);

    final isEnabled = onPressed != null;
    final effectiveCallback = isEnabled ? (isLoading ? () {} : onPressed) : null;

    final foregroundColor = switch (variant) {
      AppButtonVariant.primary =>
        isEnabled ? colors.onPrimary : colors.disabledForeground,
      AppButtonVariant.secondary =>
        isEnabled ? colors.textPrimary : colors.disabledForeground,
      AppButtonVariant.text =>
        isEnabled ? colors.primary : colors.disabledForeground,
    };

    final Widget child;
    if (isLoading) {
      child = Semantics(
        label: l10n.loading,
        child: SizedBox(
          width: sizes.progressSize,
          height: sizes.progressSize,
          child: CircularProgressIndicator(
            strokeWidth: sizes.progressStroke,
            valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
          ),
        ),
      );
    } else if (icon != null) {
      child = Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: sizes.iconMd),
          SizedBox(width: spacing.sm),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    } else {
      child = Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    final height = variant == AppButtonVariant.text
        ? sizes.minTapTarget
        : sizes.primaryButtonHeight;

    final button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
          onPressed: effectiveCallback,
          child: child,
        ),
      AppButtonVariant.secondary => OutlinedButton(
          onPressed: effectiveCallback,
          child: child,
        ),
      AppButtonVariant.text => TextButton(
          onPressed: effectiveCallback,
          child: child,
        ),
    };

    return IgnorePointer(
      ignoring: isLoading,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: isExpanded ? double.infinity : sizes.minTapTarget,
          minHeight: height,
        ),
        child: isExpanded
            ? SizedBox(width: double.infinity, height: height, child: button)
            : SizedBox(height: height, child: button),
      ),
    );
  }
}
