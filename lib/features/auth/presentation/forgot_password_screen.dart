import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/domain/auth_exception.dart';
import 'package:farmfleet/features/auth/domain/auth_validators.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/auth/presentation/whatsapp_support_launcher.dart';
import 'package:farmfleet/features/auth/presentation/widgets/auth_method_segmented_control.dart';
import 'package:farmfleet/features/auth/presentation/widgets/inline_alert_banner.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({
    this.initialMethod = AuthMethod.phone,
    required this.loginRoute,
    super.key,
  });

  final AuthMethod initialMethod;
  final String loginRoute;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();

  late AuthMethod _selectedMethod = widget.initialMethod;
  bool _isSubmitting = false;
  bool _resetLinkSent = false;
  String? _emailError;
  AuthErrorCode? _submitErrorCode;
  bool _whatsAppLaunchFailed = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _navigateBackToLogin() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(widget.loginRoute);
    }
  }

  Future<void> _sendResetLink() async {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    if (!AuthValidators.isValidEmail(_emailController.text)) {
      setState(() {
        _emailError = l10n.emailError;
        _submitErrorCode = null;
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _emailError = null;
      _submitErrorCode = null;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .sendPasswordReset(email: _emailController.text);
      if (mounted) {
        setState(() {
          _resetLinkSent = true;
        });
      }
    } on AuthFailure catch (e) {
      if (mounted) {
        setState(() {
          _submitErrorCode = e.code;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _submitErrorCode = AuthErrorCode.unknown;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _openWhatsAppSupport() async {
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.forgotPasswordTitle),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.all(spacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const OfflineBanner(),
              SizedBox(height: spacing.md),
              AuthMethodSegmentedControl(
                selected: _selectedMethod,
                enabled: !_isSubmitting,
                onChanged: (method) {
                  setState(() {
                    _selectedMethod = method;
                    _emailError = null;
                    _submitErrorCode = null;
                    _whatsAppLaunchFailed = false;
                  });
                },
              ),
              SizedBox(height: spacing.xl),
              if (_selectedMethod == AuthMethod.email) ...<Widget>[
                if (_resetLinkSent) ...<Widget>[
                  InlineAlertBanner(
                    title: l10n.resetEmailConfirmationTitle,
                    message: l10n.resetEmailConfirmationMessage,
                    tone: InlineAlertTone.success,
                  ),
                  SizedBox(height: spacing.xl),
                  AppButton.primary(
                    label: l10n.backToLoginAction,
                    isExpanded: true,
                    onPressed: _navigateBackToLogin,
                  ),
                ] else ...<Widget>[
                  Text(
                    l10n.forgotPasswordEmailSubtitle,
                    style: textStyles.bodyMedium?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  SizedBox(height: spacing.xl),
                  if (_submitErrorCode != null) ...<Widget>[
                    InlineAlertBanner(
                      message: l10n.authErrorMessage(_submitErrorCode!),
                      tone: InlineAlertTone.error,
                    ),
                    SizedBox(height: spacing.lg),
                  ],
                  AppTextField(
                    label: l10n.emailLabel,
                    controller: _emailController,
                    hintText: l10n.emailHint,
                    errorText: _emailError,
                    prefixIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    textDirection: TextDirection.ltr,
                    enabled: !_isSubmitting,
                    onChanged: (_) {
                      if (_emailError != null || _submitErrorCode != null) {
                        setState(() {
                          _emailError = null;
                          _submitErrorCode = null;
                        });
                      }
                    },
                    onSubmitted: (_) => _sendResetLink(),
                  ),
                  SizedBox(height: spacing.xl),
                  AppButton.primary(
                    label: l10n.sendResetLinkAction,
                    isExpanded: true,
                    isLoading: _isSubmitting,
                    onPressed: _sendResetLink,
                  ),
                ],
              ] else ...<Widget>[
                if (_whatsAppLaunchFailed) ...<Widget>[
                  InlineAlertBanner(
                    message: l10n.whatsappLaunchError,
                    tone: InlineAlertTone.error,
                  ),
                  SizedBox(height: spacing.lg),
                ],
                AppCard(
                  padding: EdgeInsetsDirectional.all(spacing.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.infoContainer,
                          borderRadius: sizes.cardBorderRadius,
                          border: Border.all(
                            color: colors.infoBorder,
                            width: sizes.borderWidth,
                          ),
                        ),
                        child: SizedBox(
                          width: sizes.avatarMd,
                          height: sizes.avatarMd,
                          child: Align(
                            alignment: AlignmentDirectional.center,
                            child: Icon(
                              Icons.support_agent_rounded,
                              size: sizes.iconLg,
                              color: colors.info,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: spacing.lg),
                      Text(
                        l10n.forgotPasswordPhoneTitle,
                        style: textStyles.titleLarge,
                      ),
                      SizedBox(height: spacing.sm),
                      Text(
                        l10n.forgotPasswordPhoneMessage,
                        style: textStyles.bodyMedium?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                      SizedBox(height: spacing.xl),
                      AppButton.primary(
                        label: l10n.contactWhatsAppSupport,
                        icon: Icons.chat_outlined,
                        isExpanded: true,
                        onPressed: _openWhatsAppSupport,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: spacing.lg),
                AppButton.secondary(
                  label: l10n.backToLoginAction,
                  isExpanded: true,
                  onPressed: _navigateBackToLogin,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
