import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/onboarding_provider.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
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

    return Scaffold(
      body: SafeArea(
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
                    style: textStyles.titleMedium?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                  AppButton.text(
                    label: l10n.skipAction,
                    onPressed: _completeWelcome,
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
                              AppCard(
                                backgroundColor: colors.primaryContainer,
                                borderColor: colors.border,
                                padding: EdgeInsetsDirectional.all(spacing.xxl),
                                child: Icon(
                                  slide.icon,
                                  size: sizes.avatarLg,
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                              SizedBox(height: spacing.xxl),
                              Text(
                                slide.title,
                                textAlign: TextAlign.center,
                                style: textStyles.headlineMedium,
                              ),
                              SizedBox(height: spacing.md),
                              Text(
                                slide.body,
                                textAlign: TextAlign.center,
                                style: textStyles.bodyLarge?.copyWith(
                                  color: colors.textMuted,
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
                        color: isActive ? colors.primary : colors.border,
                        borderRadius: sizes.pillBorderRadius,
                      ),
                    ),
                  );
                }),
              ),
              SizedBox(height: spacing.xl),
              AppButton.primary(
                label: isLastSlide ? l10n.getStartedAction : l10n.nextAction,
                isExpanded: true,
                onPressed: () => _handleNext(slides.length),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
