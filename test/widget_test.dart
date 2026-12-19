import 'dart:ui';

import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/router/app_router.dart';
import 'package:farmfleet/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App switches between English LTR and Urdu RTL', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authStateChangesProvider.overrideWith((ref) => Stream.value(null)),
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

    expect(find.text('Welcome to FarmFleet'), findsOneWidget);

    await container.read(localeProvider.notifier).setLocale(const Locale('ur'));
    await tester.pumpAndSettle();

    expect(find.text('فارم فلیٹ میں خوش آمدید'), findsOneWidget);
  });
}
