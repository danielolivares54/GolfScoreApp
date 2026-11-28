# REPORTE — Simplificación de pantallas (17-nov-2026)

Encargo: `docs/DISENO_V3/PROMPT_XCODE_SIMPLIFICACION.md` (Corrección A · Barra B · Resultado A · Switches A).
Sin commit. Donde el encargo o los datos no cuadran, **lo dejé como está y lo marco en la sección 6** (no lo corregí).

## 1. Resumen

| | Resultado |
|---|---|
| Build `Caddy_Score` (iPhone) | ✅ compila |
| Build `CaddieWatch Watch App` | ✅ compila |
| Tests | ✅ **293 de 293** (los 291 de antes, sin cambiar ninguno, + 2 nuevos de `HoleWhyTests`) |
| Capturas | 15 de 18 (faltan 02, 17 y 18; ver sección 5) |
| Probado tocando en un simulador en marcha | ❌ no (ver sección 5) |

## 2. Archivos borrados (esta entrega)

- `V2/AuditV2.swift` (la pantalla Auditoría completa). Antes de borrarlo moví `CorrectionTargetV2` y `CorrectionSheetV2`, que vivían dentro y usan la Tarjeta y Contraste, al final de `V2/TarjetaV2.swift` **sin cambiarlas**.
- Del `HoleScreenV2`: `showAudit` y su `.sheet`, `betsChip` (chip "Apuestas"), `iconButton` (íconos Skins, Setup, Historial y Cerrar ronda), `showNota` y su `.sheet`.
- De `RoundBarV2`: la pestaña "Reglas/Notas" y su parámetro `onNota`.
- De `ResultadoV2`: la columna $ y la tarjeta del total en curso (`totalCard`, `summaryLine`).

## 3. Archivos modificados

| Archivo | Cambio |
|---|---|
| `V2/HoleScreenV2.swift` | Menú "⋯" (Setup, Historial, Skins si `isSkinsEnabled`, Apuestas de la ronda → `BetSwitchesSheetV2`, Cerrar ronda con su confirmación), mismas variables `show…`. El semáforo (`auditButton`) abre `TarjetaV2`. |
| `V2/CaddieStyleV2.swift` | `RoundBarV2` queda en 4: Tarjeta · Unidades · Mic · Resultado (+ vista previa). |
| `V2/EventSheetV2.swift` | Botón "Reglas / Notas ›" al final; abre la misma `NoteSheetV2(matchManager:hole:)`. |
| `V2/ResultadoV2.swift` | Sin columna $ ni total; columna **Match** (F9 + B9, número de `matchResumenV2(for:).match`); encabezado "Al hoyo N · B9 en juego" (último hoyo = `lastHoleHeldV2()`, nueve = `currentSegmentV2`). |
| `V2/MatchDetailDataV2.swift` | Función nueva de solo lectura `holeWhyV2(opponentAlias:segment:)`. |
| `Caddy_Score/MatchZoomView.swift` | Línea del porqué bajo cada hoyo (individual); nota en parejas; `UnitLogDetailView` dice quién hizo la unidad. |
| `CaddieWatch Watch App/ContentView.swift` | `ConnectionBadge` fijo arriba (`safeAreaInset`): "● iPhone" (verde) / "● Sin iPhone · se manda después" (dorado), con `model.reachable`. No toqué cola ni mensajes. |
| `Caddy_ScoreTests/HoleWhyTests.swift` | **Nuevo** (2 pruebas, ver sección 4). |
| Vistas previas `#Preview` (solo depuración) | Añadidas en `TarjetaV2`, `MatchZoomView` y el `ContentView` del reloj para poder capturar. No cambian la app. |

No toqué `MatchManager` (cálculo), `VoiceHolePipelineV2`, `MatchInterpreter`, `WatchShared` ni el contrato del reloj. **`watchWhyV2` y la voz del reloj están igual** (indicación de Daniel).

### Trabajo previo del 15-nov, también sin commit y en el mismo árbol
Borrado de 13 archivos de la v1 (`ContentView`, `GuidedSetupView`, `GuidedCaptureView`, `MoneyTrackerView`, `SetupWizardView`, `MatchSummaryView`, `HoleAuditView`, `RescueCaptureView`, `FuzzyReviewView`, `RoundHistoryView`, `ScorecardView`, `IntentTestView`, `CoursePickerView`) y edición manual de `project.pbxproj`. Ver `docs/AIDOG/log/2026-11-15_revision-pantallas.md`. **Conviene abrir el proyecto en Xcode y confirmar que carga limpio.**

