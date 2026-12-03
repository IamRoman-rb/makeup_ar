import 'dart:async';

import 'package:ar_makeup_app/features/ar/domain/makeup_recipe.dart';
import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/my_looks/domain/ai_look.dart';
import 'package:ar_makeup_app/features/my_looks/presentation/my_looks_screen.dart';
import 'package:ar_makeup_app/features/studio/domain/recipe_generator.dart';
import 'package:ar_makeup_app/features/vip/domain/ai_access.dart';
import 'package:ar_makeup_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final class FakeGenerator implements IRecipeGenerator {
  FakeGenerator(this.result);

  GenerationResult result;
  final List<String> prompts = [];

  @override
  Future<GenerationResult> generate({required String prompt, required String locale}) async {
    prompts.add(prompt);
    return result;
  }

  @override
  Future<GenerationResult> remix({required MakeupRecipe base, required String instruction, required String locale}) async =>
      result;
}

/// Repositorio en memoria que se comporta como el servidor: tope y stream.
final class MemoryAiLooks implements IAiLookRepository {
  MemoryAiLooks({this.max = AiLookLimits.maxSaved});

  final int max;
  final List<AiLook> looks = [];
  final _controller = StreamController<List<AiLook>>.broadcast();
  var _next = 0;

  @override
  Stream<List<AiLook>> watch() async* {
    yield List.of(looks);
    yield* _controller.stream;
  }

  @override
  Future<AiLookFailure?> save(MakeupRecipe recipe, {AiLookSource source = AiLookSource.prompt}) async {
    if (looks.length >= max) return AiLookFailure.full;
    looks.insert(0, AiLook(id: 'l${_next++}', recipe: recipe));
    _controller.add(List.of(looks));
    return null;
  }

  @override
  Future<AiLookFailure?> delete(String id) async {
    final before = looks.length;
    looks.removeWhere((l) => l.id == id);
    _controller.add(List.of(looks));
    return looks.length < before ? null : AiLookFailure.notFound;
  }
}

final class FakeAccount implements IAiAccountService {
  FakeAccount(this.account);

  AiAccount? account;
  int calls = 0;

  @override
  Future<AiAccount?> fetch() async {
    calls++;
    return account;
  }
}

AiAccount account({bool vip = true, bool admin = false, int? left = 2}) => AiAccount(
      vip: vip,
      admin: admin,
      recipesLeftThisWeek: left,
      recipeWeeklyQuota: 2,
      coachLeftToday: 20,
      coachDailyQuota: 20,
    );

MakeupRecipe preset(String id) => RecipePresets.byId(id).recipe;

