import 'dart:convert';

import 'package:ar_makeup_app/features/ar/domain/makeup_recipe.dart';
import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/catalog/data/catalog_seed.dart';
import 'package:ar_makeup_app/features/catalog/data/drift_catalog_repository.dart';
import 'package:ar_makeup_app/features/catalog/data/drift_catalog_sync.dart';
import 'package:ar_makeup_app/features/catalog/domain/catalog_sync.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Servidor falso: devuelve lo que se le carga y anota los `since`.
final class _FakeRemote implements ICatalogRemote {
  CatalogChanges next = const CatalogChanges(version: 0);
  CatalogRemoteException? fail;
  final List<int> sinces = [];

  @override
  Future<CatalogChanges> changes({required int since}) async {
    sinces.add(since);
    final error = fail;
    if (error != null) throw error;
    return next;
  }

  @override
  String? imageUrl(String? thumbnailUrl) => thumbnailUrl == null ? null : 'https://glamur.test$thumbnailUrl';
}

RemoteCatalogItem _item(
  String id, {
  int version = 1,
  bool vipOnly = false,
  String category = 'Night',
  Map<String, Object?>? recipe,
  Map<String, String> names = const {'es': 'Nocturno', 'en': 'Night out'},
  String? thumbnail = '/thumbs/x.webp',
  int? minEngine,
}) =>
    RemoteCatalogItem(
      id: id,
      names: names,
      category: category,
      vipOnly: vipOnly,
      recipe: recipe ?? RecipePresets.all.last.recipe.toJson(),
      thumbnailUrl: thumbnail,
      updatedAt: DateTime.utc(2026, 12, 10, 12),
      version: version,
      minEngine: minEngine,
    );

