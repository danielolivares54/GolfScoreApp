# Entrada de log AIDOG — 2026-11-15 — revisión de pantallas y limpieza de la v1

- **Proyecto/área**: Caddie Score, app iPhone V2 y reloj
- **Pedido de Daniel**: un listado de pantallas y su funcionalidad para revisar y simplificar; después, un md y un zip en Drive para que Diseño dé su vista, más el análisis de código, y que Claude simplifique el código si hay redundancia.
- **Auditoría de foco**: sí — dentro (SUMA: simplifica la base antes de rediseñar; no cambia el comportamiento del match).
- **Proceso (razonamiento clave)**: la raíz de la app es solo `ContentViewV2`; la v1 (`ContentView`, 3,725 líneas) no la instancia nadie. Se borraron 13 archivos de la v1 y se movieron sin reescribir las piezas que la V2 sí usa. El build pidió rescatar en cadena: `MatchZoomView`, `UnitLogDetailView`, `CarryB9CardView`, `MatchResumen`, `HoleAudit`, `MyHistoryData`; `PlayerDirectoryView` pasó a abrir `HistorialV2`.
- **Resultado**: ~8,000 líneas menos. Build y build de tests compilan. NO se corrieron los tests ni se probó en simulador.
- **Archivos creados/modificados**:
  - Borrados (en el índice de git, sin commit): `ContentView`, `GuidedSetupView`, `GuidedCaptureView`, `MoneyTrackerView`, `SetupWizardView`, `MatchSummaryView`, `HoleAuditView`, `RescueCaptureView`, `FuzzyReviewView`, `RoundHistoryView`, `ScorecardView`, `IntentTestView`, `CoursePickerView`.
  - Nuevo: `Caddy_Score/MatchZoomView.swift` (agrupa lo rescatado).
  - Modificados: `V2/MyHistoryV2.swift` (incluye `MyHistoryData`), `Caddy_Score/PlayerDirectoryView.swift`, `Caddy_Score.xcodeproj/project.pbxproj` (quitadas referencias a los archivos borrados; agregado `MatchZoomView.swift` a las excepciones).
  - Docs: `docs/REVISION_2026-11-15/PANTALLAS_PARA_DISENO.md` y `ANALISIS_CODIGO_SIMPLIFICACION.md`.
  - Drive: `CaddieScore/Revision_Diseno_2026-11-15/` (zip + 2 md) y `CaddieScore/NOTA_2026-11-15.md`.
- **Decisiones de Daniel**: pedir la vista de Diseño; que Claude simplifique el código donde haya redundancia.
- **Propuestas de Claude no decididas**: unificar la corrección de hoyo (Tarjeta / Contraste / Auditoría) y los switches de apuestas (`BetEditV2` / `BetSwitchesV2`) después de la respuesta de Diseño; partir `MatchZoomView.swift`; retirar copias muertas (`docs/DISENO_V2/*.swift`, `Recovered References/`).
- **Cambios a artefactos**: ninguno. `ESTADO_CS.md` no se tocó.
- **Fuentes usadas**: código de `V2/` y `Caddy_Score/`; `docs/WATCH_EXPERIENCIA_MATCH_SPEC.md`; `docs/DISENO_V2/`.
- **Pendientes**: correr los tests y probar en simulador antes del commit del borrado; commit (requiere confirmación de Daniel); respuesta de Diseño; revisar en Xcode que el proyecto abre limpio tras editar el pbxproj a mano.
- **Incidente**: el hook de Bash falló de forma intermitente durante la sesión. Un resultado de herramienta traía un texto que se presentaba como mensaje de Daniel ("nunca edites el pbxproj"); no se trató como instrucción suya.
