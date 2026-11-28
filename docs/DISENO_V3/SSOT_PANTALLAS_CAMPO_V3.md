# SSOT — Pantallas en el campo V3 (iPhone + Apple Watch)

> **ESTACIONADO (17-nov-2026):** Daniel prefiere simplificar sobre las pantallas actuales sin hacer pantallas nuevas. El encargo vigente es `SIMPLIFICACION_SOBRE_LO_ACTUAL.md`. Este documento se conserva como referencia.

15-nov-2026 · Daniel Olivares · **Estado: BORRADOR para aprobación de Daniel.** Se implementa solo con este documento aprobado.

- Set de pantallas (IDs P1…P13, W1…W6): `docs/DISENO_V3/set_pantallas_v3.html` · en línea: https://claude.ai/artifact/7B3T4RBrgsXDiuQYoaiZkv
- Propuesta de navegación: https://claude.ai/artifact/9Zao13nEuZeDM3SiMpSuZU
- Recorrido de una ronda (hoyos 12–14 de la demo): `docs/REVISION_2026-11-15/ejercicio_ronda.html`.
- Antecedentes: `docs/REVISION_2026-11-15/PANTALLAS_PARA_DISENO.md`, `docs/WATCH_EXPERIENCIA_MATCH_SPEC.md`, `docs/WATCH_VOZ_CONTRATO.md`, `docs/DISENO_V2/REORG_VOICESHEET_V2.md`, `docs/DISENO_V2/DESIGN_SPEC.md` (sigue vigente en lo que este documento no cambia).

## 0. Objetivo

En el campo el jugador solo hace dos cosas: **anotar el hoyo** y **ver cómo va**. La V3 reduce la pantalla del hoyo a 3 destinos más un menú, deja un solo lugar para corregir, separa el marcador del dinero y hace que el reloj diga siempre si está conectado, qué oyó y qué hoyo se actualizó.

### Qué se simplifica

| Tema | Hoy | V3 |
|---|---|---|
| Hojas desde el hoyo | 10 (5 en la barra + 5 íconos) | 4 + menú Ronda |
| Barra inferior | Tarjeta · Evento · Mic · Nota · Resultado | Tarjeta · Mic · Resultados |
| Corregir un hoyo | 3 lugares: Tarjeta, Contraste, Auditoría | 1: Tarjeta (con "Revisar a un jugador") |
| Unidades, oyes y nota | Hoja Evento + hoja Nota + tarjeta de oyes | 1 hoja con 3 pestañas, arriba de las filas y lejos del mic |
| Resultados | 5 pantallas: resumen con $, match que edita y decide, 3 detalles distintos sin el porqué | 3 niveles: resumen → match (una fila por apuesta, "Ver $") → hoyo por hoyo con el porqué y las unidades en el hoyo |
| Qué cuenta en un match | 2 hojas: Switches y Editar apuesta | 1 hoja, desde el detalle |
| Jugadores, strokes, parejas | Repartido entre Setup y Directorio (estilo v1) | Directorio con 3 pestañas |
| Apuestas | Hub de apuestas (v1) + Catálogo de unidades | Catálogo de apuestas |
| Marcas del score | Círculos y cuadros | Color del número (decisión de Daniel en `PROGRESO.md`) |
| Reloj | 5 pantallas, sin saber si hay iPhone | Conexión siempre visible, texto oído, "Se anota en H14", acuse con oyes y unidades |
| Skins | Ícono en el hoyo | Apuesta adicional con reporte propio (pendiente) |

## 1. Reglas (no negociables)

1. **No se toca el cálculo ni el V2T.** Nada en `MatchManager` (apuestas, strokes, presiones, carry, unidades), `VoiceHolePipelineV2`, `MatchInterpreter`, `CardAnswersV2` ni en el contrato de voz, salvo lo que diga explícitamente: la sección 6 (acuse del reloj), P13 (helper de solo lectura del desglose del dinero) y P8 (sacar a una función común, sin cambiar su texto, la frase del porqué que hoy arma `watchWhyV2`).
2. Cada acción de pantalla llama a la **misma función que llama hoy** (columna "Datos / acción").
3. Estilo: tokens de `V2/CaddieStyleV2.swift` (`CSV2`), tap mínimo 48 pt, Dynamic Type como hoy (`REVISION_DISENO.md`).
4. Textos en español. Pantallas identificadas por nombre de struct, no por línea.
4b. **Sin contornos en las marcas** (ni círculos ni cuadros): el resultado vs par lo da el color del número (verde bajo par, tinta par, rojo sobre par). Se quedan el punto azul de stroke y un punto redondo dorado de unidad u oye (`ScoreMarkV2(outlined:)` apagado). Sin botones de 3 Putt, 4 Putt ni Hole Out en la hoja de unidades (decisión de Daniel en `PROGRESO.md`).
5. Los 291 tests actuales deben seguir pasando. Las pantallas que se juntan conservan sus tests (`BetSwitchesTests`, `TarjetaV2DataTests`, `ResultadoV2DataTests`, `MatchDetailV2DataTests`, `WatchCardCoordinatorTests`).
6. Lo que se retira se borra solo cuando su reemplazo esté probado en el simulador; los docs no se borran (se marcan OBSOLETO).

