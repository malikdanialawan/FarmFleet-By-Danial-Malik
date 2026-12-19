import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.label,
    this.controller,
    this.hintText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.textDirection,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final String? errorText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final int maxLines;
  final TextDirection? textDirection;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final hasError = errorText != null && errorText!.trim().isNotEmpty;

    OutlineInputBorder buildBorder(Color color, double width) {
      return OutlineInputBorder(
        borderRadius: sizes.cardBorderRadius,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            label,
            style: textStyles.titleSmall?.copyWith(
              color: enabled ? colors.textPrimary : colors.textMuted,
            ),
          ),
        ),
        SizedBox(height: spacing.sm),
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: sizes.primaryButtonHeight),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            inputFormatters: inputFormatters,
            obscureText: obscureText,
            enabled: enabled,
            readOnly: readOnly,
            maxLines: obscureText ? 1 : maxLines,
            textDirection: textDirection,
            style: textStyles.bodyMedium?.copyWith(
              color: enabled ? colors.textPrimary : colors.disabledForeground,
            ),
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            onTap: onTap,
            decoration: InputDecoration(
              hintText: hintText,
              filled: true,
              fillColor: enabled ? colors.surface : colors.disabledBackground,
              prefixIcon: prefixIcon != null
                  ? Icon(
                      prefixIcon,
                      size: sizes.iconMd,
                      color: hasError ? colors.error : colors.textMuted,
                    )
                  : null,
              suffixIcon: suffixIcon,
              enabledBorder: buildBorder(
                hasError ? colors.error : colors.border,
                sizes.borderWidth,
              ),
              focusedBorder: buildBorder(
                hasError ? colors.error : colors.borderFocused,
                sizes.focusedBorderWidth,
              ),
              disabledBorder: buildBorder(
                colors.borderSubtle,
                sizes.borderWidth,
              ),
            ),
          ),
        ),
        if (hasError) ...<Widget>[
          SizedBox(height: spacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Icon(
                Icons.error_outline_rounded,
                size: sizes.iconSm,
                color: colors.error,
              ),
              SizedBox(width: spacing.xs),
              Expanded(
                child: Text(
                  errorText!,
                  style: textStyles.bodySmall?.copyWith(color: colors.error),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
