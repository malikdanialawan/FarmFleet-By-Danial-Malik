import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/router/app_router.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/domain/auth_validators.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/auth/presentation/onboarding_provider.dart';
import 'package:farmfleet/main.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeFirebaseUser extends Fake implements User {
  _FakeFirebaseUser(this.uid);

  @override
  final String uid;

  @override
  String? get email => '923001234567@farmfleet.app';
}

void main() {
  test('supportedCities includes all 18 Pakistani cities with EN, UR, and lat/lng', () {
    const requiredCities = <String>[
      'Lahore',
      'Faisalabad',
      'Multan',
      'Sahiwal',
      'Bahawalpur',
      'Rahim Yar Khan',
      'Sargodha',
      'Okara',
      'Gujranwala',
      'Sialkot',
      'Rawalpindi',
      'Islamabad',
      'Peshawar',
      'Mardan',
      'Hyderabad',
      'Sukkur',
      'Larkana',
      'Quetta',
    ];

    expect(supportedCities.length, requiredCities.length);
    for (final name in requiredCities) {
      final city = findSupportedCity(name);
      expect(city, isNotNull, reason: 'Missing city: $name');
      expect(city!.nameUr.trim(), isNotEmpty);
      expect(city.lat, inInclusiveRange(24.0, 37.0));
      expect(city.lng, inInclusiveRange(60.0, 78.0));
    }
  });

  test('AuthValidators normalises Pakistani mobile numbers and enforces password rules', () {
    expect(
      AuthValidators.normalizePakistaniPhone('03001234567'),
      '923001234567',
    );
    expect(
      AuthValidators.normalizePakistaniPhone('0300 1234567'),
      '923001234567',
    );
    expect(
      AuthValidators.normalizePakistaniPhone('+923001234567'),
      '923001234567',
    );
    expect(
      AuthValidators.normalizePakistaniPhone('923001234567'),
      '923001234567',
    );

    // Invalid phone numbers
    expect(AuthValidators.normalizePakistaniPhone('04212345678'), isNull);
    expect(AuthValidators.normalizePakistaniPhone('0300123456'), isNull);
    expect(AuthValidators.normalizePakistaniPhone('030012345678'), isNull);

    expect(
      AuthValidators.hiddenEmailForNormalizedPhone('923001234567'),
      '923001234567@farmfleet.app',
    );
    expect(AuthValidators.isValidEmail('923001234567@farmfleet.app'), isFalse);
    expect(AuthValidators.isValidEmail('farmer@example.com'), isTrue);

    // Password rule: >= 8 chars, >= 1 letter, >= 1 digit
    expect(AuthValidators.isValidPassword('tractor1'), isTrue);
    expect(AuthValidators.isValidPassword('trac1'), isFalse);
    expect(AuthValidators.isValidPassword('tractorsonly'), isFalse);
    expect(AuthValidators.isValidPassword('12345678'), isFalse);
  });

  test('AppUser never writes email, phone, or protected fields in toMap and computes rating & effectivePlan', () {
    final createMap = AppUser.initialCreateMap(
      uid: 'u1',
      authMethod: AuthMethod.phone,
    );
    expect(createMap.containsKey('phone'), isFalse);
    expect(createMap.containsKey('email'), isFalse);
    expect(createMap.containsKey('lastReviewId'), isFalse);
    expect(createMap.containsKey('lastCountedBooking'), isFalse);
    expect(createMap['role'], 'renter');
    expect(createMap['plan'], 'free');
    expect(createMap['planExpiry'], isNull);
    expect(createMap['isActive'], isTrue);
    expect(createMap['rating'], 0);
    expect(createMap['ratingCount'], 0);
    expect(createMap['ratingSum'], 0);
    expect(createMap['completedRentals'], 0);
    expect(createMap['verified'], isFalse);
    expect(createMap['city'], '');
    expect(
      createMap['notificationPrefs'],
      <String, bool>{
        'booking': true,
        'payment': true,
        'review': true,
        'plan': true,
      },
    );

    final expiredProUser = AppUser(
      uid: 'u1',
      name: 'Tariq',
      email: 'tariq@example.com',
      phone: '923001234567',
      city: 'Sahiwal',
      photoUrl: '',
      plan: UserPlan.pro,
      planExpiry: DateTime(2024, 1, 1),
    );

    final serialized = expiredProUser.toMap();
    expect(serialized.containsKey('phone'), isFalse);
    expect(serialized.containsKey('email'), isFalse);
    expect(serialized.containsKey('role'), isFalse);
    expect(serialized.containsKey('plan'), isFalse);
    expect(serialized.containsKey('planExpiry'), isFalse);
    expect(serialized.containsKey('rating'), isFalse);
    expect(serialized.containsKey('ratingSum'), isFalse);
    expect(serialized.containsKey('createdAt'), isFalse);

    expect(expiredProUser.displayRating, 'New');
    expect(
      expiredProUser.copyWith(ratingSum: 14, ratingCount: 3).displayRating,
      '4.7',
    );

    expect(
      expiredProUser.effectivePlan(now: DateTime(2025, 1, 1)),
      UserPlan.free,
    );
    expect(
      expiredProUser
          .copyWith(clearPlanExpiry: true)
          .effectivePlan(now: DateTime(2025, 1, 1)),
      UserPlan.free,
    );
    expect(
      expiredProUser
          .copyWith(planExpiry: DateTime(2026, 1, 1))
          .effectivePlan(now: DateTime(2025, 1, 1)),
      UserPlan.pro,
    );
  });

  testWidgets(
    'Router redirects incomplete profile, suspended account, admin, and complete renter accurately',
    (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        kOnboardingLanguagePickedKey: true,
        kOnboardingWelcomeCompletedKey: true,
      });
      final prefs = await SharedPreferences.getInstance();
      final fakeAuthUser = _FakeFirebaseUser('uid-123');

      Future<ProviderContainer> pumpWithUser(AppUser user) async {
        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authStateProvider.overrideWith(
              (ref) => Stream<User?>.value(fakeAuthUser),
            ),
            currentUserDocProvider.overrideWith(
              (ref) => Stream<AppUser?>.value(user),
            ),
            connectivityResultsProvider.overrideWith(
              (ref) =>
                  Stream.value(<ConnectivityResult>[ConnectivityResult.wifi]),
            ),
          ],
        );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const FarmFleetApp(),
          ),
        );
        await tester.pumpAndSettle();
        return container;
      }

      // 1. Incomplete profile -> Profile setup
      final c1 = await pumpWithUser(
        const AppUser(
          uid: 'uid-123',
          name: '',
          email: '',
          city: '',
          photoUrl: '',
        ),
      );
      expect(find.text('Complete your profile'), findsOneWidget);
      c1.dispose();

      // 2. Suspended account -> Suspended screen (nothing else reachable)
      final c2 = await pumpWithUser(
        const AppUser(
          uid: 'uid-123',
          name: 'Bilal',
          email: '',
          city: 'Multan',
          photoUrl: '',
          isActive: false,
          suspensionNote: 'Repeated no-shows on confirmed bookings.',
        ),
      );
      expect(find.text('Account suspended'), findsOneWidget);
      expect(
        find.text('Repeated no-shows on confirmed bookings.'),
        findsOneWidget,
      );
      c2.read(appRouterProvider).go(AppRoutes.renterHome);
      await tester.pumpAndSettle();
      expect(find.text('Account suspended'), findsOneWidget);
      c2.dispose();

      // 3. Admin -> Admin home
      final c3 = await pumpWithUser(
        const AppUser(
          uid: 'uid-123',
          name: 'Admin User',
          email: 'admin@example.com',
          city: 'Lahore',
          photoUrl: '',
          role: UserRole.admin,
        ),
      );
      expect(find.text('Admin home'), findsWidgets);
      c3.dispose();

      // 4. Complete renter -> Renter home with Logout button
      final c4 = await pumpWithUser(
        const AppUser(
          uid: 'uid-123',
          name: 'Tariq Mahmood',
          email: '',
          city: 'Sahiwal',
          photoUrl: '',
        ),
      );
      expect(find.text('Renter home'), findsWidgets);
      expect(find.text('Log out'), findsOneWidget);
      c4.dispose();
    },
  );
}
