# Despliegue en DonWeb: paso a paso

Guía para poner la API (`server/`: catálogo de filtros e IA) en un Cloud Server de DonWeb.

**Reemplazá en cada comando:**
- `<DOMINIO>`: tu dominio, sin `api.` (por ejemplo `midominio.com.ar`);
- `<IP_VPS>`: la IP del servidor;
- `<EMAIL_CERTBOT>`: tu email, para los avisos de Let's Encrypt.

**Dónde corre cada comando:**
- "En tu PC": en **Git Bash**, parado en la raíz del repo (`D:\proyectos\ar_makeup_app`). Los comandos que andan igual en PowerShell lo dicen.
- "En el VPS": en la sesión SSH.

Tiempo total: entre 1 h y 1 h 30 min, sin contar la propagación del DNS.

Archivos que se usan, en `deploy/`:
- `setup_vps.sh`
- `nginx/makeup-api.conf`, `nginx/makeup-proxy.conf`
- `makeup-ai.service`
- `makeup-ai-release.sh`
- `deploy.sh`
- `backup.sh`, `makeup-ai-backup.cron`
- `env.production.example`

---

## 1. Clave SSH en Windows (5 min, antes de comprar)

En PowerShell o Git Bash:

```
ssh-keygen -t ed25519 -C "makeup-vps"
```

- Aceptá la ruta que propone (Enter).
- Poné una **frase de contraseña**: protege la clave si alguien copia el archivo.

Quedan dos archivos:
- `C:\Users\<tu usuario>\.ssh\id_ed25519` es la **privada**. No sale nunca de tu PC.
- `C:\Users\<tu usuario>\.ssh\id_ed25519.pub` es la **pública**: la que cargás en DonWeb.

Para ver la pública y copiarla:

```
cat ~/.ssh/id_ed25519.pub
```

Es una sola línea que empieza con `ssh-ed25519`.

## 2. Crear el servidor en DonWeb (15 min)

1. **Plan:** en el panel de DonWeb, **Cloud Server** (no "Hosting": el hosting compartido no corre Node). 1 vCPU y 1–2 GB de RAM alcanzan; el proceso usa unos 100 MB.
2. **Sistema operativo:** **Ubuntu 24.04 LTS**.
3. **Clave SSH:** si el formulario permite cargar una, pegá la línea de `id_ed25519.pub`.
   - Si no lo permite, DonWeb te manda la contraseña de root por mail. Entrá una vez con ella y cargá la clave desde tu PC:
     ```
     cat ~/.ssh/id_ed25519.pub | ssh root@<IP_VPS> "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
     ```
4. **IP:** anotá la **IP pública** (`<IP_VPS>`).
5. **Dominio:** si lo compraste en DonWeb, queda en el mismo panel.

## 3. DNS: `api.<DOMINIO>` → `<IP_VPS>` (5 min + propagación)

1. En la zona DNS del dominio (panel de DonWeb → Dominios → DNS), creá un **registro A**:

| Tipo | Nombre | Valor | TTL |
|---|---|---|---|
| A | `api` | `<IP_VPS>` | 3600 (o el mínimo que permita) |

2. Comprobá la propagación desde tu PC (anda igual en PowerShell):
   ```
   nslookup api.<DOMINIO>
   ```
   - Tiene que devolver `<IP_VPS>`. Puede tardar de minutos a unas horas.
   - Para preguntarle a otro DNS: `nslookup api.<DOMINIO> 8.8.8.8`.

> **certbot falla si el DNS todavía no apunta al VPS** (el paso 5 queda a medias). Mientras propaga, hacé el paso 4.

## 4. Preparar el VPS con `setup_vps.sh` (15–20 min)

1. Desde tu PC, subí la carpeta `deploy`:
   ```
   scp -r deploy root@<IP_VPS>:/root/
   ```
2. Entrá y corré el script en una sesión interactiva, porque te pide una contraseña:
   ```
   ssh root@<IP_VPS>
   bash /root/deploy/setup_vps.sh
   ```
