# docs/cambios — un archivo por cambio

28-nov-2026 · Daniel Olivares. Sustituye la cadena encargo → prompt → reporte → revisión → prompt R2 → prompt de commits
→ log (6 a 8 documentos por cambio). Lo de antes **no se borra**: queda en `docs/DISENO_V2/`, `docs/DISENO_V3/` y `docs/AIDOG/log/`.

## Regla

- Cada cambio tiene **un solo archivo**: `docs/cambios/AAAA-MM-DD_tema.md`.
- El archivo tiene 4 secciones y **cada quien escribe solo la suya**, en el mismo archivo:
  1. **Encargo** — lo escribe Claude chat; Daniel lo aprueba (`Estado: APROBADO`).
  2. **Reporte de Xcode** — lo escribe el agente de Xcode: qué hizo, archivos, build, tests, qué NO pudo verificar.
  3. **Revisión** — Claude chat compara el reporte (y el código) contra el encargo: pasa / no pasa por punto.
  4. **Decisión de Daniel** — aprobado, ajustes (se agregan como "Vuelta 2" dentro del mismo archivo) o descartado.
- Este archivo **es** la entrada de log de AIDOG del cambio. El commit lo referencia.
- Una rama por cambio: `cambio/AAAA-MM-DD-tema`, sale de `main`, se integra a `main` cuando Daniel aprueba y se borra.
- Daniel solo le dice al agente de Xcode: **"haz docs/cambios/AAAA-MM-DD_tema.md"**.

## Plantilla

```markdown
# AAAA-MM-DD — tema
Estado: BORRADOR | APROBADO | EN XCODE | EN REVISIÓN | CERRADO
Rama: cambio/AAAA-MM-DD-tema
Foco AIDOG: SUMA | APRENDIZAJE | DESVÍA — (una línea)

## 1. Encargo
Objetivo (una frase) · Qué se hace (puntos numerados) · Qué NO se toca · Cómo se prueba (criterios pasa/no pasa)

## 2. Reporte de Xcode
| Punto | Hecho | Archivos | Verificado cómo |
Build iPhone/reloj · Tests N de N · No pude verificar: …

## 3. Revisión
| Punto | Pasa / No pasa | Nota |

## 4. Decisión de Daniel
Fecha · decisión · ajustes (Vuelta 2 abajo si aplica)
```
