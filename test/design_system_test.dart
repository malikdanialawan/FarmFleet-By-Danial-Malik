import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/router/app_router.dart';
import 'package:farmfleet/core/theme/theme.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('AppFormatters formats PKR and dates per AGENTS.md Rule 9', () {
    expect(AppFormatters.formatPkr(4500), 'Rs. 4,500');
    expect(AppFormatters.formatPkr(125000), 'Rs. 125,000');
    expect(AppFormatters.formatDate(DateTime(2025, 1, 12)), '12 Jan 2025');
  });

  test('AppTheme enforces minimum 16sp body text and switches font by locale', () {
    final enLight = AppTheme.light(const Locale('en'));
    final urDark = AppTheme.dark(const Locale('ur'));

    expect(enLight.textTheme.bodyLarge!.fontSize, greaterThanOrEqualTo(16));
    expect(enLight.textTheme.bodyMedium!.fontSize, greaterThanOrEqualTo(16));
    expect(enLight.textTheme.bodySmall!.fontSize, greaterThanOrEqualTo(16));
    expect(enLight.textTheme.bodyMedium!.fontFamily, 'Manrope');

    expect(urDark.textTheme.bodyMedium!.fontSize, greaterThanOrEqualTo(16));
    expect(urDark.textTheme.bodyMedium!.fontFamily, 'NotoNastaliqUrdu');
    expect(
      urDark.scaffoldBackgroundColor,
      AppColorTokens.dark.background,
    );
  });

  testWidgets(
    '/dev/components works in English & Urdu across Light & Dark themes',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
          connectivityResultsProvider.overrideWith(
            (ref) => Stream.value(<ConnectivityResult>[ConnectivityResult.none]),
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const FarmFleetApp(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Navigate to hidden /dev/components route
      container.read(appRouterProvider).go(AppRoutes.devComponents);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // 1. English + Light
      expect(find.text('Design System'), findsOneWidget);
      expect(find.text('Rs. 4,500'), findsWidgets);
      expect(find.text('You are offline'), findsWidgets);
      expect(
        Directionality.of(tester.element(find.text('Design System'))),
        TextDirection.ltr,
      );

      // 2. English + Dark
      await container
          .read(themeModeProvider.notifier)
          .setThemeMode(ThemeMode.dark);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        Theme.of(tester.element(find.text('Design System'))).brightness,
        Brightness.dark,
      );

      // 3. Urdu + Dark (RTL)
      await container
          .read(localeProvider.notifier)
          .setLocale(const Locale('ur'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('ڈیزائن سسٹم'), findsOneWidget);
      expect(find.text('آپ آف لائن ہیں'), findsWidgets);
      expect(
        Directionality.of(tester.element(find.text('ڈیزائن سسٹم'))),
        TextDirection.rtl,
      );

      // 4. Urdu + Light (RTL)
      await container
          .read(themeModeProvider.notifier)
          .setThemeMode(ThemeMode.light);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        Theme.of(tester.element(find.text('ڈیزائن سسٹم'))).brightness,
        Brightness.light,
      );
    },
  );
}