3. En el medio te pide la **contraseña del usuario `deploy`**. Es la que va a pedir `sudo`; por SSH se entra solo con la clave. Guardala en tu gestor de contraseñas.
4. Al final muestra `ufw status` y las instrucciones para probar el acceso.

5. **Antes de cerrar la sesión de root**, abrí **otra** terminal en tu PC:
   ```
   ssh deploy@<IP_VPS>
   sudo -v
   ```
   `sudo -v` tiene que aceptar la contraseña.
   - **Si entra:** ya podés cerrar la sesión de root. Desde ahora se entra siempre como `deploy`; root ya no puede entrar por SSH.
   - **Si no entra, no cierres la sesión de root.** En ella:
     ```
     rm /etc/ssh/sshd_config.d/00-makeup.conf && systemctl reload ssh
     ```
     Después revisá `/home/deploy/.ssh/authorized_keys` y volvé a correr el script (es idempotente).

El script deja instalado:
- Node 22;
- nginx, certbot, ufw (22/80/443), fail2ban y sqlite3;
- los usuarios `makeup` (corre el servicio, sin shell) y `deploy`;
- `/opt/makeup-ai/{releases,data,public/thumbs,backups}`;
- la unidad `makeup-ai`, habilitada pero todavía sin arrancar;
- `makeup-ai-release` y `makeup-ai-backup`.

## 5. nginx y HTTPS con certbot (10 min)

1. Desde tu PC, subí de nuevo `deploy`, ahora como `deploy`:
   ```
   scp -r deploy deploy@<IP_VPS>:
   ```
2. En el VPS, como `deploy` (cambiá `midominio.com.ar` por tu dominio):
   ```
   sudo install -m 644 ~/deploy/nginx/makeup-proxy.conf /etc/nginx/snippets/makeup-proxy.conf
   sed 's/<DOMINIO>/midominio.com.ar/g' ~/deploy/nginx/makeup-api.conf | sudo tee /etc/nginx/sites-available/makeup-api >/dev/null
   sudo ln -sf /etc/nginx/sites-available/makeup-api /etc/nginx/sites-enabled/makeup-api
   sudo rm -f /etc/nginx/sites-enabled/default
   sudo nginx -t && sudo systemctl reload nginx
   ```
   `nginx -t` tiene que decir `syntax is ok` y `test is successful`.
3. Con el DNS ya propagado (paso 3):
   ```
   sudo certbot --nginx -d api.<DOMINIO> -m <EMAIL_CERTBOT> --agree-tos --redirect
   ```
   - certbot agrega el bloque 443, la redirección de HTTP a HTTPS y la renovación automática.
   - Para probar la renovación: `sudo certbot renew --dry-run`.
4. Opcional, cuando HTTPS ande: descomentá la línea `Strict-Transport-Security` en `/etc/nginx/sites-available/makeup-api` y corré:
   ```
   sudo nginx -t && sudo systemctl reload nginx
   ```

Por ahora `https://api.<DOMINIO>/v1/health` da **502**: falta el servidor Node (pasos 6 y 7).

## 6. Crear `/opt/makeup-ai/.env` (10 min)

Todas las variables, con un comentario cada una, están en `deploy/env.production.example`.

1. Generá en el VPS **dos** secretos distintos, corriendo dos veces:
   ```
   openssl rand -hex 32
   ```
   - el primero es el token de admin del catálogo (`ADMIN_API_TOKEN`);
   - el segundo es `DNI_PEPPER`, la clave con la que se guardan los DNI. **Este no se cambia nunca**: si cambia, los DNI ya registrados dejan de coincidir y se podrían repetir.

   Copialos a tu gestor de contraseñas y no los pegues en ningún archivo del repo.
2. Creá el archivo vacío con los permisos correctos y editalo:
   ```
   sudo install -m 600 -o makeup -g makeup /dev/null /opt/makeup-ai/.env
   sudo nano /opt/makeup-ai/.env
   ```
