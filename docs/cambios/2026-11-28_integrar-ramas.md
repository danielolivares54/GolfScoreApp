# 2026-11-28 — Integrar las ramas en `main` y conservar v1 y v2 de pantallas
Estado: APROBADO por Daniel en chat (28-nov-2026: "ok conserva la v1 de pantallas y la v2"). Los pasos marcados 🔒 piden confirmación de Daniel en el momento.
Rama: se trabaja directo sobre `main` (este cambio es justo crear el tronco).
Foco AIDOG: SUMA — ordena el proceso; no cambia la app.

## 1. Encargo

**Objetivo:** que `main` sea la única verdad (lo que está en el Mac, en GitHub y en TestFlight), sin perder nada.

**Situación medida el 28-nov (Claude chat, leyendo el repo):**
- `main` está en el 16-oct + 1 commit de AIDOG. Lo vigente está en `simplificacion-pantallas` (17-nov), **132 commits adelante y sin subir a GitHub**.
- El commit "AIDOG: skill aidog-gobierno v6" se aplicó por separado en 5 ramas (`main` 7d3de1a, `diseno/v2-vistas` 0ed1b66, `diseno/v2t` 318fb15, `feature/apuestas-por-rival-y-zoom` 1b570d5, y c53d561 en la línea vigente). Los 13 archivos son idénticos en todas, salvo `CLAUDE.md`. Ese es el único contenido "propio" de esas ramas.
- `gps/cgm` no tiene nada que no esté ya en `simplificacion-pantallas`.
- `release/sin-gps` solo agrega la versión 1.0.3 y su log (e05c7be = TestFlight 1.0.3).
- `backup/indice-voz-caddie-2026-10-16`: respaldo del índice del 16-oct.
- Worktree abandonado en `/private/tmp/release-wt` (marcado *prunable*).
- Sin commit en el árbol: `docs/GPS_SPEC.md` y `docs/PLAN_GOLFCOURSEAPI.md` (en stage), `Packages/CaddieGPS`, `tools/mapa_cgm`, `docs/mapa/`, `docs/ENCARGO_MARCADOR_CGM.md`, `docs/golfcourseapi_openapi_1.3.0.yml`, `.claude/skills/aidog-gobierno/references/artefactos/`, y la reorganización de docs de este día (ver punto 2). `CaddieGPS` **no** está conectado al proyecto de Xcode (0 referencias en `project.pbxproj`).

**Conservar v1 y v2 de pantallas (pedido de Daniel):**
- Ya hecho por Claude chat: etiqueta `pantallas-v1-y-v2` → e05c7be (TestFlight 1.0.3, 14-nov): tiene las 14 vistas `*View.swift` de la v1 y los 27 archivos de `V2/`. Ya existía `v1-vistas` (21-oct, antes de la V2).
- Recuperar un archivo de la v1 cuando se quiera: `git checkout pantallas-v1-y-v2 -- Caddy_Score/ContentView.swift`.
- Los docs de pantallas (`MAPA_PANTALLAS_V4.md`, `PANTALLAS_MEJORA_V2.md`, `SET_PANTALLAS_UI_V3.md`, `docs/DISENO_V2/`, `docs/DISENO_V3/`, `docs/REVISION_2026-11-15/`) se quedan donde están.
- La app sigue con una sola vista (V2), como se decidió el 15-nov. **Si Daniel quiere la v1 viva otra vez dentro de la app, es otro cambio** (no este).

**Pasos:**
1. `git status` y confirmar que estás en `simplificacion-pantallas`. Si hay otra cosa sin commit además de lo listado arriba, para y avisa.
2. Commit en `simplificacion-pantallas` con todo lo pendiente listado arriba (GPS sin conectar + docs). Mensaje: `Docs y GPS sin conectar a la app; un archivo por cambio (docs/cambios); docs obsoletos a docs/OBSOLETO` · Log: este archivo. 🔒 commit
3. Etiqueta del respaldo: `git tag respaldo-indice-2026-10-16 backup/indice-voz-caddie-2026-10-16`.
4. `git checkout main` y `git merge simplificacion-pantallas`. Conflicto esperado solo en `CLAUDE.md`: **quedarse con la versión de `simplificacion-pantallas`** (es la vigente). Cualquier otro conflicto: para y avisa.
5. `git merge release/sin-gps` (trae 1.0.3 y su log). Si hay conflicto en `project.pbxproj`, quedarse con `MARKETING_VERSION = 1.0.3` y lo demás de `main`.
6. Build iPhone y reloj + todos los tests (deben ser 300 de 300). Si algo falla, para; no corrijas código en este cambio.
7. 🔒 `git push origin main --tags` (sube 132 commits que hoy solo están en el Mac).
8. 🔒 Borrar ramas ya integradas, local y en GitHub: `simplificacion-pantallas`, `gps/cgm`, `release/sin-gps`, `diseno/v2-vistas`, `diseno/v2t`, `feature/apuestas-por-rival-y-zoom`, `backup/indice-voz-caddie-2026-10-16`. Antes, para cada una: `git rev-list main..RAMA` debe salir vacío **o** solo el commit duplicado de AIDOG (verifica que sus archivos sean iguales a los de `main` con `git diff main RAMA -- .claude docs/AIDOG`). Si una rama tiene otra cosa, no la borres y avisa.
9. `git worktree prune`.
10. `Resumen_CaddyScore_y_Correccion.txt` está como **recurso dentro de la app** (`project.pbxproj`, Resources) y es un fragmento viejo de Swift. Quítalo del target y muévelo a `docs/OBSOLETO/`. 🔒 commit junto con el paso 6 si todo pasa.

