import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/domain/auth_exception.dart';
import 'package:farmfleet/features/auth/domain/auth_validators.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthRepository {
  AuthRepository({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
    required FirebaseAnalytics analytics,
  }) : _firebaseAuth = firebaseAuth,
       _firestore = firestore,
       _analytics = analytics;

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final FirebaseAnalytics _analytics;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection('users');

  DocumentReference<Map<String, dynamic>> _privateContactRef(String uid) =>
      _usersRef.doc(uid).collection('private').doc('contact');

  Stream<User?> authStateChanges() => _firebaseAuth.authStateChanges();

  /// Real-time snapshot listener on the signed-in user's own document only.
  Stream<AppUser?> watchUserDoc(String uid) {
    return _usersRef.doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return null;
      }
      return AppUser.fromFirestore(snapshot);
    });
  }

  /// One-shot read of a public `users/{uid}` document (contains no phone/email).
  Future<AppUser?> getUserById(String uid) async {
    final snapshot = await _usersRef.doc(uid).get();
    if (!snapshot.exists) {
      return null;
    }
    return AppUser.fromFirestore(snapshot);
  }

  /// Updates only the signed-in user's `city` field on `users/{uid}`.
  Future<void> updateUserCity({
    required String uid,
    required String city,
  }) async {
    await _usersRef.doc(uid).update(<String, dynamic>{
      'city': city.trim(),
    });
  }

  /// Reads `users/{uid}/private/contact` (accessible only to self or admin).
  Future<UserPrivateContact?> getPrivateContact(String uid) async {
    final snapshot = await _privateContactRef(uid).get();
    if (!snapshot.exists) {
      return null;
    }
    return UserPrivateContact.fromFirestore(snapshot);
  }

  /// Updates `users/{uid}/private/contact` with `email` and/or `phone`.
  Future<void> updatePrivateContact({
    required String uid,
    String? email,
    String? phone,
  }) async {
    final payload = <String, dynamic>{
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (email != null) {
      final trimmed = email.trim();
      payload['email'] = AuthValidators.isHiddenPhoneEmail(trimmed)
          ? ''
          : trimmed;
    }
    if (phone != null) {
      final trimmedPhone = phone.trim();
      if (trimmedPhone.isNotEmpty) {
        payload['phone'] = trimmedPhone;
      } else {
        payload['phone'] = FieldValue.delete();
      }
    }
    await _privateContactRef(uid).set(payload, SetOptions(merge: true));
  }

  Future<UserCredential> registerWithPhone({
    required String phone,
    required String password,
  }) async {
    final normalizedPhone = AuthValidators.normalizePakistaniPhone(phone);
    if (normalizedPhone == null) {
      throw const AuthFailure(AuthErrorCode.invalidPhone);
    }
    if (!AuthValidators.isValidPassword(password)) {
      throw const AuthFailure(AuthErrorCode.weakPassword);
    }

    final hiddenEmail = AuthValidators.hiddenEmailForNormalizedPhone(
      normalizedPhone,
    );

    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: hiddenEmail,
        password: password,
      );
      final uid = credential.user?.uid;
      if (uid == null) {
        throw const AuthFailure(AuthErrorCode.unknown);
      }

      await _createInitialUserDocsBatch(
        uid: uid,
        email: '',
        authMethod: AuthMethod.phone,
        normalizedPhone: normalizedPhone,
      );

      await _safeLogSignUp('phone');
      return credential;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthException(e, isPhone: true));
    } on FirebaseException catch (e) {
      throw AuthFailure(_mapFirestoreException(e));
    }
  }

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (!AuthValidators.isValidEmail(trimmedEmail)) {
      throw const AuthFailure(AuthErrorCode.invalidEmail);
    }
    if (!AuthValidators.isValidPassword(password)) {
      throw const AuthFailure(AuthErrorCode.weakPassword);
    }

    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      final uid = credential.user?.uid;
      if (uid == null) {
        throw const AuthFailure(AuthErrorCode.unknown);
      }

      await _createInitialUserDocsBatch(
        uid: uid,
        email: trimmedEmail,
        authMethod: AuthMethod.email,
      );

      await _safeLogSignUp('email');
      return credential;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthException(e, isPhone: false));
    } on FirebaseException catch (e) {
      throw AuthFailure(_mapFirestoreException(e));
    }
  }

  Future<UserCredential> loginWithPhone({
    required String phone,
    required String password,
  }) async {
    final normalizedPhone = AuthValidators.normalizePakistaniPhone(phone);
    if (normalizedPhone == null) {
      throw const AuthFailure(AuthErrorCode.invalidPhone);
    }
    if (password.isEmpty) {
      throw const AuthFailure(AuthErrorCode.wrongPassword);
    }

    final hiddenEmail = AuthValidators.hiddenEmailForNormalizedPhone(
      normalizedPhone,
    );

    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: hiddenEmail,
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        await ensureUserDocument(user, normalizedPhoneHint: normalizedPhone);
      }
      await _safeLogLogin('phone');
      return credential;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthException(e, isPhone: true));
    } on FirebaseException catch (e) {
      throw AuthFailure(_mapFirestoreException(e));
    }
  }

  Future<UserCredential> loginWithEmail({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (!AuthValidators.isValidEmail(trimmedEmail)) {
      throw const AuthFailure(AuthErrorCode.invalidEmail);
    }
    if (password.isEmpty) {
      throw const AuthFailure(AuthErrorCode.wrongPassword);
    }

    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        await ensureUserDocument(user);
      }
      await _safeLogLogin('email');
      return credential;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthException(e, isPhone: false));
    } on FirebaseException catch (e) {
      throw AuthFailure(_mapFirestoreException(e));
    }
  }

  /// Signs in via FirebaseAuth and verifies `users/{uid}.role == 'admin'` and `isActive == true`.
  /// Signs out immediately and throws [AuthErrorCode.notAdmin] otherwise.
  Future<UserCredential> loginAsAdmin({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (!AuthValidators.isValidEmail(trimmedEmail)) {
      throw const AuthFailure(AuthErrorCode.invalidEmail);
    }
    if (password.isEmpty) {
      throw const AuthFailure(AuthErrorCode.wrongPassword);
    }

    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure(AuthErrorCode.unknown);
      }
      final doc = await _usersRef.doc(user.uid).get();
      final data = doc.data();
      if (kDebugMode) {
        debugPrint(
          'admin check uid=${user.uid} role=${data?['role']} active=${data?['isActive']}',
        );
      }
      final appUser = doc.exists ? AppUser.fromFirestore(doc) : null;
      if (appUser == null ||
          appUser.role != UserRole.admin ||
          !appUser.isActive) {
        await _firebaseAuth.signOut();
        throw const AuthFailure(AuthErrorCode.notAdmin);
      }
      await _safeLogLogin('admin_email');
      return credential;
    } on AuthFailure {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthException(e, isPhone: false));
    } on FirebaseException catch (e) {
      throw AuthFailure(_mapFirestoreException(e));
    }
  }

  /// Sends a password reset link for email users only.
  ///
  /// Does not reveal whether an account exists for the submitted email address.
  Future<void> sendPasswordReset({required String email}) async {
    final trimmedEmail = email.trim();
    if (!AuthValidators.isValidEmail(trimmedEmail)) {
      throw const AuthFailure(AuthErrorCode.invalidEmail);
    }

    try {
      await _firebaseAuth.sendPasswordResetEmail(email: trimmedEmail);
    } on FirebaseAuthException catch (e) {
      // Never reveal whether an account exists on the reset screen.
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        return;
      }
      throw AuthFailure(_mapFirebaseAuthException(e, isPhone: false));
    }
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  /// Ensures `users/{uid}` and `users/{uid}/private/contact` exist with
  /// required initial defaults if a prior registration session was interrupted.
  Future<void> ensureUserDocument(
    User firebaseUser, {
    String? normalizedPhoneHint,
  }) async {
    final docRef = _usersRef.doc(firebaseUser.uid);
    final existing = await docRef.get();
    if (existing.exists) {
      return;
    }

    final authEmail = (firebaseUser.email ?? '').trim();
    final isPhoneAccount = AuthValidators.isHiddenPhoneEmail(authEmail);
    final derivedPhone =
        normalizedPhoneHint ??
        (isPhoneAccount ? authEmail.split('@').first : null);

    await _createInitialUserDocsBatch(
      uid: firebaseUser.uid,
      email: isPhoneAccount ? '' : authEmail,
      authMethod: isPhoneAccount ? AuthMethod.phone : AuthMethod.email,
      normalizedPhone: derivedPhone,
    );
  }

  /// Updates only client-editable profile setup fields (`name` and `city`).
  Future<void> updateProfileSetup({
    required String uid,
    required String name,
    required String city,
  }) async {
    final trimmedName = name.trim();
    final trimmedCity = city.trim();
    final docRef = _usersRef.doc(uid);

    final snapshot = await docRef.get();
    if (!snapshot.exists) {
      final currentUser = _firebaseAuth.currentUser;
      final authEmail = (currentUser?.email ?? '').trim();
      final isPhoneAccount = AuthValidators.isHiddenPhoneEmail(authEmail);
      final derivedPhone = isPhoneAccount ? authEmail.split('@').first : null;
      await _createInitialUserDocsBatch(
        uid: uid,
        email: isPhoneAccount ? '' : authEmail,
        authMethod: isPhoneAccount ? AuthMethod.phone : AuthMethod.email,
        normalizedPhone: derivedPhone,
        name: trimmedName,
        city: trimmedCity,
      );
      return;
    }

    await docRef.update(<String, dynamic>{
      'name': trimmedName,
      'city': trimmedCity,
    });
  }

  /// Updates client-editable notification preferences on `users/{uid}`.
  Future<void> updateNotificationPrefs({
    required String uid,
    required Map<String, bool> notificationPrefs,
  }) async {
    await _usersRef.doc(uid).update(<String, dynamic>{
      'notificationPrefs': AppUser.normalizeNotificationPrefs(
        notificationPrefs,
      ),
    });
  }

  /// Updates client-editable profile fields (`name`, `city`, `photoUrl`).
  Future<void> updateProfile({
    required String uid,
    required String name,
    required String city,
    String? photoUrl,
  }) async {
    final payload = <String, dynamic>{
      'name': name.trim(),
      'city': city.trim(),
      if (photoUrl != null) 'photoUrl': photoUrl.trim(),
    };
    await _usersRef.doc(uid).update(payload);
  }

  /// Deletes `users/{uid}/private/contact`, all `users/{uid}/notifications`
  /// in paginated batches, and `users/{uid}`.
  Future<void> deleteUserFirestoreData(String uid) async {
    // 1. Delete private contact doc.
    try {
      await _privateContactRef(uid).delete();
    } catch (_) {
      // Ignore if already absent.
    }

    // 2. Delete notifications in pages of 15.
    final notifsRef = _usersRef.doc(uid).collection('notifications');
    while (true) {
      final snap = await notifsRef.limit(15).get();
      if (snap.docs.isEmpty) break;
      final batch = _firestore.batch();
      for (final doc in snap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      if (snap.docs.length < 15) break;
    }

    // 3. Delete user document.
    await _usersRef.doc(uid).delete();
  }

  /// Re-authenticates the signed-in email/phone user with their password.
  Future<void> reauthenticateWithPassword(String password) async {
    final user = _firebaseAuth.currentUser;
    final email = user?.email;
    if (user == null || email == null || email.isEmpty) {
      throw const AuthFailure(AuthErrorCode.unknown);
    }
    final credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );
    await user.reauthenticateWithCredential(credential);
  }

  /// Deletes the Firebase Auth account. May throw `FirebaseAuthException`
  /// with code `requires-recent-login`.
  Future<void> deleteCurrentAuthUser() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return;
    await user.delete();
  }

  /// Promotes a renter's `accountType` to `'owner'` (or `'both'` if they
  /// already have bookings as a renter) the first time they publish a machine.
  ///
  /// `accountType` is client-writable per `firestore.rules` (excluded from
  /// `lockedUserKeys()`).
  Future<AccountType> ensureOwnerAccountTypeOnFirstPublish(
    AppUser user,
  ) async {
    if (user.accountType == AccountType.owner ||
        user.accountType == AccountType.both) {
      return user.accountType;
    }

    var hasRenterBookings = user.completedRentals > 0;
    if (!hasRenterBookings) {
      final snap = await _firestore
          .collection('bookings')
          .where('renterId', isEqualTo: user.uid)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();
      hasRenterBookings = snap.docs.isNotEmpty;
    }

    final nextType = hasRenterBookings ? AccountType.both : AccountType.owner;
    await _usersRef.doc(user.uid).update(<String, dynamic>{
      'accountType': nextType.name,
    });
    return nextType;
  }

  Future<void> _createInitialUserDocsBatch({
    required String uid,
    required String email,
    required AuthMethod authMethod,
    String? normalizedPhone,
    String name = '',
    String city = '',
  }) async {
    final batch = _firestore.batch();
    final userDocRef = _usersRef.doc(uid);

    batch.set(
      userDocRef,
      AppUser.initialCreateMap(
        uid: uid,
        authMethod: authMethod,
        name: name,
        city: city,
      ),
    );

    final safeEmail = authMethod == AuthMethod.phone
        ? ''
        : (AuthValidators.isHiddenPhoneEmail(email.trim()) ? '' : email.trim());
    final contact = UserPrivateContact(
      email: safeEmail,
      phone: normalizedPhone,
    );
    batch.set(_privateContactRef(uid), contact.toMap());

    await batch.commit();
  }

  AuthErrorCode _mapFirebaseAuthException(
    FirebaseAuthException exception, {
    required bool isPhone,
  }) {
    return switch (exception.code) {
      'wrong-password' => AuthErrorCode.wrongPassword,
      'user-not-found' =>
        isPhone
            ? AuthErrorCode.phoneUserNotFound
            : AuthErrorCode.emailUserNotFound,
      'invalid-credential' || 'INVALID_LOGIN_CREDENTIALS' =>
        isPhone
            ? AuthErrorCode.invalidPhoneCredentials
            : AuthErrorCode.invalidEmailCredentials,
      'email-already-in-use' =>
        isPhone
            ? AuthErrorCode.phoneAlreadyInUse
            : AuthErrorCode.emailAlreadyInUse,
      'weak-password' => AuthErrorCode.weakPassword,
      'invalid-email' =>
        isPhone ? AuthErrorCode.invalidPhone : AuthErrorCode.invalidEmail,
      'too-many-requests' => AuthErrorCode.tooManyRequests,
      'network-request-failed' => AuthErrorCode.networkError,
      'user-disabled' => AuthErrorCode.userDisabled,
      _ => AuthErrorCode.unknown,
    };
  }

  AuthErrorCode _mapFirestoreException(FirebaseException exception) {
    return switch (exception.code) {
      'unavailable' || 'deadline-exceeded' => AuthErrorCode.networkError,
      'resource-exhausted' => AuthErrorCode.tooManyRequests,
      _ => AuthErrorCode.unknown,
    };
  }

  Future<void> _safeLogSignUp(String method) async {
    try {
      await _analytics.logSignUp(signUpMethod: method);
    } catch (_) {
      // Analytics errors must not interrupt authentication.
    }
  }

  Future<void> _safeLogLogin(String method) async {
    try {
      await _analytics.logLogin(loginMethod: method);
    } catch (_) {
      // Analytics errors must not interrupt authentication.
    }
  }
}
