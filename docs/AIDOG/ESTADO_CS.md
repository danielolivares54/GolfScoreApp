# ESTADO_CS — Caddie Score (VIGENTE — aprobado por Daniel 28-nov-2026)
> Cambia solo con aprobación de Daniel. Repo: GitHub `danielolivares54/GolfScoreApp` (el nombre ScoreCaddyAPP de antes era un error).

**Objetivo**: App de marcador y apuestas de golf operada por voz en el campo; actualizar la tarjeta en un intento, "como lápiz y goma".

**Alcance vigente**: experiencia del jugador durante el match (fuera: setup).
Sub-frente: GPS caddie láser (v1 sin mapas, voz a demanda, yardas).

**Fuentes de verdad**:
- Repo GolfScoreApp (/Users/danielolivares/Developer/Caddy_Score) — rama `main` (única; ver `docs/cambios/2026-11-28_integrar-ramas.md`)
- Pantallas v1 y v2 conservadas en la etiqueta `pantallas-v1-y-v2` (TestFlight 1.0.3); la app usa solo la V2
- Specs: docs/WATCH_EXPERIENCIA_MATCH_SPEC.md, docs/DISENO_V2/REORG_VOICESHEET_V2.md
- Datos de campo: archivo de cancha (CGM) + GolfCourseAPI
- Reglas de apuestas: catálogo en la app (Vuelta, Presión, Match, Carry, Ajuste 50, Oyes, Zapato, Skins, Medal, Putts) + `REGLAS_SETUP_Y_GOLPES.md`; lo que falta decidir está en `docs/TODO_ROADMAP.md`

**Roles**:
- Daniel: dueño del producto y probador en campo
- Claude chat: escribe el Encargo y la Revisión en `docs/cambios/AAAA-MM-DD_tema.md`; lee el repo directo (no se copian prompts a mano)
- Claude agente en Xcode: implementa solo encargos APROBADOS, escribe su Reporte en el mismo archivo, hace build, tests y git

**Artefactos**:
- ART_CS_admin_archivos (borrador, en esta carpeta)
- ART_CS_regresion_v1 (ESTACIONADO): correcciones de la ronda del 24-sep como pruebas pasa/no pasa
- ART_CS_spec_pantalla_v1 (candidato)

**Pendientes y decisiones abiertas**: una sola lista, `docs/TODO_ROADMAP.md`.

**Regla de foco**: un cambio de app entra solo si sale de una ronda real o de una decisión abierta; ideas nuevas → ESTACIONADOS.md.

**Estructura en el repo**:
```
docs/AIDOG/
├── ESTADO_CS.md
├── ESTACIONADOS.md
├── log/          (historia hasta el 17-nov; desde el 28-nov el log es docs/cambios/)
├── artefactos/   (ART_CS_*)
└── pruebas/      (regresión de rondas reales)
```