**Qué NO se toca:** código Swift, cálculo, V2T, reloj, catálogo. Ni una línea de lógica.

**Cómo se prueba (pasa / no pasa):**
- `git branch -a` muestra solo `main` (y `origin/main`).
- `git log origin/main -1` = `git log main -1`.
- `git tag` incluye `pantallas-v1-y-v2`, `v1-vistas`, `testflight-1.0.3-2026-11-14`, `respaldo-indice-2026-10-16`.
- Build iPhone y reloj ✅, tests 300/300 ✅.
- `git show pantallas-v1-y-v2:Caddy_Score/ContentView.swift | head` muestra la v1.

**Regla desde aquí:** `main` = verdad. Una rama `cambio/AAAA-MM-DD-tema` por cambio, se integra y se borra. Cada build de TestFlight sale de `main` con etiqueta `testflight-X.Y.Z-AAAA-MM-DD`. Ver `docs/cambios/README.md`.

## 2. Reporte de Xcode
| Punto | Hecho | Archivos | Verificado cómo |
| --- | --- | --- | --- |
| 1. `git status` | Sí. Rama `simplificacion-pantallas`; lo pendiente coincidía con la lista del encargo | — | `git status --short` |
| 2. Commit | Sí, con el sí de Daniel. Cambio pedido: `.claude/skills/aidog-gobierno/references/artefactos/` (es del proyecto GMM) **no entra** y se agregó al `.gitignore`. Commit `c77e071` en `simplificacion-pantallas` | `.gitignore` + lo listado | `git status` tras `git add -A`: la carpeta no aparece |
| 3. Etiqueta | Sí: `respaldo-indice-2026-10-16` → `backup/indice-voz-caddie-2026-10-16` | — | comando sin error |
| 4. Merge a `main` | Sí, `02afbf7`. **Dos conflictos** (add/add), no uno: `CLAUDE.md` (previsto) y `docs/AIDOG/ESTADO_CS.md` (no previsto: `main` tenía la versión del 16-oct). Paré y avisé; Daniel autorizó quedarse con la versión de `simplificacion-pantallas` en ambos | `CLAUDE.md`, `docs/AIDOG/ESTADO_CS.md` | `git checkout --theirs`; 0 marcadores `<<<<<<<` en los dos; 0 archivos sin resolver |
| 5. Merge `release/sin-gps` | Sí, sin conflicto (estrategia ort). Trae 1.0.3 y su log | `project.pbxproj`, `docs/AIDOG/log/2026-11-14_release-sin-gps-1.0.3.md` | `MARKETING_VERSION = 1.0.3` en 4 configuraciones; 2 quedan en `1.0` (ver nota) |
| 6. Build y tests | Sí | — | Ver abajo |
| 10. Quitar el `.txt` del target | Sí. 4 referencias borradas de `project.pbxproj`; archivo movido con `git mv` a `docs/OBSOLETO/` con encabezado OBSOLETO. El primer build tras el cambio salió "cancelado por una interacción en Xcode" (0.4 s); se repitió y compiló | `project.pbxproj`, `docs/OBSOLETO/Resumen_CaddyScore_y_Correccion.txt` | grep: 0 referencias; build iPhone ✅, build reloj ✅, tests 304 de 304 ✅ (repetidos después del cambio) |
| 7. Push | Sí, con el sí de Daniel. `git push origin main --tags`: `9a79346..1ee6c32`; etiquetas nuevas `pantallas-v1-y-v2` y `respaldo-indice-2026-10-16` | — | `git log origin/main -1` = `git log main -1` = `1ee6c32` |
| 8. Borrar ramas | Sí, con el sí de Daniel, las 7: `simplificacion-pantallas`, `gps/cgm`, `release/sin-gps`, `diseno/v2-vistas`, `diseno/v2t`, `feature/apuestas-por-rival-y-zoom`, `backup/indice-voz-caddie-2026-10-16`. En GitHub se borraron las 4 que existían (`release/sin-gps`, `diseno/v2-vistas`, `diseno/v2t`, `feature/apuestas-por-rival-y-zoom`) | — | Antes: `rev-list main..RAMA` vacío en 3 ramas y solo el commit duplicado de AIDOG en 3; en esas ramas `ESTADO_CS.md` era la única diferencia y es la versión vieja. `git branch -a` ahora: solo `main` y `origin/main` |
| 9. `git worktree prune` | Sí (antes de borrar las ramas, porque `release/sin-gps` tenía el worktree de `/private/tmp/release-wt`) | — | `git worktree list` muestra solo el repo |

