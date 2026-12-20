import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:flutter/foundation.dart';

@immutable
class CommissionBreakdown {
  const CommissionBreakdown({
    required this.effectivePlan,
    required this.commissionRate,
    required this.commissionAmount,
  });

  final UserPlan effectivePlan;
  final double commissionRate;
  final int commissionAmount;
}

/// Resolves the unit rate for [rateBasis] using the equipment's rates,
/// matching `bookingCreateOk()` in `firestore.rules`.
int resolveUnitRate({
  required RateBasis rateBasis,
  required int ratePerDay,
  int? ratePerAcre,
  int? ratePerHour,
}) {
  return switch (rateBasis) {
    RateBasis.day => ratePerDay,
    RateBasis.acre => ratePerAcre ?? 0,
    RateBasis.hour => ratePerHour ?? 0,
  };
}

/// Pure pricing formula verified by `bookingCreateOk()` in `firestore.rules`:
/// `totalCost = unitRate * quantity + transportCost + (withOperator ? operatorFeePerDay * days : 0)`.
int computeBookingTotal({
  required RateBasis rateBasis,
  required int ratePerDay,
  int? ratePerAcre,
  int? ratePerHour,
  required num quantity,
  required int days,
  int transportCost = 0,
  bool withOperator = false,
  int operatorFeePerDay = 0,
}) {
  if (quantity <= 0) {
    throw ArgumentError.value(quantity, 'quantity', 'Must be greater than 0');
  }
  if (days < 1 || days > 90) {
    throw ArgumentError.value(days, 'days', 'Must be between 1 and 90');
  }
  if (transportCost < 0 || transportCost > 100000) {
    throw ArgumentError.value(
      transportCost,
      'transportCost',
      'Must be between 0 and 100000',
    );
  }

  final unitRate = resolveUnitRate(
    rateBasis: rateBasis,
    ratePerDay: ratePerDay,
    ratePerAcre: ratePerAcre,
    ratePerHour: ratePerHour,
  );
  final operatorCost = withOperator ? operatorFeePerDay * days : 0;
  final rawTotal = (unitRate * quantity) + transportCost + operatorCost;
  return rawTotal.round();
}

/// Computes the owner's effective plan using the exact expiry check in
/// `firestore.rules`:
/// `(u.plan in ['plus', 'pro'] && u.planExpiry != null && u.planExpiry > request.time) ? u.plan : 'free'`.
UserPlan effectiveOwnerPlan({
  required UserPlan ownerPlan,
  DateTime? ownerPlanExpiry,
  DateTime? now,
}) {
  if (ownerPlan != UserPlan.plus && ownerPlan != UserPlan.pro) {
    return UserPlan.free;
  }
  if (ownerPlanExpiry == null) {
    return UserPlan.free;
  }
  final referenceNow = now ?? DateTime.now();
  return ownerPlanExpiry.isAfter(referenceNow) ? ownerPlan : UserPlan.free;
}

/// Returns the commission rate for an already-resolved effective plan.
double commissionRateForPlan(UserPlan effectivePlan) {
  return switch (effectivePlan) {
    UserPlan.pro => 0.01,
    UserPlan.plus => 0.03,
    UserPlan.free => 0.05,
  };
}

/// Pure commission helper matching `firestore.rules`:
/// - Free: `0.05`
/// - Plus (unexpired): `0.03`
/// - Pro (unexpired): `0.01`
/// `commissionAmount = (totalCost * commissionRate).round()`.
CommissionBreakdown computeCommission({
  required int totalCost,
  required UserPlan ownerPlan,
  DateTime? ownerPlanExpiry,
  DateTime? now,
}) {
  if (totalCost < 0) {
    throw ArgumentError.value(totalCost, 'totalCost', 'Cannot be negative');
  }
  final resolvedPlan = effectiveOwnerPlan(
    ownerPlan: ownerPlan,
    ownerPlanExpiry: ownerPlanExpiry,
    now: now,
  );
  final rate = commissionRateForPlan(resolvedPlan);
  final amount = (totalCost * rate).round();
  return CommissionBreakdown(
    effectivePlan: resolvedPlan,
    commissionRate: rate,
    commissionAmount: amount,
  );
}