void main() {
  late AppDatabase db;
  late _FakeRemote remote;
  late DriftCatalogSync sync;
  late DriftCatalogRepository catalog;
  final presetId = CatalogSeed.idFor(RecipePresets.all.first.id);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory(), seed: CatalogSeed.insertPresets);
    remote = _FakeRemote();
    sync = DriftCatalogSync(db, remote, clock: () => DateTime.utc(2026, 12, 10, 15));
    catalog = DriftCatalogRepository(db);
  });
  tearDown(() => db.close());

  test('la primera vez pide todo (since=0) y guarda la versión', () async {
    remote.next = CatalogChanges(version: 11, items: [_item('look-nuevo', version: 11)]);
    final report = await sync.sync();
    expect((report.version, report.applied, report.rejected, report.deleted, report.fullReset), (11, 1, 0, 0, false));
    expect(remote.sinces, [0]);
    expect(await sync.storedVersion(), 11);
    remote.next = const CatalogChanges(version: 11);
    await sync.sync();
    expect(remote.sinces, [0, 11], reason: 'después, solo los cambios');
  });

  test('un look nuevo del servidor: nombres por idioma, VIP, portada absoluta y después de los presets', () async {
    remote.next = CatalogChanges(version: 3, items: [_item('look-nuevo', vipOnly: true)]);
    await sync.sync();
    final look = await catalog.look('look-nuevo');
    expect(look?.nameFor('en'), 'Night out');
    expect(look?.nameFor('fr'), 'Nocturno', reason: 'sin francés, español');
    expect(look?.vipOnly, isTrue);
    expect(look?.image, 'https://glamur.test/thumbs/x.webp');
    expect(look?.recipe, isNotNull);
    expect(look?.steps, isEmpty);
    final ids = (await catalog.watchLooks().first).map((l) => l.id).toList();
    expect(ids.last, 'look-nuevo');
    final row = await (db.select(db.looks)..where((l) => l.id.equals('look-nuevo'))).getSingle();
    expect((row.remoteVersion, row.dirty), (1, false));
  });

  test('un preset: el servidor gana, pero quedan su portada empaquetada, su tutorial y su lugar', () async {
    final before = await (db.select(db.looks)..where((l) => l.id.equals(presetId))).getSingle();
    final recipe = RecipePresets.all.last.recipe.toJson();
    remote.next = CatalogChanges(version: 5, items: [
      _item(presetId, version: 5, category: 'Day', recipe: recipe, names: const {'es': 'Champán', 'fr': 'Champagne'}),
    ]);
    await sync.sync();
    final row = await (db.select(db.looks)..where((l) => l.id.equals(presetId))).getSingle();
    expect(row.name, 'Champán');
    expect((jsonDecode(row.recipe ?? '{}') as Map)['name'], RecipePresets.all.last.recipe.name);
    expect(row.image, before.image);
    expect(row.steps, before.steps);
    expect(row.sortOrder, before.sortOrder);
    expect(row.createdAt, before.createdAt);
    expect(row.remoteVersion, 5);
    expect((await catalog.look(presetId))?.nameFor('fr'), 'Champagne');
  });

  test('una receta que no valida o pide un motor más nuevo se ignora y queda la anterior', () async {
    final before = await (db.select(db.looks)..where((l) => l.id.equals(presetId))).getSingle();
    remote.next = CatalogChanges(version: 7, skipped: 1, items: [
      _item(presetId, version: 6, recipe: const {'schema': 'makeup-recipe/2', 'lips': 'rojo'}),
      _item('look-futuro', version: 7, minEngine: kMakeupEngineVersion + 1),
    ]);
    final report = await sync.sync();
    expect((report.applied, report.rejected), (0, 3));
    final row = await (db.select(db.looks)..where((l) => l.id.equals(presetId))).getSingle();
    expect((row.recipe, row.remoteVersion), (before.recipe, null));
    expect(await catalog.look('look-futuro'), isNull);
    expect(await sync.storedVersion(), 7);
  });

  test('deleted: lápida sin tocar los guardados; si vuelve, revive', () async {
    await db.into(db.users).insert(UsersCompanion.insert(
          id: 'ana',
          email: 'ana@mail.com',
          passwordHash: 'h',
          passwordSalt: 's',
          passwordIterations: 1,
          name: 'Ana',
          createdAt: 1,
          updatedAt: 1,
        ));
    await db.into(db.savedLooks).insert(SavedLooksCompanion.insert(userId: 'ana', lookId: presetId, createdAt: 1, updatedAt: 1));
    remote.next = CatalogChanges(version: 2, deleted: [presetId, 'no-existe']);
    expect((await sync.sync()).deleted, 1);
    expect(await catalog.look(presetId), isNull);
    expect((await db.select(db.savedLooks).get()).single.deletedAt, isNull);
    remote.next = CatalogChanges(version: 3, items: [_item(presetId, version: 3)]);
    await sync.sync();
    expect(await catalog.look(presetId), isNotNull);
  });

  test('servidor con versión menor (otra base): reemplaza lo que vino del servidor, los presets locales quedan', () async {
    remote.next = CatalogChanges(version: 20, items: [_item('look-a', version: 19), _item('look-b', version: 20)]);
    await sync.sync();
    remote.next = CatalogChanges(version: 4, items: [_item('look-b', version: 4)]);
    final report = await sync.sync();
    expect(remote.sinces, [0, 20]);
    expect((report.fullReset, report.deleted, report.version), (true, 1, 4));
    expect(await catalog.look('look-a'), isNull);
    expect(await catalog.look('look-b'), isNotNull);
    expect(await catalog.look(presetId), isNotNull, reason: 'nunca vino del servidor');
    expect(await sync.storedVersion(), 4);
  });

  test('sin red: lanza y la base queda como estaba', () async {
    remote.fail = const CatalogRemoteException(CatalogRemoteError.offline);
    final before = await db.select(db.looks).get();
    await expectLater(sync.sync(), throwsA(isA<CatalogRemoteException>()));
    expect(await db.select(db.looks).get(), before);
    expect(await sync.storedVersion(), 0);
  });

  test('un look borrado localmente que llega del servidor vuelve a mostrarse', () async {
    await (db.update(db.looks)..where((l) => l.id.equals(presetId))).write(const LooksCompanion(deletedAt: Value(1)));
    remote.next = CatalogChanges(version: 1, items: [_item(presetId)]);
    await sync.sync();
    expect(await catalog.look(presetId), isNotNull);
  });
}
