// Configuración del servidor desde el entorno (server/.env, ver .env.example).
// Los valores secretos nunca se loguean.

export interface ServerConfig {
  anthropicApiKey: string | undefined;
  revenueCatSecretKey: string | undefined;
  entitlement: string;
  adminUserIds: ReadonlySet<string>;
  recipeWeeklyQuota: number;
  coachDailyQuota: number;
  model: string;
  fallback: boolean;
  host: string;
  port: number;
  dbPath: string;
  catalogDbPath: string;
  /** Token de las rutas de admin del catálogo; sin él, apagadas. */
  adminApiToken: string | undefined;
  /** Base de los DNI (solo huellas HMAC). */
  identityDbPath: string;
  /** Secreto del HMAC de los DNI; sin él, el control de DNI está apagado. */
  dniPepper: string | undefined;
}

function intOr(value: string | undefined, fallback: number, min: number): number {
  const parsed = Number.parseInt(value ?? '', 10);
  return Number.isFinite(parsed) && parsed >= min ? parsed : fallback;
}

function nonEmpty(value: string | undefined): string | undefined {
  const trimmed = value?.trim();
  return trimmed ? trimmed : undefined;
}

export function readConfig(env: NodeJS.ProcessEnv): ServerConfig {
  return {
    anthropicApiKey: nonEmpty(env.ANTHROPIC_API_KEY),
    revenueCatSecretKey: nonEmpty(env.REVENUECAT_SECRET_KEY),
    entitlement: nonEmpty(env.REVENUECAT_ENTITLEMENT) ?? 'vip',
    adminUserIds: new Set(
      (env.ADMIN_USER_IDS ?? '')
        .split(',')
        .map((id) => id.trim())
        .filter((id) => id.length > 0),
    ),
    recipeWeeklyQuota: intOr(env.RECIPE_WEEKLY_QUOTA, 2, 0),
    coachDailyQuota: intOr(env.COACH_DAILY_QUOTA, 20, 0),
    model: nonEmpty(env.CLAUDE_MODEL) ?? 'claude-opus-5-5',
    fallback: (env.CLAUDE_FALLBACK ?? 'true').trim().toLowerCase() !== 'false',
    host: nonEmpty(env.HOST) ?? '127.0.0.1',
    port: intOr(env.PORT, 8787, 1),
    dbPath: nonEmpty(env.DB_PATH) ?? 'data/quota.sqlite',
    catalogDbPath: nonEmpty(env.CATALOG_DB_PATH) ?? 'data/catalog.sqlite',
    adminApiToken: nonEmpty(env.ADMIN_API_TOKEN),
    identityDbPath: nonEmpty(env.IDENTITY_DB_PATH) ?? 'data/identity.sqlite',
    dniPepper: nonEmpty(env.DNI_PEPPER),
  };
}