## 4. Verificación contra la ronda demo

`HoleWhyTests` (pasan): contra ROB, **F9 = +2**; **H10 = "Ganas por tu stroke"**; **H12 = empate** ("Empate 9 a 9"); **H13 = "Ganas 6 a 7"**. También se ve en la captura 12.
Corrección de DAN en `Auditoría`: `CorrectionSheetV2` corrige score, putts, oye en par 3 y unidades (revisado en el código).

## 5. Capturas (`capturas/`) y lo que NO pude probar

**Todas son renders de Xcode Preview con la ronda demo (`loadDemo18`), en el canvas de iPhone 18 Pro (402 pt).** `loadDemo18` solo se llama desde previews y pruebas, no desde la app en marcha; y la herramienta de preview no me dejó elegir iPhone 16 (siempre renderizó en 18 Pro). **No hay capturas de iPhone 16 ni de iPhone SE.**

| NN | Estado | Archivo / motivo |
|---|---|---|
| 01 | ✅ | `01_hoyo_…` barra de 4, "⋯", sin íconos ni chip "Apuestas" |
| 02 | ❌ | Menú "⋯" abierto: el menú del sistema no sale en un render estático |
| 03 | ⚠️ | `03_tarjeta_destino_semaforo_…`: es la Tarjeta; que el semáforo la abra está por código, no lo toqué |
| 04 | ✅ | Hoja de corrección. No salen unidades porque el catálogo del preview no tiene manuales activas |
| 05 | ✅ | Unidades con "Reglas / Notas ›" al final |
| 06 | ✅ | Notas (incluye Reglas locales) |
| 07 | ✅ | Contraste (que se abra desde la Tarjeta y desde la voz está por código) |
| 08 | ✅ | Dictar el hoyo, sin cambios |
| 09 | ⚠️ | Resultado: sin columna $ ni total, con Match; **todavía hay dinero**, ver 6.1 |
| 10 | ✅ | Detalle del match vs ROB |
| 11 | ✅ | Hoyo por hoyo vs ROB · F9 |
| 12 | ✅ | Hoyo por hoyo vs ROB · B9, con el porqué |
| 13 | ✅ | Pareja, con la nota de que el porqué solo está en individuales |
| 14 | ✅ | Log de unidades vs FER: "H14 FER birdie → pierdes 1" |
| 15 | ✅ | Hoyo a letra **XX Large** |
| 16 | ✅ | Resultado a letra **XX Large** |
| 17 | ❌ | Reloj conectado: el preview del reloj no compila en modo preview (ver 6.9) |
| 18 | ❌ | Reloj sin iPhone: igual |

No probé: ningún toque real (semáforo → Tarjeta, menú "⋯", Unidades → Notas, tocar fila de Resultado), el reloj corriendo, iPhone SE, tamaños AX1 o mayores.

## 6. Diferencias con el encargo y cosas que marco (no las corregí)

