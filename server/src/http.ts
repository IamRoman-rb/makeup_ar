// Servidor HTTP con node:http (sin framework). Solo JSON, cuerpos chicos.
//
//   GET  /v1/health                 -> {ok: true}
//   GET  /v1/me?userId=...          -> MeResult
//   POST /v1/recipes                -> RecipeResult
//   POST /v1/coach/chat             -> CoachResult
//
// Errores: {error: código, message} con el status de ApiError.
import { IncomingMessage, Server, ServerResponse, createServer } from 'node:http';

import { ApiError, ServiceDeps, handleCoach, handleMe, handleRecipes } from './service';

const MAX_BODY = 64 * 1024;

function send(res: ServerResponse, status: number, body: unknown): void {
  const json = JSON.stringify(body);
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Content-Length': Buffer.byteLength(json),
    'Cache-Control': 'no-store',
  });
  res.end(json);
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

export function createApp(deps: ServiceDeps): Server {
  return createServer((req, res) => {
    void route(req, res, deps);
  });
}

async function route(req: IncomingMessage, res: ServerResponse, deps: ServiceDeps): Promise<void> {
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
    return send(res, 404, { error: 'not_found', message: 'Ruta desconocida.' });
  } catch (error) {
    if (error instanceof ApiError) return send(res, error.status, { error: error.code, message: error.message });
    deps.log({ route: url.pathname, outcome: 'internal_error', error: error instanceof Error ? error.name : 'desconocido' });
    return send(res, 500, { error: 'internal', message: 'Error interno.' });
  }
}
