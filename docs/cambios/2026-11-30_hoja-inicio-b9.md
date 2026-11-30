# 2026-11-30 — Hoja "Empieza el B9": elegir Carry / Ajuste 50 / Doble B9 de todos los matches en un solo lugar
Estado: APROBADO por Daniel en chat (30-nov-2026: "ok lo adoptamos, haz el cambio", sobre el mock `V2/MockB9InicioV2.swift` y su imagen del preview).
Rama: cambio/2026-11-30-hoja-inicio-b9
Foco AIDOG: SUMA — facilita activar el refresh de B9; las reglas no cambian.

## 1. Encargo

**Objetivo:** al terminar el F9, una sola hoja lista todos los matches (individuales y parejas) con su tag y valores originales, y permite activar Carry, Ajuste 50 y Doble B9 de cada uno sin abrir el Detalle.

**Qué se hace**
1. Hoja nueva `V2/B9InicioV2.swift` (sale del mock): una tarjeta por match con nombre, F9, tag y valores (`betText`), y los botones que el tag ofrece (`refreshOptionsV2`). Aviso "Con Doble B9, todo lo del B9 vale el doble" si está activo. Match con F9 empatado: gris, sin botones. Carry de pareja que pide elegir compañero: mismo selector del Detalle. Barra: "Doble B9 a todos" (salta empates) y "Listo".
2. Los botones llaman a las mismas funciones del Detalle: `toggleCarryV2`, `toggleAdjust50V2`, `toggleDoublePressV2`. Ninguna regla ni cálculo nuevo.
3. Se abre sola, una vez por ronda, al tocar "Hoyo N listo →" en el último hoyo del primer nueve (solo si hay algún match con F9 no empatado y el tag ofrece algún botón y todavía no hay scores de B9). El Detalle conserva sus botones para corregir.
4. Se quita `V2/MockB9InicioV2.swift`.

**Qué NO se toca:** reglas, cálculo, catálogo, tags, Setup (los valores por defecto en Setup son otro cambio, después), reloj, GPS.

**Cómo se prueba (pasa / no pasa)**
- Build iPhone y reloj ✅; todos los tests pasan.
- Prueba nueva: lo que activa la hoja deja el mismo estado que activarlo desde el Detalle (carry, ajuste 50, doble B9, individual y pareja).
- Vista previa de la hoja con el demo de 18 hoyos.

## 2. Reporte de Xcode
| Punto | Hecho | Archivos | Verificado cómo |
| --- | --- | --- | --- |
| 1. Hoja nueva | Sí. Tarjeta por match con nombre, F9, tag y valores (`betText`), botones según `refreshOptionsV2`, aviso de Doble B9, empates en gris sin botones, selector de compañero para el Carry de pareja, barra "Doble B9 a todos" y "Listo" | `V2/B9InicioV2.swift` (nuevo) | Vista previa renderizada con el demo de 18 hoyos; build ✅ |
| 2. Mismas funciones del Detalle | Sí: `toggleCarryV2`, `toggleAdjust50V2`, `toggleDoublePressV2`, `setPairCarryRequest`. Se agregó `turnOnDoublePressForAllV2()` y `b9InicioRowsV2()` (extensión en el mismo archivo) | `V2/B9InicioV2.swift` | Tests nuevos |
| 3. Se abre sola | Sí, al tocar "Hoyo 9 listo →" (último hoyo del primer nueve), una vez por ronda, solo si hay algún match con F9 no empatado, el tag ofrece algún botón y `currentSegmentV2` es "F9". Se reinicia al cerrar la ronda o cambiar el hoyo de salida | `V2/HoleScreenV2.swift` | Build ✅. **No la vi abrirse en el simulador ni en el iPhone** |
| 4. Se quita el mock | Sí | `V2/MockB9InicioV2.swift` (borrado) | — |

Tests nuevos (`Caddy_ScoreTests/B9InicioV2Tests.swift`): la hoja lista solo los matches con F9 no empatado; "Doble B9 a todos" prende lo que falta, no apaga nada y no toca Carry ni Ajuste 50; activar y desactivar Doble B9 deja el estado inicial.
Build iPhone ✅ · Build reloj ✅ · Tests **307 de 307** ✅ (304 + 3 nuevos). Primer build tras crear los archivos falló en 2 s ("no member b9InicioRowsV2") por orden de compilación; repetido, ✅. Una ejecución de tests se canceló desde Xcode y se repitió completa.
Nota: en el demo el tag no aparece en la tarjeta porque `DemoFixture` no le pone plantilla a los matches; con tag, `betText` lo antepone ("Domingo · vuelta $50 …").
No pude verificar: que la hoja se abra sola al terminar el F9 en uso real (iPhone o simulador con una ronda), ni Dynamic Type grande, ni modo oscuro, ni el caso de Carry de pareja con elección de compañero (sin prueba automática).

**Integración y TestFlight (30-nov):** commit `b134a32`, integrado en `main` como `edb99db`, subido a GitHub y rama borrada. Archivo 1.0.3 (build 3 según el archivo; Xcode puede haberlo subido al exportar) subido a App Store Connect el 30-nov. Etiqueta `testflight-1.0.3-2026-11-30` en `edb99db`. Los primeros intentos de subida fallaron por "Your session has expired" (cuenta de Apple en Xcode); tras reiniciar la sesión funcionó. No verificado: que el build ya aparezca "listo para probar" en TestFlight (Apple tarda en procesarlo), ni la hoja en una ronda real.

## 3. Revisión
_(lo llena Claude chat)_

## 4. Decisión de Daniel
- 30-nov-2026 — Adopta el mock y pide hacer el cambio (hoja del B9 primero; valores por defecto en Setup, después).
