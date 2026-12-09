import 'dni.dart';

/// Resultado de reservar un DNI para una cuenta.
enum DniClaim {
  /// Quedó reservado para esta cuenta (o ya lo estaba).
  ok,

  /// Otra cuenta ya lo usa.
  taken,

  /// Sin conexión con el servidor: no se puede comprobar.
  offline,

  /// El servidor no lo pudo comprobar (no configurado, error).
  unavailable,
}

/// Registro de DNI único entre teléfonos (server/: POST /v1/identity/dni).
/// El servidor guarda una huella (HMAC con un secreto suyo), no el número.
abstract interface class IIdentityRegistry {
  Future<DniClaim> claim({required String userId, required Dni dni});

  /// Libera el DNI de la cuenta al borrarla. Si falla no lanza: borrar la
  /// cuenta no puede depender de la red.
  Future<void> release(String userId);
}

/// Sin servidor (AI_SERVER_URL vacío, desarrollo y tests): el DNI es único
/// solo en este teléfono (índice único de la base).
final class LocalOnlyIdentityRegistry implements IIdentityRegistry {
  const LocalOnlyIdentityRegistry();

  @override
  Future<DniClaim> claim({required String userId, required Dni dni}) async => DniClaim.ok;

  @override
  Future<void> release(String userId) async {}
}
