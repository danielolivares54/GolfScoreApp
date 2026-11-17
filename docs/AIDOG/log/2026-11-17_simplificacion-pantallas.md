# Entrada de log AIDOG — 2026-11-17 — simplificación de pantallas (dos vueltas)

- **Proyecto/área**: Caddie Score, app iPhone V2 y reloj
- **Pedido de Daniel**: simplificar pantallas **sobre las que ya existen** (solo borrar o agregar cosas pequeñas), según `docs/DISENO_V3/PROMPT_XCODE_SIMPLIFICACION.md` (Corrección A · Barra B · Resultado A · Switches A) y su segunda vuelta `PROMPT_XCODE_SIMPLIFICACION_R2.md`; revisar las capturas contra el encargo y no tocar la voz del reloj.
- **Auditoría de foco**: sí — dentro (SUMA: experiencia del jugador durante el match). El reloj se tocó solo con el indicador de conexión (punto 7 del encargo).
- **Proceso (razonamiento clave)**:
  - Vuelta 1: menú "⋯" en el Hoyo; barra de 4; "Reglas / Notas ›" dentro de Unidades; Auditoría fuera (antes se movió `CorrectionSheetV2` a `TarjetaV2.swift`); Resultado sin columna $ ni total y con columna Match; porqué por hoyo en el zoom (`holeWhyV2`, función propia: `watchWhyV2` y la voz del reloj no se tocaron); log de unidades con quién hizo la unidad; indicador "● iPhone" en el reloj.
  - Vuelta 2: Resultado sin ningún dinero; encabezado "Ronda completa · 18 hoyos"; chips del Hoyo sin dinero; Oyes legibles en el log; mismo texto de unidades en el desplegable del Detalle; marca naranja de faltantes y apertura en el nueve del primer faltante en la Tarjeta; texto largo del reloj partido para que compile en preview.
  - Se encontraron y corrigieron 3 cortes con letra grande: encabezados "MATCH" y "UNID" de Resultado y "H14" en el log de unidades.
- **Resultado**: build de iPhone y reloj compilan; **300 de 300** tests (291 originales sin cambiar + 2 de `HoleWhyTests` + 7 de `SegundaVueltaTests`). Verificado contra la demo: DAN vs ROB F9 +2, H10 "Ganas por tu stroke", H12 empate, H13 "Ganas 6 a 7".
- **Archivos creados/modificados** (ruta):
  - Borrado: `V2/AuditV2.swift`.
  - Modificados: `V2/HoleScreenV2.swift`, `V2/CaddieStyleV2.swift`, `V2/EventSheetV2.swift`, `V2/ResultadoV2.swift`, `V2/MatchDetailV2.swift`, `V2/MatchDetailDataV2.swift`, `V2/TarjetaV2.swift`, `Caddy_Score/MatchZoomView.swift`, `CaddieWatch Watch App/ContentView.swift`, `project.pbxproj`.
  - Nuevos tests: `Caddy_ScoreTests/HoleWhyTests.swift`, `Caddy_ScoreTests/SegundaVueltaTests.swift`.
  - Docs: `docs/DISENO_V3/` (encargos, `REPORTE_XCODE_2026-11-17.md`, `REVISION_DETALLADA_2026-11-17.md`, `ANTES_Y_DESPUES.pdf`, `capturas/`). Espejo en Drive: `CaddieScore/Revision_Xcode_2026-11-17/`.
- **Decisiones de Daniel**: la voz del reloj no se cambia; probar con iPhone 16 y Watch 42 mm; segunda vuelta con 7 ajustes; commits en una rama aparte (`simplificacion-pantallas`) dejando `gps/cgm` intacta, en dos commits (v1 del 15-nov, y esta simplificación).
- **Propuestas de Claude no decididas**: porqué por hoyo en parejas; que el zoom escale con la letra del sistema; cuál nueve abre la Tarjeta cuando se entra desde la barra (hoy abre en el del primer faltante desde cualquier entrada).
- **Cambios a artefactos**: ninguno (`ESTADO_CS.md` no se tocó).
- **Fuentes usadas**: `docs/DISENO_V3/SIMPLIFICACION_SOBRE_LO_ACTUAL.md`, `PROMPT_XCODE_SIMPLIFICACION.md`, `PROMPT_XCODE_SIMPLIFICACION_R2.md`; código de `V2/` y `Caddy_Score/`.
- **Pendientes**: capturas en iPhone SE/16 reales y toques reales (menú "⋯", semáforo → Tarjeta, Unidades → Notas); `ContentView` completo del reloj no se dibuja en el preview de Xcode (ya ocurría antes); el aviso de cola del reloj no se vio con el indicador; el porqué no existe en parejas; probar en el campo.
