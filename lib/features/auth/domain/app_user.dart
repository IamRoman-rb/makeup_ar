/// Cuentas: en el servidor si la app tiene AI_SERVER_URL (con un espejo en la
/// base local), si no solo locales (docs/ar_engine/LOCAL_DB.md). Dominio puro:
/// sin Flutter ni base de datos.
library;

/// Datos del perfil que el usuario carga y edita.
final class UserProfile {
  const UserProfile({
    required this.name,
    this.birthDate,
    this.age = 0,
    this.skinType = 'Combined',
    this.skinTone = 'Light',
    this.preferences = const [],
    this.photoPath,
    this.dni,
  });

  final String name;
  final DateTime? birthDate;
  final int age;

  /// Valores internos en inglés ('Combined', 'Light'...): se traducen al mostrar.
  final String skinType;
  final String skinTone;
  final List<String> preferences;

  /// Foto en la carpeta de documentos de la app; null sin foto.
  final String? photoPath;

  /// DNI, solo dígitos ([Dni.digits]). null en cuentas creadas antes de pedirlo.
  /// No se cambia con [IAuthRepository.updateProfile]: una vez puesto queda.
  final String? dni;

  UserProfile copyWith({String? photoPath}) => UserProfile(
        name: name,
        birthDate: birthDate,
        age: age,
        skinType: skinType,
        skinTone: skinTone,
        preferences: preferences,
        photoPath: photoPath ?? this.photoPath,
        dni: dni,
      );
}

final class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.profile,
    this.isAdmin = false,
    this.premiumUntil,
    this.onServer = false,
  });

  final String id;
  final String email;
  final UserProfile profile;

  /// Admin local: ve el contenido VIP de la app sin pagar. Sin servidor, lo es
  /// la primera cuenta creada en el dispositivo, y solo en builds internos
  /// ([LocalAdminPolicy]).
  final bool isAdmin;

  /// Vencimiento del VIP (lo decide el servidor; se compra fuera de la
  /// app); null sin VIP.
  final DateTime? premiumUntil;

  /// Cuenta del servidor (con espejo local). El servidor pide el DNI al
  /// registrarse, así que nunca le falta la identidad aunque el espejo de
  /// otro teléfono no tenga el número.
  final bool onServer;

  AppUser asServerAccount() =>
      AppUser(id: id, email: email, profile: profile, isAdmin: isAdmin, premiumUntil: premiumUntil, onServer: true);

  bool isPremiumAt(DateTime now) {
    final until = premiumUntil;
    return until != null && until.isAfter(now);
  }

  /// Ve el contenido VIP de la app: VIP vigente o admin. (Desde 2026-12-10
  /// los tutoriales no tienen video; la guía con IA la habilita el servidor.)
  bool canSeePremiumAt(DateTime now) => isAdmin || isPremiumAt(now);

  /// Cuenta de antes de pedir DNI (o sin fecha de nacimiento): al entrar
  /// tiene que completarlos ([IAuthRepository.completeIdentity]).
  bool get needsIdentity => !onServer && (profile.dni == null || profile.birthDate == null);
}

/// Quién puede ser admin sin servidor (docs/compliance/LEGAL_MATRIX.md, H1).
///
/// En un build de tienda la primera cuenta de cada teléfono sería admin: vería
/// el contenido VIP sin pagar. Por eso el admin local
/// solo existe en debug y profile (medir en el E20) o con
/// `--dart-define=LOCAL_ADMIN=true` en un build interno. Cuando haya
/// servidor, el rol vuelve a decidirlo el servidor.
abstract final class LocalAdminPolicy {
  static const bool enabled =
      bool.fromEnvironment('LOCAL_ADMIN', defaultValue: !bool.fromEnvironment('dart.vm.product'));
}

/// Por qué falló una operación de la cuenta.
enum AuthFailure {
  invalidEmail,

  /// No cumple [AuthRules.isStrongEnough].
  weakPassword,
  emailInUse,

  /// Email o contraseña incorrectos (no se distingue cuál, a propósito).
  wrongCredentials,
  notSignedIn,

  /// El DNI no tiene 7 u 8 dígitos.
  invalidDni,