3. Copiá el contenido de `env.production.example` y completá estos valores. Van **sin comillas** y sin espacios alrededor del `=`.

| Variable | Qué va | De dónde sale |
|---|---|---|
| `ANTHROPIC_API_KEY` | La key de Claude | console.anthropic.com → Settings → API Keys → Create Key. Conviene una key solo para este servidor, con un límite de gasto mensual en la consola |
| `REVENUECAT_SECRET_KEY` | La key **secreta** v1 | app.revenuecat.com → Project settings → API keys → Secret API keys. No es la pública de la app |
| `REVENUECAT_ENTITLEMENT` | `vip` | El entitlement del VIP en RevenueCat |
| `ADMIN_USER_IDS` | Tu id de cuenta (y el de otros admins, separados por coma) | En la app: Perfil → Centro de privacidad → descargar datos → `account_id` |
| `RECIPE_WEEKLY_QUOTA`, `COACH_DAILY_QUOTA` | `2` y `20` | Ya están en la plantilla |
| `CLAUDE_MODEL`, `CLAUDE_FALLBACK` | `claude-opus-5-5` y `true` | Ya están en la plantilla |
| `ADMIN_API_TOKEN` | El primer secreto del punto 1 | `openssl rand -hex 32` |
| `DNI_PEPPER` | El segundo secreto del punto 1 | `openssl rand -hex 32`. Sin él, el registro de cuentas nuevas falla |
| `HOST`, `PORT` | `127.0.0.1` y `8787` | Solo nginx habla con Node |
| `DB_PATH`, `CATALOG_DB_PATH`, `IDENTITY_DB_PATH` | `/opt/makeup-ai/data/quota.sqlite`, `/opt/makeup-ai/data/catalog.sqlite` y `/opt/makeup-ai/data/identity.sqlite` | Rutas absolutas |

4. Guardá con `Ctrl+O`, Enter, y salí con `Ctrl+X`. Verificá los permisos:
   ```
   sudo ls -l /opt/makeup-ai/.env
   ```
   Tiene que decir `-rw------- 1 makeup makeup`.

## 7. Primer despliegue (10 min)

1. Desde tu PC, en Git Bash:
   ```
   bash deploy/deploy.sh <IP_VPS> <DOMINIO>
   ```
   El script:
   1. compila y testea `server/`;
   2. sube un paquete de unos 40 KB;
   3. en el VPS instala las dependencias de producción, cambia de release y reinicia;
   4. verifica `https://api.<DOMINIO>/v1/health`.

   Si un paso falla, se corta ahí. Si el servicio nuevo no responde, vuelve solo al release anterior.

   Para probarlo sin subir nada: `bash deploy/deploy.sh --dry-run`.

2. En el VPS:
   ```
   systemctl status makeup-ai
   journalctl -u makeup-ai -n 50 --no-pager
   ```
   La primera línea del log muestra:
   - el modelo;
   - si RevenueCat está activo;
   - los cupos;
   - la versión del catálogo;
   - si el admin del catálogo está prendido.

   Ninguna key aparece en el log.

## 8. Seed del catálogo y prueba de cada endpoint (10 min)

1. Cargá los presets. En el VPS:
   ```
   sudo -u makeup node /opt/makeup-ai/current/lib/src/seed.js --db /opt/makeup-ai/data/catalog.sqlite
   ```
   Tiene que decir `11 cargados o cambiados … versión 11`. Si lo corrés de nuevo, `0 cargados`. Si el catálogo tenía los 6 presets viejos, también dice cuántos borró.

   Las portadas de los filtros (`/thumbs/preset-<id>.webp`) las instala `makeup-ai-release` en cada deploy. En un VPS preparado antes del 2026-12-10, actualizá primero el script: `sudo install -m 755 -o root -g root ~/deploy/makeup-ai-release.sh /usr/local/bin/makeup-ai-release` (o corré de nuevo `setup_vps.sh`). Probá una: `curl -sI $API/thumbs/preset-gothic_black.webp` → `200`.