void main() {
  late FakeGenerator generator;
  late MemoryAiLooks repository;
  late List<MakeupRecipe> tried;

  Future<void> pump(WidgetTester tester, {IAiAccountService? accountService, Future<void> Function()? paywall}) async {
    tried = [];
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MyLooksScreen(
        repository: repository,
        generator: generator,
        onTryOn: tried.add,
        locale: 'es',
        account: accountService,
        onOpenPaywall: paywall,
      ),
    ));
    await tester.pumpAndSettle();
  }

  setUp(() {
    generator = FakeGenerator(GenerationResult(variants: [preset('classic_red'), preset('fresh_pink')]));
    repository = MemoryAiLooks();
  });

  testWidgets('generar, probar y guardar una variante', (tester) async {
    await pump(tester);
    expect(find.text('Todavía no guardaste looks con IA.'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('ai-prompt')), 'labios rojos');
    await tester.tap(find.byKey(const ValueKey('ai-generate')));
    await tester.pumpAndSettle();
    expect(generator.prompts, ['labios rojos']);
    final red = preset('classic_red');
    expect(find.text(red.name), findsOneWidget);

    await tester.tap(find.text('Probar').first);
    expect(tried.single.name, red.name);

    await tester.tap(find.byTooltip('Guardar').first);
    await tester.pumpAndSettle();
    expect(repository.looks.single.recipe.name, red.name);
    expect(find.text('Guardado en tus looks'), findsOneWidget);
    expect(find.byKey(const ValueKey('saved-l0')), findsOneWidget);
  });

  testWidgets('sin variantes de la IA: sugiere el preset y avisa', (tester) async {
    generator.result = GenerationResult(
      variants: const [],
      failure: GenerationFailure.unavailable,
      fallback: preset('fresh_pink'),
    );
    await pump(tester);
    await tester.enterText(find.byKey(const ValueKey('ai-prompt')), 'algo rosado');
    await tester.tap(find.byKey(const ValueKey('ai-generate')));
    await tester.pumpAndSettle();
    expect(find.text('Sugerencia'), findsOneWidget);
    expect(find.text('La IA no respondió: te sugerimos un look parecido.'), findsOneWidget);
    expect(find.text(preset('fresh_pink').name), findsOneWidget);
  });

  testWidgets('cuota semanal agotada: mensaje con el límite', (tester) async {
    generator.result = GenerationResult(variants: const [], failure: GenerationFailure.quotaExhausted);
    await pump(tester);
    expect(find.text('Hasta ${AiLookLimits.weeklyGenerations} por semana con el VIP'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('ai-prompt')), 'rojo');
    await tester.tap(find.byKey(const ValueKey('ai-generate')));
    await tester.pumpAndSettle();
    expect(find.textContaining('tus ${AiLookLimits.weeklyGenerations} looks con IA de esta semana'), findsOneWidget);
  });

  testWidgets('VIP: muestra cuántos quedan y se actualiza después de crear', (tester) async {
    final service = FakeAccount(account(left: 2));
    await pump(tester, accountService: service);
    expect(find.text('Te quedan 2 de 2 esta semana'), findsOneWidget);
    service.account = account(left: 1);
    await tester.enterText(find.byKey(const ValueKey('ai-prompt')), 'rojo');
    await tester.tap(find.byKey(const ValueKey('ai-generate')));
    await tester.pumpAndSettle();
    expect(find.text('Te quedan 1 de 2 esta semana'), findsOneWidget);
    expect(service.calls, 2);
  });

  testWidgets('admin: sin límite', (tester) async {
    await pump(tester, accountService: FakeAccount(account(vip: false, admin: true, left: null)));
    expect(find.text('Sin límite (admin)'), findsOneWidget);
  });

  testWidgets('sin VIP: el botón abre el paywall y al volver se puede crear', (tester) async {
    final service = FakeAccount(account(vip: false, left: 0));
    var opened = 0;
    await pump(tester, accountService: service, paywall: () async {
      opened++;
      service.account = account(left: 2);
    });
    expect(find.text('Crear looks con IA es parte del VIP.'), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-generate')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('ai-become-vip')));
    await tester.pumpAndSettle();
    expect(opened, 1);
    expect(find.byKey(const ValueKey('ai-generate')), findsOneWidget);
    expect(find.text('Te quedan 2 de 2 esta semana'), findsOneWidget);
  });

  testWidgets('el servidor dice que no es VIP: ofrece el paywall', (tester) async {
    generator.result = GenerationResult(
      variants: const [],
      failure: GenerationFailure.notVip,
      fallback: preset('fresh_pink'),
    );
    await pump(tester, paywall: () async {});
    await tester.enterText(find.byKey(const ValueKey('ai-prompt')), 'rojo');
    await tester.tap(find.byKey(const ValueKey('ai-generate')));
    await tester.pumpAndSettle();
    expect(find.text('Crear looks con IA es parte del VIP.'), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-become-vip')), findsOneWidget);
  });

  testWidgets('pedido vacío no llama a la IA', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('ai-generate')));
    await tester.pumpAndSettle();
    expect(generator.prompts, isEmpty);
    expect(find.byKey(const ValueKey('ai-message')), findsOneWidget);
  });

  testWidgets('tope de guardados: avisa', (tester) async {
    repository = MemoryAiLooks(max: 0);
    await pump(tester);
    await tester.enterText(find.byKey(const ValueKey('ai-prompt')), 'rojo');
    await tester.tap(find.byKey(const ValueKey('ai-generate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Guardar').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Borrá uno para guardar otro'), findsOneWidget);
  });

  testWidgets('guardados: tocar prueba en AR y borrar pide confirmación', (tester) async {
    await repository.save(preset('classic_red'));
    await pump(tester);
    await tester.tap(find.byKey(const ValueKey('saved-l0')));
    expect(tried.single.name, preset('classic_red').name);

    await tester.tap(find.byTooltip('Borrar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Borrar'));
    await tester.pumpAndSettle();
    expect(repository.looks, isEmpty);
    expect(find.text('Todavía no guardaste looks con IA.'), findsOneWidget);
  });
}
