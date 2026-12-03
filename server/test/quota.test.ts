import assert from 'node:assert/strict';
import { test } from 'node:test';

import { SqliteQuotaStore, dayKey, weekKey } from '../src/quota';

test('la semana ISO empieza el lunes 00:00 de Argentina (UTC-3)', () => {
  // Lunes 7/12/2026 00:00 en Argentina = 03:00 UTC.
  assert.equal(weekKey(new Date('2026-12-07T02:59:59Z')), '2026-W49');
  assert.equal(weekKey(new Date('2026-12-07T03:00:00Z')), '2026-W50');
});

test('semana ISO en el cambio de año', () => {
  // 1/1/2027 es viernes: pertenece a la semana 53 de 2026.
  assert.equal(weekKey(new Date('2027-01-01T12:00:00Z')), '2026-W53');
  assert.equal(weekKey(new Date('2027-01-04T12:00:00Z')), '2027-W01');
});

test('el día es el de Argentina', () => {
  assert.equal(dayKey(new Date('2026-12-04T02:59:00Z')), '2026-12-03');
  assert.equal(dayKey(new Date('2026-12-04T03:00:00Z')), '2026-12-04');
});

test('reserve descuenta hasta el límite y release devuelve', () => {
  const store = new SqliteQuotaStore(':memory:');
  assert.equal(store.reserve('u', 'recipe', 'W', 2), true);
  assert.equal(store.reserve('u', 'recipe', 'W', 2), true);
  assert.equal(store.reserve('u', 'recipe', 'W', 2), false);
  assert.equal(store.used('u', 'recipe', 'W'), 2);
  store.release('u', 'recipe', 'W');
  assert.equal(store.reserve('u', 'recipe', 'W', 2), true);
  // Otra persona, otro balde u otro período no comparten cupo.
  assert.equal(store.reserve('v', 'recipe', 'W', 2), true);
  assert.equal(store.reserve('u', 'coach', 'W', 2), true);
  assert.equal(store.reserve('u', 'recipe', 'W2', 2), true);
});

test('release nunca baja de cero y límite 0 no deja pasar', () => {
  const store = new SqliteQuotaStore(':memory:');
  store.release('u', 'coach', 'D');
  assert.equal(store.used('u', 'coach', 'D'), 0);
  assert.equal(store.reserve('u', 'coach', 'D', 0), false);
});
