import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/domain/auth_exception.dart';
import 'package:farmfleet/features/auth/domain/auth_validators.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/auth/presentation/widgets/auth_method_segmented_control.dart';
import 'package:farmfleet/features/auth/presentation/widgets/inline_alert_banner.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({
    required this.forgotPasswordRoute,
    super.key,
  });

  final String forgotPasswordRoute;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  AuthMethod _authMethod = AuthMethod.phone;
  bool _isAdminMode = false;
  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;

  String? _identifierError;
  String? _passwordError;
  String? _confirmPasswordError;
  AuthErrorCode? _submitErrorCode;

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _clearValidationErrors() {
    setState(() {
      _identifierError = null;
      _passwordError = null;
      _confirmPasswordError = null;
      _submitErrorCode = null;
    });
  }

  void _switchAuthMethod(AuthMethod method) {
    if (!_isAdminMode && _authMethod == method) return;
    setState(() {
      _isAdminMode = false;
      _authMethod = method;
      _identifierError = null;
      _submitErrorCode = null;
    });
  }

  void _selectAdminMode() {
    if (_isAdminMode) return;
    setState(() {
      _isAdminMode = true;
      _isRegisterMode = false;
      _authMethod = AuthMethod.email;
      _emailController.text = 'admin@farmfleet.app';
      _emailController.selection = TextSelection.collapsed(
        offset: _emailController.text.length,
      );
      _identifierError = null;
      _passwordError = null;
      _confirmPasswordError = null;
      _submitErrorCode = null;
    });
  }

  void _toggleRegisterMode() {
    setState(() {
      _isAdminMode = false;
      _isRegisterMode = !_isRegisterMode;
      _identifierError = null;
      _passwordError = null;
      _confirmPasswordError = null;
      _submitErrorCode = null;
    });
  }

  bool _validateInputs(AppLocalizations l10n) {
    String? idErr;
    String? passErr;
    String? confirmErr;

    if (!_isAdminMode && _authMethod == AuthMethod.phone) {
      if (!AuthValidators.isValidPakistaniPhone(_phoneController.text)) {
        idErr = l10n.phoneError;
      }
    } else {
      if (!AuthValidators.isValidEmail(_emailController.text)) {
        idErr = l10n.emailError;
      }
    }

    final password = _passwordController.text;
    if (_isRegisterMode) {
      if (!AuthValidators.isValidPassword(password)) {
        passErr = l10n.passwordRuleError;
      }
      if (_confirmPasswordController.text != password) {
        confirmErr = l10n.confirmPasswordMismatchError;
      }
    } else {
      if (password.isEmpty) {
        passErr = l10n.passwordRequiredError;
      }
    }

    setState(() {
      _identifierError = idErr;
      _passwordError = passErr;
      _confirmPasswordError = confirmErr;
      _submitErrorCode = null;
    });

    return idErr == null && passErr == null && confirmErr == null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    if (!_validateInputs(l10n)) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _submitErrorCode = null;
    });

    final repo = ref.read(authRepositoryProvider);
    final password = _passwordController.text;

    try {
      if (_isAdminMode) {
        ref.read(adminLoginInProgressProvider.notifier).setInProgress(true);
        await repo.loginAsAdmin(
          email: _emailController.text,
          password: password,
        );
        if (mounted) {
          ref.read(adminLoginInProgressProvider.notifier).setInProgress(false);
          context.go('/admin');
        }
      } else if (_isRegisterMode) {
        if (_authMethod == AuthMethod.phone) {
          await repo.registerWithPhone(
            phone: _phoneController.text,
            password: password,
          );
        } else {
          await repo.registerWithEmail(
            email: _emailController.text,
            password: password,
          );
        }
      } else {
        if (_authMethod == AuthMethod.phone) {
          await repo.loginWithPhone(
            phone: _phoneController.text,
            password: password,
          );
        } else {
          await repo.loginWithEmail(
            email: _emailController.text,
            password: password,
          );
        }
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
      ref.read(adminLoginInProgressProvider.notifier).setInProgress(false);
      if (mounted) {
        setState(() {
          _isSubmitting = false;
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

    Widget buildVisibilityToggle({
      required bool obscured,
      required VoidCallback onPressed,
    }) {
      return IconButton(
        constraints: BoxConstraints(
          minWidth: sizes.minTapTarget,
          minHeight: sizes.minTapTarget,
        ),
        tooltip: obscured
            ? l10n.showPasswordSemantic
            : l10n.hidePasswordSemantic,
        icon: Icon(
          obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          size: sizes.iconMd,
          color: colors.textMuted,
        ),
        onPressed: _isSubmitting ? null : onPressed,
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            HeroHeader(
              title: _isAdminMode
                  ? l10n.authTabAdmin
                  : (_isRegisterMode ? l10n.createAccountTitle : l10n.login),
              subtitle: _isAdminMode
                  ? l10n.adminLoginSubtitle
                  : (_isRegisterMode
                        ? l10n.registerSubtitle
                        : l10n.loginSubtitle),
              bottomPadding: spacing.xxl + spacing.xl,
              trailing: FarmFleetWordmark(
                fontSize: 18,
                color: colors.heroText,
                curveColor: colors.accent,
              ),
              leading: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.accent,
                  borderRadius: BorderRadius.circular(sizes.buttonRadius),
                ),
                child: SizedBox(
                  width: sizes.avatarMd,
                  height: sizes.avatarMd,
                  child: Align(
                    alignment: AlignmentDirectional.center,
                    child: Icon(
                      Icons.agriculture_rounded,
                      size: sizes.iconLg,
                      color: colors.onAccent,
                    ),
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -32),
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: spacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const OfflineBanner(),
                    AppCard(
                      padding: EdgeInsetsDirectional.all(spacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          AuthMethodSegmentedControl(
                            selected: _authMethod,
                            enabled: !_isSubmitting,
                            showAdminTab: !_isRegisterMode,
                            isAdminSelected: _isAdminMode,
                            onChanged: _switchAuthMethod,
                            onAdminSelected: _selectAdminMode,
                          ),
                          SizedBox(height: spacing.xl),
                          if (_submitErrorCode != null) ...<Widget>[
                            InlineAlertBanner(
                              message: l10n.authErrorMessage(_submitErrorCode!),
                              tone: InlineAlertTone.error,
                            ),
                            SizedBox(height: spacing.lg),
                          ],
                          if (!_isAdminMode && _authMethod == AuthMethod.phone)
                            AppTextField(
                              label: l10n.phoneLabel,
                              controller: _phoneController,
                              hintText: l10n.phoneHint,
                              errorText: _identifierError,
                              prefixIcon: Icons.phone_outlined,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              textDirection: TextDirection.ltr,
                              enabled: !_isSubmitting,
                              onChanged: (_) {
                                if (_identifierError != null ||
                                    _submitErrorCode != null) {
                                  _clearValidationErrors();
                                }
                              },
                            )
                          else
                            AppTextField(
                              label: l10n.emailLabel,
                              controller: _emailController,
                              hintText: _isAdminMode
                                  ? 'admin@farmfleet.app'
                                  : l10n.emailHint,
                              errorText: _identifierError,
                              prefixIcon: Icons.mail_outline_rounded,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              textDirection: TextDirection.ltr,
                              enabled: !_isSubmitting,
                              onChanged: (_) {
                                if (_identifierError != null ||
                                    _submitErrorCode != null) {
                                  _clearValidationErrors();
                                }
                              },
                            ),
                          SizedBox(height: spacing.lg),
                          AppTextField(
                            label: l10n.passwordLabel,
                            controller: _passwordController,
                            hintText: l10n.passwordHint,
                            errorText: _passwordError,
                            prefixIcon: Icons.lock_outline_rounded,
                            obscureText: _obscurePassword,
                            textDirection: TextDirection.ltr,
                            textInputAction: _isRegisterMode
                                ? TextInputAction.next
                                : TextInputAction.done,
                            enabled: !_isSubmitting,
                            suffixIcon: buildVisibilityToggle(
                              obscured: _obscurePassword,
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                            onChanged: (_) {
                              if (_passwordError != null ||
                                  _submitErrorCode != null) {
                                _clearValidationErrors();
                              }
                            },
                            onSubmitted:
                                _isRegisterMode ? null : (_) => _submit(),
                          ),
                          if (_isRegisterMode &&
                              _passwordError == null) ...<Widget>[
                            SizedBox(height: spacing.xs),
                            Text(
                              l10n.passwordRuleHelper,
                              style: textStyles.bodySmall?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          ],
                          if (_isRegisterMode) ...<Widget>[
                            SizedBox(height: spacing.lg),
                            AppTextField(
                              label: l10n.confirmPasswordLabel,
                              controller: _confirmPasswordController,
                              hintText: l10n.confirmPasswordHint,
                              errorText: _confirmPasswordError,
                              prefixIcon: Icons.lock_outline_rounded,
                              obscureText: _obscureConfirmPassword,
                              textDirection: TextDirection.ltr,
                              textInputAction: TextInputAction.done,
                              enabled: !_isSubmitting,
                              suffixIcon: buildVisibilityToggle(
                                obscured: _obscureConfirmPassword,
                                onPressed: () {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
                              ),
                              onChanged: (_) {
                                if (_confirmPasswordError != null ||
                                    _submitErrorCode != null) {
                                  _clearValidationErrors();
                                }
                              },
                              onSubmitted: (_) => _submit(),
                            ),
                          ],
                          if (!_isRegisterMode && !_isAdminMode) ...<Widget>[
                            SizedBox(height: spacing.sm),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: AppButton.text(
                                label: l10n.forgotPasswordLink,
                                onPressed: _isSubmitting
                                    ? null
                                    : () {
                                        context.push(
                                          '${widget.forgotPasswordRoute}?method=${_authMethod.name}',
                                        );
                                      },
                              ),
                            ),
                          ],
                          SizedBox(height: spacing.xl),
                          AccentButton(
                            label: _isAdminMode
                                ? l10n.authTabAdmin
                                : (_isRegisterMode
                                      ? l10n.createAccountTitle
                                      : l10n.login),
                            isLoading: _isSubmitting,
                            trailingArrow: true,
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                    if (!_isAdminMode) ...<Widget>[
                      SizedBox(height: spacing.lg),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: spacing.xs,
                        children: <Widget>[
                          Text(
                            _isRegisterMode
                                ? l10n.haveAccountPrompt
                                : l10n.noAccountPrompt,
                            style: textStyles.bodyMedium?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                          AppButton.text(
                            label: _isRegisterMode ? l10n.login : l10n.register,
                            onPressed:
                                _isSubmitting ? null : _toggleRegisterMode,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
