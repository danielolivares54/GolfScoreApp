# Prompt para el agente de Xcode — simplificación de pantallas (17-nov-2026)

Copia todo lo que está debajo de la línea y pégalo en el agente de Xcode, con el proyecto `Caddy_Score` abierto.

---

Responde en español. Vas a simplificar pantallas de Caddie Score **sobre las que ya existen**: solo borrar o agregar cosas pequeñas. No hagas pantallas nuevas.

## Antes de tocar código

1. Lee `CLAUDE.md`, `docs/AIDOG/ESTADO_CS.md` y la última entrada de `docs/AIDOG/log/`.
2. Lee el encargo completo: `docs/DISENO_V3/SIMPLIFICACION_SOBRE_LO_ACTUAL.md`. Las opciones ya están elegidas: **Corrección A, Barra B, Resultado A, Switches A**.
3. Como el punto 7 toca el reloj, dime en 5 líneas qué entendiste y espera mi "ok" antes de modificar código.

## Reglas

- **No toques el cálculo ni el V2T**: nada en las reglas de `MatchManager` (apuestas, strokes, presiones, carry, unidades), ni en `VoiceHolePipelineV2`, `MatchInterpreter` o el contrato del reloj. La única excepción es el punto 5.
- Cada botón que se mueve abre **lo mismo que abre hoy**, con las mismas variables `show…`.
- Estilo: tokens de `CaddieStyleV2` (`CSV2`), tap mínimo 48 pt, textos en español.
- Nombra las pantallas por struct, no por número de línea.
- **No hagas commit.** Al terminar te digo si sí.
- Si llevas 2 intentos sin avanzar en algo, para y dime qué recomiendas.

## Cambios

1. **Hoyo · `HoleScreenV2`**
   - Borra de `topBar` los íconos Skins, Setup, Historial y Cerrar ronda.
   - Borra el chip `betsChip` ("Apuestas").
   - Agrega un solo botón "⋯" (`Menu`) con: Setup, Historial, Skins (solo si `isSkinsEnabled`), Apuestas de la ronda (abre `BetSwitchesSheetV2`, como hoy) y Cerrar ronda (con la misma confirmación).
   - El semáforo (`auditButton`) se queda, pero ahora abre `TarjetaV2` en vez de `AuditV2`.

2. **Barra · `RoundBarV2`**
   - Borra la pestaña "Reglas/Notas". Queda Tarjeta · Unidades · Mic · Resultado.
   - En `EventSheetV2` agrega al final un botón "Reglas / Notas ›" que abre la misma `NoteSheetV2(matchManager:hole:)`.
   - Ajusta la vista previa de `RoundBarV2` en `CaddieStyleV2.swift` si se rompe.

3. **Auditoría · `AuditV2`**
   - Antes de borrar, revisa que `CorrectionSheetV2` (desde `TarjetaV2`) corrige lo mismo que la hoja de `AuditV2`: score, putts, puesto de oye en par 3 y unidades. Si falta algo, **no borres**: dime qué falta.
   - Si está todo: borra `V2/AuditV2.swift`, su `.sheet` y `showAudit` en `HoleScreenV2`, y las referencias en el proyecto.
   - `ContrastV2` se queda (la voz lo usa).

4. **Resultado · `ResultadoV2`**
   - Borra la columna "$" de las tarjetas Individual y Parejas.
   - Borra la tarjeta del total en curso. El dinero queda solo en `MatchDetailV2`.
   - Agrega una columna "Match" (F9 + B9; usa el concepto "Match" de `matchResumenV2(for:)`).
   - En el encabezado, cambia "después de N hoyos" por algo en grande con el último hoyo y el nueve: "Al hoyo 14 · B9 en juego".
   - Se quedan las presiones bajo cada fila, tocar fila → `MatchDetailV2` y tocar Unid → log de unidades.
   - Ajusta `ResultadoV2DataTests` solo si prueban la columna $ o el total de esta pantalla. Avísame si cambias un test.

5. **Hoyo por hoyo · `MatchZoomView`**
   - Debajo de cada hoyo agrega una línea con el porqué ("Ganas por tu stroke", "Empate por tu stroke (neto 8 a 8)", "Pierdes 4 a 3", "Vas 2 arriba: abre presión").
   - Usa el mismo texto que ya arma `watchWhyV2` en `V2/CardAnswersV2.swift`: saca ese armado por hoyo a una función común de solo lectura y llámala desde los dos lados. **El reloj debe decir exactamente lo mismo que hoy**, así que corre los tests de `CardQuestionsTests` y `WatchCardCoordinatorTests`.
   - Para individual y parejas, si `pairZoomRows` lo permite. Si en parejas no es directo, hazlo solo en individual y dímelo.

