// Arranque: lee server/.env (si existe), arma las dependencias y escucha.
// En el VPS las variables llegan por EnvironmentFile (deploy/makeup-ai.service).
//   npm run dev   (compila y arranca)
// La key de Claude solo existe en este proceso; nunca se loguea.
import { existsSync } from 'node:fs';

import { SqliteCatalogStore } from './catalog';
import { readConfig } from './config';
import { SqliteIdentityStore } from './identity';
import { RevenueCatAccessResolver } from './entitlements';
import { createApp } from './http';
import { ClaudeClient } from './llm';
import { SqliteQuotaStore } from './quota';

if (existsSync('.env')) process.loadEnvFile('.env');
const config = readConfig(process.env);

if (!config.anthropicApiKey) {
  console.error('Falta ANTHROPIC_API_KEY en server/.env (ver .env.example).');
  process.exit(1);
}

const quota = new SqliteQuotaStore(config.dbPath);
const catalog = new SqliteCatalogStore(config.catalogDbPath);
const identity = new SqliteIdentityStore(config.identityDbPath);
const app = createApp({
  llm: new ClaudeClient(config.anthropicApiKey, config.model, config.fallback),
  quota,
  access: new RevenueCatAccessResolver({
    secretKey: config.revenueCatSecretKey,
    entitlement: config.entitlement,
    adminUserIds: config.adminUserIds,
  }),
  recipeWeeklyQuota: config.recipeWeeklyQuota,
  coachDailyQuota: config.coachDailyQuota,
  now: () => new Date(),
  log: (entry) => console.log(JSON.stringify({ t: new Date().toISOString(), ...entry })),
  catalog,
  adminApiToken: config.adminApiToken,
  identity,
  dniPepper: config.dniPepper,
});

app.listen(config.port, config.host, () => {
  console.log(
    `makeup_ar IA escuchando en http://${config.host}:${config.port} · modelo ${config.model}` +
      ` · respaldo ${config.fallback ? 'sí' : 'no'} · RevenueCat ${config.revenueCatSecretKey ? 'sí' : 'no (modo prueba)'}` +
      ` · admins ${config.adminUserIds.size} · cuotas ${config.recipeWeeklyQuota}/semana, ${config.coachDailyQuota}/día` +
      ` · catálogo v${catalog.version()} · admin del catálogo ${config.adminApiToken ? 'sí' : 'no'}` +
      ` · control de DNI ${config.dniPepper ? 'sí' : 'no'}`,
  );
});

function shutdown(): void {
  app.close(() => {
    quota.close();
    catalog.close();
    identity.close();
    process.exit(0);
  });
}
process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
