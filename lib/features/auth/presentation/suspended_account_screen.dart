import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/auth/presentation/whatsapp_support_launcher.dart';
import 'package:farmfleet/features/auth/presentation/widgets/inline_alert_banner.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SuspendedAccountScreen extends ConsumerStatefulWidget {
  const SuspendedAccountScreen({super.key});

  @override
  ConsumerState<SuspendedAccountScreen> createState() =>
      _SuspendedAccountScreenState();
}

class _SuspendedAccountScreenState
    extends ConsumerState<SuspendedAccountScreen> {
  bool _whatsAppLaunchFailed = false;
  bool _isSigningOut = false;

  Future<void> _openWhatsApp() async {
    setState(() {
      _whatsAppLaunchFailed = false;
    });
    final ok = await WhatsAppSupportLauncher.launchSupportChat();
    if (!ok && mounted) {
      setState(() {
        _whatsAppLaunchFailed = true;
      });
    }
  }

  Future<void> _signOut() async {
    setState(() {
      _isSigningOut = true;
    });
    try {
      await ref.read(authRepositoryProvider).signOut();
    } finally {
      if (mounted) {
        setState(() {
          _isSigningOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    final appUser = ref.watch(currentUserDocProvider).value;
    final note = appUser?.suspensionNote?.trim();
    final effectiveReason = (note != null && note.isNotEmpty)
        ? note
        : l10n.suspendedDefaultReason;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsetsDirectional.all(spacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const OfflineBanner(),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.center,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Align(
                            alignment: AlignmentDirectional.center,
                            child: DecoratedBox(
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
                                    Icons.block_rounded,
                                    size: sizes.iconXl,
                                    color: colors.error,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: spacing.xl),
                          Text(
                            l10n.suspendedTitle,
                            textAlign: TextAlign.center,
                            style: textStyles.headlineMedium,
                          ),
                          SizedBox(height: spacing.sm),
                          Text(
                            l10n.suspendedSubtitle,
                            textAlign: TextAlign.center,
                            style: textStyles.bodyMedium?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                          SizedBox(height: spacing.xl),
                          AppCard(
                            backgroundColor: colors.warningContainer,
                            borderColor: colors.warningBorder,
                            padding: EdgeInsetsDirectional.all(spacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  l10n.suspendedReasonLabel,
                                  style: textStyles.titleSmall?.copyWith(
                                    color: colors.warning,
                                  ),
                                ),
                                SizedBox(height: spacing.xs),
                                Text(
                                  effectiveReason,
                                  style: textStyles.bodyMedium?.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_whatsAppLaunchFailed) ...<Widget>[
                            SizedBox(height: spacing.lg),
                            InlineAlertBanner(
                              message: l10n.whatsappLaunchError,
                              tone: InlineAlertTone.error,
                            ),
                          ],
                          SizedBox(height: spacing.xxl),
                          AppButton.primary(
                            label: l10n.contactWhatsAppSupport,
                            icon: Icons.chat_outlined,
                            isExpanded: true,
                            onPressed: _isSigningOut ? null : _openWhatsApp,
                          ),
                          SizedBox(height: spacing.md),
                          AppButton.secondary(
                            label: l10n.logoutAction,
                            icon: Icons.logout_rounded,
                            isExpanded: true,
                            isLoading: _isSigningOut,
                            onPressed: _signOut,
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
      ),
    );
  }
}
