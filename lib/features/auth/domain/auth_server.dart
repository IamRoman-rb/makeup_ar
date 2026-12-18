/// Cuentas en el servidor (la web de Glamur reemplaza a server/; contrato en
/// docs/ar_engine/AI_SERVER.md §Cuentas y tokens). Dominio puro: sin Flutter,
/// sin HTTP y sin base.
library;

import 'app_user.dart';

/// Tokens de una sesión del servidor. El access dura 1 h y va en
/// `Authorization: Bearer`; el refresh dura 30 días y **rota**: cada refresh
/// devuelve uno nuevo y reusar uno viejo revoca toda la sesión.
final class SessionTokens {
  const SessionTokens({required this.accessToken, required this.refreshToken, required this.accessExpiresAt});

  /// [expiresIn] en segundos, contados desde [now].
  factory SessionTokens.fromServer({
    required String accessToken,
    required String refreshToken,
    required int expiresIn,
    required DateTime now,
  }) =>
      SessionTokens(
        accessToken: accessToken,
        refreshToken: refreshToken,
        accessExpiresAt: now.add(Duration(seconds: expiresIn)),
      );

  final String accessToken;
  final String refreshToken;
  final DateTime accessExpiresAt;

  /// Vence (o vence dentro de [margin]): conviene refrescar antes de usarlo.
  bool expiresSoon(DateTime now, {Duration margin = const Duration(seconds: 60)}) =>
      !now.add(margin).isBefore(accessExpiresAt);

  Map<String, Object?> toJson() => {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'accessExpiresAt': accessExpiresAt.toUtc().toIso8601String(),
      };

  /// null si el JSON no es de una sesión (archivo viejo o roto).
  static SessionTokens? tryFromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final access = json['accessToken'];
    final refresh = json['refreshToken'];
    final expires = json['accessExpiresAt'];
    if (access is! String || refresh is! String || expires is! String) return null;
    final at = DateTime.tryParse(expires);
    if (at == null || access.isEmpty || refresh.isEmpty) return null;
    return SessionTokens(accessToken: access, refreshToken: refresh, accessExpiresAt: at);
  }
}

/// Dónde se guardan los tokens: Keystore / Keychain, nunca la base ni
/// SharedPreferences en claro.
abstract interface class ISessionTokenStore {
  Future<SessionTokens?> read();
  Future<void> write(SessionTokens tokens);
  Future<void> clear();
}

/// La cuenta como la devuelve el servidor (`account`).
final class RemoteAccount {
  const RemoteAccount({
    required this.id,
    required this.email,
    required this.name,
    this.birthDate,
    this.skinType = 'Combined',
    this.preferences = const [],
    this.premiumUntil,
  });

  final String id;
  final String email;
  final String name;
  final DateTime? birthDate;
  final String skinType;
  final List<String> preferences;

  /// Vencimiento del VIP (se compra fuera de la app); null sin VIP.
  final DateTime? premiumUntil;

  /// null si falta algo obligatorio.
  static RemoteAccount? tryFromJson(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final id = json['id'];
    final email = json['email'];
    final name = json['name'];
    if (id is! String || email is! String || name is! String || id.isEmpty) return null;
    final birth = json['birthDate'];
    final premium = json['premiumUntil'];
    final prefs = json['preferences'];
    final skinType = json['skinType'];
    return RemoteAccount(
      id: id,
      email: email,
      name: name,
      birthDate: birth is String ? DateTime.tryParse(birth) : null,
      skinType: skinType is String ? skinType : 'Combined',
      preferences: prefs is List ? [for (final p in prefs) if (p is String) p] : const [],
      premiumUntil: premium is String ? DateTime.tryParse(premium) : null,
    );
  }
}

/// Cuenta + tokens: respuesta de registro y login.
final class AuthSession {
  const AuthSession(this.account, this.tokens);

  final RemoteAccount account;
  final SessionTokens tokens;
}

/// Lo que se manda para crear la cuenta en el servidor.
final class RegisterRequest {
  const RegisterRequest({
    required this.id,
    required this.email,
    required this.password,
    required this.profile,
    required this.birthDate,
    this.policyVersion,
  });

  /// El id de la cuenta local: se conserva al migrar.
  final String id;
  final String email;
  final String password;
  final UserProfile profile;
  final DateTime birthDate;

  /// Versión de términos y privacidad que aceptó en el registro; el servidor
  /// la guarda con la fecha (prueba del consentimiento). null en la
  /// migración de cuentas locales: esas aceptan después (PolicyUpdateDialog).
  final String? policyVersion;
}

/// Por qué falló un pedido de cuentas.
enum AuthServerError {
  /// Email o contraseña incorrectos (401 en login).
  invalidCredentials,

  /// El access/refresh ya no sirve: hay que volver a iniciar sesión.
  sessionExpired,
  emailTaken,

  /// Ya existe una cuenta con ese id.
  idTaken,

  /// Menor que la edad mínima del servidor (403 too_young).
  tooYoung,

  /// Datos que el servidor rechazó (400).
  invalid,

  /// Demasiados intentos (429).
  rateLimited,

  /// Código de recuperación equivocado, vencido o usado (400 invalid_code).
  invalidCode,
  offline,
  unavailable,
  unknown,
}

final class AuthServerException implements Exception {
  const AuthServerException(this.error);

  final AuthServerError error;

  @override
  String toString() => 'AuthServerException(${error.name})';
}

/// Rutas de cuentas del servidor. Todo lo que falla lanza [AuthServerException].
abstract interface class IAuthServer {
  Future<AuthSession> register(RegisterRequest request);
  Future<AuthSession> login({required String email, required String password});

  /// Tokens nuevos; el refresh viejo deja de servir.
  Future<SessionTokens> refresh(String refreshToken);

  /// Best effort: cierra la sesión en el servidor.
  Future<void> logout(String refreshToken);

  Future<RemoteAccount> fetchAccount(String accessToken);
  Future<RemoteAccount> updateAccount(String accessToken, UserProfile profile);

  /// Devuelve tokens nuevos: el servidor cierra las otras sesiones.
  Future<SessionTokens> changePassword(String accessToken, {required String current, required String next});

  /// Borra la cuenta; pide la contraseña.
  Future<void> deleteAccount(String accessToken, {required String password});

  /// Manda el código de recuperación por mail si la cuenta existe (responde
  /// igual si no existe).
  Future<void> requestPasswordReset({required String email, required String locale});

  /// Cambia la contraseña con el código; el servidor cierra todas las sesiones.
  Future<void> resetPassword({required String email, required String code, required String newPassword});
}

/// Qué le falta a una cuenta local para pasar al servidor.
final class MigrationNeeds {
  const MigrationNeeds({required this.newPassword, required this.identity});

  /// La contraseña local no cumple la regla del servidor ([AuthRules]).
  final bool newPassword;

  /// Cuenta sin fecha de nacimiento.
  final bool identity;
}

/// Paso de una cuenta local (de antes del servidor) a una cuenta del
/// servidor, con el mismo id. Lo ofrece el login cuando [IAuthRepository.signIn]
/// devuelve [AuthFailure.migrationRequired].
abstract interface class IAccountMigration {
  /// null si email y contraseña no son de una cuenta local.
  Future<MigrationNeeds?> needsFor({required String email, required String password});

  /// Crea la cuenta en el servidor con los datos locales (más lo que faltaba)
  /// y abre sesión. null si salió bien.
  Future<AuthFailure?> migrate({
    required String email,
    required String password,
    String? newPassword,
    DateTime? birthDate,
  });
}
