import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'database_cipher.dart';
import 'tables.dart';

export 'tables.dart';

part 'app_database.g.dart';

/// Se llama una sola vez, al crear la base (primera apertura en el teléfono).
typedef DatabaseSeed = Future<void> Function(AppDatabase db);

/// Pone el catálogo de presets al día (CatalogSeed.syncPresets): la llama la
/// migración cuando cambian los presets de la app.
typedef DatabasePresetSync = Future<void> Function(AppDatabase db);

/// Base local SQLite (drift). La abre AppServices al arrancar; los tests usan
/// `AppDatabase(NativeDatabase.memory())`.
@DriftDatabase(tables: [Users, Sessions, Looks, LookDrafts, SavedLooks, AiLooks, SyncState])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor, {this._seed, this._presetSync});

  /// Archivo `makeup_ar.sqlite` en la carpeta de la app, cifrado con
  /// [keyHex] ([DatabaseCipher]) y abierto en un isolate de fondo
  /// (drift_flutter): las consultas no bloquean la UI.
  factory AppDatabase.open({required String keyHex, DatabaseSeed? seed, DatabasePresetSync? presetSync}) =>
      AppDatabase(
        driftDatabase(name: fileName, native: DriftNativeOptions(setup: DatabaseCipher.setup(keyHex))),
        seed: seed,
        presetSync: presetSync,
      );

  /// Nombre del archivo, sin `.sqlite`.
  static const String fileName = 'makeup_ar';

  /// Donde drift_flutter guarda la base.
  static Future<File> defaultFile() async =>
      File(p.join((await getApplicationDocumentsDirectory()).path, '$fileName.sqlite'));

  final DatabaseSeed? _seed;
  final DatabasePresetSync? _presetSync;

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          final seed = _seed;
          if (seed != null) await seed(this);
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // v2: DNI de la cuenta, único.
            await m.addColumn(users, users.dni);
            await m.createIndex(usersDni);
          }
          if (from < 5) {
            // v5: catálogo del servidor (docs/ar_engine/CATALOG_API.md §7).
            // Antes que presetSync: ese select lee todas las columnas de looks.
            await m.addColumn(looks, looks.remoteVersion);
            await m.addColumn(looks, looks.vipOnly);
            await m.addColumn(looks, looks.nameI18n);
            await m.createTable(syncState);
          }
          if (from < 8) {
            // v3, v4, v7 y v8: solo datos (docs/ar_engine/LOCAL_DB.md). v3: los
            // filtros por ocasión reemplazan a los 6 presets viejos; v4: los
            // presets traen su tutorial y su portada; v7: 6 filtros de solo
            // delineado y "Azul hielo", y los pasos dicen qué zona dibujar;
            // v8: "Gótico vampiro" con menos brillo en los labios y sombras más suaves.
            // Una sola llamada pone los presets al día desde cualquier
            // versión anterior.
            final presetSync = _presetSync;
            if (presetSync != null) await presetSync(this);
          }
          if (from < 6) {
            // v6: solo datos. La app ya no pide el DNI (Ley 25.326, art. 4:
            // datos no excesivos): se borra el que hubiera. La columna y el
            // índice quedan, sin uso, para no rehacer la tabla.
            await customStatement('UPDATE users SET dni = NULL');
          }
        },
        beforeOpen: (details) async {
          // Sin esto SQLite ignora las referencias (y el borrado en cascada).
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