**Excepción a la regla del paso 8 (decidida por Daniel):** `backup/indice-voz-caddie-2026-10-16` tenía el commit propio `c5a5cf2` (no de AIDOG), y la regla dice "no la borres y avisa". El documento se contradice: el paso 3 crea la etiqueta de respaldo justo para sustituirla y el paso 8 la lista para borrar. Se avisó, se recomendó borrarla porque `respaldo-indice-2026-10-16` apunta al mismo `c5a5cf2` y está en GitHub, y Daniel respondió "haz lo recomendado". Para recuperarla: `git checkout -b backup/indice respaldo-indice-2026-10-16`.
Se usó `git branch -D` (no `-d`) en las ramas con el commit duplicado de AIDOG y en la de respaldo, porque `-d` las rechaza al no estar fusionadas.

Build iPhone (esquema Caddy_Score): ✅ compila. El primer intento con `buildForTesting` falló en 1.4 s con "Unable to resolve Swift module dependency 'Caddy_Score'" (orden de compilación tras abrir Xcode); repetido tras compilar la app, ✅. No toqué código.
Build reloj (esquema CaddieWatch Watch App, destino Series 12 42 mm simulador): ✅ compila.
Tests: **304 de 304 pasan** (el encargo decía 300; hay 4 más que la meta, ninguno falla). Esquema de Xcode devuelto a Caddy_Score.

Notas:
- `MARKETING_VERSION`: 4 configuraciones en 1.0.3 y 2 en `1.0`. No sé a qué target pertenecen las dos de 1.0; no las toqué.
- `git status` tras el merge: sin archivos sin commit extra (verificar en el paso siguiente).

No pude verificar: instalación en iPhone o reloj físico, ni TestFlight (fuera de este encargo). `origin/main` aún no tiene nada de esto: el push es el paso 7.

## 3. Revisión
_(lo llena Claude chat)_

## 4. Decisión de Daniel
- 28-nov-2026 12:11 — Aprueba el cambio y pide conservar v1 y v2 de pantallas (resuelto con la etiqueta `pantallas-v1-y-v2`; la app sigue solo con V2).
- 28-nov-2026 12:22 — "Autorizo todo lo que recomiendas":
  - Repo = única fuente de AIDOG para Caddie Score. La copia de `ESTADO_CS.md` en Drive quedó marcada HISTÓRICO (descripción del archivo).
  - **GPS sin rama larga.** El paquete `Packages/CaddieGPS` y sus docs entran a `main` sin conectar a la app (paso 2). Cuando se retome: interruptor `gpsEnabled` apagado por defecto y cada paso del GPS como cambio corto (`cambio/AAAA-MM-DD-gps-tema`) que se integra a `main` en días, no semanas. Motivo: las ramas largas son lo que dejó a `main` 132 commits atrás.
- Los pasos 🔒 (commit, push, borrar ramas) siguen pidiendo un sí de Daniel en el momento, en Xcode.

---
**Reorganización de docs hecha por Claude chat el 28-nov (sin commit, entra en el paso 2):**
- `docs/cambios/README.md` y este archivo (nuevos).
- Movidos a `docs/OBSOLETO/` con encabezado OBSOLETO: `WORKING_AGREEMENT.md` (describía Codex, servidor y base de datos que no existen) y `RECOVERY_CHECKLIST.md` (lista de octubre ya cubierta).
- `docs/AIDOG/ESTADO_CS.md` actualizado a la realidad y `docs/TODO_ROADMAP.md` queda como la única lista de pendientes.
- `CLAUDE.md`: sección "Un archivo por cambio".
