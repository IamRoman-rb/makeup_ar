import assert from 'node:assert/strict';
import { mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { AddressInfo } from 'node:net';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { after, before, test } from 'node:test';

import { createApp } from '../src/http';
import { SqliteIdentityStore, dniHmac } from '../src/identity';
import { DNI_PEPPER, makeDeps } from './fakes';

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

function claim(userId: string, dni: unknown, url = base): Promise<Response> {
  return fetch(`${url}/v1/identity/dni`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ userId, dni }),
  });
}

test('un DNI es de una sola cuenta; repetir el mismo pedido es idempotente', async () => {
  const first = await claim('cuenta-ana-0001', '30123456');
  assert.equal(first.status, 200);
  assert.deepEqual(await first.json(), { ok: true, outcome: 'claimed' });

  const again = await claim('cuenta-ana-0001', '30123456');
  assert.deepEqual(await again.json(), { ok: true, outcome: 'already' });

  const other = await claim('cuenta-bea-0002', '30123456');
  assert.equal(other.status, 409);
  assert.equal(((await other.json()) as { error: string }).error, 'dni_taken');
});

test('una cuenta no puede reservar un segundo DNI', async () => {
  assert.equal((await claim('cuenta-caro-0003', '31000001')).status, 200);
  assert.equal((await claim('cuenta-caro-0003', '31000002')).status, 409);
});

test('borrar la cuenta libera el DNI para otra', async () => {
  assert.equal((await claim('cuenta-dani-0004', '32000000')).status, 200);
  const del = await fetch(`${base}/v1/identity/cuenta-dani-0004`, { method: 'DELETE' });
  assert.deepEqual(await del.json(), { ok: true, released: true });
  const none = await fetch(`${base}/v1/identity/cuenta-dani-0004`, { method: 'DELETE' });
  assert.deepEqual(await none.json(), { ok: true, released: false });
  assert.equal((await claim('cuenta-eli-0005', '32000000')).status, 200);
});

test('valida el DNI y el userId', async () => {
  for (const dni of ['1234567a', '123456', '123456789', '01234567', 30123456, '30.123.456']) {
    assert.equal((await claim('cuenta-fede-0006', dni)).status, 400, String(dni));
  }
  assert.equal((await claim('corto', '30123457')).status, 400);
  assert.equal((await fetch(`${base}/v1/identity/no%20vale`, { method: 'DELETE' })).status, 400);
});

test('ni el DNI ni su huella aparecen en los logs', async () => {
  await claim('cuenta-gabi-0007', '33444555');
  const text = JSON.stringify(deps.logs);
  assert.ok(!text.includes('33444555'));
  assert.ok(!text.includes(dniHmac(DNI_PEPPER, '33444555')));
  assert.ok(deps.logs.some((entry) => entry.route === 'identity.claim'));
});

test('sin DNI_PEPPER el control está apagado (503) y no guarda nada', async () => {
  const offDeps = { ...makeDeps(), dniPepper: undefined };
  const off = createApp(offDeps);
  await new Promise<void>((resolve) => off.listen(0, '127.0.0.1', resolve));
  try {
    const url = `http://127.0.0.1:${(off.address() as AddressInfo).port}`;
    const res = await claim('cuenta-hugo-0008', '34000000', url);
    assert.equal(res.status, 503);
    assert.equal(((await res.json()) as { error: string }).error, 'identity_disabled');
    assert.equal((await fetch(`${url}/v1/identity/cuenta-hugo-0008`, { method: 'DELETE' })).status, 503);
  } finally {
    off.close();
  }
});

test('la base guarda solo la huella (el número no está en el archivo) y persiste', () => {
  const dir = mkdtempSync(join(tmpdir(), 'identity-'));
  try {
    const path = join(dir, 'identity.sqlite');
    const store = new SqliteIdentityStore(path);
    const hmac = dniHmac(DNI_PEPPER, '35123456');
    assert.equal(store.claim(hmac, 'cuenta-ines-0009', new Date('2026-12-09T00:00:00Z')), 'claimed');
    store.close();
    assert.ok(!readFileSync(path).toString('latin1').includes('35123456'));
    const reopened = new SqliteIdentityStore(path);
    assert.equal(reopened.claim(hmac, 'otra-cuenta-0010', new Date()), 'taken');
    reopened.close();
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});

test('otra clave del HMAC da otra huella', () => {
  assert.notEqual(dniHmac('a', '30123456'), dniHmac('b', '30123456'));
  assert.match(dniHmac('a', '30123456'), /^[0-9a-f]{64}$/);
});
