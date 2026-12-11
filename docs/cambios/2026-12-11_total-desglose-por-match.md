# 2026-12-11 — Resultados: el total se despliega por match (con zoom), y "E" pasa a "0"
Estado: EN REVISIÓN (aprobado por Daniel en chat el 11-dic-2026: "cuando despliegue vas ganando haz un zoom del valor de cada individual y parejas, por ejemplo dice 875, desglosa cada uno… y si quieren comparar hacemos zoom en ese dato"; "E debe ser 0"; "olvida el tema de cambiar montos de apuesta")
Rama: sin crear (cambio sin commit todavía)
Foco AIDOG: SUMA — pantalla; no cambia reglas ni cálculo.

## 1. Encargo
1. La tarjeta "Llevas ganado / perdido" se despliega y lista cada individual y cada pareja con su dinero (la suma es el total). Tocar un renglón abre el detalle de ese match (F9, presiones, B9, Match, Carry, unidades con su dinero) = el zoom.
2. Donde Resultados mostraba "E" (empate) en F9, B9, Match y Unid, ahora muestra "0".
**No se toca:** reglas, cálculo, editar montos de apuesta desde esta pantalla (descartado por Daniel).

## 2. Reporte de Xcode
| Punto | Hecho | Archivos | Verificado cómo |
| --- | --- | --- | --- |
| 1. Desglose del total | Sí: renglón "Total de la ronda…" con flecha; despliega cada match con `row.money`; tocar abre `MatchDetailV2` | `V2/ResultadoV2.swift` | Build ✅; **no vi la tarjeta desplegada** (la vista previa sale cerrada) |
| 2. "E" → "0" | Sí, en `MatchStatusV2` y en la columna Unid | `V2/CaddieStyleV2.swift`, `V2/ResultadoV2.swift` | Build ✅ |

Tests **333 de 333** ✅. No pude verificar: la tarjeta desplegada en pantalla ni en el iPhone; qué quiso decir con "toda la apuesta, no solo la vuelta" (las columnas F9/B9 siguen mostrando la vuelta; pendiente de que Daniel lo aclare).

## 3. Revisión
_(lo llena Claude chat)_

## 4. Decisión de Daniel
- 11-dic-2026 — Pide el desglose por match con zoom y "0" en vez de "E"; descarta cambiar montos desde Resultados.
