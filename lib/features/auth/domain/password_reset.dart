/// "Olvidé mi contraseña": el servidor de cuentas manda un código de 6
/// dígitos al mail y con ese código se crea una contraseña nueva (contrato en
/// docs/ar_engine/AI_SERVER.md §Recuperar la contraseña). Dominio puro: sin
/// Flutter, sin HTTP y sin base.
library;

/// Por qué falló un paso de la recuperación.
enum PasswordResetFailure {
  invalidEmail,

  /// No cumple AuthRules.isStrongEnough.
  weakPassword,

  /// El código no tiene 6 dígitos.
  malformedCode,

  /// Código equivocado, vencido, ya usado o reemplazado por otro.
  invalidCode,

  /// Demasiados pedidos seguidos: esperar un rato.
  rateLimited,
  offline,

  /// El servidor no puede mandar mails todavía, o falló.
  unavailable,
}

abstract final class PasswordResetRules {
  static final RegExp _code = RegExp(r'^[0-9]{6}$');

  /// Lo que se escribe se limpia de espacios (al copiar del mail suelen venir).
  static String normalizeCode(String code) => code.replaceAll(RegExp(r'\s'), '');

  static bool isValidCode(String code) => _code.hasMatch(normalizeCode(code));
}

abstract interface class IPasswordReset {
  /// Pide el código. null si el servidor aceptó el pedido: responde igual
  /// exista o no la cuenta (no dice si el email está registrado).
  /// [locale]: idioma del mail (es, en, pt o fr).
  Future<PasswordResetFailure?> requestCode({required String email, required String locale});

  /// Cambia la contraseña con el código. null si salió bien; el servidor
  /// cierra todas las sesiones y hay que entrar con la contraseña nueva.
  Future<PasswordResetFailure?> resetPassword({required String email, required String code, required String newPassword});
}
