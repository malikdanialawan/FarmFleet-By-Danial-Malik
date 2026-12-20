import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/router/app_mode_provider.dart';
import 'package:farmfleet/core/router/app_router.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/auth/presentation/onboarding_provider.dart';
import 'package:farmfleet/features/listings/data/equipment_repository.dart';
import 'package:farmfleet/features/listings/data/listing_draft_storage.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/listings/presentation/owner_machines_controller.dart';
import 'package:farmfleet/features/settings/domain/config_models.dart';
import 'package:farmfleet/main.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthUser extends Fake implements User {
  _FakeAuthUser(this.uid);

  @override
  final String uid;

  @override
  String? get email => '923001234567@farmfleet.app';
}

void main() {
  group('Lowest-free-slot selection', () {
    test('picks 1 when empty, fills lowest gaps, and ignores other owners', () {
      expect(
        EquipmentRepository.pickLowestFreeSlot(
          ownerId: 'u1',
          effectivePlan: UserPlan.free,
          existingDocIds: const <String>[],
        ),
        1,
      );

      expect(
        EquipmentRepository.pickLowestFreeSlot(
          ownerId: 'u1',
          effectivePlan: UserPlan.free,
          existingDocIds: const <String>['u2_1', 'u1_2', 'u1_3', 'malformed'],
        ),
        1,
      );

      expect(
        EquipmentRepository.pickLowestFreeSlot(
          ownerId: 'u1',
          effectivePlan: UserPlan.plus,
          existingDocIds: const <String>['u1_1', 'u1_2', 'u1_4', 'u1_5'],
        ),
        3,
      );
    });

    test('enforces Free (3), Plus (15), and Pro (200) slot caps', () {
      final freeFull = List<String>.generate(3, (i) => 'u1_${i + 1}');
      expect(
        () => EquipmentRepository.pickLowestFreeSlot(
          ownerId: 'u1',
          effectivePlan: UserPlan.free,
          existingDocIds: freeFull,
        ),
        throwsA(
          isA<EquipmentSlotLimitException>()
              .having((e) => e.plan, 'plan', UserPlan.free)
              .having((e) => e.maxSlots, 'maxSlots', 3),
        ),
      );

      final plusFull = List<String>.generate(15, (i) => 'u1_${i + 1}');
      expect(
        EquipmentRepository.pickLowestFreeSlot(
          ownerId: 'u1',
          effectivePlan: UserPlan.plus,
          existingDocIds: freeFull,
        ),
        4,
      );
      expect(
        () => EquipmentRepository.pickLowestFreeSlot(
          ownerId: 'u1',
          effectivePlan: UserPlan.plus,
          existingDocIds: plusFull,
        ),
        throwsA(
          isA<EquipmentSlotLimitException>()
              .having((e) => e.plan, 'plan', UserPlan.plus)
              .having((e) => e.maxSlots, 'maxSlots', 15),
        ),
      );

      final proFull = List<String>.generate(200, (i) => 'u1_${i + 1}');
      expect(
        EquipmentRepository.pickLowestFreeSlot(
          ownerId: 'u1',
          effectivePlan: UserPlan.pro,
          existingDocIds: plusFull,
        ),
        16,
      );
      expect(
        () => EquipmentRepository.pickLowestFreeSlot(
          ownerId: 'u1',
          effectivePlan: UserPlan.pro,
          existingDocIds: proFull,
        ),
        throwsA(
          isA<EquipmentSlotLimitException>()
              .having((e) => e.plan, 'plan', UserPlan.pro)
              .having((e) => e.maxSlots, 'maxSlots', 200),
        ),
      );
    });
  });

  group('Plan-limit helpers & rule-safe owner update serialization', () {
    test('returns exact slot, photo, and duplication entitlements per plan', () {
      expect(Equipment.slotLimitForPlan(UserPlan.free), 3);
      expect(Equipment.slotLimitForPlan(UserPlan.plus), 15);
      expect(Equipment.slotLimitForPlan(UserPlan.pro), 200);

      expect(Equipment.photoLimitForPlan(UserPlan.free), 3);
      expect(Equipment.photoLimitForPlan(UserPlan.plus), 5);
      expect(Equipment.photoLimitForPlan(UserPlan.pro), 8);

      expect(Equipment.canDuplicateForPlan(UserPlan.free), isFalse);
      expect(Equipment.canDuplicateForPlan(UserPlan.plus), isTrue);
      expect(Equipment.canDuplicateForPlan(UserPlan.pro), isTrue);
    });

    test('effectivePlan falls back to Free on null or past planExpiry', () {
      final now = DateTime(2026, 12, 20);
      const baseUser = AppUser(
        uid: 'u1',
        name: 'Tariq',
        city: 'Sahiwal',
        photoUrl: '',
        plan: UserPlan.plus,
      );

      expect(baseUser.effectivePlan(now: now), UserPlan.free);
      expect(
        baseUser
            .copyWith(planExpiry: DateTime(2026, 12, 19))
            .effectivePlan(now: now),
        UserPlan.free,
      );
      expect(
        baseUser
            .copyWith(planExpiry: DateTime(2027, 1, 15))
            .effectivePlan(now: now),
        UserPlan.plus,
      );
    });

    test('toOwnerUpdateMap excludes all immutable keys and optionally omits unchanged photos', () {
      final eq = Equipment(
        id: 'u1_1',
        ownerId: 'u1',
        ownerName: 'Tariq',
        title: 'MF 385',
        category: 'tractor',
        ratePerDay: 9000,
        city: 'Sahiwal',
        lat: 30.6682,
        lng: 73.1114,
        photos: const <String>[
          'https://res.cloudinary.com/demo/image/upload/1.jpg',
          'https://res.cloudinary.com/demo/image/upload/2.jpg',
          'https://res.cloudinary.com/demo/image/upload/3.jpg',
          'https://res.cloudinary.com/demo/image/upload/4.jpg',
        ],
        approved: true,
        isFeatured: true,
        featuredUntil: DateTime(2027, 1, 1),
        viewCount: 42,
        createdAt: DateTime(2026, 1, 1),
      );

      final mapWithPhotos = eq.toOwnerUpdateMap();
      for (final forbidden in const <String>[
        'ownerId',
        'isFeatured',
        'featuredUntil',
        'approved',
        'viewCount',
        'createdAt',
      ]) {
        expect(
          mapWithPhotos.containsKey(forbidden),
          isFalse,
          reason: 'Must never send $forbidden in owner update',
        );
      }
      expect(mapWithPhotos.containsKey('photos'), isTrue);

      final mapWithoutPhotos = eq.toOwnerUpdateMap(includePhotos: false);
      expect(mapWithoutPhotos.containsKey('photos'), isFalse);
    });
  });

  group('Wizard draft persistence & restore logic', () {
    test('saves, restores uploaded photo URLs & fields, isolates by uid, and clears', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final storage = ListingDraftStorage(prefs);

      expect(storage.load('u1'), isNull);

      // Empty draft should not persist
      await storage.save('u1', const ListingWizardDraft());
      expect(storage.load('u1'), isNull);

      final savedDraft = ListingWizardDraft(
        step: 2,
        category: 'harvester',
        title: 'New Holland Combine',
        description: 'Well maintained wheat harvester',
        ratePerDayText: '35000',
        ratePerAcreText: '4500',
        operatorAvailable: true,
        operatorFeePerDayText: '2000',
        depositAmountText: '10000',
        city: 'Multan',
        lat: 30.1575,
        lng: 71.5249,
        hasCustomGps: true,
        uploadedPhotos: const <String>[
          'https://res.cloudinary.com/r7efz53s/image/upload/v1/farmfleet/equipment/p1.jpg',
          'https://res.cloudinary.com/r7efz53s/image/upload/v1/farmfleet/equipment/p2.jpg',
        ],
        hpText: '130',
        modelYearText: '2023',
        fuel: 'diesel',
        isAvailable: false,
        blockedRanges: <EquipmentDateRange>[
          EquipmentDateRange(
            start: DateTime(2027, 2, 10),
            end: DateTime(2027, 2, 14),
          ),
        ],
      );

      await storage.save('u1', savedDraft);
      expect(storage.load('other_uid'), isNull);

      final restored = storage.load('u1');
      expect(restored, isNotNull);
      expect(restored!.step, 2);
      expect(restored.category, 'harvester');
      expect(restored.title, 'New Holland Combine');
      expect(restored.ratePerDayText, '35000');
      expect(restored.ratePerAcreText, '4500');
      expect(restored.operatorAvailable, isTrue);
      expect(restored.operatorFeePerDayText, '2000');
      expect(restored.city, 'Multan');
      expect(restored.hasCustomGps, isTrue);
      expect(restored.uploadedPhotos, <String>[
        'https://res.cloudinary.com/r7efz53s/image/upload/v1/farmfleet/equipment/p1.jpg',
        'https://res.cloudinary.com/r7efz53s/image/upload/v1/farmfleet/equipment/p2.jpg',
      ]);
      expect(restored.hpText, '130');
      expect(restored.modelYearText, '2023');
      expect(restored.fuel, 'diesel');
      expect(restored.isAvailable, isFalse);
      expect(restored.blockedRanges.length, 1);
      expect(restored.blockedRanges.first.start, DateTime(2027, 2, 10));

      await storage.clear('u1');
      expect(storage.load('u1'), isNull);
    });

    testWidgets(
      'MachineWizardScreen restores half-finished draft from shared_preferences and clears on Discard draft',
      (tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          kOnboardingLanguagePickedKey: true,
          kOnboardingWelcomeCompletedKey: true,
        });
        final prefs = await SharedPreferences.getInstance();
        final storage = ListingDraftStorage(prefs);

        await storage.save(
          'owner-1',
          const ListingWizardDraft(
            step: 0,
            category: 'tractor',
            title: 'Fiat 640 Special',
            description: 'Ready for ploughing',
            ratePerDayText: '7500',
            uploadedPhotos: <String>[
              'https://res.cloudinary.com/r7efz53s/image/upload/v1/farmfleet/equipment/cover.jpg',
            ],
          ),
        );

        final fakeUser = _FakeAuthUser('owner-1');
        const appUser = AppUser(
          uid: 'owner-1',
          name: 'Tariq Mahmood',
          city: 'Sahiwal',
          photoUrl: '',
          accountType: AccountType.owner,
        );

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authStateProvider.overrideWith(
              (ref) => Stream<User?>.value(fakeUser),
            ),
            currentUserDocProvider.overrideWith(
              (ref) => Stream<AppUser?>.value(appUser),
            ),
            categoriesConfigProvider.overrideWith(
              (ref) async => const CategoriesConfig(),
            ),
            connectivityResultsProvider.overrideWith(
              (ref) =>
                  Stream.value(<ConnectivityResult>[ConnectivityResult.wifi]),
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

        // Owner accountType lands in Owner shell automatically.
        expect(find.text('Dashboard'), findsWidgets);
        expect(find.text('My machines'), findsWidgets);

        // Open Add machine wizard directly via router.
        container.read(appRouterProvider).push(AppRoutes.ownerAddMachine);
        await tester.pumpAndSettle();

        // Verifies draft restored banner and restored title/description fields.
        expect(
          find.text('Restored your unfinished machine draft.'),
          findsOneWidget,
        );
        expect(find.text('Fiat 640 Special'), findsOneWidget);
        expect(find.text('Ready for ploughing'), findsOneWidget);
        expect(find.text('Discard draft'), findsOneWidget);

        // Explicit discard clears shared_preferences draft.
        await tester.tap(find.text('Discard draft'));
        await tester.pumpAndSettle();
        expect(find.text('Discard saved draft?'), findsOneWidget);

        await tester.tap(find.text('Discard draft').last);
        await tester.pumpAndSettle();

        expect(storage.load('owner-1'), isNull);
      },
    );

    testWidgets(
      'Any signed-in renter can switch to Owner mode via Profile and preference is saved',
      (tester) async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          kOnboardingLanguagePickedKey: true,
          kOnboardingWelcomeCompletedKey: true,
        });
        final prefs = await SharedPreferences.getInstance();
        final fakeUser = _FakeAuthUser('renter-1');
        const renterUser = AppUser(
          uid: 'renter-1',
          name: 'Bilal Ahmed',
          city: 'Multan',
          photoUrl: '',
          accountType: AccountType.renter,
        );

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authStateProvider.overrideWith(
              (ref) => Stream<User?>.value(fakeUser),
            ),
            currentUserDocProvider.overrideWith(
              (ref) => Stream<AppUser?>.value(renterUser),
            ),
            connectivityResultsProvider.overrideWith(
              (ref) =>
                  Stream.value(<ConnectivityResult>[ConnectivityResult.wifi]),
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

        expect(find.text('Renter home'), findsWidgets);

        // Tap Profile tab in Renter bottom nav
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();

        expect(find.text('Switch to Owner mode'), findsWidgets);
        await tester.tap(find.text('Switch to Owner mode').last);
        await tester.pumpAndSettle();

        // Now inside Owner shell and preference is saved in SharedPreferences
        expect(find.text('My machines'), findsWidgets);
        expect(
          prefs.getString('$kActiveAppModeUserKeyPrefix${renterUser.uid}'),
          'owner',
        );
      },
    );
  });
}
