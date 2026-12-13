# 2026-12-13 — Dictado del reloj: sin duplicados al hoyo siguiente, aviso claro sin conexión y par por omisión
Estado: EN REVISIÓN (aprobado por Daniel en chat el 13-dic-2026: "has el reloj también")
Rama: cambio/2026-12-13-dictado-duplicado
Foco AIDOG: SUMA — **cambia dinero** (los hoyos sin anotar pasan a contar como par al tocar "Hoyo N listo →").

## 1. Encargo (Daniel, 13-dic)
1. El reloj sin conexión dice que no hay, pero debe avisar si ya guardó el dictado.
2. Lo dictado en el hoyo X se duplicaba en el hoyo siguiente.
3. En el iPhone había que dar −/+ para que el par contara; por omisión debe guardarse si no se toca.

## 2. Reporte de Xcode
| Punto | Hecho | Archivos | Verificado cómo |
| --- | --- | --- | --- |
| 1. Aviso | Mensajes nuevos: "✓ Guardado en el reloj. Se manda y se anota cuando el iPhone despierte…" y "El iPhone no confirmó. Puede que ya se haya anotado: revisa la tarjeta antes de volver a dictar." | `CaddieWatch Watch App/WatchModel.swift` | Build ✅; **no probado en el reloj** |
| 2. Duplicado | El iPhone ignora un audio ya recibido (huella SHA-256, últimos 50, guardados en UserDefaults). Causa: inferida del código (mensaje + cola de archivos/reenvío entregan el mismo audio; el segundo caía en el hoyo en pantalla). **No lo reproduje** | `V2/WatchBridgeV2.swift` | Build ✅; sin prueba automática nueva |
| 3. Par por omisión | Al tocar "Hoyo N listo →" los jugadores sin score reciben el par (misma escritura que −/+); putts sin cambio | `V2/HoleScreenV2.swift` | Build ✅; sin prueba automática |

Tests 342 de 342 ✅ (ninguno cubre los puntos nuevos).

## 3. Revisión
_(lo llena Claude chat)_

## 4. Decisión de Daniel
- 13-dic-2026 — Pide corregir las tres fallas.
