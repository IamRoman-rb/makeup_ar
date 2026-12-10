// Carga en el catálogo los presets que trae la app (server/seed/presets.json,
// generado con `dart run tool/catalog/export_presets.dart`). Upsert directo
// en la base, sin HTTP; idempotente: un preset sin cambios no sube la versión.
// Los `preset-*` que ya no están en el archivo se borran (borrado lógico: los
// teléfonos se enteran por `deleted[]`); los ítems creados por admins, no.
//
//   npm run catalog:seed                       (CATALOG_DB_PATH o data/catalog.sqlite)
//   node lib/src/seed.js --db /opt/makeup-ai/data/catalog.sqlite --file seed/presets.json
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

import { CatalogStore, SqliteCatalogStore, parseCatalogInput, parseItemId } from './catalog';
import { ApiError } from './service';

export const SEED_SCHEMA = 'makeup-catalog-seed/1';

export interface SeedResult {
  changed: string[];
  unchanged: string[];
  /** Presets viejos borrados (ya no están en el archivo). */
  removed: string[];
  version: number;
}

const PRESET_PREFIX = 'preset-';

/** Valida todo el archivo antes de escribir: un ítem malo no deja el catálogo a medias. */
export function seedCatalog(store: CatalogStore, seed: unknown, now: Date): SeedResult {
  if (typeof seed !== 'object' || seed === null || (seed as Record<string, unknown>).schema !== SEED_SCHEMA) {
    throw new Error(`El archivo no es ${SEED_SCHEMA}.`);
  }
  const raw = (seed as Record<string, unknown>).items;
  if (!Array.isArray(raw) || raw.length === 0) throw new Error('El archivo no tiene items.');
  const items = raw.map((entry, index) => {
    const data = entry as Record<string, unknown>;
    try {
      return { id: parseItemId(String(data.id)), input: parseCatalogInput(data) };
    } catch (error) {
      const detail = error instanceof ApiError ? `${error.message} ${JSON.stringify(error.details ?? '')}` : String(error);
      throw new Error(`Ítem ${index} (${String(data.id)}): ${detail}`);
    }
  });
  const result: SeedResult = { changed: [], unchanged: [], removed: [], version: 0 };
  for (const { id, input } of items) {
    (store.put(id, input, now).changed ? result.changed : result.unchanged).push(id);
  }
  const current = new Set(items.map(({ id }) => id));
  for (const { id } of store.changes(0).items) {
    if (id.startsWith(PRESET_PREFIX) && !current.has(id) && store.remove(id, now) === 'deleted') {
      result.removed.push(id);
    }
  }
  result.version = store.version();
  return result;
}

function arg(name: string): string | undefined {
  const index = process.argv.indexOf(name);
  return index >= 0 ? process.argv[index + 1] : undefined;
}

function main(): void {
  if (existsSync('.env')) process.loadEnvFile('.env');
  const dbPath = arg('--db') ?? process.env.CATALOG_DB_PATH?.trim() ?? 'data/catalog.sqlite';
  const file = arg('--file') ?? join(__dirname, '..', '..', 'seed', 'presets.json');
  const store = new SqliteCatalogStore(dbPath || 'data/catalog.sqlite');
  try {
    const result = seedCatalog(store, JSON.parse(readFileSync(file, 'utf-8')), new Date());
    console.log(
      `Catálogo ${dbPath}: ${result.changed.length} cargados o cambiados, ${result.unchanged.length} sin cambios, ` +
        `${result.removed.length} presets viejos borrados · versión ${result.version}`,
    );
  } finally {
    store.close();
  }
}

if (require.main === module) {
  try {
    main();
  } catch (error) {
    console.error(error instanceof Error ? error.message : error);
    process.exit(1);
  }
}