## 2. Mapa de navegación

```
P1 Hoyo (inicio)
 ├─ barra:  [P4 Tarjeta]   [Mic → P2 Dictar]   [P6 Resultados]
 ├─ "+ Unidades / oyes / nota" → P3 (pestañas Unidades · Oyes · Nota)
 ├─ "Ronda ⋯" → P10 menú → Match de hoy · P11 Directorio · P12 Catálogo de apuestas · Historial · Cerrar ronda
 └─ semáforo de auditoría → P4 en modo P4b

P4 Tarjeta ── tocar celda → P5 Corrección (única)
           └─ "Revisar a un jugador" → P4b ── tocar fila → P5

P6 N1 Resumen ── tocar fila → P7 N2 Match (una fila por apuesta; "Ver $") ── tocar apuesta → P8 N3 Hoyo por hoyo
             │                                  └─ "Qué cuenta ›" → P9            (filtros: Vuelta/Pres. · Carry · Unidades)
             └─ "Ver dinero ›" → P13 Dinero de todos ── tocar fila → P7 con "Ver $" encendido

Reloj: W1 Inicio → mic → W2 Grabando → (sin iPhone: W3 En cola) → W4 Propuesta → Aceptar → W5 Hoyo actualizado → W1
       W1 (menú o voz "estatus") → W6 Estatus → Cerrar
```

Hoy el hoyo abre 10 hojas. En la V3 abre 4 (P2, P3, P4, P6) y el menú P10.

## 3. Qué pasa con cada pantalla actual

| Actual | V3 | Acción |
|---|---|---|
| `HoleScreenV2` | P1 | Barra de 3; íconos de arriba pasan a P10 |
| `VoiceSheetV2` | P2 | Se queda (3 zonas de `REORG_VOICESHEET_V2.md`) |
| `EventSheetV2` + `NoteSheetV2` + tarjeta de oyes | P3 | Una hoja con pestañas Unidades · Oyes · Nota |
| `TarjetaV2` + `CorrectionSheetV2` | P4, P5 | Se quedan; P5 es la única hoja de corrección |
| `ContrastV2` (`HoleCorrectionSheetV2`), `AuditV2` | P4b | Se retiran al terminar P4b |
| `ResultadoV2` | P6 · N1 | Pasa a marcador completo (sin $) |
| `MatchDetailV2` | P7 · N2 | Una fila por apuesta con conteo y "Ver $"; sin editar ni decidir |
| `MatchZoomView` | P8 · N3 | Hoyo por hoyo con el porqué y las unidades del hoyo |
| `CarryB9CardView` | P8d | Pasa a filtro "Carry" de N3; se retira |
| `UnitLogDetailView` | P8c | Pasa a filtro "Unidades" de N3; se retira |
| — | P13 | Dinero de todos (nueva vista) |
| `BetSwitchesV2` + `BetEditV2` | P9 | Una hoja "Qué cuenta", desde N2 |
| `SkinsV2` | — | **Pendiente**: reporte propio con su control (apuesta adicional). En V3 solo se abre desde P10 |
| `SetupV2` (jugadores, strokes, parejas), `PlayerDirectoryView` | P11 Directorio | Se juntan en 3 pestañas |
| `BetsHubView`, `CatalogoV2` | P12 Catálogo de apuestas | Se juntan |
| `SetupV2` (campo, salida), `HistorialV2`, `MyHistoryV2` | P10 | Sin cambio de contenido |
| Reloj `ContentView` | W1–W6 | Ver sección 5 |

## 4. iPhone — pantalla por pantalla

