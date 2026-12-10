import assert from 'node:assert/strict';
import { mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { AddressInfo } from 'node:net';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { after, before, test } from 'node:test';

import { CatalogInput, SqliteCatalogStore, parseCatalogInput } from '../src/catalog';
import { createApp } from '../src/http';
import { ApiError } from '../src/service';
import { SEED_SCHEMA, seedCatalog } from '../src/seed';
import { ADMIN_TOKEN, VALID_RECIPE, makeDeps } from './fakes';

const NOW = new Date('2026-12-09T12:00:00Z');

function input(overrides: Partial<CatalogInput> = {}): CatalogInput {
  return {
    name: { es: 'Rojo clásico', en: 'Classic red' },
    category: 'Lips',
    vipOnly: false,
    recipe: { ...VALID_RECIPE },
    thumbnailUrl: null,
    ...overrides,
  };
}

function body(overrides: Record<string, unknown> = {}): Record<string, unknown> {
  return { ...input(), ...overrides };
}

test('since: todo desde 0, solo lo nuevo desde una versión intermedia y nada desde la actual', () => {
  const store = new SqliteCatalogStore(':memory:');
  assert.deepEqual(store.changes(0), { version: 0, items: [], deleted: [] });
  store.put('a', input(), NOW);
  store.put('b', input({ category: 'Eyes' }), NOW);
  store.put('c', input({ vipOnly: true }), NOW);
  assert.equal(store.version(), 3);
  assert.deepEqual(store.changes(0).items.map((i) => i.id), ['a', 'b', 'c']);
  assert.deepEqual(store.changes(1).items.map((i) => i.id), ['b', 'c']);
  assert.deepEqual(store.changes(3), { version: 3, items: [], deleted: [] });
  // Un since de otra base (mayor que la actual) trae todo de nuevo.
  assert.equal(store.changes(99).items.length, 3);
  const c = store.get('c');
  assert.equal(c?.vipOnly, true);
  assert.equal(c?.version, 3);
  assert.equal(c?.updatedAt, NOW.toISOString());
  assert.deepEqual(c?.name, { es: 'Rojo clásico', en: 'Classic red' });
});

test('un PUT idéntico no sube la versión; uno distinto sí', () => {
  const store = new SqliteCatalogStore(':memory:');
  assert.equal(store.put('a', input(), NOW).changed, true);
  assert.equal(store.put('a', input(), NOW).changed, false);
  assert.equal(store.version(), 1);
  const changed = store.put('a', input({ thumbnailUrl: '/thumbs/a.webp' }), NOW);
  assert.equal(changed.changed, true);
  assert.equal(changed.item.version, 2);
  assert.equal(store.changes(1).items[0]?.thumbnailUrl, '/thumbs/a.webp');
});

test('borrado lógico: aparece en deleted[], no se entrega y un PUT lo revive', () => {
  const store = new SqliteCatalogStore(':memory:');
  store.put('a', input(), NOW);
  store.put('b', input(), NOW);
  assert.equal(store.remove('a', NOW), 'deleted');
  assert.equal(store.remove('a', NOW), 'already');
  assert.equal(store.remove('nada', NOW), 'missing');
  assert.equal(store.get('a'), undefined);
  assert.deepEqual(store.changes(0), { version: 3, items: [store.get('b')], deleted: ['a'] });
  assert.deepEqual(store.changes(2).deleted, ['a']);
  assert.deepEqual(store.changes(3).deleted, []);
  // El mismo contenido de antes, pero estaba borrado: vuelve con versión nueva.
  const revived = store.put('a', input(), NOW);
  assert.equal(revived.changed, true);
  assert.deepEqual(store.changes(3), { version: 4, items: [revived.item], deleted: [] });
});

test('base en archivo: persiste entre aperturas', () => {
  const dir = mkdtempSync(join(tmpdir(), 'catalog-'));
  try {
    const path = join(dir, 'data', 'catalog.sqlite');
    const first = new SqliteCatalogStore(path);
    first.put('a', input(), NOW);
    first.close();
    const second = new SqliteCatalogStore(path);
    assert.equal(second.version(), 1);
    assert.equal(second.get('a')?.name.es, 'Rojo clásico');
    second.close();
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});

test('validación del ítem: nombre, categoría, vipOnly, miniatura y receta', () => {
  const errorOf = (data: unknown): ApiError => {
    try {
      parseCatalogInput(data);
    } catch (error) {
      if (error instanceof ApiError) return error;
      throw error;
    }
    assert.fail('debía fallar');
  };
  assert.equal(parseCatalogInput(body()).category, 'Lips');
  assert.equal(parseCatalogInput(body({ thumbnailUrl: 'https://cdn.example.com/a.webp' })).thumbnailUrl, 'https://cdn.example.com/a.webp');
  assert.equal(errorOf(body({ name: { en: 'Red' } })).status, 400);
  assert.equal(errorOf(body({ name: { es: 'Rojo', de: 'Rot' } })).status, 400);
  assert.equal(errorOf(body({ name: { es: 'x'.repeat(81) } })).status, 400);
  assert.equal(errorOf(body({ category: 'Nails' })).status, 400);
  assert.equal(errorOf(body({ vipOnly: 'sí' })).status, 400);
  assert.equal(errorOf(body({ thumbnailUrl: 'http://inseguro.com/a.png' })).status, 400);
  assert.equal(errorOf(body({ thumbnailUrl: '/otra/a.png' })).status, 400);
  const bad = errorOf(body({ recipe: { schema: 'makeup-recipe/2', name: 'x', lips: { color: 'rojo', opacity: 3 } } }));
  assert.equal(bad.code, 'invalid_input');
  assert.ok(Array.isArray(bad.details) && bad.details.length >= 2);
  assert.match(JSON.stringify(bad.details), /\/lips\/(color|opacity)/);
});

test('seed: carga los presets versionados y la segunda vez no cambia nada', () => {
  const store = new SqliteCatalogStore(':memory:');
  const seed = JSON.parse(readFileSync(join(__dirname, '..', '..', 'seed', 'presets.json'), 'utf-8'));
  const first = seedCatalog(store, seed, NOW);
  assert.ok(first.changed.length >= 11);
  assert.deepEqual(first.removed, []);
  assert.ok(first.changed.every((id) => id.startsWith('preset-')));
  const second = seedCatalog(store, seed, NOW);
  assert.equal(second.changed.length, 0);
  assert.equal(second.version, first.version);
  assert.throws(() => seedCatalog(store, { schema: 'otro', items: [] }, NOW));
  // Un ítem inválido no deja nada a medias.
  const broken = { schema: SEED_SCHEMA, items: [{ id: 'nuevo', ...body() }, { id: 'malo', ...body({ category: 'Nails' }) }] };
  assert.throws(() => seedCatalog(store, broken, NOW), /malo/);
  assert.equal(store.get('nuevo'), undefined);
});

test('seed: borra los presets que ya no están, no los looks de admins', () => {
  const store = new SqliteCatalogStore(':memory:');
  store.put('preset-viejo', parseCatalogInput(body()), NOW);
  store.put('look-de-admin', parseCatalogInput(body()), NOW);
  const seed = JSON.parse(readFileSync(join(__dirname, '..', '..', 'seed', 'presets.json'), 'utf-8'));
  const result = seedCatalog(store, seed, NOW);
  assert.deepEqual(result.removed, ['preset-viejo']);
  assert.equal(store.get('preset-viejo'), undefined);
  assert.ok(store.changes(0).deleted.includes('preset-viejo'));
  assert.notEqual(store.get('look-de-admin'), undefined);
  assert.deepEqual(seedCatalog(store, seed, NOW).removed, []);
});

test('categorías: las ocasiones del catálogo y las regiones viejas', () => {
  for (const category of ['Day', 'Night', 'Cocktail', 'Gothic', 'Lips']) {
    assert.equal(parseCatalogInput(body({ category })).category, category);
  }
});

// --- HTTP ---

const deps = makeDeps();
const app = createApp(deps);
let base = '';

before(async () => {
  await new Promise<void>((resolve) => app.listen(0, '127.0.0.1', resolve));
  base = `http://127.0.0.1:${(app.address() as AddressInfo).port}`;
});

after(() => {
  app.close();
});

function admin(method: string, id: string, payload?: unknown, token: string | null = ADMIN_TOKEN): Promise<Response> {
  const headers: Record<string, string> = { 'Content-Type': 'application/json' };
  if (token !== null) headers.Authorization = `Bearer ${token}`;
  return fetch(`${base}/v1/admin/catalog/${id}`, {
    method,
    headers,
    body: payload === undefined ? undefined : JSON.stringify(payload),
  });
}

test('admin: sin token, con token malo y con el bueno', async () => {
  assert.equal((await admin('PUT', 'look-1', body(), null)).status, 401);
  assert.equal((await admin('PUT', 'look-1', body(), 'otro')).status, 401);
  const res = await admin('PUT', 'look-1', body());
  assert.equal(res.status, 200);
  const json = (await res.json()) as any;
  assert.equal(json.changed, true);
  assert.equal(json.item.id, 'look-1');
  assert.ok(deps.logs.some((entry) => entry.route === 'admin.catalog.put' && entry.id === 'look-1'));
  // Los logs del admin no llevan el contenido.
  assert.ok(!JSON.stringify(deps.logs).includes('Rojo clásico'));
});

test('admin: id inválido, receta inválida con detalle y borrado', async () => {
  assert.equal((await admin('PUT', 'Mayúsculas', body())).status, 400);
  const bad = await admin('PUT', 'look-2', body({ recipe: { schema: 'makeup-recipe/2', name: 'x', lips: { color: '#zzzzzz' } } }));
  assert.equal(bad.status, 400);
  const json = (await bad.json()) as any;
  assert.equal(json.error, 'invalid_input');
  assert.ok(Array.isArray(json.details) && json.details.length > 0);
  assert.equal((await admin('DELETE', 'no-existe')).status, 404);
  await admin('PUT', 'look-3', body());
  const deleted = await admin('DELETE', 'look-3');
  assert.equal(deleted.status, 200);
  assert.deepEqual(await deleted.json(), { id: 'look-3', deleted: true, changed: true });
  assert.equal(((await (await admin('DELETE', 'look-3')).json()) as any).changed, false);
  assert.equal((await fetch(`${base}/v1/catalog/look-3`)).status, 404);
  const list = (await (await fetch(`${base}/v1/catalog`)).json()) as any;
  assert.ok(list.deleted.includes('look-3'));
});

test('admin apagado sin ADMIN_API_TOKEN', async () => {
  const off = createApp({ ...makeDeps(), adminApiToken: undefined });
  await new Promise<void>((resolve) => off.listen(0, '127.0.0.1', resolve));
  try {
    const res = await fetch(`http://127.0.0.1:${(off.address() as AddressInfo).port}/v1/admin/catalog/a`, {
      method: 'PUT',
      headers: { Authorization: 'Bearer cualquiera' },
      body: JSON.stringify(body()),
    });
    assert.equal(res.status, 503);
    assert.equal(((await res.json()) as any).error, 'admin_disabled');
  } finally {
    off.close();
  }
});

test('público: lista incremental con ETag, 304 e ítem', async () => {
  await admin('PUT', 'look-4', body({ category: 'Eyes' }));
  const res = await fetch(`${base}/v1/catalog`);
  assert.equal(res.status, 200);
  assert.equal(res.headers.get('cache-control'), 'public, max-age=60');
  const etag = res.headers.get('etag');
  assert.ok(etag);
  const list = (await res.json()) as any;
  assert.ok(list.items.some((item: any) => item.id === 'look-4'));
  const again = await fetch(`${base}/v1/catalog`, { headers: { 'If-None-Match': etag } });
  assert.equal(again.status, 304);
  const nothing = (await (await fetch(`${base}/v1/catalog?since=${list.version}`)).json()) as any;
  assert.deepEqual(nothing, { version: list.version, items: [], deleted: [] });
  assert.equal((await fetch(`${base}/v1/catalog?since=-1`)).status, 400);
  assert.equal((await fetch(`${base}/v1/catalog?since=abc`)).status, 400);

  const item = await fetch(`${base}/v1/catalog/look-4`);
  assert.equal(item.status, 200);
  assert.equal(item.headers.get('cache-control'), 'public, max-age=300');
  assert.equal(((await item.json()) as any).category, 'Eyes');
  assert.equal((await fetch(`${base}/v1/catalog/look-4`, { headers: { 'If-None-Match': item.headers.get('etag') ?? '' } })).status, 304);
  assert.equal((await fetch(`${base}/v1/catalog/no-existe`)).status, 404);
  // Las rutas de IA siguen sin caché.
  assert.equal((await fetch(`${base}/v1/health`)).headers.get('cache-control'), 'no-store');
});
