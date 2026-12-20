import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/features/settings/domain/config_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

const String _kLowDataModeKey = 'app_low_data_mode';

final lowDataModeProvider = NotifierProvider<LowDataModeNotifier, bool>(
  LowDataModeNotifier.new,
);

class LowDataModeNotifier extends Notifier<bool> {
  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(_kLowDataModeKey) ?? false;
  }

  Future<void> setEnabled(bool value) async {
    state = value;
    await ref.read(sharedPreferencesProvider).setBool(_kLowDataModeKey, value);
  }
}

final packageInfoProvider = FutureProvider<PackageInfo>((ref) {
  return PackageInfo.fromPlatform();
});

final appConfigDocProvider = FutureProvider<AppConfigDoc>((ref) {
  return ref.watch(configRepositoryProvider).getAppConfig();
});

/// Compares semantic version strings like `1.0.0` vs `1.2.0`.
/// Returns negative if [a] < [b], 0 if equal, positive if [a] > [b].
int compareSemver(String a, String b) {
  List<int> parse(String v) {
    final core = v.split('+').first.split('-').first;
    final parts = core.split('.');
    return List<int>.generate(
      3,
      (i) => i < parts.length ? (int.tryParse(parts[i].trim()) ?? 0) : 0,
    );
  }

  final pa = parse(a);
  final pb = parse(b);
  for (var i = 0; i < 3; i++) {
    if (pa[i] != pb[i]) return pa[i].compareTo(pb[i]);
  }
  return 0;
}

/// True when `package_info_plus` version is strictly lower than `config/app.minVersion`.
final forceUpdateRequiredProvider = Provider<bool>((ref) {
  final pkg = ref.watch(packageInfoProvider).value;
  final cfg = ref.watch(appConfigDocProvider).value;
  if (pkg == null || cfg == null) return false;
  return compareSemver(pkg.version, cfg.minVersion) < 0;
});