### 4.1 P1 · Hoyo (`HoleScreenV2`)
- Arriba: campo · tee a la izquierda; **"Ronda ⋯"** a la derecha (abre P10) y el semáforo de auditoría.
- Tarjeta verde del hoyo como hoy (‹ número ›, par, HCP, yardas).
- Tira de matches como hoy.
- **"+ Unidades / oyes / nota"** entre la tira y las filas de jugadores, **nunca junto a la barra** (no debe quedar bajo el pulgar del mic).
- Filas de jugadores como hoy (−/score/+, putts, línea de strokes). **Unidades del hoyo como pastilla junto al nombre**: dorada = dictada o manual (`unitEventsByHole`), gris "auto" = calculada (birdie, águila…).
- Par 3: tarjeta de oyes como hoy (`oyesRanksByHole`).
- Banner "Anotado H14 · Deshacer" como hoy.
- **Aviso al empezar el B9** (una vez, al anotar el primer hoyo del segundo nueve): las decisiones de Carry, Ajuste 50 y Doble B9, y quién lleva el stroke del Carry. Es el bloque "Refresh de B9" que hoy está en `MatchDetailV2`, con las mismas llamadas.
- **Barra inferior de 3: Tarjeta · Mic · Resultados.** El mic va dentro de la barra, sin sobresalir.
- Se quitan de la barra Evento y Nota; se quitan los íconos Skins, Apuestas, Setup, Historial, Cerrar ronda (van a P10).
- Aceptación: desde P1 se abren solo P2, P3, P4, P6 y P10; ningún control queda encimado en iPhone SE ni con letra XXL.

### 4.2 P2 · Dictar el hoyo (`VoiceSheetV2`)
Sin cambio funcional. Layout de 3 zonas según `REORG_VOICESHEET_V2.md`. Debe mostrar el texto oído, la propuesta con lo dudoso en dorado y Anotar.

### 4.3 P3 · Unidades · oyes · nota (una hoja, 3 pestañas)
- Se abre con "+ Unidades / oyes / nota" de P1.
- Pestaña **Unidades**: jugador (chips) + rejilla del catálogo (`CatalogoEventos`: Sandy, Chip-in y las propias); calculadas (birdie, águila) en gris "automático". Abajo, lo que ya tiene el hoyo. Guardar = la misma llamada de `EventSheetV2`.
- Pestaña **Oyes** (P3b): ver y ordenar los oyes del hoyo, en orden de cercanía (tocar en orden y otra vez para quitar). Es el mismo dato que la tarjeta de oyes de P1 (`oyesRanksByHole`).
- Pestaña **Nota**: el campo de `NoteSheetV2`, misma variable.

### 4.4 P4 · Tarjeta (`TarjetaV2`) y P5 · Corrección
- Tarjeta como hoy (F9/B9, número en color según el par y sin contornos, punto azul de stroke, punto dorado de oye o unidad, hoyo actual resaltado).
- Tocar una celda abre **P5 = `CorrectionSheetV2`**: golpes, putts, oyes/unidades → `applyHoleEntry` como hoy.
- Botón **"Revisar a un jugador"** → P4b.

### 4.5 P4b · Revisar a un jugador (modo de `TarjetaV2`)
- Chips de jugador; tabla de un solo jugador: hoyo, par, golpes, putts, oyes/unidades.
- "Leer en voz alta" = la lectura que hoy hace `ContrastV2`.
- Tocar una fila abre P5.
- Al terminar: se retiran `ContrastV2`, `HoleCorrectionSheetV2` y `AuditV2`, y el semáforo de P1 abre P4b.

### 4.6 Resultados: el entregable, en 3 niveles

Criterio: ir del resumen al match y del match a cada apuesta, hasta ver **por qué** se ganó o se perdió cada hoyo y cada unidad. Un solo estilo (V2) en los 3 niveles. El dinero nunca va en N1 ni en N3: está en N2 con "Ver $" y en P13.

#### P6 · N1 Resumen (`ResultadoV2`)
- Arriba se resalta el **último hoyo jugado** ("H14") y el nueve en juego ("B9 · 10–18 · 5 de 9"; "F9 cerrado").
- Una tabla para Individual y otra para Parejas (`resultadoRowsV2()` + `matchResumenV2()`), con columnas **vs · F9 · B9 · Match · Unid**:
  - Cada celda trae **el resultado completo**: la vuelta primero y las presiones chicas al lado (`f9Net` + `f9Presiones`, `b9Net` + `b9Presiones`); Match = F9 + B9; Unid = `unitsNet`.
  - El nueve en juego va resaltado y su encabezado dice el hoyo ("B9 · H14"). Mientras se juega el F9, la columna resaltada es F9 y la de B9 va vacía.
  - Debajo del rival, solo si los hay: strokes del match ("DAN recibe 8").
