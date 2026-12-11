# 2026-12-09 — Resultados con el total ganado o perdido, y la hoja del B9 que sigue disponible para editar la apuesta
Estado: EN REVISIÓN (aprobado por Daniel en chat el 9-dic-2026: "el tema de resultados debe aparecer el total ganado o perdido; la pantalla al terminar los F9 déjala para que desde ahí se edite la apuesta porque cuando abres B9 ya desaparece")
Rama: cambio/2026-12-09-total-resultados-b9-editable
Foco AIDOG: SUMA — pantallas; no cambia reglas ni cálculo.

## 1. Encargo
**Objetivo:** ver en Resultados cuánto llevas ganado o perdido en la ronda, y poder volver durante todo el B9 a la hoja del refresh para editar el refresh y la apuesta de cada match.

**Qué se hace**
1. **Total en Resultados:** una tarjeta arriba, "Llevas ganado / Llevas perdido / Vas en cero" con el monto (suma de todos los matches, el mismo número del historial y de `resultadoTotalV2`). No muestra el dinero por match (el 17-nov Resultado se dejó sin dinero a propósito).
2. **La hoja del B9 ya no desaparece:** se sigue abriendo sola, una vez, al terminar el F9, y se puede volver a abrir en cualquier momento del B9 desde el botón "Refresh y apuesta del B9" (en la tarjeta del total y en el menú ⋯ de la ronda) una vez completado el F9.
3. **Editar la apuesta desde esa hoja:** cada match tiene "Editar apuesta" (el mismo editor del Detalle: tag, valores y lo que cuenta). En el B9 el título dice "Refresh y apuesta del B9".

**Qué NO se toca:** reglas, cálculo, tags, reloj.

**Cómo se prueba:** build iPhone y reloj ✅; tests ✅; vista previa de Resultados con el demo (total +$1225, igual que `resultadoTotalV2`).

## 2. Reporte de Xcode
| Punto | Hecho | Archivos | Verificado cómo |
| --- | --- | --- | --- |
| 1. Total | Sí | `V2/ResultadoV2.swift` | Preview con el demo: "+$1225"; el mismo número que prueba `ResultadoV2DataTests` |
| 2. Hoja siempre disponible | Sí: botón en Resultados y opción en ⋯ cuando el F9 está completo | `V2/ResultadoV2.swift`, `V2/HoleScreenV2.swift` | Build ✅; **no vi el flujo en el iPhone** |
| 3. Editar apuesta | Sí: botón por match que abre `BetEditSheetV2`; título según el momento | `V2/B9InicioV2.swift` | Build ✅; preview de la hoja ✅; **no abrí el editor desde la hoja** |

Tests **333 de 333** ✅ (con el resto de los cambios del día). Sin pruebas nuevas propias.
No pude verificar: el menú ⋯ y el editor anidado en un iPhone real; que la hoja siga siendo fácil de encontrar en una ronda real.

**Integración y TestFlight (11-dic):** integrado en `main` (commit separado por cambio, merge `46a2bd5`), subido a GitHub y a TestFlight 1.0.3 ("Upload succeeded", archivo con el número de build 3; Xcode lo sube con el siguiente al exportar: confirmarlo en App Store Connect). Etiqueta `testflight-1.0.3-2026-12-11` en `8e37b84`. Las ramas se hicieron una por cambio y se integraron en un solo merge porque el primer intento de cambiar de rama falló con archivos a medias.

## 3. Revisión
_(lo llena Claude chat)_

## 4. Decisión de Daniel
- 9-dic-2026 — Pide el total en Resultados y que la hoja del B9 quede disponible para editar la apuesta.
