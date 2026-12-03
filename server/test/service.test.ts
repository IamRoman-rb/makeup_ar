import assert from 'node:assert/strict';
import { test } from 'node:test';

import { RevenueCatUnavailableError } from '../src/entitlements';
import { LlmUnavailableError } from '../src/llm';
import { ApiError, handleCoach, handleMe, handleRecipes, validVariants } from '../src/service';
import { ADMIN, USER, VALID_RECIPE, makeDeps } from './fakes';

function recipeBody(userId = USER, extra: Record<string, unknown> = {}) {
  return { userId, kind: 'prompt', text: 'labios rojos glossy', locale: 'es', ...extra };
}

function coachBody(userId = USER, extra: Record<string, unknown> = {}) {
  return {
    userId,
    locale: 'es',
    look: { name: 'Rojo clásico', steps: ['Labios'] },
    state: { step: 'Labios', zones: { lips: 'falta' } },
    messages: [{ role: 'user', content: '¿Cuánto labial me pongo?' }],
    ...extra,
  };
}

async function rejectsWith(promise: Promise<unknown>, status: number, code: string) {
  await assert.rejects(promise, (error: unknown) => {
    assert.ok(error instanceof ApiError);
    assert.equal(error.status, status);
    assert.equal(error.code, code);
    return true;
  });
}

test('validVariants descarta las inválidas y tolera ``` alrededor', () => {
  const text = '```json\n' + JSON.stringify({ variants: [VALID_RECIPE, { schema: 'x' }, VALID_RECIPE, VALID_RECIPE] }) + '\n```';
  const { valid, invalid } = validVariants(text);
  assert.equal(valid.length, 2);
  assert.equal(invalid, 2);
  assert.deepEqual(validVariants('no es json'), { valid: [], invalid: 1 });
});

test('sin VIP: 402 y no se llama a Claude', async () => {
  const deps = makeDeps();
  await rejectsWith(handleRecipes(recipeBody(), deps), 402, 'not_vip');
  await rejectsWith(handleCoach(coachBody(), deps), 402, 'not_vip');
  assert.equal(deps.llm.requests.length, 0);
});

test('RevenueCat caído: 503', async () => {
  const deps = makeDeps();
  deps.access.error = new RevenueCatUnavailableError('x');
  await rejectsWith(handleRecipes(recipeBody(), deps), 503, 'unavailable');
});

test('VIP: 2 filtros por semana; el tercero da 429 y la semana siguiente vuelve', async () => {
  const deps = makeDeps();
  deps.access.vip.add(USER);
  const first = await handleRecipes(recipeBody(), deps);
  assert.equal(first.variants.length, 3);
  assert.equal(first.recipesLeftThisWeek, 1);
  assert.equal((await handleRecipes(recipeBody(), deps)).recipesLeftThisWeek, 0);
  await rejectsWith(handleRecipes(recipeBody(), deps), 429, 'quota_exhausted');
  assert.equal(deps.llm.requests.length, 2);
  deps.clock.now = new Date('2026-12-07T03:00:00Z');
  assert.equal((await handleRecipes(recipeBody(), deps)).recipesLeftThisWeek, 1);
});

test('admin sin límite', async () => {
  const deps = makeDeps();
  for (let i = 0; i < 5; i++) {
    assert.equal((await handleRecipes(recipeBody(ADMIN), deps)).recipesLeftThisWeek, null);
  }
});

test('si Claude falla, no devuelve nada válido o rechaza, no se descuenta', async () => {
  const deps = makeDeps();
  deps.access.vip.add(USER);
  deps.llm.next = new LlmUnavailableError('caído');
  await rejectsWith(handleRecipes(recipeBody(), deps), 503, 'unavailable');
  deps.llm.next = { text: JSON.stringify({ variants: [] }) };
  await rejectsWith(handleRecipes(recipeBody(), deps), 422, 'no_valid_variants');
  deps.llm.next = { text: '', refused: true };
  await rejectsWith(handleRecipes(recipeBody(), deps), 422, 'refused');
  const me = await handleMe(USER, deps);
  assert.equal(me.recipesLeftThisWeek, 2);
});

