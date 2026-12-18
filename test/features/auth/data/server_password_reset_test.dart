import 'package:ar_makeup_app/features/auth/data/server_password_reset.dart';
import 'package:ar_makeup_app/features/auth/domain/auth_server.dart';
import 'package:ar_makeup_app/features/auth/domain/password_reset.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_auth_server.dart';

void main() {
  late FakeAuthServer server;
  late ServerPasswordReset reset;

  setUp(() {
    server = FakeAuthServer();
    server.seed(id: 'u1', email: 'ana@mail.com', password: 'vieja-clave-123');
    reset = ServerPasswordReset(server);
  });

  test('pide el código y cambia la contraseña con él', () async {
    expect(await reset.requestCode(email: ' Ana@Mail.com ', locale: 'pt'), isNull);
    expect(server.lastResetLocale, 'pt');
    final code = server.resetCodes['ana@mail.com'];
    expect(code, isNotNull);

    expect(await reset.resetPassword(email: 'ana@mail.com', code: ' ${code ?? ''} ', newPassword: 'nueva-clave-456'), isNull);
    expect(server.accounts['u1']?.password, 'nueva-clave-456');
  });

  test('no dice si la cuenta existe', () async {
    expect(await reset.requestCode(email: 'nadie@mail.com', locale: 'es'), isNull);
    expect(server.resetCodes, isEmpty);
  });

  test('idioma desconocido: el mail sale en español', () async {
    await reset.requestCode(email: 'ana@mail.com', locale: 'de');
    expect(server.lastResetLocale, 'es');
  });

  test('valida antes de llamar al servidor (no gasta intentos del código)', () async {
    expect(await reset.requestCode(email: 'no-es-mail', locale: 'es'), PasswordResetFailure.invalidEmail);
    expect(await reset.resetPassword(email: 'ana@mail.com', code: '12a', newPassword: 'nueva-clave-456'), PasswordResetFailure.malformedCode);
    expect(await reset.resetPassword(email: 'ana@mail.com', code: '123456', newPassword: 'corta'), PasswordResetFailure.weakPassword);
    expect(server.calls, isEmpty);
  });

  test('código equivocado y errores del servidor', () async {
    await reset.requestCode(email: 'ana@mail.com', locale: 'es');
    expect(await reset.resetPassword(email: 'ana@mail.com', code: '000000', newPassword: 'nueva-clave-456'), PasswordResetFailure.invalidCode);

    server.failAll = AuthServerError.offline;
    expect(await reset.requestCode(email: 'ana@mail.com', locale: 'es'), PasswordResetFailure.offline);
    server.failAll = AuthServerError.rateLimited;
    expect(await reset.requestCode(email: 'ana@mail.com', locale: 'es'), PasswordResetFailure.rateLimited);
    server.failAll = AuthServerError.unavailable;
    expect(await reset.requestCode(email: 'ana@mail.com', locale: 'es'), PasswordResetFailure.unavailable);
  });

  test('reglas del código', () {
    expect(PasswordResetRules.isValidCode('123456'), isTrue);
    expect(PasswordResetRules.isValidCode('123 456'), isTrue);
    expect(PasswordResetRules.isValidCode('12345'), isFalse);
    expect(PasswordResetRules.isValidCode('12345a'), isFalse);
  });
}
