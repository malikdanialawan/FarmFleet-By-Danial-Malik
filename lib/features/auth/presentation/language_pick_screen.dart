import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/theme/theme.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/onboarding_provider.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LanguagePickScreen extends ConsumerWidget {
  const LanguagePickScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final currentLocale = ref.watch(localeProvider);

    Widget buildLanguageCard({
      required Locale locale,
      required String title,
      required String subtitle,
      required String fontFamily,
    }) {
      final isSelected = currentLocale.languageCode == locale.languageCode;
      return Semantics(
        button: true,
        selected: isSelected,
        child: AppCard(
          backgroundColor: isSelected
              ? colors.primaryContainer
              : colors.surface,
          borderColor: isSelected ? colors.primary : colors.border,
          padding: EdgeInsetsDirectional.all(spacing.xl),
          onTap: () {
            ref.read(localeProvider.notifier).setLocale(locale);
          },
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      title,
                      style: textStyles.headlineMedium?.copyWith(
                        fontFamily: fontFamily,
                        color: isSelected
                            ? colors.onPrimaryContainer
                            : colors.textPrimary,
                      ),
                    ),
                    SizedBox(height: spacing.xs),
                    Text(
                      subtitle,
                      style: textStyles.bodyMedium?.copyWith(
                        fontFamily: fontFamily,
                        color: isSelected
                            ? colors.onPrimaryContainer
                            : colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: spacing.lg),
              Icon(
                isSelected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: sizes.iconLg,
                color: isSelected ? colors.primary : colors.textMuted,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsetsDirectional.all(spacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const OfflineBanner(),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      SizedBox(height: spacing.xl),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: sizes.cardBorderRadius,
                            border: Border.all(
                              color: colors.border,
                              width: sizes.borderWidth,
                            ),
                          ),
                          child: SizedBox(
                            width: sizes.avatarMd,
                            height: sizes.avatarMd,
                            child: Align(
                              alignment: AlignmentDirectional.center,
                              child: Icon(
                                Icons.translate_rounded,
                                size: sizes.iconLg,
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: spacing.xl),
                      Text(
                        l10n.languagePickTitle,
                        style: textStyles.headlineLarge,
                      ),
                      SizedBox(height: spacing.sm),
                      Text(
                        l10n.languagePickSubtitle,
                        style: textStyles.bodyMedium?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                      SizedBox(height: spacing.xxl),
                      buildLanguageCard(
                        locale: const Locale('en'),
                        title: l10n.languageCardEnglish,
                        subtitle: l10n.languageCardEnglishSubtitle,
                        fontFamily: AppTypography.latinFontFamily,
                      ),
                      SizedBox(height: spacing.lg),
                      buildLanguageCard(
                        locale: const Locale('ur'),
                        title: l10n.languageCardUrdu,
                        subtitle: l10n.languageCardUrduSubtitle,
                        fontFamily: AppTypography.urduFontFamily,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: spacing.lg),
              AppButton.primary(
                label: l10n.continueAction,
                isExpanded: true,
                onPressed: () {
                  ref.read(onboardingProvider.notifier).markLanguagePicked();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
