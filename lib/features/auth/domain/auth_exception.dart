import 'package:farmfleet/l10n/app_localizations.dart';

enum AuthErrorCode {
  invalidPhone,
  invalidEmail,
  weakPassword,
  wrongPassword,
  phoneUserNotFound,
  emailUserNotFound,
  invalidPhoneCredentials,
  invalidEmailCredentials,
  phoneAlreadyInUse,
  emailAlreadyInUse,
  tooManyRequests,
  networkError,
  userDisabled,
  notAdmin,
  unknown,
}

class AuthFailure implements Exception {
  const AuthFailure(this.code);

  final AuthErrorCode code;

  @override
  String toString() => 'AuthFailure($code)';
}

extension AuthErrorLocalization on AppLocalizations {
  String authErrorMessage(AuthErrorCode code) {
    return switch (code) {
      AuthErrorCode.invalidPhone => phoneError,
      AuthErrorCode.invalidEmail => emailError,
      AuthErrorCode.weakPassword => authErrorWeakPassword,
      AuthErrorCode.wrongPassword => authErrorWrongPassword,
      AuthErrorCode.phoneUserNotFound => authErrorPhoneUserNotFound,
      AuthErrorCode.emailUserNotFound => authErrorEmailUserNotFound,
      AuthErrorCode.invalidPhoneCredentials => authErrorInvalidPhoneCredentials,
      AuthErrorCode.invalidEmailCredentials => authErrorInvalidEmailCredentials,
      AuthErrorCode.phoneAlreadyInUse => authErrorPhoneInUse,
      AuthErrorCode.emailAlreadyInUse => authErrorEmailInUse,
      AuthErrorCode.tooManyRequests => authErrorTooManyRequests,
      AuthErrorCode.networkError => authErrorNetwork,
      AuthErrorCode.userDisabled => authErrorUserDisabled,
      AuthErrorCode.notAdmin => authErrorNotAdmin,
      AuthErrorCode.unknown => authErrorGeneric,
    };
  }
}
