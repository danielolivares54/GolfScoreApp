# Simplificación sobre lo actual — qué borrar y qué agregar, pantalla por pantalla

17-nov-2026 · Daniel Olivares · **BORRADOR para aprobación de Daniel.** Sustituye como encargo a `SSOT_PANTALLAS_CAMPO_V3.md`, que queda estacionado (no se borra).

**Opciones elegidas por Daniel (17-nov):** Corrección A · Barra B · Resultado A · Switches A. Prompt para Xcode: `PROMPT_XCODE_SIMPLIFICACION.md`.

Regla: no se hacen pantallas nuevas. En cada pantalla que ya existe solo se **borra (✕)** o se **agrega (＋)** algo pequeño. No se toca el cálculo ni el V2T. Donde hay dos caminos va **A vs B**, con la recomendación.

## Resumen

| Pantalla | ✕ Borrar | ＋ Agregar |
|---|---|---|
| Hoyo `HoleScreenV2` | 4 íconos de arriba, chip "Apuestas" | Botón "⋯" con esas 5 cosas |
| Barra `RoundBarV2` | Pestaña "Reglas/Notas" (opción B) | — |
| Unidades `EventSheetV2` | — | Botón "Reglas / Notas ›" (opción B) |
| Auditoría `AuditV2` | **La pantalla completa** | — |
| Tarjeta `TarjetaV2` | — | — (queda como el lugar para corregir) |
| Resultado `ResultadoV2` | Columna $ (y total, opción A) | Columna Match; "Al hoyo 14 · B9" resaltado |
| Detalle `MatchDetailV2` | — | — (queda como el lugar del dinero y de las apuestas) |
| Zoom `MatchZoomView` | — | Una línea por hoyo con el porqué |
| Log de unidades `UnitLogDetailView` | — | Decir quién hizo la unidad |
| Switches `BetSwitchesV2` | Entrada desde el hoyo | Entrada en "⋯" (opción A) |
| Reloj `ContentView` | — | Indicador fijo de conexión con el iPhone |
| Sin cambios | `VoiceSheetV2`, `ContrastV2`, `CorrectionSheetV2`, `NoteSheetV2`, `CarryB9CardView`, `SkinsV2`, `SetupV2`, `CatalogoV2`, `PlayerDirectoryView`, `BetsHubView`, `HistorialV2`, `MyHistoryV2` | |

## 1. Hoyo — `HoleScreenV2`

**Hoy:** fila de íconos arriba (semáforo de auditoría, Skins si está activo, Setup, Historial, Cerrar ronda) y el chip "Apuestas" (abre `BetSwitchesSheetV2`).

- ✕ Los íconos Skins, Setup, Historial y Cerrar ronda de `topBar`.
- ✕ El chip `betsChip` ("Apuestas").
- ＋ Un solo botón **"⋯"** (`Menu` de SwiftUI) con: Setup, Historial, Skins (si está activo), Apuestas de la ronda (`BetSwitchesSheetV2`) y Cerrar ronda (con la misma confirmación). Las mismas variables `show…` de hoy; solo cambia el botón que las abre.
- El semáforo se queda, pero abre la **Tarjeta** en vez de `AuditV2` (ver 4).

## 2. Barra — `RoundBarV2` (Tarjeta · Unidades · Mic · Reglas/Notas · Resultado)

- **A.** Dejarla como está (5 pestañas).
- **B (recomendada).** ✕ La pestaña "Reglas/Notas"; queda Tarjeta · Unidades · Mic · Resultado. ＋ En `EventSheetV2` un botón **"Reglas / Notas ›"** que abre la misma `NoteSheetV2`. El mic queda con más espacio y la nota sigue a un toque más.

## 3. Unidades — `EventSheetV2`

- ＋ Solo si se elige 2B: el botón "Reglas / Notas ›" al final.

## 4. Corregir un hoyo: Tarjeta, Contraste y Auditoría

**Hoy** se corrige en tres lugares. La Tarjeta corrige al tocar una celda (`CorrectionSheetV2`). Contraste se abre desde la Tarjeta y **desde la voz** (`VoiceSheetV2`: "Contrastar tarjeta" y la ruta de corrección `correctionRoute`). Auditoría se abre con el semáforo del hoyo.