test('pedido de receta: effort medium, prompt fijo con el esquema y log sin texto', async () => {
  const deps = makeDeps();
  await handleRecipes(recipeBody(ADMIN), deps);
  const request = deps.llm.requests[0];
  assert.equal(request.effort, 'medium');
  assert.match(request.system, /makeup-recipe\/2/);
  assert.match(request.messages[0].content, /labios rojos glossy/);
  assert.ok(!JSON.stringify(deps.logs).includes('labios rojos'));
});

test('remix exige una receta base válida', async () => {
  const deps = makeDeps();
  await rejectsWith(handleRecipes(recipeBody(ADMIN, { kind: 'remix', baseRecipe: { schema: 'x' } }), deps), 400, 'invalid_input');
  const ok = await handleRecipes(recipeBody(ADMIN, { kind: 'remix', text: 'más natural', baseRecipe: VALID_RECIPE }), deps);
  assert.equal(ok.variants.length, 3);
  assert.match(deps.llm.requests[0].system, /existing recipe/);
});

test('entradas inválidas: 400', async () => {
  const deps = makeDeps();
  await rejectsWith(handleRecipes(recipeBody('x'), deps), 400, 'invalid_input');
  await rejectsWith(handleRecipes(recipeBody(ADMIN, { text: '' }), deps), 400, 'invalid_input');
  await rejectsWith(handleRecipes(recipeBody(ADMIN, { text: 'a'.repeat(301) }), deps), 400, 'invalid_input');
  await rejectsWith(handleRecipes(recipeBody(ADMIN, { locale: 'de' }), deps), 400, 'invalid_input');
  await rejectsWith(handleRecipes(null, deps), 400, 'invalid_input');
  await rejectsWith(
    handleCoach(coachBody(ADMIN, { messages: [{ role: 'assistant', content: 'hola' }] }), deps),
    400,
    'invalid_input',
  );
  await rejectsWith(
    handleCoach(coachBody(ADMIN, { messages: [{ role: 'user', content: 'a' }, { role: 'assistant', content: 'b' }] }), deps),
    400,
    'invalid_input',
  );
});

test('guía: respuesta, contexto con la última pregunta, effort low y tope diario', async () => {
  const deps = makeDeps();
  deps.access.vip.add(USER);
  deps.llm.next = { text: '  Poné un poco más en el centro del labio.  ' };
  const result = await handleCoach(coachBody(), deps);
  assert.equal(result.reply, 'Poné un poco más en el centro del labio.');
  assert.equal(result.coachLeftToday, 2);
  const request = deps.llm.requests[0];
  assert.equal(request.effort, 'low');
  assert.match(request.messages[0].content, /App measurements now: .*falta/);
  assert.match(request.messages[0].content, /Question: ¿Cuánto labial/);
  await handleCoach(coachBody(), deps);
  await handleCoach(coachBody(), deps);
  await rejectsWith(handleCoach(coachBody(), deps), 429, 'quota_exhausted');
  // Al día siguiente (Argentina) vuelve.
  deps.clock.now = new Date('2026-12-04T03:00:00Z');
  assert.equal((await handleCoach(coachBody(), deps)).coachLeftToday, 2);
  assert.ok(!JSON.stringify(deps.logs).includes('labial'));
});

test('guía: rechazo o respuesta vacía no descuenta', async () => {
  const deps = makeDeps();
  deps.access.vip.add(USER);
  deps.llm.next = { text: '', refused: true };
  await rejectsWith(handleCoach(coachBody(), deps), 422, 'refused');
  deps.llm.next = { text: '   ' };
  await rejectsWith(handleCoach(coachBody(), deps), 422, 'refused');
  assert.equal((await handleMe(USER, deps)).coachLeftToday, 3);
});

test('me: sin VIP todo en 0; admin null (sin límite)', async () => {
  const deps = makeDeps();
  assert.deepEqual(await handleMe(USER, deps), {
    vip: false,
    admin: false,
    recipesLeftThisWeek: 0,
    recipeWeeklyQuota: 2,
    coachLeftToday: 0,
    coachDailyQuota: 3,
  });
  const admin = await handleMe(ADMIN, deps);
  assert.equal(admin.recipesLeftThisWeek, null);
  assert.equal(admin.coachLeftToday, null);
});
