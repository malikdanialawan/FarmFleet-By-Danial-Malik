import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'First launch opens Language Pick, flips immediately to Urdu RTL, and advances through Welcome to Login',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authStateProvider.overrideWith((ref) => Stream.value(null)),
          connectivityResultsProvider.overrideWith(
            (ref) => Stream.value(<ConnectivityResult>[ConnectivityResult.wifi]),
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
      await tester.pumpAndSettle();

      // Starts on Language Pick (English LTR by default).
      expect(find.text('Choose language'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('اردو'), findsOneWidget);

      // Tapping اردو flips UI immediately to Urdu RTL.
      await tester.tap(find.text('اردو'));
      await tester.pumpAndSettle();

      expect(find.text('زبان منتخب کریں'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.text('زبان منتخب کریں'))),
        TextDirection.rtl,
      );

      // Flip back to English and tap Continue -> Welcome carousel.
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(find.text('Find machines nearby'), findsOneWidget);

      // Advance through all 3 welcome slides to Login screen.
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Rent with trust: ratings and history'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Earn from your idle machines'), findsOneWidget);

      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();

      expect(find.text('Log in'), findsWidgets);
      expect(find.text('Phone'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Forgot password?'), findsOneWidget);
    },
  );
}
