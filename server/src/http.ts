// Servidor HTTP con node:http (sin framework). Solo JSON, cuerpos chicos.
//
//   GET  /v1/health                 -> {ok: true}
//   GET  /v1/me?userId=...          -> MeResult
//   POST /v1/recipes                -> RecipeResult
//   POST /v1/coach/chat             -> CoachResult
//   GET  /v1/catalog?since=N        -> {version, items[], deleted[]}   (público)
//   GET  /v1/catalog/:id            -> CatalogItem                     (público)
//   PUT  /v1/admin/catalog/:id      -> {item, changed}                 (Bearer ADMIN_API_TOKEN)
//   DELETE /v1/admin/catalog/:id    -> {id, deleted, changed}          (Bearer ADMIN_API_TOKEN)
//   POST /v1/identity/dni           -> {ok, outcome}  409 dni_taken    (DNI único, guarda solo un HMAC)
//   DELETE /v1/identity/:userId     -> {ok, released}
//
// Errores: {error: código, message, details?} con el status de ApiError.
// Catálogo: docs/ar_engine/CATALOG_API.md.
import { createHash, timingSafeEqual } from 'node:crypto';
import { IncomingMessage, Server, ServerResponse, createServer } from 'node:http';

import { CatalogStore, parseCatalogInput, parseItemId } from './catalog';
import { IdentityStore, dniHmac, parseIdentityInput } from './identity';
import { ApiError, ServiceDeps, handleCoach, handleMe, handleRecipes, parseUserId } from './service';

const MAX_BODY = 64 * 1024;
const CATALOG_LIST_CACHE = 'public, max-age=60';
const CATALOG_ITEM_CACHE = 'public, max-age=300';
const CATALOG_ITEM_PATH = /^\/v1\/catalog\/([^/]+)$/;
const ADMIN_ITEM_PATH = /^\/v1\/admin\/catalog\/([^/]+)$/;
const IDENTITY_USER_PATH = /^\/v1\/identity\/([^/]+)$/;

export interface AppDeps extends ServiceDeps {
  catalog: CatalogStore;
  /** Token de las rutas de admin; sin token, esas rutas están apagadas. */
  adminApiToken: string | undefined;
  identity: IdentityStore;
  /** Secreto del HMAC de los DNI; sin él, las rutas de identidad responden 503. */
  dniPepper: string | undefined;
}

function requirePepper(pepper: string | undefined): string {
  if (!pepper) throw new ApiError(503, 'identity_disabled', 'El control de DNI no está configurado.');
  return pepper;
}

function send(res: ServerResponse, status: number, body: unknown, headers: Record<string, string> = {}): void {
  const json = JSON.stringify(body);
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Content-Length': Buffer.byteLength(json),
    'Cache-Control': 'no-store',
    ...headers,
  });
  res.end(json);
}

/** Respuesta pública cacheable: 304 si el cliente ya tiene esa versión. */
function sendCached(req: IncomingMessage, res: ServerResponse, etag: string, cacheControl: string, body: unknown): void {
  const headers = { ETag: etag, 'Cache-Control': cacheControl };
  const ifNoneMatch = req.headers['if-none-match'];
  if (ifNoneMatch && ifNoneMatch.split(',').some((tag) => tag.trim() === etag)) {
    res.writeHead(304, headers);
    res.end();
    return;
  }
  send(res, 200, body, headers);
}

function sha256(value: string): Buffer {
  return createHash('sha256').update(value, 'utf-8').digest();
}

/** Bearer contra ADMIN_API_TOKEN en tiempo constante (hash de los dos: mismo largo). */
function requireAdmin(req: IncomingMessage, token: string | undefined): void {
  if (!token) throw new ApiError(503, 'admin_disabled', 'Rutas de admin apagadas: falta ADMIN_API_TOKEN.');
  const match = /^Bearer (.+)$/.exec(req.headers.authorization ?? '');
  const given = match?.[1] ?? '';
  if (!timingSafeEqual(sha256(given), sha256(token)) || given.length === 0) {
    throw new ApiError(401, 'unauthorized', 'Token de admin inválido.');
  }
}

function parseSince(value: string | null): number {
  if (value === null || value === '') return 0;
  if (!/^\d{1,15}$/.test(value)) throw new ApiError(400, 'invalid_input', 'since debe ser un entero >= 0.');
  return Number(value);
}

function decodeSegment(raw: string): string {
  try {
    return decodeURIComponent(raw);
  } catch {
    throw new ApiError(400, 'invalid_input', 'id inválido.');
  }
}

function decodeId(raw: string): string {
  return parseItemId(decodeSegment(raw));
}

