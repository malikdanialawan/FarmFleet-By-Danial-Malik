import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

enum AccountType {
  renter,
  owner,
  both;

  static AccountType fromString(String? raw) {
    return switch (raw) {
      'owner' => AccountType.owner,
      'both' => AccountType.both,
      _ => AccountType.renter,
    };
  }
}

enum UserRole {
  renter,
  owner,
  admin;

  static UserRole fromString(String? raw) {
    return switch (raw) {
      'admin' => UserRole.admin,
      'owner' => UserRole.owner,
      _ => UserRole.renter,
    };
  }
}

enum UserPlan {
  free,
  plus,
  pro;

  static UserPlan fromString(String? raw) {
    return switch (raw) {
      'plus' => UserPlan.plus,
      'pro' => UserPlan.pro,
      _ => UserPlan.free,
    };
  }
}

enum AuthMethod {
  phone,
  email;

  static AuthMethod fromString(String? raw) {
    return switch (raw) {
      'email' => AuthMethod.email,
      _ => AuthMethod.phone,
    };
  }
}

/// Private contact record stored exclusively at `users/{uid}/private/contact`.
@immutable
class UserPrivateContact {
  const UserPrivateContact({
    this.email = '',
    this.phone,
    this.updatedAt,
  });

  final String email;
  final String? phone;
  final DateTime? updatedAt;

  factory UserPrivateContact.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawEmail = (data['email'] as String? ?? '').trim();
    final safeEmail = rawEmail.toLowerCase().endsWith('@farmfleet.app')
        ? ''
        : rawEmail;
    final rawPhone = (data['phone'] as String?)?.trim();
    return UserPrivateContact(
      email: safeEmail,
      phone: (rawPhone != null && rawPhone.isNotEmpty) ? rawPhone : null,
      updatedAt: _parseTimestamp(data['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    final safeEmail = email.trim().toLowerCase().endsWith('@farmfleet.app')
        ? ''
        : email.trim();
    final trimmedPhone = phone?.trim();
    return <String, dynamic>{
      'email': safeEmail,
      if (trimmedPhone != null && trimmedPhone.isNotEmpty)
        'phone': trimmedPhone,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  UserPrivateContact copyWith({
    String? email,
    String? phone,
    bool clearPhone = false,
    DateTime? updatedAt,
  }) {
    return UserPrivateContact(
      email: email ?? this.email,
      phone: clearPhone ? null : (phone ?? this.phone),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

@immutable
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    this.email = '',
    this.phone,
    required this.city,
    required this.photoUrl,
    this.accountType = AccountType.renter,
    this.role = UserRole.renter,
    this.plan = UserPlan.free,
    this.planExpiry,
    this.isActive = true,
    this.rating = 0,
    this.ratingCount = 0,
    this.ratingSum = 0,
    this.completedRentals = 0,
    this.verified = false,
    this.authMethod = AuthMethod.phone,
    this.lastReviewId,
    this.lastCountedBooking,
    this.notificationPrefs = defaultNotificationPrefs,
    this.createdAt,
    this.suspensionNote,
  });

  static const Map<String, bool> defaultNotificationPrefs = <String, bool>{
    'booking': true,
    'payment': true,
    'review': true,
    'plan': true,
  };

  final String uid;
  final String name;

  /// Stored exclusively in `users/{uid}/private/contact`, never on `users/{uid}`.
  final String email;

  /// Stored exclusively in `users/{uid}/private/contact`, never on `users/{uid}`.
  final String? phone;

  final String city;
  final String photoUrl;
  final AccountType accountType;
  final UserRole role;
  final UserPlan plan;
  final DateTime? planExpiry;
  final bool isActive;

  /// Legacy field required to remain `0` by `firestore.rules`; never used for display.
  final double rating;

  final int ratingCount;
  final int ratingSum;
  final int completedRentals;
  final bool verified;
  final AuthMethod authMethod;
  final String? lastReviewId;
  final String? lastCountedBooking;
  final Map<String, bool> notificationPrefs;
  final DateTime? createdAt;
  final String? suspensionNote;

  bool get isProfileComplete =>
      name.trim().isNotEmpty && city.trim().isNotEmpty;

  bool get hasRatings => ratingCount > 0;

  /// Computed average rating (`ratingSum / ratingCount`), or `null` when unrated.
  double? get averageRating => ratingCount > 0 ? ratingSum / ratingCount : null;

  /// Formats rating as `ratingSum / ratingCount` (1 decimal) or [newLabel] ("New") when `ratingCount == 0`.
  String formatRating({String newLabel = 'New'}) {
    if (ratingCount <= 0) {
      return newLabel;
    }
    return (ratingSum / ratingCount).toStringAsFixed(1);
  }

  /// Display rating using `"New"` when [ratingCount] is 0.
  String get displayRating => formatRating();

  /// Matches `effPlan(u)` in `firestore.rules`:
  /// `(u.plan in ['plus', 'pro'] && u.planExpiry != null && u.planExpiry > request.time) ? u.plan : 'free'`.
  UserPlan effectivePlan({DateTime? now}) {
    if (plan != UserPlan.plus && plan != UserPlan.pro) {
      return UserPlan.free;
    }
    final expiry = planExpiry;
    if (expiry == null || !expiry.isAfter(now ?? DateTime.now())) {
      return UserPlan.free;
    }
    return plan;
  }

  static Map<String, bool> normalizeNotificationPrefs(Object? raw) {
    final map = raw is Map ? raw : const <String, dynamic>{};
    return <String, bool>{
      'booking': map['booking'] as bool? ?? true,
      'payment': map['payment'] as bool? ?? true,
      'review': map['review'] as bool? ?? true,
      'plan': map['plan'] as bool? ?? true,
    };
  }

  factory AppUser.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    String email = '',
    String? phone,
  }) {
    final data = doc.data() ?? const <String, dynamic>{};
    final safeEmail = email.trim().toLowerCase().endsWith('@farmfleet.app')
        ? ''
        : email.trim();

    return AppUser(
      uid: (data['uid'] as String?)?.trim().isNotEmpty == true
          ? (data['uid'] as String).trim()
          : doc.id,
      name: data['name'] as String? ?? '',
      email: safeEmail,
      phone: phone,
      city: data['city'] as String? ?? '',
      photoUrl: data['photoUrl'] as String? ?? '',
      accountType: AccountType.fromString(data['accountType'] as String?),
      role: UserRole.fromString(data['role'] as String?),
      plan: UserPlan.fromString(data['plan'] as String?),
      planExpiry: _parseTimestamp(data['planExpiry']),
      isActive: data['isActive'] as bool? ?? true,
      rating: 0,
      ratingCount: (data['ratingCount'] as num?)?.toInt() ?? 0,
      ratingSum: (data['ratingSum'] as num?)?.toInt() ?? 0,
      completedRentals: (data['completedRentals'] as num?)?.toInt() ?? 0,
      verified: data['verified'] as bool? ?? false,
      authMethod: AuthMethod.fromString(data['authMethod'] as String?),
      lastReviewId: data['lastReviewId'] as String?,
      lastCountedBooking: data['lastCountedBooking'] as String?,
      notificationPrefs: normalizeNotificationPrefs(data['notificationPrefs']),
      createdAt: _parseTimestamp(data['createdAt']),
      suspensionNote: data['suspensionNote'] as String?,
    );
  }

  /// Serializes only client-editable public fields for `users/{uid}` updates.
  ///
  /// Never includes private PII (`email`, `phone`) or `lockedUserKeys()`
  /// (`role`, `plan`, `planExpiry`, `isActive`, `rating`, `ratingCount`,
  /// `ratingSum`, `completedRentals`, `suspensionNote`, `verified`,
  /// `lastReviewId`, `lastCountedBooking`, `createdAt`).
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'name': name.trim(),
      'city': city.trim(),
      'photoUrl': photoUrl.trim(),
      'accountType': accountType.name,
      'authMethod': authMethod.name,
      'notificationPrefs': normalizeNotificationPrefs(notificationPrefs),
    };
  }