2. Probá desde tu PC:
   ```
   API=https://api.<DOMINIO>
   curl -s $API/v1/health
   curl -s "$API/v1/catalog" | head -c 300; echo
   curl -s "$API/v1/catalog?since=11"
   curl -s $API/v1/catalog/preset-gothic_vampire | head -c 300; echo
   curl -s -o /dev/null -w "%{http_code}\n" $API/v1/catalog/no-existe
   ```
   Resultados esperados:
   - `/v1/health` devuelve `{"ok":true}`;
   - `?since=11` devuelve `{"version":11,"items":[],"deleted":[]}` (en una base nueva);
   - `no-existe` devuelve `404`.

3. Probá el admin. En el VPS, sin mostrar el token en pantalla:
   ```
   TOKEN=$(sudo sed -n 's/^ADMIN_API_TOKEN=//p' /opt/makeup-ai/.env)
   curl -s -o /dev/null -w "%{http_code}\n" -X PUT http://127.0.0.1:8787/v1/admin/catalog/prueba -H "Authorization: Bearer malo"
   curl -s -X PUT http://127.0.0.1:8787/v1/admin/catalog/prueba \
     -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
     -d '{"name":{"es":"Prueba"},"category":"Lips","vipOnly":false,"recipe":{"schema":"makeup-recipe/2","name":"Prueba","lips":{"color":"#B3122D","opacity":0.8}}}'
   curl -s -X DELETE http://127.0.0.1:8787/v1/admin/catalog/prueba -H "Authorization: Bearer $TOKEN"
   unset TOKEN
   ```
   Resultados esperados:
   - con el token malo, `401`;
   - el PUT devuelve `{"item":…,"changed":true}`;
   - el DELETE devuelve `{"id":"prueba","deleted":true,"changed":true}`.

4. Probá la IA sin gastar tokens:
   ```
   curl -s "$API/v1/me?userId=<tu account_id>"
   ```
   Tiene que devolver `"admin":true`.

5. Probá el DNI único con un número de prueba (no uses uno real):
   ```
   curl -s -X POST $API/v1/identity/dni -H "Content-Type: application/json" -d '{"userId":"prueba-0001","dni":"10000001"}'
   curl -s -o /dev/null -w "%{http_code}
" -X POST $API/v1/identity/dni -H "Content-Type: application/json" -d '{"userId":"prueba-0002","dni":"10000001"}'
   curl -s -X DELETE $API/v1/identity/prueba-0001
   ```
   Resultados esperados: `{"ok":true,"outcome":"claimed"}`, después `409`, y `{"ok":true,"released":true}`.

## 9. Probar desde el E20 (15 min)

En tu PC, con el teléfono conectado:

```
flutter run --profile -d <id> --dart-define-from-file=env/revenuecat.json --dart-define=AI_SERVER_URL=https://api.<DOMINIO>
```

Va con HTTPS: no hace falta `adb reverse`, y la app sale del teléfono por la red normal (wifi o datos).

Qué probar:
- **Registro con DNI:** cuenta nueva con un DNI; otra cuenta (en el mismo teléfono o en otro) con el mismo DNI tiene que dar "Ese DNI ya está registrado". En modo avión: "Necesitás conexión…".
- **Cuenta vieja:** una cuenta creada antes de esta versión pide "Completá tus datos" al entrar.
- **Base cifrada:** el primer arranque con la versión nueva muestra `STARTUP db_encrypt` en logcat; anotá `STARTUP db` antes y después.
- **Guía con IA:** catálogo → un look → "Guíame" → "Preguntarle a la IA". Hacé una pregunta escrita y una por voz. La respuesta se lee en voz alta.
- **Cupo:** con una cuenta no admin y VIP, "Te quedan N preguntas hoy" baja. Sin VIP aparece el paywall.
- **Logs en el VPS:** `journalctl -u makeup-ai -f` muestra una línea por pregunta, con `ms` y tokens. No muestra textos.
- **Catálogo:** la app todavía muestra sus presets locales. Leer el catálogo del servidor es la Fase 2 (`CATALOG_API.md` §7).