1. **Resultado todavía muestra dinero.** El encargo pide quitar la columna $ y el total, y eso se hizo; pero siguen: la línea "vuelta $50 · presión $50 · match $50 · unidad $25" (`betText`) en cada fila y, en la fila de ROB, "Carry +$100" (y "$X por unidad" cuando F9 salió Carry). Si el criterio es "Resultado sin dinero", faltan esas líneas.
2. **Los chips de la tira del Hoyo muestran dinero** ("−$300", "+$425") y las respuestas por voz y del reloj ("cómo voy") dicen dinero. El encargo no los toca.
3. **El porqué del zoom no comparte código con `watchWhyV2`.** El encargo pedía sacar el armado a una función común; como Daniel pidió no tocar la voz del reloj, escribí `holeWhyV2` aparte (mismos datos de `individualZoomRows`). Además el texto del reloj hoy tiene otro formato ("tú 6 · él 7 · stroke tuyo · neto…") que los ejemplos del encargo ("Ganas por tu stroke…"); seguí los ejemplos del encargo. "Abre presión" = el hoyo en que sube la cantidad de presiones abiertas.
4. **Parejas sin porqué:** mejor bola y strokes por pareja no salen directo de `pairZoomRows`. Solo individual, con nota visible en la tabla de parejas.
5. **Log de unidades.** Las entradas no traen quién la hizo: guardan "tu lado" (`player`) y las unidades con signo. **Lo deduzco del signo** (positiva = tuya, negativa = del rival; en parejas el jugador viene en `detail`). Es correcto mientras ninguna unidad del catálogo tenga valor negativo; no lo verifiqué. Los Oyes salen como "FER rank 3 vs 1 → pierdes 1" (el texto de `detail` ya era "rank tuyo vs rival"). **El encargo cita "H14 · DAN · Birdie (−1)", pero ese texto vive en el desplegable "Unidades" del Detalle del match (`matchResumenV2`), no en `UnitLogDetailView`; ese desplegable sigue con el formato viejo.**
6. **Auditoría.** Se pierde la lista de hoyos con faltantes y la advertencia de putts. El semáforo del Hoyo sigue calculándose con `HoleAudit` pero ahora abre la Tarjeta, que **no marca** el hoyo con faltantes: el jugador llega sin saber cuál es.
7. **Defectos míos encontrados al estresar con letra grande, ya corregidos** (detalle en `REVISION_DETALLADA.md`): (a) a XX Large el encabezado "MATCH" de Resultado se partía ("MATC/H"); (b) a XXX Large "UNID" se partía ("UNI/D") y quedaba pegado a MATCH; (c) en el log de unidades "H14" se partía en dos líneas ("H1/4") por un ancho fijo. Arreglos: encabezados F9/B9/Match/Unid en una línea con escala mínima 0.6, columnas Match 72 pt y Unid 56 pt, y número de hoyo del log sin ancho fijo. Tests siguen en 293 de 293.
8. **Match en Resultado** sale de `matchResumenV2` por cada fila (calcula la billetera cada vez). Con 4 rivales y 3 parejas no se nota; no medí tiempos.
9. **Reloj, preview roto:** el `Text` de `CardView` en `ContentView.swift:228` ("HOYO … · PAR … · HCP … · yd") es tan largo que el compilador no lo resuelve en modo preview (la app sí compila). Ya existía; ni "Tarjeta · 5 jugadores" se podía renderizar. Con 2 intentos sin avanzar paré. **Recomendación:** partir ese texto en 2 o 3 partes (cambio de 3 líneas, mismo resultado) y ahí sí tomo 17 y 18 en 42 mm.
10. **Verificar a mano:** semáforo → Tarjeta, menú "⋯", Unidades → Reglas / Notas ›, que `ConnectionBadge` no tape contenido en 42 mm.

## 7. Pendiente de tu decisión

- ¿Quito el dinero que queda en Resultado (6.1)?
- ¿Parto el `Text` del reloj (6.9) para tomar 17 y 18?
- ¿Hago commit? (nada hecho; referenciaría `docs/AIDOG/log/2026-11-17_simplificacion-pantallas.md`, que **no escribí**).

---

# Segunda vuelta (17-nov-2026, prompt `PROMPT_XCODE_SIMPLIFICACION_R2.md`)

Sin commit. Mismas reglas: no se tocó el cálculo ni el V2T; **tampoco las respuestas por voz ni del reloj**.

## Resultado

| | |
|---|---|
| Build iPhone y reloj | ✅ compilan |
| Tests | ✅ **300 de 300** (291 originales sin cambiar + 2 de `HoleWhyTests` + **7 nuevos** de `SegundaVueltaTests`) |
| Capturas `_r2` | 01, 03, 09, 10, 14, 16, 17 y 18 (17 y 18 en 46 mm y al ancho de 42 mm) |

## Qué se hizo, por punto

1. **Resultado sin dinero.** `ResultadoV2`: fuera la línea de valores por fila (`betText`), el monto del Carry (queda solo "Carry") y "$X por unidad" del caso "F9 en cero · salió Carry" (queda sin el precio). Ya no hay ningún `$` en el archivo.
2. **Encabezado.** Nueva `resultadoProgressTitleV2()` (en `MatchDetailDataV2.swift`): "Ronda completa · 18 hoyos" cuando `isRoundComplete()`; mientras se juega, "Al hoyo N · B9 en juego". Pruebas: ronda completa y ronda sin el hoyo 18 ("Al hoyo 17 · B9 en juego").
3. **Tira del Hoyo.** `statusChip` en `HoleScreenV2` muestra solo el marcador ("FER 5↓"). Voz y reloj no se tocaron.
4. **Oyes en el log.** "Oyes: FER 1º, tú 3º → pierdes 1" (individual) y "Oyes: RIC+ANS 2º, DAN+FER 1º → DAN+FER gana 1" (pareja), a partir de `detail` ("rank 3 vs 1" / "best 1 vs 2"). Pruebas para los dos.
5. **Detalle del match.** El desplegable "Unidades" (`matchResumenV2`) usa el mismo texto que el log, porque ahora los dos salen de una sola extensión (`UnitLogEntry.lineV2` / `partsV2`). Solo cambia el texto, no los números. Prueba: contiene "H14 · FER birdie → pierdes 1" y ya no "· DAN · Birdie". Se añadió un parámetro opcional `initiallyExpanded` a `MatchDetailV2` solo para vistas previas; por defecto todo arranca cerrado.
6. **Semáforo → Tarjeta.** `TarjetaV2` marca con punto naranja (`CSV2.warning`) las celdas que `HoleAudit` da por incompletas (score o putts) y abre en el nueve del primer faltante. En la demo salen los puntos en toda la columna de DAN (le faltan putts). Solo es marca: se corrige con `CorrectionSheetV2`, y la etiqueta de accesibilidad añade ", incompleto".
7. **Reloj.** El `Text` largo de `CardView` ahora es `headerTitle`, armado por partes con el mismo texto. Con eso el preview ya compila. El indicador `ConnectionBadge` no se movió.

