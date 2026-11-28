# Caddie Score — Análisis de código y simplificación (lado técnico)

15-nov-2026 · Complemento de `PANTALLAS_PARA_DISENO.md`. Esto es lo que ve el código; lo que ve Diseño está en el otro documento.

## 1. Hallazgo principal

La app tiene una sola versión: `RootView` abre `ContentViewV2` → `HoleScreenV2`. La v1 (`ContentView`, 3,725 líneas) ya no se instanciaba desde ningún lado y arrastraba otros 12 archivos que nadie llamaba.

## 2. Lo que se hizo (sin commit; los borrados están en el índice de git)

Se borraron 13 archivos de la v1: `ContentView`, `GuidedSetupView`, `GuidedCaptureView`, `MoneyTrackerView`, `SetupWizardView`, `MatchSummaryView`, `HoleAuditView`, `RescueCaptureView`, `FuzzyReviewView`, `RoundHistoryView`, `ScorecardView`, `IntentTestView`, `CoursePickerView`.

Lo que la V2 sí usaba de ellos se movió (no se reescribió):

| Pieza | Antes | Ahora |
|---|---|---|
| `MatchZoomView`, `UnitLogTarget`, `UnitLogRequest`, tipos de ronda (`RoundResultFile`…), `ActivityView` | `ContentView.swift` | `Caddy_Score/MatchZoomView.swift` |
| `UnitLogDetailView`, `CarryB9CardView`, `MatchResumen`, `ConceptoMatch` | `MoneyTrackerView.swift` | `Caddy_Score/MatchZoomView.swift` |
| `HoleAudit`, `HoleAuditStatus` | `HoleAuditView.swift` | `Caddy_Score/MatchZoomView.swift` |
| `MyHistoryData` | `RoundHistoryView.swift` | final de `V2/MyHistoryV2.swift` |
| Historial desde el Directorio | `RoundHistoryView` | `HistorialV2` (misma función) |

Resultado: ~8,000 líneas menos. Build y build de tests compilan; **no se corrieron los tests ni se probó la app en el simulador**.

## 3. Pendiente de limpieza

- `MatchZoomView.swift` quedó como cajón de sastre (≈1,000 líneas, 8 tipos sin relación con su nombre). Partirlo en archivos propios exige registrarlos en el proyecto desde Xcode.
- Copias muertas: `docs/DISENO_V2/CaddieStyleV2.swift`, `docs/DISENO_V2/SplashMarkV2.swift` y `Recovered References/` (duplicados de archivos vivos).
- Los colores `cBg`, `cInk`… están repetidos como `private extension Color` en varios archivos; `CaddieStyleV2` ya tiene la paleta V2.

## 4. Redundancias que quedan (no se tocaron: cambian la experiencia, las decide Diseño)

| # | Redundancia | Archivos | Riesgo al unificar |
|---|---|---|---|
| 1 | Corregir un hoyo en 3 lugares | `TarjetaV2` (+`CorrectionSheetV2`), `ContrastV2` (`HoleCorrectionSheetV2`), `AuditV2` | Medio: las tres escriben con `applyHoleEntry` + oyes/unidades; unificar la hoja de corrección es viable |
| 2 | Encender/apagar conceptos del match en 2 lugares | `BetEditV2`, `BetSwitchesV2` | Medio: ambos usan `MatchBetSwitches`; `BetSwitchesTests` cubre uno |
| 3 | Respuestas por voz repiten cálculo de pantallas | `CardAnswersV2`, `CardReadbackV2` vs `ResultadoV2`, `TarjetaV2` | Bajo: ya leen de las mismas filas de `MatchManager`; solo hay texto duplicado |
| 4 | `HoleScreenV2` con 10 hojas y ~20 `@State` | `HoleScreenV2` | Bajo si se agrupan en un enum de hoja única |
| 5 | Directorio y Hub de apuestas con estilo v1 | `PlayerDirectoryView`, `BetCatalog.swift` (`BetsHubView`) | Bajo; es rediseño visual |

Los puntos 1, 2 y 4 conviene hacerlos **después** de la respuesta de Diseño, para no simplificar algo que se va a rediseñar.

## 5. Recomendación

1. Probar en simulador y correr los tests del proyecto antes de hacer commit del borrado de la v1.
2. Esperar la vista de Diseño y entonces unificar corrección de hoyo (#1) y switches de apuestas (#2).
3. Después, partir `MatchZoomView.swift` y retirar las copias muertas.
