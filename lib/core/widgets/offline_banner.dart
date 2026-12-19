import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final connectivityInstanceProvider = Provider<Connectivity>((ref) {
  return Connectivity();
});

final connectivityResultsProvider =
    StreamProvider<List<ConnectivityResult>>((ref) async* {
  final connectivity = ref.watch(connectivityInstanceProvider);
  final initial = await connectivity.checkConnectivity();
  yield initial;
  yield* connectivity.onConnectivityChanged;
});

final isOfflineProvider = Provider<bool>((ref) {
  final resultsAsync = ref.watch(connectivityResultsProvider);
  return resultsAsync.maybeWhen(
    data: (results) =>
        results.isEmpty || results.every((r) => r == ConnectivityResult.none),
    orElse: () => false,
  );
});

class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({
    this.isOfflineOverride,
    super.key,
  });

  /// Optional override for design-system previews or tests.
  /// When null, visibility is driven live by `connectivity_plus`.
  final bool? isOfflineOverride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isOffline =
        isOfflineOverride ?? ref.watch<bool>(isOfflineProvider);
    if (!isOffline) {
      return const SizedBox.shrink();
    }

    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);

    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.warningContainer,
          borderRadius: sizes.cardBorderRadius,
          border: Border.all(
            color: colors.warningBorder,
            width: sizes.borderWidth,
          ),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: spacing.lg,
            vertical: spacing.md,
          ),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.wifi_off_rounded,
                size: sizes.iconMd,
                color: colors.warning,
              ),
              SizedBox(width: spacing.md),
              Expanded(
                child: Text(
                  l10n.offline,
                  style: textStyles.titleSmall?.copyWith(
                    color: colors.warning,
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