## 10. Backups (10 min)

1. En el VPS, activá el cron diario (03:30 UTC, que son las 00:30 en Argentina) y hacé un backup a mano:
   ```
   sudo install -m 644 -o root -g root ~/deploy/makeup-ai-backup.cron /etc/cron.d/makeup-ai-backup
   sudo -u makeup /usr/local/bin/makeup-ai-backup
   ls -l /opt/makeup-ai/backups/
   ```
2. La primera descarga a tu PC. Desde Git Bash o PowerShell:
   ```
   mkdir -p ~/backups-makeup
   scp "deploy@<IP_VPS>:/opt/makeup-ai/backups/makeup-*.tar.gz" ~/backups-makeup/
   ```
   - Repetilo una vez por semana: en el VPS quedan solo 14 días, y si se pierde el VPS se pierden con él.
   - El log del cron está en `/opt/makeup-ai/backups/backup.log`.
3. Para restaurar:
   1. `sudo systemctl stop makeup-ai`;
   2. extraé el `.tar.gz` y copiá los `.sqlite` a `/opt/makeup-ai/data/` con dueño `makeup` (`sudo install -m 600 -o makeup -g makeup …`);
   3. `sudo systemctl start makeup-ai`.

## 11. Problemas comunes

| Síntoma | Causa probable | Qué hacer |
|---|---|---|
| `nslookup` no devuelve `<IP_VPS>` | El DNS no propagó o el registro está mal | Revisá que el registro A diga `api` y la IP. Esperá y probá con `nslookup api.<DOMINIO> 8.8.8.8` |
| certbot: `Challenge failed` / `NXDOMAIN` | El DNS todavía no apunta al VPS, o el 80 está cerrado | Esperá la propagación. `sudo ufw status` tiene que mostrar 80 abierto. Repetí el certbot |
| `502 Bad Gateway` | Node no está corriendo | `systemctl status makeup-ai` y `journalctl -u makeup-ai -n 50`. Lo típico es que falte el `.env`, o `ANTHROPIC_API_KEY` |
| El servicio se reinicia en bucle con `SQLITE_CANTOPEN` o `EACCES` en `data/` | Permisos de `data/`, o `DB_PATH` relativo | `sudo chown -R makeup:makeup /opt/makeup-ai/data` y `sudo chmod 750 /opt/makeup-ai/data`. Las rutas del `.env` tienen que ser absolutas |
| `EADDRINUSE` en el log | Otro proceso usa el 8787 | `sudo ss -ltnp \| grep 8787`. Pará ese proceso, o cambiá `PORT` en el `.env` y en el `upstream makeup_node` de `/etc/nginx/sites-available/makeup-api` |
| `deploy.sh`: `Permission denied (publickey)` | La clave no está en `/home/deploy/.ssh/authorized_keys` | Entrá como `deploy` desde otra sesión y agregala. Si ya no entra nadie, usá la consola web del panel de DonWeb |
| `deploy.sh`: `sudo: a password is required` | Falta la regla de sudoers | Corré de nuevo `setup_vps.sh` (avisa si la regla no validó) |
| `deploy.sh` corta en `npm test` | Falla un test en tu PC | No se subió nada: corregí y volvé a correrlo |
| `429 Too Many Requests` | Los límites por IP de nginx | Son por IP: en redes móviles muchas personas comparten una. Ajustá `rate` en `makeup-api.conf` |
| Una miniatura da 404 | Está fuera de `public/thumbs/` o con permisos 600 | `sudo install -m 644 -o makeup -g makeup … /opt/makeup-ai/public/thumbs/` |
