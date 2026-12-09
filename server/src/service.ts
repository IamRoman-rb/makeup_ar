// Lógica de los endpoints, sin HTTP: todo lo externo entra por ServiceDeps,
// así se testea sin red. Contrato en docs/ar_engine/AI_SERVER.md.
//
// Orden en cada pedido: entrada -> acceso (VIP o admin) -> cuota (reserva) ->
// Claude -> validación -> se libera la cuota si no hubo nada útil -> log
// solo con números (nunca el texto de la persona ni la respuesta).
import { randomUUID } from 'node:crypto';

import { AccessResolver, RevenueCatUnavailableError } from './entitlements';
import { LlmClient, LlmMessage, LlmUnavailableError } from './llm';
import { coachContext, coachSystem, promptSystem, promptUser, remixSystem, remixUser } from './prompt';
import { QuotaBucket, QuotaStore, dayKey, weekKey } from './quota';
import { isValidRecipe } from './recipeSchema';

export const MAX_PROMPT_LENGTH = 300;
export const MAX_VARIANTS = 3;
export const MAX_RECIPE_JSON = 16 * 1024;
export const MAX_COACH_MESSAGES = 12;
export const MAX_COACH_MESSAGE_LENGTH = 500;
// Las respuestas de la IA vuelven como historial: pueden ser más largas.
export const MAX_COACH_REPLY_LENGTH = 2000;
export const MAX_COACH_CONTEXT_JSON = 8 * 1024;
export const LOCALES: readonly string[] = ['es', 'en', 'pt', 'fr'];
const USER_ID = /^[A-Za-z0-9_-]{8,128}$/;

export type ErrorCode =
  | 'invalid_input'
  | 'not_vip'
  | 'quota_exhausted'
  | 'unavailable'
  | 'refused'
  | 'no_valid_variants'
  | 'not_found'
  | 'unauthorized'
  | 'admin_disabled'
  | 'dni_taken'
  | 'identity_disabled'
  | 'internal';

export class ApiError extends Error {
  constructor(
    readonly status: number,
    readonly code: ErrorCode,
    message: string,
    /** Detalle para quien llama (p. ej. errores de esquema de una receta). */
    readonly details?: unknown,
  ) {
    super(message);
  }
}

export interface ServiceDeps {
  llm: LlmClient;
  quota: QuotaStore;
  access: AccessResolver;
  recipeWeeklyQuota: number;
  coachDailyQuota: number;
  now(): Date;
  log(entry: Record<string, unknown>): void;
}

function invalid(message: string): ApiError {
  return new ApiError(400, 'invalid_input', message);
}

function asObject(data: unknown): Record<string, unknown> {
  if (typeof data !== 'object' || data === null || Array.isArray(data)) throw invalid('Entrada inválida.');
  return data as Record<string, unknown>;
}

export function parseUserId(value: unknown): string {
  if (typeof value !== 'string' || !USER_ID.test(value)) throw invalid('userId inválido.');
  return value;
}

function parseLocale(value: unknown): string {
  if (typeof value !== 'string' || !LOCALES.includes(value)) throw invalid('locale inválido.');
  return value;
}

async function requireAccess(deps: ServiceDeps, userId: string) {
  try {
    const access = await deps.access.resolve(userId);
    if (!access.vip && !access.admin) throw new ApiError(402, 'not_vip', 'La IA es parte del VIP.');
    return access;
  } catch (error) {
    if (error instanceof RevenueCatUnavailableError) {
      throw new ApiError(503, 'unavailable', 'No se pudo verificar la suscripción.');
    }
    throw error;
  }
}

/** Cupo restante; null = sin límite (admin). */
function remaining(deps: ServiceDeps, userId: string, admin: boolean, bucket: QuotaBucket): number | null {
  if (admin) return null;
  const now = deps.now();
  const limit = bucket === 'recipe' ? deps.recipeWeeklyQuota : deps.coachDailyQuota;
  const period = bucket === 'recipe' ? weekKey(now) : dayKey(now);
  return Math.max(0, limit - deps.quota.used(userId, bucket, period));
}

// ---------------------------------------------------------------- /v1/me

export interface MeResult {
  vip: boolean;
  admin: boolean;
  recipesLeftThisWeek: number | null;
  recipeWeeklyQuota: number;
  coachLeftToday: number | null;
  coachDailyQuota: number;
}

