import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const String kOnboardingLanguagePickedKey = 'onboarding_language_picked';
const String kOnboardingWelcomeCompletedKey = 'onboarding_welcome_completed';

@immutable
class OnboardingState {
  const OnboardingState({
    required this.hasPickedLanguage,
    required this.hasCompletedWelcome,
  });

  final bool hasPickedLanguage;
  final bool hasCompletedWelcome;

  bool get isFullyOnboarded => hasPickedLanguage && hasCompletedWelcome;

  OnboardingState copyWith({
    bool? hasPickedLanguage,
    bool? hasCompletedWelcome,
  }) {
    return OnboardingState(
      hasPickedLanguage: hasPickedLanguage ?? this.hasPickedLanguage,
      hasCompletedWelcome: hasCompletedWelcome ?? this.hasCompletedWelcome,
    );
  }
}

final onboardingProvider =
    NotifierProvider<OnboardingNotifier, OnboardingState>(
      OnboardingNotifier.new,
    );

class OnboardingNotifier extends Notifier<OnboardingState> {
  @override
  OnboardingState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return OnboardingState(
      hasPickedLanguage: prefs.getBool(kOnboardingLanguagePickedKey) ?? false,
      hasCompletedWelcome:
          prefs.getBool(kOnboardingWelcomeCompletedKey) ?? false,
    );
  }

  Future<void> markLanguagePicked() async {
    state = state.copyWith(hasPickedLanguage: true);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(kOnboardingLanguagePickedKey, true);
  }

  Future<void> markWelcomeCompleted() async {
    state = state.copyWith(
      hasPickedLanguage: true,
      hasCompletedWelcome: true,
    );
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(kOnboardingLanguagePickedKey, true);
    await prefs.setBool(kOnboardingWelcomeCompletedKey, true);
  }
}