6. **Log de unidades · `UnitLogDetailView`**
   - Que la línea diga quién hizo la unidad. Hoy, contra FER, sale "H14 · DAN · Birdie (−1)" cuando el birdie fue de FER; debe leerse "H14 · FER birdie → pierdes 1". Usa los campos de `UnitLogEntry` (`player`, `vs`, `units`, `type`, `detail`). Si los datos no permiten saber quién la hizo, dime y no inventes.

7. **Reloj · `CaddieWatch Watch App/ContentView.swift`**
   - Arriba, en todas las pantallas, un indicador fijo: "● iPhone" en verde si `WatchModel.reachable`, y "● Sin iPhone · se manda después" en dorado si no.
   - No cambies la cola ni los mensajes que ya existen.

8. **Switches · `BetSwitchesV2`**: no se borra; solo se abre desde "⋯" (punto 1).

## Verificación

- Build de `Caddy_Score` y de `CaddieWatch Watch App`.
- Todos los tests de `Caddy_ScoreTests` (hoy son 291) en verde. Si alguno cambia, dime cuál y por qué.
- En el simulador con la ronda demo (`loadDemo18`):
  - Desde el hoyo se llega a todo lo de antes, por la barra o por "⋯".
  - El semáforo abre la Tarjeta.
  - Unidades → "Reglas / Notas ›" abre las notas.
  - Resultado no muestra $; el detalle del match sí.
  - El zoom contra ROB muestra el porqué de cada hoyo (H10: ganas por tu stroke; H12: empate; H13: ganas 6 a 7).
  - El reloj muestra el indicador de conexión.
- Toma capturas de cada pantalla cambiada y guárdalas en `docs/DISENO_V3/capturas/`.

## Entrega para revisión (set de capturas en Google Drive)

Guarda todo en `~/Library/CloudStorage/GoogleDrive-daniel@dobusiness.com.mx/My Drive/CaddieScore/Revision_Xcode_AAAA-MM-DD/` (con la fecha del día):

- `capturas/`: PNG del simulador con la ronda demo (`loadDemo18`), en iPhone 17 Pro, iPhone SE y Apple Watch 42 mm y 46 mm. Nombre de cada archivo: `NN_pantalla_dispositivo.png` (por ejemplo `09_resultado_17pro.png`).
- `REPORTE.md`: archivos borrados y modificados, resultado del build de los dos targets, tests (cuántos pasan y cuáles cambiaste), qué no pudiste probar y cualquier diferencia con el encargo.

Capturas que necesito (iPhone 17 Pro; las marcadas con SE también en iPhone SE):

| NN | Pantalla | Qué debe verse |
|---|---|---|
| 01 | Hoyo (SE) | Barra de 4, botón "⋯", sin íconos arriba ni chip "Apuestas" |
| 02 | Menú "⋯" abierto | Setup, Historial, Skins (si está activo), Apuestas de la ronda, Cerrar ronda |
| 03 | Semáforo → Tarjeta | Se abre la Tarjeta, no Auditoría |
| 04 | Corrección desde la Tarjeta | La hoja al tocar una celda: score, putts, oye, unidades |
| 05 | Unidades | El botón "Reglas / Notas ›" al final |
| 06 | Notas | Abiertas desde Unidades |
| 07 | Contraste | Sigue abriendo desde la Tarjeta y desde la voz |
| 08 | Dictar el hoyo | Sin cambios (para comparar) |
| 09 | Resultado (SE) | Sin $ ni total; columna Match; "Al hoyo N · B9" en grande |
| 10 | Detalle del match vs ROB | Conceptos con su dinero y total |
| 11 | Hoyo por hoyo vs ROB · F9 | Una línea con el porqué en cada hoyo |
| 12 | Hoyo por hoyo vs ROB · B9 | Igual que 11 |
| 13 | Hoyo por hoyo de una pareja | El porqué, o una nota si en parejas no se hizo |
| 14 | Log de unidades vs FER | La línea del H14 dice que el birdie fue de FER |
| 15 | Hoyo con letra grande (XXL) | Que nada se encime ni se corte |
| 16 | Resultado con letra grande (XXL) | Igual que 15 |
| 17 | Reloj conectado (42 y 46 mm) | "● iPhone" arriba |
| 18 | Reloj sin iPhone (42 y 46 mm) | "● Sin iPhone · se manda después" y el aviso de cola |

Si una captura no se puede tomar, anótalo en `REPORTE.md` con el motivo.

## Al terminar

Dame un resumen corto con:
- Archivos borrados y modificados.
- Resultado del build y de los tests.
- Qué probaste en el simulador y qué no pudiste probar.

Después propón la entrada de log AIDOG (`docs/AIDOG/log/2026-11-17_simplificacion-pantallas.md`, plantilla en `.claude/skills/aidog-gobierno/assets/LOG_entrada_plantilla.md`). No la escribas ni hagas commit hasta que yo lo apruebe.
