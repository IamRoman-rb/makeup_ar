/// DNI argentino (docs/ar_engine/LOCAL_DB.md). Dominio puro.
///
/// Sirve para que una persona tenga una sola cuenta (no se repite ni en el
/// teléfono ni en el servidor). La edad sale de la fecha de nacimiento: el
/// número del DNI no tiene una relación confiable con el año.
library;

final class Dni {
  const Dni._(this.digits);

  /// Solo dígitos, 7 u 8, sin ceros a la izquierda.
  final String digits;

  static final RegExp _allowed = RegExp(r'^[0-9.\s-]+$');

  /// Acepta `12.345.678`, `12 345 678`, `12-345-678` o `12345678`. null si no
  /// es un DNI posible.
  static Dni? tryParse(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty || !_allowed.hasMatch(trimmed)) return null;
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '').replaceFirst(RegExp(r'^0+'), '');
    if (digits.length < 7 || digits.length > 8) return null;
    return Dni._(digits);
  }

  /// Con puntos: `12.345.678`.
  String get formatted {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  /// Solo los últimos 3 dígitos a la vista: `**.***.678`.
  String get masked {
    final f = formatted;
    final keep = f.length - 3;
    return f.substring(0, keep).replaceAll(RegExp(r'[0-9]'), '*') + f.substring(keep);
  }

  @override
  bool operator ==(Object other) => other is Dni && other.digits == digits;

  @override
  int get hashCode => digits.hashCode;

  @override
  String toString() => 'Dni($masked)';
}
