import 'package:flutter/foundation.dart';

import '../domain/app_user.dart';
import 'profile_photo_store.dart';

enum AccountDeletionResult {
  /// Se borró todo lo que la app guarda.
  deleted,

  /// La cuenta y la base se borraron, pero quedó algún archivo de foto.
  deletedWithLeftovers,

  /// No se borró nada (la base o el servidor fallaron): se puede reintentar.
  failed,

  /// Con cuentas en el servidor: la contraseña no es. No se borró nada.
  wrongPassword,

  /// Con cuentas en el servidor: sin conexión. No se borró nada.
  offline,
  notSignedIn,
}

/// Borrado de la cuenta en todo lo que la app alcanza (Ley 25.326 art. 16;
/// App Store 5.1.1(v); política de borrado de cuentas de Google Play):
///
/// 1. La cuenta ([IAuthRepository.deleteAccount]): con servidor, primero
///    allá (pide la contraseña y libera el DNI); después la base, en una
///    transacción. Si algo falla, no se borró nada y se puede reintentar.
/// 2. Las fotos de perfil del usuario (todas, también restos de cambios
///    anteriores).
///
/// La app no vende nada: el VIP vigente se pierde con la cuenta.
final class AccountDeletion {
  AccountDeletion({required this.auth, required this.photos});

  final IAuthRepository auth;
  final ProfilePhotoStore photos;

  /// [password]: la pide el servidor (sin servidor no se usa).
  Future<AccountDeletionResult> run({String? password}) async {
    final user = auth.currentUser;
    if (user == null) return AccountDeletionResult.notSignedIn;
    try {
      await auth.deleteAccount(password: password);
    } on AuthFailureException catch (e) {
      return switch (e.failure) {
        AuthFailure.wrongCredentials => AccountDeletionResult.wrongPassword,
        AuthFailure.offline => AccountDeletionResult.offline,
        _ => AccountDeletionResult.failed,
      };
    } catch (e) {
      debugPrint('Borrado de cuenta falló (${e.runtimeType})');
      return AccountDeletionResult.failed;
    }

    var leftovers = false;
    try {
      await photos.deleteAllFor(user.id);
    } catch (e) {
      debugPrint('Fotos de perfil sin borrar (${e.runtimeType})');
      leftovers = true;
    }
    return leftovers ? AccountDeletionResult.deletedWithLeftovers : AccountDeletionResult.deleted;
  }
}
