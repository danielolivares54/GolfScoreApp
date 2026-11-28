# Prompt para el agente de Xcode — antes y durante los commits (17-nov-2026)

Copia lo que está debajo de la línea y pégalo en el agente de Xcode.

---

Revisé la segunda vuelta: 300/300 tests (los corrí yo también), el reloj compila y las capturas `_r2` están bien. Al mandarte este mensaje, Daniel aprueba la entrada de log que propusiste y los commits, con estas condiciones:

## Dos ajustes chicos antes del commit

1. **Reloj:** en 42 mm, "● Sin iPhone · se manda después" ocupa dos líneas. Déjalo en una: "● Sin iPhone". El aviso de cola que ya existe explica que se manda después.
2. **Detalle del match:** "Ver unidades" sale dos veces (dentro del desplegable Unidades y como fila al final). Quita la fila de abajo y deja la del desplegable.

Vuelve a correr build y tests después de los dos ajustes.

## Commits

- **No uses `git add -A` ni `git add .`.** Agrega los archivos por nombre.
- **Incluye `Caddy_Score/MatchZoomView.swift`.** Hoy no está en git y sin él el proyecto no compila: ahí están `MatchZoomView`, `UnitLogDetailView`, `CarryB9CardView` y `MatchResumen`.
- **Saca del commit lo que es de otro tema:** `docs/GPS_SPEC.md`, `docs/PLAN_GOLFCOURSEAPI.md`, `docs/golfcourseapi_openapi_1.3.0.yml`, `docs/ENCARGO_MARCADOR_CGM.md`, `Packages/`, `tools/`, `docs/mapa/` y `.claude/skills/.../artefactos/`. Si están en el índice, quítalos con `git restore --staged`, sin borrar los archivos.
- **Dos commits, solo si el primero compila solo:**
  1. Borrado de la v1 (15-nov), con `docs/AIDOG/log/2026-11-15_revision-pantallas.md`.
  2. Simplificación de pantallas (17-nov), con la entrada nueva `docs/AIDOG/log/2026-11-17_simplificacion-pantallas.md`.

  `project.pbxproj`, `MatchZoomView.swift` y `MatchDetailDataV2.swift` mezclan cambios de los dos días. Si no puedes separarlos de modo que el commit 1 compile por sí solo, haz **un solo commit** que cite los dos logs. Cada commit que quede en la historia debe compilar.
- Docs que sí van: `docs/DISENO_V3/` completo (encargo, prompts, reporte, SSOT V3 estacionado y capturas) y `docs/REVISION_2026-11-15/`.
- Antes del primer commit, abre el proyecto en Xcode y confirma que carga sin referencias rotas.
- No hagas push.

## Al terminar

Dame `git log --oneline -3`, `git status --short` y el resultado del build y de los tests después del último commit.