## Capturas del reloj: qué sí y qué no

- ✅ **Sí:** la pantalla de inicio del reloj con el indicador, en **46 mm** (simulador real) y **al ancho de 42 mm** (187 × 223 pt, layout fijo). "● iPhone" en verde; "● Sin iPhone · se manda después" en dorado, **en dos líneas, sin cortarse y sin tapar** el nombre del campo ni el botón Dictar.
- ❌ **No:** el `ContentView` completo (con su `NavigationStack`) **se cae al dibujarse en el preview de Xcode** (cierre de UIKit en `layoutSublayersOfLayer`). Lo comprobé quitando mi `safeAreaInset` y se cae igual, así que **no lo causa el indicador**; ya ocurría con el preview que existía ("Tarjeta · 5 jugadores"). Por eso las capturas 17 y 18 son de `HomeView` + el indicador, no del `ContentView` entero.
- ❌ **No probé** el aviso de cola ("iPhone dormido: tu dictado queda en cola"), que queda más abajo en esa pantalla, ni el indicador sobre las demás pantallas del reloj (tarjeta propuesta, respuesta, resultado), ni el simulador de 42 mm real (el preview siempre dibuja en 46 mm).
- Dejé 4 previews en `ContentView.swift` del reloj ("Inicio + indicador" con y sin iPhone, y sus dos versiones "42 mm"); quité los 2 de la vista completa que se caían.

## Qué no pude probar (segunda vuelta)

- Ningún toque real (semáforo → Tarjeta abriendo en el nueve del faltante, "⋯", Unidades → Notas).
- iPhone SE / iPhone 16: los renders siguen siendo del canvas de iPhone 18 Pro.
- La Tarjeta abre ahora en el nueve del primer faltante desde **cualquier** entrada (también desde la barra), no solo desde el semáforo; eso sigue el texto del prompt, pero es un cambio de comportamiento para quien abre la Tarjeta con un faltante viejo en el otro nueve.
- La pareja sigue sin el porqué del zoom.

## Diferencias o dudas con el prompt

- Pediste "una" prueba para el punto 2 y "otra" para el 4; hice 7 (2 del encabezado, 2 de oyes, 2 de quién hizo la unidad y 1 del desplegable) porque el texto compartido toca también el log y el detalle.
- `ANTES_Y_DESPUES.pdf` y `REVISION_DETALLADA.md` son **de la primera vuelta**; no los regeneré.
- No escribí el log AIDOG ni hice commits.

## Propuesta de log AIDOG (no escrita)

`docs/AIDOG/log/2026-11-17_simplificacion-pantallas.md`: pedido (simplificar pantallas sobre las actuales; segunda vuelta con 7 ajustes); proceso (borrado de la Auditoría, menú "⋯", barra de 4, Resultado sin dinero con Match y encabezado, porqué por hoyo, quién hizo la unidad, marca de faltantes en la Tarjeta, indicador del reloj); resultado (300/300, ambos targets); archivos borrados: `V2/AuditV2.swift`; modificados: `HoleScreenV2`, `CaddieStyleV2`, `EventSheetV2`, `ResultadoV2`, `MatchDetailV2`, `MatchDetailDataV2`, `MatchZoomView`, `TarjetaV2`, reloj `ContentView`; nuevos tests: `HoleWhyTests`, `SegundaVueltaTests`; pendientes: capturas SE/16 y toques reales, porqué en parejas, `ContentView` del reloj en el preview, abrir el proyecto en Xcode antes del commit.
