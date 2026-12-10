import 'package:sqlite3/sqlite3.dart';

/// Deja una base creada con el esquema actual como era en la v4 (antes del
/// catálogo del servidor), para probar las migraciones desde versiones viejas.
Database dropV5Schema(Database raw) => raw
  ..execute('ALTER TABLE looks DROP COLUMN remote_version')
  ..execute('ALTER TABLE looks DROP COLUMN vip_only')
  ..execute('ALTER TABLE looks DROP COLUMN name_i18n')
  ..execute('DROP TABLE sync_state');
