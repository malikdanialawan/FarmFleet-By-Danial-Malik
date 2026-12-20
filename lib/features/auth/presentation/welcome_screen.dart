import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/onboarding_provider.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeWelcome() async {
    await ref.read(onboardingProvider.notifier).markWelcomeCompleted();
  }

  Future<void> _handleNext(int slideCount) async {
    if (_currentIndex < slideCount - 1) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    await _completeWelcome();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    final slides = <({IconData icon, String title, String body})>[
      (
        icon: Icons.agriculture_outlined,
        title: l10n.welcomeSlide1Title,
        body: l10n.welcomeSlide1Body,
      ),
      (
        icon: Icons.verified_user_outlined,
        title: l10n.welcomeSlide2Title,
        body: l10n.welcomeSlide2Body,
      ),
      (
        icon: Icons.handshake_outlined,
        title: l10n.welcomeSlide3Title,
        body: l10n.welcomeSlide3Body,
      ),
    ];

    final isLastSlide = _currentIndex == slides.length - 1;

    Widget buildHighlightedHeadline(String text) {
      final words = text.trim().split(RegExp(r'\s+'));
      if (words.length < 2) {
        return Text(
          text,
          textAlign: TextAlign.center,
          style: textStyles.displayMedium?.copyWith(
            color: colors.heroText,
            fontWeight: FontWeight.w800,
          ),
        );
      }
      final lead = words.sublist(0, words.length - 1).join(' ');
      final accentWord = words.last;
      return Text.rich(
        TextSpan(
          children: <InlineSpan>[
            TextSpan(
              text: '$lead ',
              style: textStyles.displayMedium?.copyWith(
                color: colors.heroText,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextSpan(
              text: accentWord,
              style: textStyles.displayMedium?.copyWith(
                color: colors.accent,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text(
                            l10n.appName,
                            style: textStyles.titleLarge?.copyWith(
                              color: colors.heroText,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          TextButton(
                            onPressed: _completeWelcome,
                            style: TextButton.styleFrom(
                              foregroundColor: colors.accent,
                            ),
                            child: Text(l10n.skipAction),
                          ),
                        ],
                      ),
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: slides.length,
                          onPageChanged: (index) {
                            setState(() {
                              _currentIndex = index;
                            });
                          },
                          itemBuilder: (context, index) {
                            final slide = slides[index];
                            return Align(
                              alignment: AlignmentDirectional.center,
                              child: SingleChildScrollView(
                                child: Padding(
                                  padding: EdgeInsetsDirectional.symmetric(
                                    horizontal: spacing.sm,
                                    vertical: spacing.xl,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      SizedBox(
                                        width: 152,
                                        height: 152,
                                        child: Stack(
                                          alignment:
                                              AlignmentDirectional.center,
                                          children: <Widget>[
                                            DecoratedBox(
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: colors.accent
                                                      .withValues(alpha: 0.35),
                                                  width: 1.5,
                                                ),
                                              ),
                                              child: const SizedBox.expand(),
                                            ),
                                            DecoratedBox(
                                              decoration: BoxDecoration(
                                                color: colors.heroText
                                                    .withValues(alpha: 0.1),
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color: colors.accent,
                                                  width: 2,
                                                ),
                                              ),
                                              child: SizedBox(
                                                width: 112,
                                                height: 112,
                                                child: Align(
                                                  alignment:
                                                      AlignmentDirectional
                                                          .center,
                                                  child: Icon(
                                                    slide.icon,
                                                    size: 54,
                                                    color: colors.accent,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: spacing.xxl),
                                      buildHighlightedHeadline(slide.title),
                                      SizedBox(height: spacing.md),
                                      Text(
                                        slide.body,
                                        textAlign: TextAlign.center,
                                        style: textStyles.bodyLarge?.copyWith(
                                          color: colors.heroTextMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: spacing.lg),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List<Widget>.generate(slides.length, (index) {
                          final isActive = index == _currentIndex;
                          return Padding(
                            padding: EdgeInsetsDirectional.symmetric(
                              horizontal: spacing.xs,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: isActive ? spacing.xl : spacing.sm,
                              height: spacing.sm,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? colors.accent
                                    : colors.heroText.withValues(alpha: 0.3),
                                borderRadius: sizes.pillBorderRadius,
                              ),
                            ),
                          );
                        }),
                      ),
                      SizedBox(height: spacing.xl),
                      AccentButton(
                        label:
                            isLastSlide ? l10n.getStartedAction : l10n.nextAction,
                        trailingArrow: true,
                        onPressed: () => _handleNext(slides.length),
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
