import 'dart:convert';
import 'dart:io';

import 'package:ar_makeup_app/features/ar/domain/recipe_presets.dart';
import 'package:ar_makeup_app/features/catalog/data/catalog_seed.dart';
import 'package:ar_makeup_app/features/catalog/data/drift_catalog_repository.dart';
import 'package:ar_makeup_app/shared/data/local_db/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../../helpers/old_schema.dart';

void main() {
  test('una base v3 (presets sin tutorial) pasa a v4 con el paso a paso', () async {
    final dir = Directory.systemTemp.createTempSync('makeup_db_v3');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/makeup_ar.sqlite');

    // Como quedó una base v3: presets sembrados sin pasos y uno guardado.
    final old = AppDatabase(NativeDatabase(file), seed: CatalogSeed.insertPresets);
    final id = CatalogSeed.idFor(RecipePresets.all.first.id);
    await old.update(old.looks).write(const LooksCompanion(steps: Value('[]'), createdAt: Value(7)));
    await old
        .into(old.users)
        .insert(
          UsersCompanion.insert(
            id: 'ana',
            email: 'ana@mail.com',
            passwordHash: 'h',
            passwordSalt: 's',
            passwordIterations: 1,
            name: 'Ana',
            createdAt: 1,
            updatedAt: 1,
          ),
        );
    await old
        .into(old.savedLooks)
        .insert(SavedLooksCompanion.insert(userId: 'ana', lookId: id, createdAt: 1, updatedAt: 1));
    await old.close();
    dropV5Schema(sqlite3.open(file.path))
      ..execute('PRAGMA user_version = 3')
      ..close();

    final db = AppDatabase(NativeDatabase(file), presetSync: CatalogSeed.syncPresets);
    addTearDown(db.close);
    for (final row in await db.select(db.looks).get()) {
      expect(jsonDecode(row.steps), isNotEmpty, reason: row.id);
      expect(row.createdAt, 7, reason: 'createdAt queda el de la primera siembra');
    }
    final look = await DriftCatalogRepository(db).look(id);
    expect(look?.steps.first.titleFor('en'), isNotEmpty);
    expect((await db.select(db.savedLooks).get()).map((s) => s.lookId), [id], reason: 'los guardados quedan');
    expect((await db.customSelect('PRAGMA user_version').getSingle()).data.values.single, db.schemaVersion);
  });

  test('syncPresets es idempotente y reescribe los presets con el contenido de la app', () async {
    final db = AppDatabase(NativeDatabase.memory(), seed: CatalogSeed.insertPresets);
    addTearDown(db.close);
    final id = CatalogSeed.idFor(RecipePresets.all.first.id);
    final original = (await (db.select(db.looks)..where((t) => t.id.equals(id))).getSingle()).steps;
    await (db.update(
      db.looks,
    )..where((t) => t.id.equals(id))).write(const LooksCompanion(steps: Value('[{"title":"x"}]')));
    await CatalogSeed.syncPresets(db);
    await CatalogSeed.syncPresets(db);
    final rows = await db.select(db.looks).get();
    expect(rows, hasLength(RecipePresets.all.length));
    expect(rows.firstWhere((r) => r.id == id).steps, original);
  });
}
