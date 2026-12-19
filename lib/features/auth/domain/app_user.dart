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

@immutable
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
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
    this.completedRentals = 0,
    this.verified = false,
    this.authMethod = AuthMethod.phone,
    this.createdAt,
    this.suspensionNote,
  });

  final String uid;
  final String name;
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
  final double rating;
  final int ratingCount;
  final int completedRentals;
  final bool verified;
  final AuthMethod authMethod;
  final DateTime? createdAt;
  final String? suspensionNote;

  bool get isProfileComplete =>
      name.trim().isNotEmpty && city.trim().isNotEmpty;

  /// Returns [UserPlan.free] when [planExpiry] is in the past.
  UserPlan effectivePlan({DateTime? now}) {
    if (plan == UserPlan.free) {
      return UserPlan.free;
    }
    final expiry = planExpiry;
    if (expiry != null && expiry.isBefore(now ?? DateTime.now())) {
      return UserPlan.free;
    }
    return plan;
  }

  factory AppUser.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    String? phone,
  }) {
    final data = doc.data() ?? const <String, dynamic>{};

    final rawEmail = (data['email'] as String? ?? '').trim();
    final safeEmail = rawEmail.toLowerCase().endsWith('@farmfleet.app')
        ? ''
        : rawEmail;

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
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      ratingCount: (data['ratingCount'] as num?)?.toInt() ?? 0,
      completedRentals: (data['completedRentals'] as num?)?.toInt() ?? 0,
      verified: data['verified'] as bool? ?? false,
      authMethod: AuthMethod.fromString(data['authMethod'] as String?),
      createdAt: _parseTimestamp(data['createdAt']),
      suspensionNote: data['suspensionNote'] as String?,
    );
  }

  /// Serializes only client-safe public fields for `users/{uid}`.
  ///
  /// Security-sensitive fields (`role`, `plan`, `planExpiry`, `isActive`,
  /// `rating`, `ratingCount`, `completedRentals`, `verified`, `suspensionNote`)
  /// and private PII (`phone`) are intentionally excluded.
  Map<String, dynamic> toMap() {
    final safeEmail = email.trim().toLowerCase().endsWith('@farmfleet.app')
        ? ''
        : email.trim();

    return <String, dynamic>{
      'uid': uid,
      'name': name.trim(),
      'email': safeEmail,
      'city': city.trim(),
      'photoUrl': photoUrl.trim(),
      'accountType': accountType.name,
      'authMethod': authMethod.name,
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
    };
  }

  /// Initial `users/{uid}` payload with exact defaults required by `firestore.rules`.
  /// Never includes `phone` (which belongs in `users/{uid}/private/contact`).
  static Map<String, dynamic> initialCreateMap({
    required String uid,
    required String email,
    required AuthMethod authMethod,
    String name = '',
    String city = '',
  }) {
    final safeEmail = authMethod == AuthMethod.phone
        ? ''
        : (email.trim().toLowerCase().endsWith('@farmfleet.app')
              ? ''
              : email.trim());

    return <String, dynamic>{
      'uid': uid,
      'name': name.trim(),
      'email': safeEmail,
      'city': city.trim(),
      'photoUrl': '',
      'accountType': AccountType.renter.name,
      'role': 'renter',
      'plan': 'free',
      'planExpiry': null,
      'isActive': true,
      'rating': 0,
      'ratingCount': 0,
      'completedRentals': 0,
      'verified': false,
      'authMethod': authMethod.name,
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
    int? completedRentals,
    bool? verified,
    AuthMethod? authMethod,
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
      completedRentals: completedRentals ?? this.completedRentals,
      verified: verified ?? this.verified,
      authMethod: authMethod ?? this.authMethod,
      createdAt: createdAt ?? this.createdAt,
      suspensionNote: clearSuspensionNote
          ? null
          : (suspensionNote ?? this.suspensionNote),
    );
  }

  static DateTime? _parseTimestamp(Object? value) {
    if (value is Timestamp) {
      return value.toDate();
    }
    if (value is DateTime) {
      return value;
    }
    return null;
  }
}
