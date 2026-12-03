import assert from 'node:assert/strict';
import { test } from 'node:test';

import { FetchLike, RevenueCatAccessResolver, RevenueCatUnavailableError, isEntitlementActive } from '../src/entitlements';

const NOW = Date.parse('2026-12-03T15:00:00Z');

function body(expires: string | null | undefined, entitlement = 'vip') {
  return { subscriber: { entitlements: { [entitlement]: expires === undefined ? {} : { expires_date: expires } } } };
}

test('entitlement activo, vencido, de por vida y ausente', () => {
  assert.equal(isEntitlementActive(body('2026-12-10T00:00:00Z'), 'vip', NOW), true);
  assert.equal(isEntitlementActive(body('2026-12-01T00:00:00Z'), 'vip', NOW), false);
  assert.equal(isEntitlementActive(body(null), 'vip', NOW), true);
  assert.equal(isEntitlementActive(body('2026-12-10T00:00:00Z', 'otro'), 'vip', NOW), false);
  assert.equal(isEntitlementActive({}, 'vip', NOW), false);
});

function resolver(responses: Array<{ status: number; body?: unknown } | Error>, secretKey: string | undefined = 'sk') {
  const calls: Array<{ url: string; auth: string | undefined }> = [];
  let now = NOW;
  const fetch: FetchLike = async (url, init) => {
    calls.push({ url, auth: init.headers.Authorization });
    const next = responses.shift();
    if (!next) throw new Error('sin respuesta');
    if (next instanceof Error) throw next;
    return { status: next.status, json: async () => next.body };
  };
  const r = new RevenueCatAccessResolver({
    secretKey,
    entitlement: 'vip',
    adminUserIds: new Set(['admin-1']),
    fetch,
    now: () => now,
  });
  return { r, calls, advance: (ms: number) => (now += ms) };
}

test('VIP verificado en RevenueCat con la key secreta y guardado 5 minutos', async () => {
  const { r, calls, advance } = resolver([
    { status: 200, body: body('2026-12-10T00:00:00Z') },
    { status: 200, body: body('2026-12-01T00:00:00Z') },
  ]);
  assert.deepEqual(await r.resolve('user/1'), { vip: true, admin: false });
  assert.equal(calls[0].url, 'https://api.revenuecat.com/v1/subscribers/user%2F1');
  assert.equal(calls[0].auth, 'Bearer sk');
  advance(60_000);
  assert.deepEqual(await r.resolve('user/1'), { vip: true, admin: false });
  assert.equal(calls.length, 1);
  advance(5 * 60_000);
  assert.deepEqual(await r.resolve('user/1'), { vip: false, admin: false });
  assert.equal(calls.length, 2);
});

test('404 = nunca compró; otros errores = no disponible', async () => {
  const { r } = resolver([{ status: 404 }, { status: 500 }, new Error('red')]);
  assert.deepEqual(await r.resolve('a'), { vip: false, admin: false });
  await assert.rejects(r.resolve('b'), RevenueCatUnavailableError);
  await assert.rejects(r.resolve('c'), RevenueCatUnavailableError);
});

test('admin sin consultar; sin key (modo prueba) nadie más es VIP', async () => {
  const { r, calls } = resolver([], '');
  assert.deepEqual(await r.resolve('admin-1'), { vip: true, admin: true });
  assert.deepEqual(await r.resolve('otro'), { vip: false, admin: false });
  assert.equal(calls.length, 0);
});

test('un "no es VIP" se vuelve a consultar a los 20 segundos (recién pagó)', async () => {
  const { r, calls, advance } = resolver([
    { status: 200, body: body('2026-12-01T00:00:00Z') },
    { status: 200, body: body('2026-12-10T00:00:00Z') },
  ]);
  assert.equal((await r.resolve('u-1')).vip, false);
  advance(10_000);
  assert.equal((await r.resolve('u-1')).vip, false);
  assert.equal(calls.length, 1);
  advance(15_000);
  assert.equal((await r.resolve('u-1')).vip, true);
  assert.equal(calls.length, 2);
});
