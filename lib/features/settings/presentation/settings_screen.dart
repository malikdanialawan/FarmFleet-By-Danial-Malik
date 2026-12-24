import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/theme/theme_provider.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/auth/presentation/whatsapp_support_launcher.dart';
import 'package:farmfleet/features/settings/presentation/settings_providers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _busy = false;

  Future<void> _updatePref(String key, bool value) async {
    final user = ref.read(currentUserDocProvider).value;
    if (user == null) return;
    final next = Map<String, bool>.from(user.notificationPrefs)..[key] = value;
    try {
      await ref.read(authRepositoryProvider).updateNotificationPrefs(
        uid: user.uid,
        notificationPrefs: next,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).actionFailedError)),
        );
      }
    }
  }

  Future<void> _openSupport() async {
    final ok = await WhatsAppSupportLauncher.launchSupportChat();
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).whatsappLaunchError),
        ),
      );
    }
  }

  Future<void> _logout() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).signOut();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.settingsDeleteAccount),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.deleteAccountWarning),
            SizedBox(height: context.spacing.md),
            AppTextField(
              controller: ctrl,
              label: l10n.deleteAccountTypePrompt,
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              if (ctrl.text.trim() == 'DELETE') {
                Navigator.of(ctx).pop(true);
              }
            },
            child: Text(l10n.deleteAction),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    final repo = ref.read(authRepositoryProvider);
    try {
      await repo.deleteUserFirestoreData(uid);
      try {
        await repo.deleteCurrentAuthUser();
      } on FirebaseAuthException catch (e) {
        if (e.code == 'requires-recent-login' && mounted) {
          final password = await _promptPassword();
          if (password != null && password.isNotEmpty) {
            await repo.reauthenticateWithPassword(password);
            await repo.deleteCurrentAuthUser();
          } else {
            await repo.signOut();
          }
        } else {
          rethrow;
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.actionFailedError)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _promptPassword() async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final pwd = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.reauthTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.reauthSubtitle),
            SizedBox(height: context.spacing.md),
            AppTextField(
              controller: ctrl,
              label: l10n.passwordLabel,
              obscureText: true,
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    ctrl.dispose();
    return pwd;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final lowData = ref.watch(lowDataModeProvider);
    final appUser = ref.watch(currentUserDocProvider).value;
    final prefs = appUser?.notificationPrefs ?? AppUser.defaultNotificationPrefs;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: EdgeInsetsDirectional.all(spacing.lg),
        children: <Widget>[
          PhotoBannerStrip(
            assetPath: 'assets/images/welcome_2.jpg',
            title: l10n.settingsTitle,
          ),
          SizedBox(height: spacing.lg),
          // Account section
          SectionHeader(title: l10n.profileSectionAccount),
          SizedBox(height: spacing.sm),
          _SettingsTile(
            icon: Icons.person_outline_rounded,
            title: l10n.settingsEditProfile,
            onTap: () => context.push('/settings/profile'),
          ),
          SizedBox(height: spacing.lg),

          // Appearance & Language
          SectionHeader(title: l10n.profileSectionPreferences),
          SizedBox(height: spacing.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(l10n.language, style: textStyles.titleSmall),
                SizedBox(height: spacing.sm),
                SegmentedButton<String>(
                  segments: <ButtonSegment<String>>[
                    ButtonSegment<String>(
                      value: 'en',
                      label: Text(l10n.languageCardEnglish),
                    ),
                    ButtonSegment<String>(
                      value: 'ur',
                      label: Text(l10n.languageCardUrdu),
                    ),
                  ],
                  selected: <String>{locale.languageCode},
                  onSelectionChanged: (s) => ref
                      .read(localeProvider.notifier)
                      .setLocale(Locale(s.first)),
                ),
                SizedBox(height: spacing.lg),
                Text(l10n.settingsThemeLabel, style: textStyles.titleSmall),
                SizedBox(height: spacing.sm),
                SegmentedButton<ThemeMode>(
                  segments: <ButtonSegment<ThemeMode>>[
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.system,
                      label: Text(l10n.themeSystem),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.light,
                      label: Text(l10n.themeLight),
                    ),
                    ButtonSegment<ThemeMode>(
                      value: ThemeMode.dark,
                      label: Text(l10n.themeDark),
                    ),
                  ],
                  selected: <ThemeMode>{themeMode},
                  onSelectionChanged: (s) => ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(s.first),
                ),
                SizedBox(height: spacing.md),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.settingsLowDataMode),
                  subtitle: Text(l10n.settingsLowDataSubtitle),
                  value: lowData,
                  onChanged: (v) =>
                      ref.read(lowDataModeProvider.notifier).setEnabled(v),
                ),
              ],
            ),
          ),
          SizedBox(height: spacing.lg),

          // Notification Preferences
          SectionHeader(title: l10n.settingsNotifPrefsTitle),
          SizedBox(height: spacing.sm),
          AppCard(
            child: Column(
              children: <Widget>[
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.notifPrefBooking),
                  value: prefs['booking'] ?? true,
                  onChanged: (v) => _updatePref('booking', v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.notifPrefPayment),
                  value: prefs['payment'] ?? true,
                  onChanged: (v) => _updatePref('payment', v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.notifPrefReview),
                  value: prefs['review'] ?? true,
                  onChanged: (v) => _updatePref('review', v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.notifPrefPlan),
                  value: prefs['plan'] ?? true,
                  onChanged: (v) => _updatePref('plan', v),
                ),
              ],
            ),
          ),
          SizedBox(height: spacing.lg),

          // Support & Info
          SectionHeader(title: l10n.settingsSupportSection),
          SizedBox(height: spacing.sm),
          _SettingsTile(
            icon: Icons.help_outline_rounded,
            title: l10n.helpCenterTitle,
            onTap: () => context.push('/settings/help'),
          ),
          SizedBox(height: spacing.xs),
          _SettingsTile(
            icon: Icons.chat_outlined,
            title: l10n.contactWhatsAppSupport,
            onTap: _openSupport,
          ),
          SizedBox(height: spacing.xs),
          _SettingsTile(
            icon: Icons.feedback_outlined,
            title: l10n.feedbackTitle,
            onTap: () => context.push('/settings/feedback'),
          ),
          SizedBox(height: spacing.xs),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: l10n.privacyPolicyTitle,
            onTap: () => context.push('/settings/privacy'),
          ),
          SizedBox(height: spacing.xs),
          _SettingsTile(
            icon: Icons.description_outlined,
            title: l10n.termsTitle,
            onTap: () => context.push('/settings/terms'),
          ),
          SizedBox(height: spacing.xs),
          _SettingsTile(
            icon: Icons.info_outline_rounded,
            title: l10n.aboutTitle,
            onTap: () => context.push('/settings/about'),
          ),
          SizedBox(height: spacing.xl),

          AppButton.secondary(
            label: l10n.logoutAction,
            icon: Icons.logout_rounded,
            isExpanded: true,
            isLoading: _busy,
            onPressed: _logout,
          ),
          SizedBox(height: spacing.md),
          SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.error,
                side: BorderSide(color: colors.errorBorder),
              ),
              onPressed: _busy ? null : _confirmDeleteAccount,
              icon: const Icon(Icons.delete_forever_outlined),
              label: Text(l10n.settingsDeleteAccount),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    return AppCard(
      onTap: onTap,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: spacing.lg,
        vertical: spacing.md,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: sizes.minTapTarget),
        child: Row(
          children: <Widget>[
            Icon(icon, size: sizes.iconMd, color: colors.primary),
            SizedBox(width: spacing.md),
            Expanded(child: Text(title, style: textStyles.titleMedium)),
            Icon(
              Icons.chevron_right_rounded,
              size: sizes.iconMd,
              color: colors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
