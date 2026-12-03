import assert from 'node:assert/strict';
import { AddressInfo } from 'node:net';
import { after, before, test } from 'node:test';

import { createApp } from '../src/http';
import { ADMIN, USER, makeDeps } from './fakes';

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

test('health y ruta desconocida', async () => {
  assert.equal((await fetch(`${base}/v1/health`)).status, 200);
  const res = await fetch(`${base}/nada`);
  assert.equal(res.status, 404);
});

test('me por query', async () => {
  const res = await fetch(`${base}/v1/me?userId=${ADMIN}`);
  assert.equal(res.status, 200);
  assert.equal(((await res.json()) as any).admin, true);
});

test('recetas: 402 sin VIP con código de error', async () => {
  const res = await fetch(`${base}/v1/recipes`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ userId: USER, kind: 'prompt', text: 'nude', locale: 'es' }),
  });
  assert.equal(res.status, 402);
  assert.equal(((await res.json()) as any).error, 'not_vip');
});

test('recetas y guía con admin', async () => {
  const recipes = await fetch(`${base}/v1/recipes`, {
    method: 'POST',
    body: JSON.stringify({ userId: ADMIN, kind: 'prompt', text: 'nude', locale: 'es' }),
  });
  assert.equal(recipes.status, 200);
  assert.equal(((await recipes.json()) as any).variants.length, 3);
  deps.llm.next = { text: 'Bien.' };
  const coach = await fetch(`${base}/v1/coach/chat`, {
    method: 'POST',
    body: JSON.stringify({ userId: ADMIN, locale: 'es', messages: [{ role: 'user', content: 'hola' }] }),
  });
  assert.equal(coach.status, 200);
  assert.equal(((await coach.json()) as any).reply, 'Bien.');
});

test('JSON inválido y cuerpo demasiado grande', async () => {
  const bad = await fetch(`${base}/v1/recipes`, { method: 'POST', body: '{' });
  assert.equal(bad.status, 400);
  const big = await fetch(`${base}/v1/recipes`, { method: 'POST', body: 'x'.repeat(70 * 1024) });
  assert.equal(big.status, 413);
});
