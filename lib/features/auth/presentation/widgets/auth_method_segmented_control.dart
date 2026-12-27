import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class AuthMethodSegmentedControl extends StatelessWidget {
  const AuthMethodSegmentedControl({
    required this.selected,
    required this.onChanged,
    this.enabled = true,
    this.showAdminTab = false,
    this.isAdminSelected = false,
    this.onAdminSelected,
    super.key,
  });

  final AuthMethod selected;
  final ValueChanged<AuthMethod> onChanged;
  final bool enabled;
  final bool showAdminTab;
  final bool isAdminSelected;
  final VoidCallback? onAdminSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final l10n = AppLocalizations.of(context);

    final innerRadius = BorderRadius.circular(sizes.radius - spacing.xs);

    Widget buildSegment({
      required bool isSelected,
      required VoidCallback onTap,
      required String label,
      required IconData icon,
    }) {
      final bg = isSelected ? colors.primary : colors.transparent;
      final fg = isSelected
          ? (enabled ? colors.onPrimary : colors.disabledForeground)
          : (enabled ? colors.textMuted : colors.disabledForeground);

      return Expanded(
        child: Semantics(
          button: true,
          selected: isSelected,
          enabled: enabled,
          child: Material(
            color: bg,
            borderRadius: innerRadius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: enabled && !isSelected ? onTap : null,
              borderRadius: innerRadius,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: sizes.minTapTarget),
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: spacing.sm,
                    vertical: spacing.sm,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(icon, size: sizes.iconMd, color: fg),
                      SizedBox(width: spacing.xs),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textStyles.titleSmall?.copyWith(
                            color: fg,
                          ),
                        ),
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

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: sizes.cardBorderRadius,
        border: Border.all(
          color: colors.border,
          width: sizes.borderWidth,
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.all(spacing.xs),
        child: Row(
          children: <Widget>[
            buildSegment(
              isSelected: !isAdminSelected && selected == AuthMethod.phone,
              onTap: () => onChanged(AuthMethod.phone),
              label: l10n.authTabPhone,
              icon: Icons.phone_outlined,
            ),
            SizedBox(width: spacing.xs),
            buildSegment(
              isSelected: !isAdminSelected && selected == AuthMethod.email,
              onTap: () => onChanged(AuthMethod.email),
              label: l10n.authTabEmail,
              icon: Icons.mail_outline_rounded,
            ),
            if (showAdminTab && onAdminSelected != null) ...<Widget>[
              SizedBox(width: spacing.xs),
              buildSegment(
                isSelected: isAdminSelected,
                onTap: onAdminSelected!,
                label: l10n.authTabAdmin,
                icon: Icons.admin_panel_settings_outlined,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