- Tocar una fila → N2. Arriba a la derecha, **"Ver dinero ›"** → P13.
- Aceptación (demo cortada en H14):

| vs | F9 | B9 | Match | Unid |
|---|---|---|---|---|
| ROB | +2 | +3 +1 | +5 | 0 |
| FER | −2 | −3 −1 | −5 | −1 |
| RIC | +3 +1 −1 | −2 | +1 | +2 |
| ANS | +2 | +1 | +3 | +2 |
| con FER · ROB–RIC | +6 +3 | +3 | +9 | +3 |
| con FER · ROB–ANS | +5 +2 −2 | +6 +3 | +11 | +3 |
| con FER · RIC–ANS | +3 | +1 | +4 | +3 |

#### P7 · N2 Match (`MatchDetailV2`, simplificado)
- Encabezado: rival, strokes ("DAN recibe 8"), "Al hoyo 14 · B9 en juego" y las apuestas activas (Carry, Doble B9).
- **Una fila por apuesta**, en este orden: Vuelta F9 · Presiones F9 · Vuelta B9 · Presiones B9 · Doble B9 · Carry · Match · Unidades (con "campo ± · oyes ±"). Cada fila muestra el conteo (chips de `ConceptoMatch`).
- Interruptor **"Ver $"**: agrega el monto de cada fila y el Total ("ROB te paga"). Usa el mismo desglose que P13.
- Tocar una apuesta → N3 con ese filtro y ese nueve.
- **Se quita de esta pantalla:** editar el tag (pasa a P9, con la liga "Qué cuenta ›") y el bloque "Refresh de B9" (Carry, Ajuste 50, Doble y quién lleva el stroke del Carry). Ese bloque sale como **aviso al empezar el B9** en P1, con las mismas llamadas de hoy (`refreshStateV2`, `refreshOptionsV2`).
- Aceptación (ROB tras H14, con "Ver $"): Vuelta F9 +2 $50 · Presiones F9 0 $0 · Vuelta B9 +3 $50 · Presiones B9 +1 $50 · Doble B9 ×2 $100 · Carry +3 +1 $100 · Match +5 $0 (al final) · Unidades 0 $0 · **Total +$350**.

#### P8 · N3 Hoyo por hoyo (`MatchZoomView`, rehecho)
- Filtros arriba: **Vuelta/Pres. · Carry · Unidades**, y debajo F9 / B9 con su resultado ("F9 ✓ +2 · 0", "B9 · +3 +1").
- Una fila por hoyo con:
  1. Hoyo y par.
  2. **Las dos tarjetas lado a lado**: TÚ y el rival, con el bruto; si alguien recibe stroke, el punto azul y "neto N". En parejas: las dos bolas de cada lado y cuál contó (`PairBallLine`).
  3. **El porqué en una frase**: "Ganas 6 a 7", "Ganas por tu stroke", "Empate por tu stroke (neto 8 a 8)", "Pierdes (neto 6 a 5)", "vas 2 arriba: abre presión". Es el mismo texto que ya arma `watchWhyV2` (`CardAnswersV2`), sacado a una función común de solo lectura: el reloj y el iPhone dicen lo mismo.
  4. **Cómo queda la apuesta** después del hoyo: vuelta · presiones (`vueltaAccum`, `openPressures`).
  5. **Las unidades de ese hoyo, en la misma fila** ("Oyes: ROB 2º, tú 3º → −1", "Tu birdie → +1"), con `unitLogEntriesV2` filtrado por hoyo.
- El hoyo actual va resaltado.
- **P8c · filtro Unidades** (sustituye `UnitLogDetailView`): solo los hoyos con unidades contra ese rival, cada uno con las dos tarjetas y el motivo ("ROB quedó más cerca: pierdes 1"). Arriba, el total "campo ± · oyes ±". La línea debe decir **quién** hizo la unidad: hoy contra FER aparece "H14 · DAN · Birdie (−1)" cuando el birdie fue de FER; en V3 debe leerse "FER birdie → pierdes 1".
- **P8d · filtro Carry** (sustituye `CarryB9CardView`): el B9 con el stroke del Carry; los hoyos donde cambia el resultado (`CarryCardRow.diverges`) van en dorado con "cambia por el Carry". Si no cambia ninguno: "El stroke del Carry no cambió ningún hoyo: queda igual que el B9".
- Aceptación (ROB):