  /// Otra cuenta (en este teléfono o en otro) ya usa ese DNI.
  dniTaken,

  /// Sin conexión: el DNI se comprueba en el servidor.
  identityOffline,

  /// El servidor no pudo comprobar el DNI.
  identityUnavailable,

  /// Falta la fecha de nacimiento.
  missingBirthDate,

  /// Email y contraseña son de una cuenta local de antes del servidor: hay
  /// que pasarla al servidor ([IAccountMigration] en auth_server.dart).
  migrationRequired,

  /// Menor que la edad mínima que exige el servidor.
  tooYoung,

  /// Sin conexión con el servidor de cuentas.
  offline,

  /// El servidor no respondió o rechazó el pedido sin motivo útil.
  unavailable,

  /// Demasiados intentos seguidos: esperar un rato.
  rateLimited,

  /// La sesión del servidor venció o se cerró: hay que volver a entrar.
  sessionExpired,
}

/// Una operación de la cuenta que no devuelve [AuthFailure] (por ejemplo,
/// [IAuthRepository.deleteAccount]) falló por este motivo.
final class AuthFailureException implements Exception {
  const AuthFailureException(this.failure);

  final AuthFailure failure;

  @override
  String toString() => 'AuthFailureException(${failure.name})';
}

/// Las mismas reglas que el servidor (shared/contracts.ts de la web): si
/// cambian allá, cambian acá.
abstract final class AuthRules {
  static const int minPasswordLength = 10;
  static const int maxPasswordLength = 128;
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _letter = RegExp('[A-Za-z]');
  static final RegExp _digit = RegExp('[0-9]');

  /// Email normalizado: sin espacios alrededor y en minúsculas.
  static String normalizeEmail(String email) => email.trim().toLowerCase();

  static bool isValidEmail(String email) => _email.hasMatch(normalizeEmail(email));

  /// 10 a 128 caracteres, con letras y números (larga antes que "compleja").
  static bool isStrongEnough(String password) =>
      password.length >= minPasswordLength &&
      password.length <= maxPasswordLength &&
      _letter.hasMatch(password) &&
      _digit.hasMatch(password);
}

abstract interface class IAuthRepository {
  /// Usuario con sesión abierta (el último leído); null sin sesión.
  AppUser? get currentUser;

  /// Cambios del usuario con sesión (perfil, VIP, cierre de sesión).
  Stream<AppUser?> watchCurrentUser();

  /// Lee la sesión guardada al arrancar.
  Future<AppUser?> restoreSession();

  /// Crea la cuenta y abre sesión. null si salió bien. [UserProfile.dni] es
  /// obligatorio y se reserva en el servidor antes de crear la cuenta.
  Future<AuthFailure?> signUp({required String email, required String password, required UserProfile profile});

  /// Para cuentas sin DNI o sin fecha ([AppUser.needsIdentity]): reserva el DNI
  /// y guarda los dos. Si la cuenta ya tenía DNI, no lo cambia.
  Future<AuthFailure?> completeIdentity({required String dni, required DateTime birthDate});

  /// null si salió bien.
  Future<AuthFailure?> signIn({required String email, required String password});

  Future<void> signOut();

  /// Pide la contraseña actual. null si salió bien.
  Future<AuthFailure?> changePassword({required String current, required String next});

  Future<AuthFailure?> updateProfile(UserProfile profile);

  /// Guarda el vencimiento del VIP que informó el servidor.
  Future<void> setPremiumUntil(DateTime? until);

  /// Trae del servidor la cuenta (VIP incluido) y la guarda. Sin servidor o
  /// sin red no cambia nada; nunca lanza.
  Future<void> syncAccount();

  /// Borra la cuenta y sus datos de la base en una transacción (sesión,
  /// guardados, Mis looks, borradores del Studio; los looks que publicó
  /// quedan sin autor) y cierra la sesión. Con cuentas en el servidor, antes
  /// la borra allá (libera el DNI) y pide [password]; si eso falla lanza
  /// [AuthFailureException] y no borra nada. La foto de perfil es un archivo:
  /// la borra quien llama (ProfilePhotoStore.deleteAllFor).
  Future<void> deleteAccount({String? password});
}
