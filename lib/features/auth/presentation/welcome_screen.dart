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

    final slides = <({String assetPath, String title, String body})>[
      (
        assetPath: 'assets/images/welcome_1.jpg',
        title: l10n.welcomeSlide1Title,
        body: l10n.welcomeSlide1Body,
      ),
      (
        assetPath: 'assets/images/welcome_2.jpg',
        title: l10n.welcomeSlide2Title,
        body: l10n.welcomeSlide2Body,
      ),
      (
        assetPath: 'assets/images/welcome_3.jpg',
        title: l10n.welcomeSlide3Title,
        body: l10n.welcomeSlide3Body,
      ),
    ];

    final isLastSlide = _currentIndex == slides.length - 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: colors.heroGradientStart,
        body: Stack(
          children: <Widget>[
            PageView.builder(
              controller: _pageController,
              itemCount: slides.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final slide = slides[index];
                return Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    AssetPhoto(
                      assetPath: slide.assetPath,
                      cacheWidth: 1080,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.topCenter,
                          end: AlignmentDirectional.bottomCenter,
                          stops: const <double>[0.0, 0.52, 1.0],
                          colors: <Color>[
                            colors.brandGreen.withValues(alpha: 0.48),
                            colors.brandGreen.withValues(alpha: 0.68),
                            colors.heroGradientEnd.withValues(alpha: 0.94),
                          ],
                        ),
                      ),
                    ),
                    SafeArea(
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          spacing.xl,
                          spacing.xxl + spacing.xl,
                          spacing.xl,
                          148,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            HighlightedHeadline(
                              text: slide.title,
                              textAlign: TextAlign.start,
                              style: textStyles.displayMedium?.copyWith(
                                fontSize: 40,
                                fontWeight: FontWeight.w800,
                                color: colors.heroText,
                              ),
                            ),
                            SizedBox(height: spacing.md),
                            Text(
                              slide.body,
                              textAlign: TextAlign.start,
                              style: textStyles.bodyMedium?.copyWith(
                                color: colors.heroTextMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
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
                    const Spacer(),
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
                                  : colors.heroText.withValues(alpha: 0.35),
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
    );
  }
}
