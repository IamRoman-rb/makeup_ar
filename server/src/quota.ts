// Cuotas por persona en SQLite (node:sqlite, sin dependencias). Un solo
// proceso: cada operación es una sentencia atómica, así dos pedidos
// simultáneos no pasan el cupo.
//
// Flujo: reserve() antes de llamar a Claude (descuenta si hay lugar) y
// release() si la llamada falla o no dio nada válido: un error del modelo no
// le come el cupo a nadie.
import { mkdirSync } from 'node:fs';
import { dirname } from 'node:path';
import { DatabaseSync } from 'node:sqlite';

// Argentina no tiene horario de verano: UTC-3 fijo.
export const ARGENTINA_OFFSET_MS = -3 * 60 * 60 * 1000;

export type QuotaBucket = 'recipe' | 'coach';

export interface QuotaStore {
  /** Descuenta uno si quedan; false si ya se usaron [limit]. */
  reserve(userId: string, bucket: QuotaBucket, period: string, limit: number): boolean;
  /** Devuelve uno reservado (la llamada falló). */
  release(userId: string, bucket: QuotaBucket, period: string): void;
  used(userId: string, bucket: QuotaBucket, period: string): number;
}

function local(now: Date): Date {
  return new Date(now.getTime() + ARGENTINA_OFFSET_MS);
}

/** Día local de Argentina: "2026-12-03". */
export function dayKey(now: Date): string {
  return local(now).toISOString().slice(0, 10);
}

/** Semana ISO local de Argentina (empieza el lunes a las 00:00): "2026-W49". */
export function weekKey(now: Date): string {
  const d = local(now);
  const date = new Date(Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate()));
  // El jueves de esta semana decide el año ISO.
  const weekday = date.getUTCDay() || 7;
  date.setUTCDate(date.getUTCDate() + 4 - weekday);
  const yearStart = Date.UTC(date.getUTCFullYear(), 0, 1);
  const week = Math.ceil(((date.getTime() - yearStart) / 86_400_000 + 1) / 7);
  return `${date.getUTCFullYear()}-W${String(week).padStart(2, '0')}`;
}

export class SqliteQuotaStore implements QuotaStore {
  private readonly db: DatabaseSync;

  constructor(path: string) {
    if (path !== ':memory:') mkdirSync(dirname(path), { recursive: true });
    this.db = new DatabaseSync(path);
    this.db.exec(`CREATE TABLE IF NOT EXISTS usage (
      user_id TEXT NOT NULL,
      bucket TEXT NOT NULL,
      period TEXT NOT NULL,
      count INTEGER NOT NULL DEFAULT 0,
      PRIMARY KEY (user_id, bucket, period)
    )`);
  }

  reserve(userId: string, bucket: QuotaBucket, period: string, limit: number): boolean {
    if (limit <= 0) return false;
    this.db
      .prepare('INSERT OR IGNORE INTO usage (user_id, bucket, period, count) VALUES (?, ?, ?, 0)')
      .run(userId, bucket, period);
    const result = this.db
      .prepare('UPDATE usage SET count = count + 1 WHERE user_id = ? AND bucket = ? AND period = ? AND count < ?')
      .run(userId, bucket, period, limit);
    return Number(result.changes) === 1;
  }

  release(userId: string, bucket: QuotaBucket, period: string): void {
    this.db
      .prepare('UPDATE usage SET count = count - 1 WHERE user_id = ? AND bucket = ? AND period = ? AND count > 0')
      .run(userId, bucket, period);
  }

  used(userId: string, bucket: QuotaBucket, period: string): number {
    const row = this.db
      .prepare('SELECT count FROM usage WHERE user_id = ? AND bucket = ? AND period = ?')
      .get(userId, bucket, period) as { count: number } | undefined;
    return row?.count ?? 0;
  }

  close(): void {
    this.db.close();
  }
}
