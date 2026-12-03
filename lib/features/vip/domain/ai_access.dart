/// La IA (crear filtros y preguntarle a la guía) es parte del VIP. Lo decide
/// el servidor, nunca la app: acá solo se muestra. Dart puro.
library;

/// Lo que el servidor dice de la persona.
final class AiAccount {
  const AiAccount({
    required this.vip,
    required this.admin,
    required this.recipesLeftThisWeek,
    required this.recipeWeeklyQuota,
    required this.coachLeftToday,
    required this.coachDailyQuota,
  });

  final bool vip;

  /// Admin: sin límite (los cupos restantes son null).
  final bool admin;

  /// Filtros con IA que le quedan esta semana; null = sin límite.
  final int? recipesLeftThisWeek;
  final int recipeWeeklyQuota;

  /// Preguntas a la guía que le quedan hoy; null = sin límite.
  final int? coachLeftToday;
  final int coachDailyQuota;

  /// Puede usar la IA.
  bool get allowed => vip || admin;

  /// null si el mapa no tiene la forma esperada.
  static AiAccount? fromJson(Map<String, Object?> json) {
    final vip = json['vip'];
    final admin = json['admin'];
    final recipeQuota = json['recipeWeeklyQuota'];
    final coachQuota = json['coachDailyQuota'];
    if (vip is! bool || admin is! bool || recipeQuota is! int || coachQuota is! int) return null;
    int? left(Object? value) => value is int && value >= 0 ? value : null;
    return AiAccount(
      vip: vip,
      admin: admin,
      recipesLeftThisWeek: left(json['recipesLeftThisWeek']),
      recipeWeeklyQuota: recipeQuota,
      coachLeftToday: left(json['coachLeftToday']),
      coachDailyQuota: coachQuota,
    );
  }
}

abstract interface class IAiAccountService {
  /// Estado de la persona que inició sesión. null si no hay servidor de IA,
  /// no hay sesión o no se pudo consultar (la pantalla sigue sin cupos).
  Future<AiAccount?> fetch();
}
