import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ActiveAppMode {
  renter,
  owner;

  static ActiveAppMode? tryParse(String? raw) {
    return switch (raw) {
      'owner' => ActiveAppMode.owner,
      'renter' => ActiveAppMode.renter,
      _ => null,
    };
  }
}

const String kActiveAppModeKey = 'farmfleet_active_app_mode';
const String kActiveAppModeUserKeyPrefix = 'farmfleet_active_app_mode_';

final appModeProvider = NotifierProvider<AppModeNotifier, ActiveAppMode>(
  AppModeNotifier.new,
);

class AppModeNotifier extends Notifier<ActiveAppMode> {
  @override
  ActiveAppMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final appUser = ref.watch(currentUserDocProvider).value;

    if (appUser != null && appUser.uid.isNotEmpty) {
      final userSaved = ActiveAppMode.tryParse(
        prefs.getString('$kActiveAppModeUserKeyPrefix${appUser.uid}'),
      );
      if (userSaved != null) {
        return userSaved;
      }
    }

    final globalSaved = ActiveAppMode.tryParse(
      prefs.getString(kActiveAppModeKey),
    );
    if (globalSaved != null) {
      return globalSaved;
    }

    if (appUser != null &&
        (appUser.accountType == AccountType.owner ||
            appUser.accountType == AccountType.both)) {
      return ActiveAppMode.owner;
    }

    return ActiveAppMode.renter;
  }

  Future<void> setMode(ActiveAppMode mode) async {
    state = mode;
    final prefs = ref.read(sharedPreferencesProvider);
    final uid =
        ref.read(authStateProvider).value?.uid ??
        ref.read(currentUserDocProvider).value?.uid;
    await prefs.setString(kActiveAppModeKey, mode.name);
    if (uid != null && uid.isNotEmpty) {
      await prefs.setString('$kActiveAppModeUserKeyPrefix$uid', mode.name);
    }
  }
}