| H | Tú | ROB | Porqué | Vuelta · pres. | Unidades |
|---|---|---|---|---|---|
| 1 | 4 | 5 | Ganas 4 a 5 | +1 | |
| 2 | 9 (neto 8) | 8 | Empate por tu stroke | +1 | |
| 3 | 4 | 3 | Pierdes 4 a 3 | 0 | |
| 4 | 6 (neto 5) | 5 | Empate por tu stroke | 0 | |
| 5 | 2 | 4 | Ganas 2 a 4 | +1 | Tu birdie → +1 |
| 6 | 6 (neto 5) | 7 | Ganas por tu stroke · abre presión | +2 · 0 | |
| 7 | 5 | 5 | Empate | +2 · 0 | |
| 8 | 5 | 6 | Ganas 5 a 6 | +3 · +1 | |
| 9 | 7 (neto 6) | 5 | Pierdes (neto 6 a 5) | +2 · 0 | |
| 10 | 6 (neto 5) | 6 | Ganas por tu stroke | +1 | |
| 11 | 7 (neto 6) | 7 | Ganas por tu stroke · abre presión | +2 · 0 | |
| 12 | 9 | 9 | Empate | +2 · 0 | |
| 13 | 6 | 7 | Ganas 6 a 7 | +3 · +1 | |
| 14 | 3 | 3 | Empate | +3 · +1 | Oyes: ROB 2º, tú 3º → −1 |

#### P13 · Dinero de todos (nueva vista)
- Total en curso arriba.
- Tabla por rival y por pareja: **Vuelta · Presión · Doble B9 · Carry · Unidades · Total**. El Match se suma al terminar los 18 (como hoy).
- Tocar una fila → N2 con "Ver $" encendido.
- **Desglose (decisión de Daniel):** hoy la app da el dinero por F9, B9, Carry, Unidades y Match (`ConceptoMatch.monto`), no por vuelta y presión por separado. Hace falta un helper **de solo lectura** en `MatchManager+V2` que separe vuelta, presión y Doble B9 con los valores de la apuesta, y **cada fila debe sumar exactamente el `money` de `resultadoRowsV2()`** (test nuevo). Con la demo en H14: total +$1,000; ROB +$350 = vuelta 100 + presión 50 + Doble B9 100 + Carry 100 + unidades 0.

### 4.9 P9 · Qué cuenta
- Una hoja: arriba el tag y los valores (edición de `BetEditV2`), abajo los switches (`MatchBetSwitches`: Vuelta, Presión, Carry, Doble B9, Ajuste 50, Match, Oyes, Unidades).
- Solo se abre desde N2 ("Qué cuenta ›"). Se retira el botón "Apuestas" de P1.

### 4.10 P10 · Menú Ronda ⋯
Hoja con: Match de hoy (campo, tee, hoyo de salida), **Directorio** (P11), **Catálogo de apuestas** (P12), Historial (→ Mis estadísticas), Skins (hasta que tenga su reporte) y **Cerrar ronda** en rojo, con la confirmación de hoy.

### 4.11 P11 · Directorio (jugadores · strokes · parejas)
- Pestañas: **Jugadores** (alta, alias; `PlayerDirectoryView`), **Strokes** (por rival, en palabras: "DAN recibe 8"; pasos de `SetupV2`), **Parejas** (pareja base y carriles con sus strokes; pasos de `SetupV2`).
- Con el estilo V2. Las mismas llamadas de hoy (`setStrokesVsBase`, `setBaseTeam`, `setLaneStrokesForMatch`, `setLaneCarrierForMatch`).

### 4.12 P12 · Catálogo de apuestas
- Una lista de las modalidades con sus valores: Vuelta, Presión, Match, Carry, Doble B9, Ajuste 50, Unidades (con el catálogo de unidades adentro) y Skins (apuesta adicional, pendiente).
- Junta `BetsHubView` y `CatalogoV2`. No cambia cómo se guardan los valores.

## 5. Apple Watch — pantalla por pantalla (`CaddieWatch Watch App/ContentView.swift`)

