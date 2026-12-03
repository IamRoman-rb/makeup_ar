import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/studio/data/server_recipe_generator.dart';
import 'package:ar_makeup_app/features/studio/domain/recipe_generator.dart';
import 'package:ar_makeup_app/shared/data/ai_server_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final red = RecipePresets.byId('classic_red').recipe;
  late List<Map<String, Object?>?> bodies;

  ServerRecipeGenerator generator(AiHttpResponse response, {String? userId = 'user-0001'}) {
    bodies = [];
    final client = AiServerClient(Uri.parse('http://127.0.0.1:8787'), transport: (method, uri, {body, required timeout}) async {
      bodies.add(body);
      return response;
    });
    return ServerRecipeGenerator(client, () => userId);
  }

  test('manda el pedido con el usuario y valida cada variante en la app', () async {
    final g = generator(AiHttpResponse(200, {
      'variants': [red.toJson(), {'schema': 'roto'}, red.toJson()],
      'model': 'claude-opus-5-5',
      'requestId': 'r1',
    }));
    final result = await g.generate(prompt: '  labios rojos ', locale: 'es');
    expect(bodies.single, {'kind': 'prompt', 'text': 'labios rojos', 'locale': 'es', 'userId': 'user-0001'});
    expect(result.variants, hasLength(2));
    expect(result.discarded, 1);
    expect(result.model, 'claude-opus-5-5');
    expect(result.failure, isNull);
  });

  test('remix manda la receta base', () async {
    final g = generator(AiHttpResponse(200, {'variants': [red.toJson()]}));
    await g.remix(base: red, instruction: 'más natural', locale: 'es');
    expect(bodies.single?['kind'], 'remix');
    expect(bodies.single?['baseRecipe'], red.toJson());
  });

  test('sin VIP, sin cupo o sin red: falla tipada y el preset local', () async {
    final notVip = await generator(const AiHttpResponse(402, {'error': 'not_vip'})).generate(prompt: 'rojo', locale: 'es');
    expect(notVip.failure, GenerationFailure.notVip);
    expect(notVip.fallback, isNotNull);
    final quota = await generator(const AiHttpResponse(429, {'error': 'quota_exhausted'})).generate(prompt: 'rojo', locale: 'es');
    expect(quota.failure, GenerationFailure.quotaExhausted);
    final none = await generator(const AiHttpResponse(200, {'variants': []})).generate(prompt: 'rojo', locale: 'es');
    expect(none.failure, GenerationFailure.noValidVariants);
    expect(none.fallback, isNotNull);
  });

  test('sin sesión no llama al servidor', () async {
    final g = generator(const AiHttpResponse(200, {}), userId: null);
    final result = await g.generate(prompt: 'rojo', locale: 'es');
    expect(result.failure, GenerationFailure.unauthenticated);
    expect(bodies, isEmpty);
  });

  test('mapeo de errores', () {
    expect(ServerRecipeGenerator.failureFor(AiServerError.offline), GenerationFailure.unavailable);
    expect(ServerRecipeGenerator.failureFor(AiServerError.refused), GenerationFailure.noValidVariants);
    expect(ServerRecipeGenerator.failureFor(AiServerError.invalidInput), GenerationFailure.invalidInput);
  });
}
