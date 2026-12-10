// Catálogo de filtros (docs/ar_engine/CATALOG_API.md). El servidor solo
// guarda y entrega: los filtros se crean y se editan acá (rutas de admin) y la
// app los lee. SQLite propio (data/catalog.sqlite), separado de los cupos.
//
// Sincronización incremental: un contador global de versión sube en cada
// alta, cambio o borrado; cada ítem guarda la versión en que cambió. Un
// borrado es lógico (tombstone), así `deleted[]` le avisa a la app qué sacar.
import { mkdirSync } from 'node:fs';
import { dirname } from 'node:path';
import { DatabaseSync } from 'node:sqlite';

import { recipeErrors } from './recipeSchema';
import { ApiError } from './service';

// Ocasiones (los filtros del catálogo) y, por compatibilidad, las regiones de
// los looks viejos. Mismos valores que LookCategory.wireName en la app.
export const CATEGORIES = ['Day', 'Night', 'Cocktail', 'Gothic', 'Lips', 'Eyes', 'Complexion'] as const;
export type Category = (typeof CATEGORIES)[number];
export const NAME_LOCALES = ['es', 'en', 'pt', 'fr'] as const;
export const MAX_NAME_LENGTH = 80;
export const MAX_URL_LENGTH = 512;
const ITEM_ID = /^[a-z0-9][a-z0-9_-]{0,63}$/;
// Miniatura servida por nginx (/thumbs/...) o una URL https.
const THUMBNAIL_URL = /^(\/thumbs\/[A-Za-z0-9._\/-]+|https:\/\/[^\s"'<>]+)$/;

export type CatalogName = { es: string } & Partial<Record<'en' | 'pt' | 'fr', string>>;

export interface CatalogInput {
  name: CatalogName;
  category: Category;
  vipOnly: boolean;
  recipe: Record<string, unknown>;
  thumbnailUrl: string | null;
}

export interface CatalogItem extends CatalogInput {
  id: string;
  updatedAt: string;
  version: number;
}

export interface CatalogChanges {
  version: number;
  items: CatalogItem[];
  deleted: string[];
}

export interface CatalogStore {
  version(): number;
  /** Lo que cambió después de [since]; si [since] es de otra base (mayor que la actual), todo. */
  changes(since: number): CatalogChanges;
  /** El ítem vigente, o undefined si no existe o está borrado. */
  get(id: string): CatalogItem | undefined;
  /** Alta o cambio. Un contenido idéntico al vigente no sube la versión. */
  put(id: string, input: CatalogInput, now: Date): { item: CatalogItem; changed: boolean };
  /** Borrado lógico: 'deleted', 'already' si ya estaba borrado o 'missing'. */
  remove(id: string, now: Date): 'deleted' | 'already' | 'missing';
}

interface Row {
  id: string;
  name_json: string;
  category: string;
  vip_only: number;
  recipe_json: string;
  thumbnail_url: string | null;
  updated_at: string;
  version: number;
  deleted: number;
}

function invalid(message: string, details?: unknown): ApiError {
  return new ApiError(400, 'invalid_input', message, details);
}

export function parseItemId(value: string): string {
  if (!ITEM_ID.test(value)) throw invalid('id inválido: minúsculas, números, "-" y "_", hasta 64.');
  return value;
}

function parseName(value: unknown): CatalogName {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) throw invalid('name debe ser un objeto por idioma.');
  const name: Record<string, string> = {};
  for (const [locale, text] of Object.entries(value)) {
    if (!(NAME_LOCALES as readonly string[]).includes(locale)) throw invalid(`name: idioma desconocido "${locale}".`);
    if (typeof text !== 'string' || text.trim().length === 0 || text.length > MAX_NAME_LENGTH) {
      throw invalid(`name.${locale}: texto de 1 a ${MAX_NAME_LENGTH} caracteres.`);
    }
    name[locale] = text.trim();
  }
  if (!name.es) throw invalid('name.es es obligatorio.');
  return name as CatalogName;
}

/** Valida el cuerpo de un PUT de admin; la receta, contra recipe_v2.schema.json. */
export function parseCatalogInput(body: unknown): CatalogInput {
  if (typeof body !== 'object' || body === null || Array.isArray(body)) throw invalid('Entrada inválida.');
  const data = body as Record<string, unknown>;
  const name = parseName(data.name);
  if (typeof data.category !== 'string' || !(CATEGORIES as readonly string[]).includes(data.category)) {
    throw invalid(`category debe ser ${CATEGORIES.join(', ')}.`);
  }
  if (typeof data.vipOnly !== 'boolean') throw invalid('vipOnly debe ser true o false.');
  const thumbnail = data.thumbnailUrl ?? null;
  if (thumbnail !== null && (typeof thumbnail !== 'string' || thumbnail.length > MAX_URL_LENGTH || !THUMBNAIL_URL.test(thumbnail))) {
    throw invalid('thumbnailUrl debe ser /thumbs/... o https://..., o null.');
  }
  const recipe = data.recipe;
  if (typeof recipe !== 'object' || recipe === null || Array.isArray(recipe)) throw invalid('recipe debe ser un objeto.');
  const errors = recipeErrors(recipe);
  if (errors.length > 0) throw invalid('La receta no valida contra makeup-recipe/2.', errors);
  return {
    name,
    category: data.category as Category,
    vipOnly: data.vipOnly,
    recipe: recipe as Record<string, unknown>,
    thumbnailUrl: thumbnail as string | null,
  };
}

export class SqliteCatalogStore implements CatalogStore {
  private readonly db: DatabaseSync;

  constructor(path: string) {
    if (path !== ':memory:') mkdirSync(dirname(path), { recursive: true });
    this.db = new DatabaseSync(path);
    // El seed puede correr con el servidor andando: WAL y espera corta.
    this.db.exec('PRAGMA busy_timeout = 5000');
    if (path !== ':memory:') this.db.exec('PRAGMA journal_mode = WAL');
    this.db.exec(`CREATE TABLE IF NOT EXISTS items (
      id TEXT PRIMARY KEY,
      name_json TEXT NOT NULL,
      category TEXT NOT NULL,
      vip_only INTEGER NOT NULL,
      recipe_json TEXT NOT NULL,
      thumbnail_url TEXT,
      updated_at TEXT NOT NULL,
      version INTEGER NOT NULL,
      deleted INTEGER NOT NULL DEFAULT 0
    );
    CREATE INDEX IF NOT EXISTS items_version ON items (version);
    CREATE TABLE IF NOT EXISTS meta (key TEXT PRIMARY KEY, value INTEGER NOT NULL);
    INSERT OR IGNORE INTO meta (key, value) VALUES ('version', 0);`);
  }

  version(): number {
    const row = this.db.prepare("SELECT value FROM meta WHERE key = 'version'").get() as { value: number };
    return Number(row.value);
  }

  changes(since: number): CatalogChanges {
    const version = this.version();
    const from = since > version ? 0 : since;
    const rows = this.db.prepare('SELECT * FROM items WHERE version > ? ORDER BY version').all(from) as unknown as Row[];
    return {
      version,
      items: rows.filter((row) => row.deleted === 0).map(toItem),
      deleted: rows.filter((row) => row.deleted !== 0).map((row) => row.id),
    };
  }

  get(id: string): CatalogItem | undefined {
    const row = this.db.prepare('SELECT * FROM items WHERE id = ? AND deleted = 0').get(id) as Row | undefined;
    return row ? toItem(row) : undefined;
  }

  put(id: string, input: CatalogInput, now: Date): { item: CatalogItem; changed: boolean } {
    const nameJson = JSON.stringify(input.name);
    const recipeJson = JSON.stringify(input.recipe);
    return this.transaction(() => {
      const current = this.db.prepare('SELECT * FROM items WHERE id = ?').get(id) as Row | undefined;
      if (
        current &&
        current.deleted === 0 &&
        current.name_json === nameJson &&
        current.category === input.category &&
        current.vip_only === (input.vipOnly ? 1 : 0) &&
        current.recipe_json === recipeJson &&
        current.thumbnail_url === input.thumbnailUrl
      ) {
        return { item: toItem(current), changed: false };
      }
      const version = this.bump();
      this.db
        .prepare(
          `INSERT INTO items (id, name_json, category, vip_only, recipe_json, thumbnail_url, updated_at, version, deleted)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, 0)
           ON CONFLICT (id) DO UPDATE SET name_json = excluded.name_json, category = excluded.category,
             vip_only = excluded.vip_only, recipe_json = excluded.recipe_json, thumbnail_url = excluded.thumbnail_url,
             updated_at = excluded.updated_at, version = excluded.version, deleted = 0`,
        )
        .run(id, nameJson, input.category, input.vipOnly ? 1 : 0, recipeJson, input.thumbnailUrl, now.toISOString(), version);
      return { item: toItem(this.db.prepare('SELECT * FROM items WHERE id = ?').get(id) as unknown as Row), changed: true };
    });
  }

  remove(id: string, now: Date): 'deleted' | 'already' | 'missing' {
    return this.transaction(() => {
      const current = this.db.prepare('SELECT deleted FROM items WHERE id = ?').get(id) as { deleted: number } | undefined;
      if (!current) return 'missing';
      if (current.deleted !== 0) return 'already';
      const version = this.bump();
      this.db.prepare('UPDATE items SET deleted = 1, updated_at = ?, version = ? WHERE id = ?').run(now.toISOString(), version, id);
      return 'deleted';
    });
  }

  close(): void {
    this.db.close();
  }

  private bump(): number {
    this.db.prepare("UPDATE meta SET value = value + 1 WHERE key = 'version'").run();
    return this.version();
  }

  private transaction<T>(body: () => T): T {
    this.db.exec('BEGIN IMMEDIATE');
    try {
      const result = body();
      this.db.exec('COMMIT');
      return result;
    } catch (error) {
      this.db.exec('ROLLBACK');
      throw error;
    }
  }
}

function toItem(row: Row): CatalogItem {
  return {
    id: row.id,
    name: JSON.parse(row.name_json) as CatalogName,
    category: row.category as Category,
    vipOnly: row.vip_only !== 0,
    recipe: JSON.parse(row.recipe_json) as Record<string, unknown>,
    thumbnailUrl: row.thumbnail_url,
    updatedAt: row.updated_at,
    version: Number(row.version),
  };
}
