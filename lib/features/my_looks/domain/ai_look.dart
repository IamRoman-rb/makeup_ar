/// Looks que los usuarios crearon con IA en la app ("Mis looks"). La creación
/// de filtros pasó al servidor (docs/ar_engine/CATALOG_API.md): la app ya no
/// crea looks nuevos, pero los guardados siguen en la base local para la
/// exportación de datos y el borrado de la cuenta. Dominio puro.
library;

import '../../ar/domain/makeup_recipe.dart';
import '../../ar/domain/recipe_validator.dart';

/// Límites de "Mis looks".
abstract final class AiLookLimits {
  /// Looks guardados por usuario (MAX_AI_LOOKS).
  static const int maxSaved = 30;
}

final class AiLook {
  const AiLook({required this.id, required this.recipe, this.createdAt});

  final String id;
  final MakeupRecipe recipe;
  final DateTime? createdAt;

  /// null si la receta no valida (rota o de un esquema más nuevo): se omite.
  static AiLook? fromMap(String id, Map<String, Object?> data, {DateTime? createdAt}) {
    final recipe = const RecipeValidator().validate(data['recipe']).recipe;
    if (recipe == null) return null;
    return AiLook(id: id, recipe: recipe, createdAt: createdAt);
  }
}

/// Por qué no se pudo guardar o borrar.
enum AiLookFailure {
  unauthenticated,

  /// Ya hay [AiLookLimits.maxSaved] looks guardados.
  full,

  /// El servidor rechazó la receta.
  invalid,

  /// El look ya no existe.
  notFound,

  /// App Check rechazó la app.
  appCheck,

  /// Sin red o el servidor no respondió.
  unavailable,
  unknown;

  /// Códigos de HttpsError de functions/src/aiLooks.ts.
  static AiLookFailure fromCode(String code) => switch (code) {
        'unauthenticated' => unauthenticated,
        'resource-exhausted' => full,
        'invalid-argument' => invalid,
        'not-found' => notFound,
        'failed-precondition' => appCheck,
        'unavailable' || 'deadline-exceeded' => unavailable,
        _ => unknown,
      };
}

/// De dónde vino la receta que se guarda (source.type en el servidor).
enum AiLookSource {
  prompt('prompt'),
  remix('remix');

  const AiLookSource(this.wireName);
  final String wireName;
}

abstract interface class IAiLookRepository {
  /// Los looks del usuario, del más nuevo al más viejo.
  Stream<List<AiLook>> watch();

  /// null si se guardó.
  Future<AiLookFailure?> save(MakeupRecipe recipe, {AiLookSource source = AiLookSource.prompt});

  /// null si se borró.
  Future<AiLookFailure?> delete(String id);
}

/// Colores de muestra de una receta (labios, rubor, primera sombra, iris), sin repetir.
List<RecipeColor> swatchesOf(MakeupRecipe recipe) {
  final colors = <RecipeColor>[
    ?recipe.lips?.color,
    ?recipe.cheeks?.color,
    ?recipe.eyes?.shadow?.firstOrNull?.color,
    ?recipe.eyes?.liner?.color,
    ?recipe.eyes?.iris?.color,
    ?recipe.skin?.foundation?.color,
  ];
  final seen = <int>{};
  return [for (final c in colors) if (seen.add(c.toHex().hashCode)) c];
}
