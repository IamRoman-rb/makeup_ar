// DNI único entre teléfonos (docs/ar_engine/AI_SERVER.md §Identidad).
//
// El servidor nunca guarda el número: guarda HMAC-SHA256(DNI_PEPPER, dni). Sin
// el pepper (solo en el .env) una copia de la base no sirve para probar DNI
// por DNI. Una cuenta tiene un solo DNI y un DNI una sola cuenta.
//
// Límite conocido: las cuentas no tienen contraseña en el servidor; quien
// conozca el userId aleatorio de otra persona podría liberar su DNI. Es el
// mismo nivel de confianza que la cuota de la guía.
import { createHmac } from 'node:crypto';
import { mkdirSync } from 'node:fs';
import { dirname } from 'node:path';
import { DatabaseSync } from 'node:sqlite';

import { ApiError, parseUserId } from './service';

/** Solo dígitos, 7 u 8, sin cero adelante (la app ya lo normaliza). */
const DNI = /^[1-9][0-9]{6,7}$/;

export type ClaimOutcome = 'claimed' | 'already' | 'taken';

export interface IdentityStore {
  /** Reserva [hmac] para [userId]. 'taken' si es de otra cuenta o la cuenta ya tiene otro. */
  claim(hmac: string, userId: string, now: Date): ClaimOutcome;
  /** Libera el DNI de la cuenta. false si no tenía. */
  release(userId: string): boolean;
  close(): void;
}

export interface IdentityInput {
  userId: string;
  dni: string;
}

export function parseIdentityInput(body: unknown): IdentityInput {
  if (typeof body !== 'object' || body === null) throw new ApiError(400, 'invalid_input', 'Cuerpo inválido.');
  const { userId, dni } = body as Record<string, unknown>;
  const id = parseUserId(userId);
  if (typeof dni !== 'string' || !DNI.test(dni)) throw new ApiError(400, 'invalid_input', 'DNI inválido.');
  return { userId: id, dni };
}

export function dniHmac(pepper: string, dni: string): string {
  return createHmac('sha256', pepper).update(`makeup-dni:${dni}`).digest('hex');
}

export class SqliteIdentityStore implements IdentityStore {
  private readonly db: DatabaseSync;

  constructor(path: string) {
    if (path !== ':memory:') mkdirSync(dirname(path), { recursive: true });
    this.db = new DatabaseSync(path);
    this.db.exec('PRAGMA busy_timeout = 5000');
    if (path !== ':memory:') this.db.exec('PRAGMA journal_mode = WAL');
    this.db.exec(`CREATE TABLE IF NOT EXISTS identities (
      dni_hmac TEXT PRIMARY KEY,
      user_id TEXT NOT NULL UNIQUE,
      created_at TEXT NOT NULL
    );`);
  }

  claim(hmac: string, userId: string, now: Date): ClaimOutcome {
    this.db.exec('BEGIN IMMEDIATE');
    try {
      const owner = this.db.prepare('SELECT user_id FROM identities WHERE dni_hmac = ?').get(hmac) as
        | { user_id: string }
        | undefined;
      let outcome: ClaimOutcome;
      if (owner) {
        outcome = owner.user_id === userId ? 'already' : 'taken';
      } else {
        const other = this.db.prepare('SELECT 1 FROM identities WHERE user_id = ?').get(userId);
        if (other) {
          outcome = 'taken';
        } else {
          this.db.prepare('INSERT INTO identities (dni_hmac, user_id, created_at) VALUES (?, ?, ?)').run(
            hmac,
            userId,
            now.toISOString(),
          );
          outcome = 'claimed';
        }
      }
      this.db.exec('COMMIT');
      return outcome;
    } catch (error) {
      this.db.exec('ROLLBACK');
      throw error;
    }
  }

  release(userId: string): boolean {
    return Number(this.db.prepare('DELETE FROM identities WHERE user_id = ?').run(userId).changes) > 0;
  }

  close(): void {
    this.db.close();
  }
}
