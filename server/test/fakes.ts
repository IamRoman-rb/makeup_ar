// Dobles de prueba: Claude, acceso y reloj, sin red.
import { SqliteCatalogStore } from '../src/catalog';
import { SqliteIdentityStore } from '../src/identity';
import { Access, AccessResolver } from '../src/entitlements';
import { AppDeps } from '../src/http';
import { LlmClient, LlmRequest, LlmResponse } from '../src/llm';
import { SqliteQuotaStore } from '../src/quota';

export const VALID_RECIPE = {
  schema: 'makeup-recipe/2',
  name: 'Rojo clásico',
  lips: { color: '#B3122D', opacity: 0.85, finish: 'gloss', gloss: 0.6, lumaFollow: 0.35 },
};

export const USER = 'user-0001-aaaa';
export const ADMIN = 'admin-0001-aaaa';
/** Token de admin del catálogo de los tests (no es un secreto). */
export const ADMIN_TOKEN = 'token-de-prueba-del-catalogo';
export const DNI_PEPPER = 'pepper-de-prueba';

export class FakeLlm implements LlmClient {
  readonly requests: LlmRequest[] = [];
  next: Partial<LlmResponse> | Error = { text: JSON.stringify({ variants: [VALID_RECIPE, VALID_RECIPE, VALID_RECIPE] }) };

  async complete(request: LlmRequest): Promise<LlmResponse> {
    this.requests.push(request);
    if (this.next instanceof Error) throw this.next;
    return {
      text: '',
      model: 'claude-opus-5-5',
      refused: false,
      inputTokens: 10,
      outputTokens: 20,
      cacheReadTokens: 0,
      ...this.next,
    };
  }
}

export class FakeAccess implements AccessResolver {
  vip = new Set<string>();
  admins = new Set<string>([ADMIN]);
  error: Error | undefined;

  async resolve(userId: string): Promise<Access> {
    if (this.error) throw this.error;
    const admin = this.admins.has(userId);
    return { vip: admin || this.vip.has(userId), admin };
  }
}

export interface TestDeps extends AppDeps {
  llm: FakeLlm;
  access: FakeAccess;
  quota: SqliteQuotaStore;
  catalog: SqliteCatalogStore;
  identity: SqliteIdentityStore;
  logs: Record<string, unknown>[];
  clock: { now: Date };
}

export function makeDeps(): TestDeps {
  const logs: Record<string, unknown>[] = [];
  const clock = { now: new Date('2026-12-03T15:00:00Z') };
  return {
    llm: new FakeLlm(),
    access: new FakeAccess(),
    quota: new SqliteQuotaStore(':memory:'),
    recipeWeeklyQuota: 2,
    coachDailyQuota: 3,
    now: () => clock.now,
    log: (entry) => logs.push(entry),
    catalog: new SqliteCatalogStore(':memory:'),
    adminApiToken: ADMIN_TOKEN,
    identity: new SqliteIdentityStore(':memory:'),
    dniPepper: DNI_PEPPER,
    logs,
    clock,
  };
}