async function readJson(req: IncomingMessage): Promise<unknown> {
  const chunks: Buffer[] = [];
  let size = 0;
  for await (const chunk of req) {
    const buffer = chunk as Buffer;
    size += buffer.length;
    if (size > MAX_BODY) throw new ApiError(413, 'invalid_input', 'Pedido demasiado grande.');
    chunks.push(buffer);
  }
  try {
    return JSON.parse(Buffer.concat(chunks).toString('utf-8'));
  } catch {
    throw new ApiError(400, 'invalid_input', 'JSON inválido.');
  }
}

export function createApp(deps: AppDeps): Server {
  return createServer((req, res) => {
    void route(req, res, deps);
  });
}

async function route(req: IncomingMessage, res: ServerResponse, deps: AppDeps): Promise<void> {
  const url = new URL(req.url ?? '/', 'http://localhost');
  try {
    if (req.method === 'GET' && url.pathname === '/v1/health') return send(res, 200, { ok: true });
    if (req.method === 'GET' && url.pathname === '/v1/me') {
      return send(res, 200, await handleMe(url.searchParams.get('userId'), deps));
    }
    if (req.method === 'POST' && url.pathname === '/v1/recipes') {
      return send(res, 200, await handleRecipes(await readJson(req), deps));
    }
    if (req.method === 'POST' && url.pathname === '/v1/coach/chat') {
      return send(res, 200, await handleCoach(await readJson(req), deps));
    }
    if (url.pathname === '/v1/catalog' && req.method === 'GET') {
      const since = parseSince(url.searchParams.get('since'));
      const changes = deps.catalog.changes(since);
      return sendCached(req, res, `W/"catalog-${changes.version}-${since}"`, CATALOG_LIST_CACHE, changes);
    }
    const itemPath = CATALOG_ITEM_PATH.exec(url.pathname);
    if (itemPath && req.method === 'GET') {
      const item = deps.catalog.get(decodeId(itemPath[1]));
      if (!item) throw new ApiError(404, 'not_found', 'No existe ese filtro.');
      return sendCached(req, res, `W/"item-${item.id}-${item.version}"`, CATALOG_ITEM_CACHE, item);
    }
    const adminPath = ADMIN_ITEM_PATH.exec(url.pathname);
    if (adminPath && (req.method === 'PUT' || req.method === 'DELETE')) {
      requireAdmin(req, deps.adminApiToken);
      const id = decodeId(adminPath[1]);
      if (req.method === 'PUT') {
        const input = parseCatalogInput(await readJson(req));
        const result = deps.catalog.put(id, input, deps.now());
        deps.log({ route: 'admin.catalog.put', id, outcome: result.changed ? 'changed' : 'unchanged', version: result.item.version });
        return send(res, 200, result);
      }
      const outcome = deps.catalog.remove(id, deps.now());
      deps.log({ route: 'admin.catalog.delete', id, outcome });
      if (outcome === 'missing') throw new ApiError(404, 'not_found', 'No existe ese filtro.');
      return send(res, 200, { id, deleted: true, changed: outcome === 'deleted' });
    }
    if (req.method === 'POST' && url.pathname === '/v1/identity/dni') {
      const pepper = requirePepper(deps.dniPepper);
      const input = parseIdentityInput(await readJson(req));
      // Ni el DNI ni su huella van al log.
      const outcome = deps.identity.claim(dniHmac(pepper, input.dni), input.userId, deps.now());
      deps.log({ route: 'identity.claim', outcome });
      if (outcome === 'taken') throw new ApiError(409, 'dni_taken', 'Ese DNI ya está registrado.');
      return send(res, 200, { ok: true, outcome });
    }
    const identityPath = IDENTITY_USER_PATH.exec(url.pathname);
    if (identityPath && identityPath[1] !== 'dni' && req.method === 'DELETE') {
      requirePepper(deps.dniPepper);
      const released = deps.identity.release(parseUserId(decodeSegment(identityPath[1])));
      deps.log({ route: 'identity.release', outcome: released ? 'released' : 'none' });
      return send(res, 200, { ok: true, released });
    }
    return send(res, 404, { error: 'not_found', message: 'Ruta desconocida.' });
  } catch (error) {
    if (error instanceof ApiError) {
      return send(res, error.status, {
        error: error.code,
        message: error.message,
        ...(error.details === undefined ? {} : { details: error.details }),
      });
    }
    deps.log({ route: url.pathname, outcome: 'internal_error', error: error instanceof Error ? error.name : 'desconocido' });
    return send(res, 500, { error: 'internal', message: 'Error interno.' });
  }
}
