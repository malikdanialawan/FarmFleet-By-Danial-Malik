import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/theme/theme.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/onboarding_provider.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
        child: AccentEdge(
          tone: isSelected ? AccentEdgeTone.featured : AccentEdgeTone.neutral,
          backgroundColor: isSelected
              ? colors.surface
              : colors.heroText.withValues(alpha: 0.1),
          borderColor: isSelected
              ? colors.accent
              : colors.heroText.withValues(alpha: 0.22),
          padding: EdgeInsetsDirectional.all(spacing.lg),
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
                            ? colors.textPrimary
                            : colors.heroText,
                      ),
                    ),
                    SizedBox(height: spacing.xs),
                    Text(
                      subtitle,
                      style: textStyles.bodyMedium?.copyWith(
                        fontFamily: fontFamily,
                        color: isSelected
                            ? colors.textMuted
                            : colors.heroTextMuted,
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
                color: isSelected ? colors.accent : colors.heroTextMuted,
              ),
            ],
          ),
        ),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: colors.heroGradientStart,
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: <Color>[
                colors.heroGradientStart,
                colors.heroGradientEnd,
              ],
            ),
          ),
          child: Stack(
            children: <Widget>[
              const Positioned.fill(
                child: FurrowPattern(
                  tone: FurrowTone.ochre,
                  lineCount: 7,
                  opacity: 0.12,
                ),
              ),
              SafeArea(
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
                              EntranceMotion(
                                index: 0,
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: colors.accent.withValues(
                                        alpha: 0.18,
                                      ),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: colors.accent,
                                        width: sizes.borderWidth,
                                      ),
                                    ),
                                    child: SizedBox(
                                      width: sizes.avatarLg,
                                      height: sizes.avatarLg,
                                      child: Align(
                                        alignment: AlignmentDirectional.center,
                                        child: Icon(
                                          Icons.translate_rounded,
                                          size: sizes.iconXl,
                                          color: colors.accent,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: spacing.xl),
                              EntranceMotion(
                                index: 1,
                                child: Text(
                                  l10n.languagePickTitle,
                                  style: textStyles.displayMedium?.copyWith(
                                    color: colors.heroText,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              SizedBox(height: spacing.sm),
                              EntranceMotion(
                                index: 2,
                                child: Text(
                                  l10n.languagePickSubtitle,
                                  style: textStyles.bodyMedium?.copyWith(
                                    color: colors.heroTextMuted,
                                  ),
                                ),
                              ),
                              SizedBox(height: spacing.xxl),
                              EntranceMotion(
                                index: 3,
                                child: buildLanguageCard(
                                  locale: const Locale('en'),
                                  title: l10n.languageCardEnglish,
                                  subtitle: l10n.languageCardEnglishSubtitle,
                                  fontFamily: AppTypography.latinFontFamily,
                                ),
                              ),
                              SizedBox(height: spacing.lg),
                              EntranceMotion(
                                index: 4,
                                child: buildLanguageCard(
                                  locale: const Locale('ur'),
                                  title: l10n.languageCardUrdu,
                                  subtitle: l10n.languageCardUrduSubtitle,
                                  fontFamily: AppTypography.urduFontFamily,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: spacing.lg),
                      AccentButton(
                        label: l10n.continueAction,
                        trailingArrow: true,
                        onPressed: () {
                          ref
                              .read(onboardingProvider.notifier)
                              .markLanguagePicked();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