export async function handleMe(userIdRaw: unknown, deps: ServiceDeps): Promise<MeResult> {
  const userId = parseUserId(userIdRaw);
  let access;
  try {
    access = await deps.access.resolve(userId);
  } catch (error) {
    if (error instanceof RevenueCatUnavailableError) {
      throw new ApiError(503, 'unavailable', 'No se pudo verificar la suscripción.');
    }
    throw error;
  }
  const allowed = access.vip || access.admin;
  return {
    vip: access.vip,
    admin: access.admin,
    recipesLeftThisWeek: allowed ? remaining(deps, userId, access.admin, 'recipe') : 0,
    recipeWeeklyQuota: deps.recipeWeeklyQuota,
    coachLeftToday: allowed ? remaining(deps, userId, access.admin, 'coach') : 0,
    coachDailyQuota: deps.coachDailyQuota,
  };
}

// ----------------------------------------------------------- /v1/recipes

interface RecipeInput {
  userId: string;
  kind: 'prompt' | 'remix';
  text: string;
  locale: string;
  baseRecipe?: unknown;
}

function parseRecipeInput(data: unknown): RecipeInput {
  const input = asObject(data);
  const userId = parseUserId(input.userId);
  const kind = input.kind;
  if (kind !== 'prompt' && kind !== 'remix') throw invalid('kind inválido.');
  const text = typeof input.text === 'string' ? input.text.trim() : '';
  if (text.length === 0 || text.length > MAX_PROMPT_LENGTH) {
    throw invalid(`El texto tiene que tener entre 1 y ${MAX_PROMPT_LENGTH} caracteres.`);
  }
  const locale = parseLocale(input.locale);
  if (kind === 'prompt') return { userId, kind, text, locale };
  const baseRecipe = input.baseRecipe;
  if (JSON.stringify(baseRecipe ?? null).length > MAX_RECIPE_JSON || !isValidRecipe(baseRecipe)) {
    throw invalid('La receta base no es válida.');
  }
  return { userId, kind, text, locale, baseRecipe };
}

/** El JSON de la respuesta, aunque venga entre ``` (no debería). */
function extractJson(text: string): unknown {
  const trimmed = text.trim();
  const start = trimmed.indexOf('{');
  const end = trimmed.lastIndexOf('}');
  if (start < 0 || end <= start) throw new SyntaxError('sin objeto JSON');
  return JSON.parse(trimmed.slice(start, end + 1));
}

/** Variantes válidas de la respuesta del modelo (0 a MAX_VARIANTS). */
export function validVariants(text: string): { valid: unknown[]; invalid: number } {
  let parsed: unknown;
  try {
    parsed = extractJson(text);
  } catch {
    return { valid: [], invalid: 1 };
  }
  const variants = (parsed as { variants?: unknown })?.variants;
  if (!Array.isArray(variants)) return { valid: [], invalid: 1 };
  const valid: unknown[] = [];
  let invalidCount = 0;
  for (const variant of variants.slice(0, MAX_VARIANTS)) {
    if (isValidRecipe(variant)) valid.push(variant);
    else invalidCount++;
  }
  return { valid, invalid: invalidCount + Math.max(0, variants.length - MAX_VARIANTS) };
}

export interface RecipeResult {
  variants: unknown[];
  discarded: number;
  model: string;
  requestId: string;
  recipesLeftThisWeek: number | null;
}

export async function handleRecipes(data: unknown, deps: ServiceDeps): Promise<RecipeResult> {
  const input = parseRecipeInput(data);
  const access = await requireAccess(deps, input.userId);
  const period = weekKey(deps.now());
  if (!access.admin && !deps.quota.reserve(input.userId, 'recipe', period, deps.recipeWeeklyQuota)) {
    throw new ApiError(429, 'quota_exhausted', 'Se agotaron los filtros con IA de esta semana.');
  }
  const release = () => {
    if (!access.admin) deps.quota.release(input.userId, 'recipe', period);
  };

  const requestId = randomUUID();
  const started = Date.now();
  const request =
    input.kind === 'prompt'
      ? { system: promptSystem(), user: promptUser(input.locale, input.text) }
      : { system: remixSystem(), user: remixUser(input.locale, input.text, input.baseRecipe) };
  let response;
  try {
    response = await deps.llm.complete({
      system: request.system,
      messages: [{ role: 'user', content: request.user }],
      effort: 'medium',
      maxTokens: 16000,
    });
  } catch (error) {
    release();
    deps.log({ requestId, route: 'recipes', kind: input.kind, outcome: 'llm_unavailable', ms: Date.now() - started });
    if (error instanceof LlmUnavailableError) throw new ApiError(503, 'unavailable', 'La IA no está disponible.');
    throw new ApiError(500, 'internal', 'Error de la IA.');
  }
  const { valid, invalid: discarded } = response.refused ? { valid: [], invalid: 0 } : validVariants(response.text);
  if (valid.length === 0) release();
  deps.log({
    requestId,
    route: 'recipes',
    kind: input.kind,
    model: response.model,
    admin: access.admin,
    promptLength: input.text.length,
    valid: valid.length,
    discarded,
    refused: response.refused,
    inTokens: response.inputTokens,
    outTokens: response.outputTokens,
    cacheRead: response.cacheReadTokens,
    ms: Date.now() - started,
  });
  if (response.refused) throw new ApiError(422, 'refused', 'La IA no pudo crear ese look.');
  if (valid.length === 0) throw new ApiError(422, 'no_valid_variants', 'La IA no devolvió ningún look válido.');
  return {
    variants: valid,
    discarded,
    model: response.model,
    requestId,
    recipesLeftThisWeek: remaining(deps, input.userId, access.admin, 'recipe'),
  };
}

