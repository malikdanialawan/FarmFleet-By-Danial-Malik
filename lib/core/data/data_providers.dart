import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/features/admin/data/report_repository.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/bookings/data/booking_repository.dart';
import 'package:farmfleet/features/bookings/data/chat_repository.dart';
import 'package:farmfleet/features/bookings/data/dispute_repository.dart';
import 'package:farmfleet/features/listings/data/equipment_repository.dart';
import 'package:farmfleet/features/listings/data/listing_draft_storage.dart';
import 'package:farmfleet/features/notifications/data/notification_repository.dart';
import 'package:farmfleet/features/plans/data/plan_request_repository.dart';
import 'package:farmfleet/features/requests/data/machine_request_repository.dart';
import 'package:farmfleet/features/reviews/data/review_repository.dart';
import 'package:farmfleet/features/settings/data/config_repository.dart';
import 'package:farmfleet/features/settings/data/feedback_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final equipmentRepositoryProvider = Provider<EquipmentRepository>((ref) {
  return EquipmentRepository(
    firestore: ref.watch(firestoreProvider),
    sharedPreferences: ref.watch(sharedPreferencesProvider),
    configRepository: ref.watch(configRepositoryProvider),
    analytics: ref.watch(firebaseAnalyticsProvider),
  );
});

final listingDraftStorageProvider = Provider<ListingDraftStorage>((ref) {
  return ListingDraftStorage(ref.watch(sharedPreferencesProvider));
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(
    firestore: ref.watch(firestoreProvider),
  );
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(
    firestore: ref.watch(firestoreProvider),
  );
});

final disputeRepositoryProvider = Provider<DisputeRepository>((ref) {
  return DisputeRepository(
    firestore: ref.watch(firestoreProvider),
  );
});

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository(
    firestore: ref.watch(firestoreProvider),
  );
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(
    firestore: ref.watch(firestoreProvider),
  );
});

final planRequestRepositoryProvider = Provider<PlanRequestRepository>((ref) {
  return PlanRequestRepository(
    firestore: ref.watch(firestoreProvider),
  );
});

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepository(
    firestore: ref.watch(firestoreProvider),
  );
});

final machineRequestRepositoryProvider = Provider<MachineRequestRepository>((
  ref,
) {
  return MachineRequestRepository(
    firestore: ref.watch(firestoreProvider),
  );
});

final configRepositoryProvider = Provider<ConfigRepository>((ref) {
  return ConfigRepository(
    firestore: ref.watch(firestoreProvider),
  );
});

final feedbackRepositoryProvider = Provider<FeedbackRepository>((ref) {
  return FeedbackRepository(
    firestore: ref.watch(firestoreProvider),
  );
});
