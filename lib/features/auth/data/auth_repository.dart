import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/domain/auth_exception.dart';
import 'package:farmfleet/features/auth/domain/auth_validators.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';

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

  /// Ensures `users/{uid}` exists with required initial defaults if a prior
  /// registration session was interrupted before Firestore batch commit.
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
      await docRef.set(
        AppUser.initialCreateMap(
          uid: uid,
          email: isPhoneAccount ? '' : authEmail,
          authMethod: isPhoneAccount ? AuthMethod.phone : AuthMethod.email,
          name: trimmedName,
          city: trimmedCity,
        ),
      );
      return;
    }

    await docRef.update(<String, dynamic>{
      'name': trimmedName,
      'city': trimmedCity,
    });
  }

  Future<void> _createInitialUserDocsBatch({
    required String uid,
    required String email,
    required AuthMethod authMethod,
    String? normalizedPhone,
  }) async {
    final batch = _firestore.batch();
    final userDocRef = _usersRef.doc(uid);

    batch.set(
      userDocRef,
      AppUser.initialCreateMap(
        uid: uid,
        email: email,
        authMethod: authMethod,
      ),
    );

    if (normalizedPhone != null && normalizedPhone.trim().isNotEmpty) {
      final privateContactRef = userDocRef.collection('private').doc('contact');
      batch.set(privateContactRef, <String, dynamic>{
        'phone': normalizedPhone.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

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
