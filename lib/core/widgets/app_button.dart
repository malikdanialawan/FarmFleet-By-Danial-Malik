import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum AppButtonVariant {
  primary,
  secondary,
  text,
  accent,
}

class AppButton extends StatefulWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.trailingArrow = false,
    this.isExpanded = false,
    super.key,
  });

  const AppButton.primary({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.trailingArrow = false,
    this.isExpanded = false,
    super.key,
  }) : variant = AppButtonVariant.primary;

  const AppButton.secondary({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.trailingArrow = false,
    this.isExpanded = false,
    super.key,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.text({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.trailingArrow = false,
    this.isExpanded = false,
    super.key,
  }) : variant = AppButtonVariant.text;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final bool trailingArrow;
  final bool isExpanded;

  @override
  State<AppButton> createState() => _AppButtonState();
}

/// Harvest Ochre primary CTA button (Ink text, 56dp height, radius 14,
/// press scale 0.98 @120ms, light haptic). Use for the single main action per screen.
class AccentButton extends StatelessWidget {
  const AccentButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.trailingArrow = false,
    this.isExpanded = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool trailingArrow;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: label,
      onPressed: onPressed,
      variant: AppButtonVariant.accent,
      isLoading: isLoading,
      icon: icon,
      trailingArrow: trailingArrow,
      isExpanded: isExpanded,
    );
  }
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  void _handlePressed() {
    if (widget.onPressed == null || widget.isLoading) return;
    if (widget.variant == AppButtonVariant.primary ||
        widget.variant == AppButtonVariant.accent) {
      HapticFeedback.lightImpact();
    }
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    final isEnabled = widget.onPressed != null;
    final effectiveCallback =
        isEnabled ? (widget.isLoading ? () {} : _handlePressed) : null;

    final foregroundColor = switch (widget.variant) {
      AppButtonVariant.primary =>
        isEnabled ? colors.onPrimary : colors.disabledForeground,
      AppButtonVariant.accent =>
        isEnabled ? colors.onAccent : colors.disabledForeground,
      AppButtonVariant.secondary =>
        isEnabled ? colors.textPrimary : colors.disabledForeground,
      AppButtonVariant.text =>
        isEnabled ? colors.primary : colors.disabledForeground,
    };

    final Widget child;
    if (widget.isLoading) {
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
    } else if (widget.icon != null || widget.trailingArrow) {
      child = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (widget.icon != null) ...<Widget>[
            Icon(widget.icon, size: sizes.iconMd),
            SizedBox(width: spacing.sm),
          ],
          Flexible(
            child: Text(
              widget.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (widget.trailingArrow) ...<Widget>[
            SizedBox(width: spacing.sm),
            Icon(Icons.arrow_forward_rounded, size: sizes.iconMd),
          ],
        ],
      );
    } else {
      child = Text(
        widget.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    final height = widget.variant == AppButtonVariant.text
        ? sizes.minTapTarget
        : sizes.primaryButtonHeight;

    final button = switch (widget.variant) {
      AppButtonVariant.primary => FilledButton(
          onPressed: effectiveCallback,
          child: child,
        ),
      AppButtonVariant.accent => FilledButton(
          onPressed: effectiveCallback,
          style: FilledButton.styleFrom(
            elevation: 0,
            backgroundColor: colors.accent,
            foregroundColor: colors.onAccent,
            disabledBackgroundColor: colors.disabledBackground,
            disabledForegroundColor: colors.disabledForeground,
            minimumSize: Size(sizes.minTapTarget, sizes.primaryButtonHeight),
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: spacing.xl,
              vertical: spacing.md,
            ),
            textStyle: textStyles.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: sizes.buttonBorderRadius,
            ),
          ),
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

    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return IgnorePointer(
      ignoring: widget.isLoading,
      child: Listener(
        onPointerDown: isEnabled ? (_) => _setPressed(true) : null,
        onPointerUp: (_) => _setPressed(false),
        onPointerCancel: (_) => _setPressed(false),
        child: AnimatedScale(
          scale: (_pressed && !disableAnimations) ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: widget.isExpanded ? double.infinity : sizes.minTapTarget,
              minHeight: height,
            ),
            child: widget.isExpanded
                ? SizedBox(width: double.infinity, height: height, child: button)
                : SizedBox(height: height, child: button),
          ),
        ),
      ),
    );
  }
}