// -------------------------------------------------------- /v1/coach/chat

interface CoachInput {
  userId: string;
  locale: string;
  look: unknown;
  state: unknown;
  messages: LlmMessage[];
}

function parseCoachInput(data: unknown): CoachInput {
  const input = asObject(data);
  const userId = parseUserId(input.userId);
  const locale = parseLocale(input.locale);
  const look = input.look ?? null;
  const state = input.state ?? null;
  if (JSON.stringify({ look, state }).length > MAX_COACH_CONTEXT_JSON) throw invalid('Contexto demasiado grande.');
  const raw = input.messages;
  if (!Array.isArray(raw) || raw.length === 0 || raw.length > MAX_COACH_MESSAGES) throw invalid('messages inválido.');
  const messages: LlmMessage[] = [];
  raw.forEach((item, index) => {
    const message = asObject(item);
    const role = message.role;
    const content = typeof message.content === 'string' ? message.content.trim() : '';
    // Alternados, empezando y terminando con la persona.
    const expected = index % 2 === 0 ? 'user' : 'assistant';
    if (role !== expected) throw invalid('Los mensajes tienen que alternar, empezando por el usuario.');
    const max = expected === 'user' ? MAX_COACH_MESSAGE_LENGTH : MAX_COACH_REPLY_LENGTH;
    if (content.length === 0 || content.length > max) throw invalid('Mensaje vacío o largo.');
    messages.push({ role: expected, content });
  });
  if (messages[messages.length - 1].role !== 'user') throw invalid('El último mensaje tiene que ser del usuario.');
  return { userId, locale, look, state, messages };
}

export interface CoachResult {
  reply: string;
  model: string;
  coachLeftToday: number | null;
}

export async function handleCoach(data: unknown, deps: ServiceDeps): Promise<CoachResult> {
  const input = parseCoachInput(data);
  const access = await requireAccess(deps, input.userId);
  const period = dayKey(deps.now());
  if (!access.admin && !deps.quota.reserve(input.userId, 'coach', period, deps.coachDailyQuota)) {
    throw new ApiError(429, 'quota_exhausted', 'Se agotaron las preguntas a la IA de hoy.');
  }
  const release = () => {
    if (!access.admin) deps.quota.release(input.userId, 'coach', period);
  };

  // El contexto (look y mediciones) va con la última pregunta: el historial
  // anterior no cambia y la caché de prompts lo reutiliza.
  const messages = input.messages.slice();
  const last = messages[messages.length - 1];
  messages[messages.length - 1] = {
    role: 'user',
    content: `${coachContext({ locale: input.locale, look: input.look, state: input.state })}\nQuestion: ${last.content}`,
  };

  const started = Date.now();
  let response;
  try {
    response = await deps.llm.complete({ system: coachSystem(), messages, effort: 'low', maxTokens: 4000 });
  } catch (error) {
    release();
    deps.log({ route: 'coach', outcome: 'llm_unavailable', ms: Date.now() - started });
    if (error instanceof LlmUnavailableError) throw new ApiError(503, 'unavailable', 'La IA no está disponible.');
    throw new ApiError(500, 'internal', 'Error de la IA.');
  }
  const reply = response.text.trim();
  deps.log({
    route: 'coach',
    model: response.model,
    admin: access.admin,
    turns: input.messages.length,
    refused: response.refused,
    replyLength: reply.length,
    inTokens: response.inputTokens,
    outTokens: response.outputTokens,
    cacheRead: response.cacheReadTokens,
    ms: Date.now() - started,
  });
  if (response.refused || reply.length === 0) {
    release();
    throw new ApiError(422, 'refused', 'La IA no pudo responder eso.');
  }
  return { reply, model: response.model, coachLeftToday: remaining(deps, input.userId, access.admin, 'coach') };
}