- **A (recomendada).** ✕ **`AuditV2` completo** (pantalla y archivo). El semáforo abre la Tarjeta. Contraste se queda porque la voz lo usa y sirve para cotejar con la tarjeta de papel. Pasa de 3 lugares a 2, sin tocar la voz.
- **B.** ✕ También `ContrastV2`, y la ruta de corrección por voz abre la `CorrectionSheetV2` de la Tarjeta. Queda en 1 lugar, pero cambia a dónde lleva la voz.
- Antes de borrar `AuditV2`: confirmar que `CorrectionSheetV2` corrige lo mismo (score, putts, oye en par 3, unidades) y que las advertencias de putts de Auditoría no hacen falta.

## 5. Resultado — `ResultadoV2`

**Hoy:** tarjeta de total ($), columnas F9 · B9 · Unid · $, debajo las presiones y el Carry; tocar una fila abre el detalle y tocar Unid abre el log de unidades.

- ✕ La columna **$**.
- **A (recomendada).** ✕ También la tarjeta de total en curso: el dinero queda solo en el detalle del match.
  **B.** Dejar el total arriba como única cifra de dinero.
- ＋ Columna **Match** (= F9 + B9, ya viene en `matchResumenV2`).
- ＋ En el encabezado, en grande, el último hoyo y el nueve: "Al hoyo 14 · B9 en juego" (hoy dice "después de N hoyos").
- Se quedan: las presiones debajo de cada fila, tocar fila → detalle, tocar Unid → log.

## 6. Detalle del match — `MatchDetailV2`

Sin cambios. Ya es el nivel 2: una fila por concepto (F9, B9, Match, Carry, Unidades, Ajuste 50) con su dinero, el total "quién paga a quién", y ligas a hoyo por hoyo, tarjeta Carry y unidades. Con 1 y 5 queda como **el único lugar del dinero** y, con el tag, el lugar para editar la apuesta de ese match (`BetEditV2`).

## 7. Hoyo por hoyo — `MatchZoomView`

- ＋ Debajo de cada hoyo, **una línea con el porqué**: "Ganas por tu stroke", "Empate por tu stroke (neto 8 a 8)", "Pierdes 4 a 3", "Vas 2 arriba: abre presión". Es el mismo texto que ya arma `watchWhyV2` para el reloj; se saca a una función común sin cambiar el texto.
- Nada que borrar.

## 8. Log de unidades — `UnitLogDetailView`

- ＋ Que la línea diga **quién hizo la unidad**. Hoy, contra FER, sale "H14 · DAN · Birdie (−1)" cuando el birdie fue de FER; debe leerse "H14 · FER birdie → pierdes 1".

## 9. Switches de apuestas — `BetSwitchesV2`

`BetEditV2` (desde el detalle del match) ya tiene los mismos switches por match: Vuelta, Presión, Match, Unidades, Carry, Ajuste 50 y Oyes.

- **A (recomendada).** ✕ La entrada desde el hoyo; ＋ entrada en "⋯" (punto 1). Se conserva la vista de todos los matches a la vez.
- **B.** ✕ `BetSwitchesV2` completo; las apuestas se cambian match por match desde el detalle. `BetSwitchesTests` prueba `MatchBetSwitches`, no la pantalla, así que sigue sirviendo.

## 10. Reloj — `CaddieWatch Watch App/ContentView.swift`

- ＋ Arriba, siempre visible: **"● iPhone"** en verde o **"● Sin iPhone · se manda después"** en dorado, con la variable `reachable` que ya tiene `WatchModel`.
- Lo demás ya existe: la cola sin iPhone ("iPhone dormido: tu dictado queda en cola"), "Oí: «…»" y el acuse "Hoyo N actualizado".

## Cómo se prueba

Build de iPhone y reloj, los 291 tests, y en el simulador con la ronda demo: desde el hoyo se llega a todo lo de antes (por la barra o por "⋯"); el semáforo abre la Tarjeta; Resultado no muestra $; el detalle sí; el zoom muestra el porqué de cada hoyo.

## Estacionado (no se hace ahora)

Todo lo del SSOT V3 que no está aquí: unir Directorio con Setup, Catálogo de apuestas unido, vista de dinero de todos, desglose de vuelta y presión por separado, hoyo por hoyo rehecho, reloj rediseñado, aviso del B9 en el hoyo y reporte de Skins.