  /// Initial `users/{uid}` payload matching `firestore.rules` `allow create`
  /// exactly. Never includes `email`, `phone`, `lastReviewId`, or `lastCountedBooking`.
  static Map<String, dynamic> initialCreateMap({
    required String uid,
    required AuthMethod authMethod,
    String name = '',
    String city = '',
    Map<String, bool>? notificationPrefs,
  }) {
    return <String, dynamic>{
      'uid': uid,
      'name': name.trim(),
      'city': city.trim(),
      'photoUrl': '',
      'accountType': AccountType.renter.name,
      'role': 'renter',
      'plan': 'free',
      'planExpiry': null,
      'isActive': true,
      'rating': 0,
      'ratingCount': 0,
      'ratingSum': 0,
      'completedRentals': 0,
      'verified': false,
      'authMethod': authMethod.name,
      'notificationPrefs': normalizeNotificationPrefs(notificationPrefs),
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  AppUser copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    bool clearPhone = false,
    String? city,
    String? photoUrl,
    AccountType? accountType,
    UserRole? role,
    UserPlan? plan,
    DateTime? planExpiry,
    bool clearPlanExpiry = false,
    bool? isActive,
    double? rating,
    int? ratingCount,
    int? ratingSum,
    int? completedRentals,
    bool? verified,
    AuthMethod? authMethod,
    String? lastReviewId,
    bool clearLastReviewId = false,
    String? lastCountedBooking,
    bool clearLastCountedBooking = false,
    Map<String, bool>? notificationPrefs,
    DateTime? createdAt,
    String? suspensionNote,
    bool clearSuspensionNote = false,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: clearPhone ? null : (phone ?? this.phone),
      city: city ?? this.city,
      photoUrl: photoUrl ?? this.photoUrl,
      accountType: accountType ?? this.accountType,
      role: role ?? this.role,
      plan: plan ?? this.plan,
      planExpiry: clearPlanExpiry ? null : (planExpiry ?? this.planExpiry),
      isActive: isActive ?? this.isActive,
      rating: rating ?? this.rating,
      ratingCount: ratingCount ?? this.ratingCount,
      ratingSum: ratingSum ?? this.ratingSum,
      completedRentals: completedRentals ?? this.completedRentals,
      verified: verified ?? this.verified,
      authMethod: authMethod ?? this.authMethod,
      lastReviewId: clearLastReviewId
          ? null
          : (lastReviewId ?? this.lastReviewId),
      lastCountedBooking: clearLastCountedBooking
          ? null
          : (lastCountedBooking ?? this.lastCountedBooking),
      notificationPrefs: notificationPrefs != null
          ? normalizeNotificationPrefs(notificationPrefs)
          : this.notificationPrefs,
      createdAt: createdAt ?? this.createdAt,
      suspensionNote: clearSuspensionNote
          ? null
          : (suspensionNote ?? this.suspensionNote),
    );
  }
}

DateTime? _parseTimestamp(Object? value) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  return null;
}