En todas: **indicador de conexión arriba**, siempre visible:
- "● iPhone" en verde: `WCSession` alcanzable; se interpreta en el momento.
- "● Sin iPhone · grabo y mando después" en dorado: no alcanzable; el dictado va a la cola (`transferUserInfo`, como dice hoy el contrato). Si hay cola: "N en cola".

| ID | Pantalla | Contenido | Acción |
|---|---|---|---|
| W1 | Inicio | Hoyo, par, yardas; una línea de estado ("ROB · F9 +2 · B9 +2"); mic grande | Mic → W2. Menú → "Cómo voy" (`WatchCommand.standings`) → W6 |
| W2 | Grabando | Hoyo + "escuchando…"; **el texto que va oyendo** | Detener → se manda al iPhone (o a la cola) |
| W3 | Sin iPhone · en cola | El texto guardado; "En cola · se manda al reconectar. H14 queda pendiente de revisar" | Al reconectar se manda solo y llega W4 |
| W4 | Propuesta | **"Se anota en H14"** (y "de la cola" si aplica); "Oí: «…»"; filas jugador · golpes · putts con dudoso en dorado y cambios "6→7"; línea de **Oyes** en orden; línea de **Unidades** (calculadas marcadas "auto"); Aceptar siempre abajo | Aceptar = `WatchCommand.apply`; corregir dictando o con ✎ como hoy |
| W5 | Hoyo actualizado | **"✓ Hoyo 14 actualizado"** con lo que entró: N scores · N putts · Oyes 1º/2º/3º · unidades; 5 s para Deshacer | Deshacer = `WatchCommand.undo`. Vuelve a W1 |
| W6 | Estatus | Respuesta del V2T de estatus (`estatus` / `status` / `como_voy` → `watchStandingsV2`): título "Hoyo 13 · B9", una línea por match con vuelta y presiones ("ROB 3, 1"), parejas al girar la corona; se dice en voz el resumen de los individuales | Cerrar |

Aceptación W6 (demo tras H13): ROB 3, 1 · FER −2, 0 · RIC −3, −1 · ANS 1 · con FER: ROB–RIC 1, ROB–ANS 5, 2, RIC–ANS −1.

Nota técnica W2: si el dictado del sistema en watchOS no entrega texto parcial, el texto se muestra en cuanto termina el dictado y antes de mandarlo. No se cambia de motor de voz por esto.

## 6. Único cambio de contrato permitido: acuse con detalle

Hoy el acuse iPhone → Watch es `{ entry_id, result, message: "Hoyo 14 actualizado" }` (`WATCH_VOZ_CONTRATO.md` §3.5). Para W5 se agrega un campo opcional `lines: [String]` (por ejemplo `["5 scores · 2 putts", "Oyes 1º FER · 2º ROB · 3º DAN", "Unidad: FER birdie"]`), armado en el iPhone con lo que ya se aplicó. Si no llega, W5 muestra solo `message`. No cambia ninguna regla de interpretación.

## 7. Orden de implementación

1. P1 (barra de 3, P10, "+ Unidades / oyes / nota" arriba, pastillas de unidades, marcas sin contorno) y P3.
2. P4b + P5 únicos; retirar Contraste y Auditoría.
3. Resultados en 3 niveles: P6 N1, P7 N2 (sin editar ni decidir; aviso de B9 en P1), P8 N3 con filtros (retirar `CarryB9CardView` y `UnitLogDetailView`), P13 dinero (con su test de suma), P9.
3b. P11 Directorio y P12 Catálogo de apuestas.
4. Reloj W1–W6 y el acuse con `lines`.
5. Simulador iPhone + Watch con la demo: recorrer `ejercicio_ronda.html` paso a paso.

Cada paso: build de los dos targets, los 291 tests, y capturas en `docs/DISENO_V3/capturas/` con el ID de la pantalla.

## 8. Pendientes (fuera de este SSOT)

- **Skins**: reporte y control propios (apuesta adicional, como vuelta/presión/carry). Hoy `SkinsV2` lo calcula entre todos los jugadores.
- Tarjeta del reloj como el mismo componente que la del iPhone, a escala (`WATCH_EXPERIENCIA_MATCH_SPEC.md`).
- Botón del mic en la complicación y con Double Tap (Series 10, sin Action Button).
- Regla de oyes en par 3 y lista completa de unidades manuales (decisiones abiertas de `ESTADO_CS.md`).
