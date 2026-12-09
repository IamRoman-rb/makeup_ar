import 'package:ar_makeup_app/features/auth/domain/dni.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('acepta los formatos habituales y guarda solo dígitos', () {
    for (final input in ['12.345.678', '12345678', ' 12 345 678 ', '12-345-678', '1.234.567', '01234567']) {
      expect(Dni.tryParse(input), isNotNull, reason: input);
    }
    expect(Dni.tryParse('12.345.678')?.digits, '12345678');
    expect(Dni.tryParse('01234567')?.digits, '1234567');
  });

  test('rechaza lo que no puede ser un DNI', () {
    for (final input in ['', '   ', '123456', '123456789', '12AB5678', '0000000', '12,345,678', '+12345678']) {
      expect(Dni.tryParse(input), isNull, reason: input);
    }
  });

  test('con puntos y enmascarado', () {
    final dni = Dni.tryParse('30123456');
    expect(dni?.formatted, '30.123.456');
    expect(dni?.masked, '**.***.456');
    expect(Dni.tryParse('1234567')?.formatted, '1.234.567');
    expect(Dni.tryParse('1234567')?.masked, '*.***.567');
  });

  test('toString no muestra el número completo', () {
    expect('${Dni.tryParse('30123456')}', isNot(contains('30123')));
  });

  test('igualdad por dígitos', () {
    expect(Dni.tryParse('30.123.456'), Dni.tryParse('30123456'));
  });
}
