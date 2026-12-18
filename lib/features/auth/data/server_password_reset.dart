import '../domain/app_user.dart';
import '../domain/auth_server.dart';
import '../domain/password_reset.dart';

/// [IPasswordReset] con el servidor de cuentas. Valida lo mismo que el
/// servidor antes de mandar nada (email, código de 6 dígitos y contraseña
/// fuerte), así un error de tipeo no gasta uno de los 5 intentos del código.
final class ServerPasswordReset implements IPasswordReset {
  const ServerPasswordReset(this._server);

  final IAuthServer _server;

  static const Set<String> _locales = {'es', 'en', 'pt', 'fr'};

  @override
  Future<PasswordResetFailure?> requestCode({required String email, required String locale}) async {
    if (!AuthRules.isValidEmail(email)) return PasswordResetFailure.invalidEmail;
    try {
      await _server.requestPasswordReset(email: AuthRules.normalizeEmail(email), locale: _locales.contains(locale) ? locale : 'es');
      return null;
    } on AuthServerException catch (e) {
      return failureFor(e.error);
    }
  }

  @override
  Future<PasswordResetFailure?> resetPassword({required String email, required String code, required String newPassword}) async {
    if (!AuthRules.isValidEmail(email)) return PasswordResetFailure.invalidEmail;
    if (!PasswordResetRules.isValidCode(code)) return PasswordResetFailure.malformedCode;
    if (!AuthRules.isStrongEnough(newPassword)) return PasswordResetFailure.weakPassword;
    try {
      await _server.resetPassword(email: AuthRules.normalizeEmail(email), code: PasswordResetRules.normalizeCode(code), newPassword: newPassword);
      return null;
    } on AuthServerException catch (e) {
      return failureFor(e.error);
    }
  }

  static PasswordResetFailure failureFor(AuthServerError error) => switch (error) {
    AuthServerError.invalidCode => PasswordResetFailure.invalidCode,
    AuthServerError.rateLimited => PasswordResetFailure.rateLimited,
    AuthServerError.offline => PasswordResetFailure.offline,
    // El servidor valida lo mismo que la app: un 400 genérico es el mail
    // mal formado que la regla local dejó pasar.
    AuthServerError.invalid => PasswordResetFailure.invalidEmail,
    AuthServerError.invalidCredentials ||
    AuthServerError.sessionExpired ||
    AuthServerError.emailTaken ||
    AuthServerError.idTaken ||
    AuthServerError.tooYoung ||
    AuthServerError.unavailable ||
    AuthServerError.unknown => PasswordResetFailure.unavailable,
  };
}
