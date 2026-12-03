// Quién puede usar la IA: VIP activo en RevenueCat (verificado acá con la key
// secreta, nunca creyéndole a la app) o admin por ADMIN_USER_IDS.
//
// El ID es el de la cuenta local de la app, el mismo que la app usa en
// Purchases.logIn. RevenueCat se consulta con GET /v1/subscribers/{id}; la
// respuesta se guarda unos minutos para no consultar en cada mensaje.

export interface Access {
  vip: boolean;
  admin: boolean;
}

export interface AccessResolver {
  resolve(userId: string): Promise<Access>;
}

export class RevenueCatUnavailableError extends Error {}

export type FetchLike = (url: string, init: { headers: Record<string, string>; signal?: AbortSignal }) => Promise<{
  status: number;
  json(): Promise<unknown>;
}>;

interface CacheEntry {
  vip: boolean;
  at: number;
}

export interface RevenueCatOptions {
  secretKey: string | undefined;
  entitlement: string;
  adminUserIds: ReadonlySet<string>;
  fetch?: FetchLike;
  now?: () => number;
  cacheMs?: number;
  /** Un "no es VIP" se guarda menos: quien acaba de pagar no espera 5 minutos. */
  negativeCacheMs?: number;
}

/** true si el entitlement está activo en la respuesta de /v1/subscribers. */
export function isEntitlementActive(body: unknown, entitlement: string, nowMs: number): boolean {
  const entitlements = (body as { subscriber?: { entitlements?: Record<string, unknown> } })?.subscriber?.entitlements;
  const entry = entitlements?.[entitlement] as { expires_date?: string | null } | undefined;
  if (!entry || typeof entry !== 'object') return false;
  // Sin fecha de vencimiento: de por vida.
  if (entry.expires_date === null || entry.expires_date === undefined) return true;
  const expires = Date.parse(entry.expires_date);
  return Number.isFinite(expires) && expires > nowMs;
}

export class RevenueCatAccessResolver implements AccessResolver {
  private readonly cache = new Map<string, CacheEntry>();
  private readonly fetchFn: FetchLike;
  private readonly now: () => number;
  private readonly cacheMs: number;
  private readonly negativeCacheMs: number;

  constructor(private readonly options: RevenueCatOptions) {
    this.fetchFn = options.fetch ?? (globalThis.fetch as unknown as FetchLike);
    this.now = options.now ?? Date.now;
    this.cacheMs = options.cacheMs ?? 5 * 60 * 1000;
    this.negativeCacheMs = options.negativeCacheMs ?? 20 * 1000;
  }

  async resolve(userId: string): Promise<Access> {
    const admin = this.options.adminUserIds.has(userId);
    if (admin) return { vip: true, admin };
    return { vip: await this.vip(userId), admin };
  }

  private async vip(userId: string): Promise<boolean> {
    const key = this.options.secretKey;
    // Modo de prueba local: sin key nadie es VIP (solo pasan los admins).
    if (!key) return false;
    const now = this.now();
    const cached = this.cache.get(userId);
    if (cached && now - cached.at < (cached.vip ? this.cacheMs : this.negativeCacheMs)) return cached.vip;

    let response;
    try {
      response = await this.fetchFn(`https://api.revenuecat.com/v1/subscribers/${encodeURIComponent(userId)}`, {
        headers: { Authorization: `Bearer ${key}`, Accept: 'application/json' },
        signal: AbortSignal.timeout(8000),
      });
    } catch {
      throw new RevenueCatUnavailableError('RevenueCat no respondió');
    }
    // 404: nunca compró (sin suscriptor).
    if (response.status === 404) return this.remember(userId, false, now);
    if (response.status !== 200) throw new RevenueCatUnavailableError(`RevenueCat respondió ${response.status}`);
    const vip = isEntitlementActive(await response.json(), this.options.entitlement, now);
    return this.remember(userId, vip, now);
  }

  private remember(userId: string, vip: boolean, at: number): boolean {
    // Tope para que la caché no crezca sin límite.
    if (this.cache.size > 10_000) this.cache.clear();
    this.cache.set(userId, { vip, at });
    return vip;
  }
}
