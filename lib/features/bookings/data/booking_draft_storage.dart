import 'dart:convert';

import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

@immutable
class BookingFormDraft {
  const BookingFormDraft({
    this.startDateMs,
    this.endDateMs,
    this.rateBasis = RateBasis.day,
    this.quantityText = '',
    this.withOperator = false,
    this.transportCostText = '',
    this.advanceAmountText = '',
    this.paymentMethod = PaymentMethod.cash,
    this.pickupNote = '',
  });

  final int? startDateMs;
  final int? endDateMs;
  final RateBasis rateBasis;
  final String quantityText;
  final bool withOperator;
  final String transportCostText;
  final String advanceAmountText;
  final PaymentMethod paymentMethod;
  final String pickupNote;

  DateTime? get startDate => startDateMs != null
      ? DateTime.fromMillisecondsSinceEpoch(startDateMs!)
      : null;

  DateTime? get endDate => endDateMs != null
      ? DateTime.fromMillisecondsSinceEpoch(endDateMs!)
      : null;

  factory BookingFormDraft.fromJson(Map<String, dynamic> map) {
    return BookingFormDraft(
      startDateMs: (map['startDateMs'] as num?)?.toInt(),
      endDateMs: (map['endDateMs'] as num?)?.toInt(),
      rateBasis: RateBasis.fromString(map['rateBasis'] as String?),
      quantityText: map['quantityText'] as String? ?? '',
      withOperator: map['withOperator'] as bool? ?? false,
      transportCostText: map['transportCostText'] as String? ?? '',
      advanceAmountText: map['advanceAmountText'] as String? ?? '',
      paymentMethod: PaymentMethod.fromString(map['paymentMethod'] as String?),
      pickupNote: map['pickupNote'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      if (startDateMs != null) 'startDateMs': startDateMs,
      if (endDateMs != null) 'endDateMs': endDateMs,
      'rateBasis': rateBasis.name,
      'quantityText': quantityText,
      'withOperator': withOperator,
      'transportCostText': transportCostText,
      'advanceAmountText': advanceAmountText,
      'paymentMethod': paymentMethod.name,
      'pickupNote': pickupNote,
    };
  }
}

final bookingDraftStorageProvider = Provider<BookingDraftStorage>((ref) {
  return BookingDraftStorage(ref.watch(sharedPreferencesProvider));
});

class BookingDraftStorage {
  const BookingDraftStorage(this._prefs);

  static const String _prefix = 'farmfleet_booking_draft_';
  final SharedPreferences _prefs;

  BookingFormDraft? load(String equipmentId) {
    final raw = _prefs.getString('$_prefix$equipmentId');
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return BookingFormDraft.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(String equipmentId, BookingFormDraft draft) async {
    await _prefs.setString(
      '$_prefix$equipmentId',
      jsonEncode(draft.toJson()),
    );
  }

  Future<void> clear(String equipmentId) async {
    await _prefs.remove('$_prefix$equipmentId');
  }
}
