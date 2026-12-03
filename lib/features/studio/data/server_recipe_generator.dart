import 'package:flutter/foundation.dart';

import '../../../shared/data/ai_server_client.dart';
import '../../ar/domain/makeup_recipe.dart';
import '../../ar/domain/recipe_validator.dart';
import '../domain/prompt_fallback.dart';
import '../domain/recipe_generator.dart';

/// [IRecipeGenerator] con Claude a través del servidor de IA
/// (`POST /v1/recipes`). El servidor verifica el VIP y la cuota, llama a
/// Claude y valida; la app vuelve a validar cada variante (nunca se confía en
/// lo que llega por red) y, si no hubo ninguna, ofrece el preset local.
final class ServerRecipeGenerator implements IRecipeGenerator {
  ServerRecipeGenerator(this._client, this._userId);

  final AiServerClient _client;
  final String? Function() _userId;

  /// Claude con esfuerzo medio puede tardar con tres recetas completas.
  static const Duration timeout = Duration(seconds: 150);

  @override
  Future<GenerationResult> generate({required String prompt, required String locale}) => _request(
        {'kind': 'prompt', 'text': prompt.trim(), 'locale': locale},
        fallback: () => PromptFallback.recipeFor(prompt),
      );

  @override
  Future<GenerationResult> remix({required MakeupRecipe base, required String instruction, required String locale}) =>
      _request({'kind': 'remix', 'text': instruction.trim(), 'locale': locale, 'baseRecipe': base.toJson()});

  Future<GenerationResult> _request(Map<String, Object?> body, {MakeupRecipe Function()? fallback}) async {
    final userId = _userId();
    if (userId == null) {
      return GenerationResult(variants: const [], failure: GenerationFailure.unauthenticated, fallback: fallback?.call());
    }
    final Map<String, Object?> json;
    try {
      json = await _client.post('/v1/recipes', {...body, 'userId': userId}, timeout: timeout);
    } on AiServerException catch (e) {
      debugPrint('AI_SERVER recipes: ${e.error.name}');
      return GenerationResult(variants: const [], failure: failureFor(e.error), fallback: fallback?.call());
    }
    final raw = json['variants'];
    const validator = RecipeValidator();
    final variants = <MakeupRecipe>[];
    var discarded = 0;
    if (raw is List) {
      for (final item in raw.take(3)) {
        final recipe = validator.validate(item).recipe;
        if (recipe == null) {
          discarded++;
        } else {
          variants.add(recipe);
        }
      }
    }
    final model = json['model'];
    final requestId = json['requestId'];
    return GenerationResult(
      variants: variants,
      failure: variants.isEmpty ? GenerationFailure.noValidVariants : null,
      fallback: variants.isEmpty ? fallback?.call() : null,
      discarded: discarded,
      model: model is String ? model : null,
      requestId: requestId is String ? requestId : null,
    );
  }

  @visibleForTesting
  static GenerationFailure failureFor(AiServerError error) => switch (error) {
        AiServerError.notVip => GenerationFailure.notVip,
        AiServerError.quotaExhausted => GenerationFailure.quotaExhausted,
        AiServerError.invalidInput => GenerationFailure.invalidInput,
        AiServerError.noValidVariants || AiServerError.refused => GenerationFailure.noValidVariants,
        AiServerError.unavailable || AiServerError.offline => GenerationFailure.unavailable,
        AiServerError.unknown => GenerationFailure.unknown,
      };
}
