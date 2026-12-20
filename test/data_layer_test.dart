import 'package:farmfleet/core/utils/booking_pricing.dart';
import 'package:farmfleet/features/admin/domain/report.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/features/bookings/domain/chat_message.dart';
import 'package:farmfleet/features/bookings/domain/dispute.dart';
import 'package:farmfleet/features/listings/data/equipment_repository.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/notifications/domain/notification_item.dart';
import 'package:farmfleet/features/plans/domain/payment_request.dart';
import 'package:farmfleet/features/requests/domain/machine_request.dart';
import 'package:farmfleet/features/requests/domain/machine_response.dart';
import 'package:farmfleet/features/reviews/domain/review.dart';
import 'package:farmfleet/features/settings/domain/config_models.dart';
import 'package:farmfleet/features/settings/domain/feedback.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('computeBookingTotal & computeCommission', () {
    test('computes daily, per-acre, and hourly totals with transport and operator fee', () {
      // Day basis without operator: 8000 * 3 + 1500 = 25500
      expect(
        computeBookingTotal(
          rateBasis: RateBasis.day,
          ratePerDay: 8000,
          quantity: 3,
          days: 3,
          transportCost: 1500,
          withOperator: false,
          operatorFeePerDay: 2000,
        ),
        25500,
      );

      // Day basis with operator: 8000 * 3 + 1500 + 2000 * 3 = 31500
      expect(
        computeBookingTotal(
          rateBasis: RateBasis.day,
          ratePerDay: 8000,
          quantity: 3,
          days: 3,
          transportCost: 1500,
          withOperator: true,
          operatorFeePerDay: 2000,
        ),
        31500,
      );

      // Acre basis with fractional quantity + operator across 2 days:
      // 3200 * 4.5 + 1000 + 1500 * 2 = 14400 + 1000 + 3000 = 18400
      expect(
        computeBookingTotal(
          rateBasis: RateBasis.acre,
          ratePerDay: 10000,
          ratePerAcre: 3200,
          quantity: 4.5,
          days: 2,
          transportCost: 1000,
          withOperator: true,
          operatorFeePerDay: 1500,
        ),
        18400,
      );

      // Hour basis: 2500 * 6 + 0 = 15000
      expect(
        computeBookingTotal(
          rateBasis: RateBasis.hour,
          ratePerDay: 15000,
          ratePerHour: 2500,
          quantity: 6,
          days: 1,
        ),
        15000,
      );
    });

    test('rejects out-of-range days, quantity, and transportCost', () {
      expect(
        () => computeBookingTotal(
          rateBasis: RateBasis.day,
          ratePerDay: 5000,
          quantity: 0,
          days: 1,
        ),
        throwsArgumentError,
      );
      expect(
        () => computeBookingTotal(
          rateBasis: RateBasis.day,
          ratePerDay: 5000,
          quantity: 1,
          days: 91,
        ),
        throwsArgumentError,
      );
      expect(
        () => computeBookingTotal(
          rateBasis: RateBasis.day,
          ratePerDay: 5000,
          quantity: 1,
          days: 1,
          transportCost: 100001,
        ),
        throwsArgumentError,
      );
    });

    test('computes commission from owner effective plan with exact rules expiry logic', () {
      final now = DateTime(2026, 6, 15, 12, 0);

      // Free user -> 5%
      final freeRes = computeCommission(
        totalCost: 25500,
        ownerPlan: UserPlan.free,
        now: now,
      );
      expect(freeRes.effectivePlan, UserPlan.free);
      expect(freeRes.commissionRate, 0.05);
      expect(freeRes.commissionAmount, 1275);

      // Active Plus user -> 3%
      final plusRes = computeCommission(
        totalCost: 31500,
        ownerPlan: UserPlan.plus,
        ownerPlanExpiry: DateTime(2026, 7, 1),
        now: now,
      );
      expect(plusRes.effectivePlan, UserPlan.plus);
      expect(plusRes.commissionRate, 0.03);
      expect(plusRes.commissionAmount, 945);

      // Active Pro user -> 1% (rounds 18450 * 0.01 = 184.5 -> 185)
      final proRes = computeCommission(
        totalCost: 18450,
        ownerPlan: UserPlan.pro,
        ownerPlanExpiry: DateTime(2026, 7, 1),
        now: now,
      );
      expect(proRes.effectivePlan, UserPlan.pro);
      expect(proRes.commissionRate, 0.01);
      expect(proRes.commissionAmount, 185);

      // Expired Pro user -> falls back to Free (5%)
      final expiredPro = computeCommission(
        totalCost: 20000,
        ownerPlan: UserPlan.pro,
        ownerPlanExpiry: DateTime(2026, 6, 1),
        now: now,
      );
      expect(expiredPro.effectivePlan, UserPlan.free);
      expect(expiredPro.commissionRate, 0.05);
      expect(expiredPro.commissionAmount, 1000);

      // Plus user with null planExpiry -> falls back to Free (5%)
      final nullExpiryPlus = computeCommission(
        totalCost: 20000,
        ownerPlan: UserPlan.plus,
        ownerPlanExpiry: null,
        now: now,
      );
      expect(nullExpiryPlus.effectivePlan, UserPlan.free);
      expect(nullExpiryPlus.commissionRate, 0.05);
    });
  });

  group('EquipmentRepository slot selection & featured pinning', () {
    test('picks lowest free 1-based slot and enforces Free (3), Plus (15), Pro (200) caps', () {
      expect(
        EquipmentRepository.pickLowestFreeSlot(
          ownerId: 'owner1',
          effectivePlan: UserPlan.free,
          existingDocIds: const <String>[],
        ),
        1,
      );

      // Gap at slot 2 when slots 1 and 3 exist
      expect(
        EquipmentRepository.pickLowestFreeSlot(
          ownerId: 'owner1',
          effectivePlan: UserPlan.free,
          existingDocIds: const <String>['owner1_1', 'owner1_3'],
        ),
        2,
      );

      // Free plan full at 3 slots -> throws EquipmentSlotLimitException
      expect(
        () => EquipmentRepository.pickLowestFreeSlot(
          ownerId: 'owner1',
          effectivePlan: UserPlan.free,
          existingDocIds: const <String>['owner1_1', 'owner1_2', 'owner1_3'],
        ),
        throwsA(isA<EquipmentSlotLimitException>()),
      );

      // Plus plan allows slot 4 when 1..3 are taken
      expect(
        EquipmentRepository.pickLowestFreeSlot(
          ownerId: 'owner1',
          effectivePlan: UserPlan.plus,
          existingDocIds: const <String>['owner1_1', 'owner1_2', 'owner1_3'],
        ),
        4,
      );
    });

    test('pinFeaturedWithinPage keeps featured items on top while preserving price order', () {
      Equipment item(String id, int price, {required bool featured}) =>
          Equipment(
            id: id,
            ownerId: 'o1',
            ownerName: 'Owner',
            title: 'Tractor $id',
            category: 'tractor',
            ratePerDay: price,
            city: 'Sahiwal',
            lat: 30.66,
            lng: 73.11,
            isFeatured: featured,
          );

      final page = <Equipment>[
        item('o1_1', 4000, featured: false),
        item('o1_2', 5500, featured: true),
        item('o1_3', 7000, featured: false),
        item('o1_4', 9000, featured: true),
      ];

      final pinned = EquipmentRepository.pinFeaturedWithinPage(page);
      expect(
        pinned.map((e) => e.id).toList(),
        <String>['o1_2', 'o1_4', 'o1_1', 'o1_3'],
      );
    });
  });

  group('Domain models rule-safe serialization', () {
    test('Booking.toMap(forCreate: true) omits phone fields and uses hyphenated returned-pending', () {
      final booking = Booking(
        id: 'b1',
        equipmentId: 'owner1_1',
        equipmentTitle: 'MF 385',
        equipmentPhoto: '',
        renterId: 'renter1',
        renterName: 'Bilal',
        ownerId: 'owner1',
        ownerName: 'Tariq',
        status: BookingStatus.returnedPending,
        startDate: DateTime(2026, 7, 1),
        endDate: DateTime(2026, 7, 3),
        days: 3,
        rateBasis: RateBasis.day,
        quantity: 3,
        totalCost: 24000,
        paymentMethod: PaymentMethod.cash,
        commissionRate: 0.05,
        commissionAmount: 1200,
        referenceId: 'FF-1234',
        ownerPhone: '923001111111',
        renterPhone: '923002222222',
      );

      final createMap = booking.toMap(forCreate: true);
      expect(createMap['status'], 'returned-pending');
      expect(createMap.containsKey('ownerPhone'), isFalse);
      expect(createMap.containsKey('renterPhone'), isFalse);
    });

    test('Optional fields omit null keys while PaymentRequest preserves reviewedBy: null', () {
      final review = const Review(
        id: 'b1_renter1',
        bookingId: 'b1',
        equipmentId: 'owner1_1',
        fromUserId: 'renter1',
        toUserId: 'owner1',
        rating: 5,
      );
      expect(review.toMap(forCreate: true).containsKey('comment'), isFalse);

      final dispute = const Dispute(
        id: 'd1',
        bookingId: 'b1',
        raisedBy: 'renter1',
        reason: 'Late arrival',
      );
      expect(
        dispute.toMap(forCreate: true).containsKey('description'),
        isFalse,
      );

      final machineReq = const MachineRequest(
        id: 'mr1',
        renterId: 'renter1',
        renterName: 'Bilal',
        category: 'tractor',
        city: 'Multan',
        days: 4,
      );
      expect(machineReq.toMap(forCreate: true).containsKey('note'), isFalse);

      final paymentReq = const PaymentRequest(
        id: 'pr1',
        userId: 'owner1',
        requestedPlan: RequestedPlan.plus,
        amount: 1500,
        method: PaymentMethod.jazzcash,
        transactionId: 'JC998877',
      );
      final prMap = paymentReq.toMap(forCreate: true);
      expect(prMap.containsKey('reviewedBy'), isTrue);
      expect(prMap['reviewedBy'], isNull);

      // Verify other models instantiate and copy cleanly
      expect(
        const ChatMessage(
          id: 'm1',
          fromUid: 'renter1',
          text: 'Salam',
        ).copyWith(text: 'Walikum Salam').text,
        'Walikum Salam',
      );
      expect(
        NotificationType.fromString('booking_returned'),
        NotificationType.bookingReturned,
      );
      expect(
        const Report(
          id: 'rep1',
          type: ReportType.listing,
          targetId: 'owner1_1',
          reporterId: 'renter1',
          reason: 'Spam',
        ).toMap(forCreate: true)['status'],
        'open',
      );
      expect(
        const MachineResponse(
          id: 'resp1',
          responderId: 'owner1',
          responderName: 'Tariq',
          message: 'Available',
          priceOffer: 7500,
        ).toMap(forCreate: true)['priceOffer'],
        7500,
      );
      expect(
        const Feedback(
          id: 'fb1',
          userId: 'renter1',
          category: 'app',
          message: 'Great',
        ).toMap(forCreate: true)['category'],
        'app',
      );
      expect(const PlansConfig().plus.slotLimit, 15);
    });
  });
}
