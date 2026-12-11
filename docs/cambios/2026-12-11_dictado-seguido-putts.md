# 2026-12-11 — Dictado seguido: putts distintos por hoyo, y recalcular los matches al cambiar un número
Estado: EN REVISIÓN (aprobado por Daniel en chat el 11-dic-2026: "sí hacerlo… revisa que si se actualiza un número, hoyo x jugador y, recalcule los match… escríbelo… tú defines la regla")
Rama: cambio/2026-12-11-dictado-seguido-putts
Foco AIDOG: SUMA — completa el dictado de varios hoyos que ya existía ("corridas"); no cambia reglas de apuestas ni dinero.

## 1. Encargo

**Objetivo:** dictar de corrido varios hoyos de un jugador, con sus golpes y **sus putts distintos por hoyo**, también para corregir; y que cambiar cualquier número recalcule los matches.

**Lo que ya existía** (leído en el código, 11-dic): `corridas` en `VoiceHolePipelineV2` / `OpenAIService`: "del hoyo 5 al 8 Daniel tiró par, bogey, doble bogey y dos putts por hoyo", con vuelta de hoyos (17 al 2), un resultado por hoyo o uno para todos, "se levantó", y `putts` como **un solo número** para todos los hoyos. Aplicar la corrida **reemplaza** lo anotado (por eso sirve para corregir) y se deshace con el token de "deshacer". Nada se anota sin Anotar.

**La regla (definida por el agente, a pedido de Daniel)**
1. Una corrida acepta `puttsPorHoyo: [Int]`: un número de putts por hoyo, **en el orden dicho**. Con `putts` (un solo número para todos) manda la lista.
2. **Cuenta exacta:** la lista debe tener un número por hoyo (o uno solo, que vale para todos). Si no cuadra, **se pregunta** ("Dijiste 3 putts para 4 hoyos (5 al 8) de ROB: ¿cuáles son?"); nunca se adivina ni se completa. Igual que ya pasa con los golpes.
3. **Nunca más putts que golpes**, con el dictado o con lo ya anotado: si pasa, se pregunta ("Hoyo 5 de ROB: 4 putts son más que 3 golpes") y no se puede anotar hasta resolverlo (regla de validación del contrato, §6).
4. Se pueden dictar solo los golpes, solo los putts, o los dos. Con solo putts se conservan los golpes que ya estaban.
5. **Recalcular:** nada se guarda calculado; F9, B9, presiones, Match, Carry, unidades y dinero se derivan de los golpes y de los strokes cada vez que se leen. Cambiar un golpe de un hoyo de un jugador, o los strokes de un rival, recalcula **solo los matches de ese jugador** (su match individual y las parejas donde juega); los demás no cambian. Deshacer vuelve todo a como estaba.

**Qué NO se toca:** reglas de apuestas, dinero, hoyo por defecto de los dictados, que nada se anota sin Anotar.

**Cómo se prueba (pasa / no pasa)**
- Build iPhone ✅ y todos los tests ✅.
- Pruebas: lista de putts por hoyo; cuenta que no cuadra pregunta; un solo número vale para todos; solo putts conserva los golpes; putts mayores que golpes pregunta; corregir por corrida da los mismos matches que escribir el golpe directo; cambiar un golpe o los strokes mueve solo los matches de ese jugador; deshacer restaura los matches.

## 2. Reporte de Xcode
| Punto | Hecho | Archivos | Verificado cómo |
| --- | --- | --- | --- |
| 1. Putts por hoyo | Sí. Nuevo campo `puttsPorHoyo: [Int]?` en la corrida; se lee en orden, uno solo vale para todos, cuenta que no cuadra se pregunta | `V2/VoiceHolePipelineV2.swift` | 3 pruebas ✅ |
| 2. Putts ≤ golpes | Sí, en corridas (dictado o lo ya anotado): se pregunta y bloquea Anotar | `V2/VoiceHolePipelineV2.swift` | 1 prueba ✅ |
| 3. Instrucciones al modelo | Sí: el prompt explica `puttsPorHoyo` frente a `putts` | `Caddy_Score/OpenAIService.swift` | **No probado con el modelo real** (requiere red y OpenAI) |
| 4. Recalcular matches | Verificado, **sin cambio de código**: el dinero y los resultados ya se derivan en cada lectura | — | 4 pruebas ✅ (corrección por corrida = escribir el golpe directo; un golpe o los strokes de ROB solo mueven los matches de ROB; deshacer restaura) |

Build iPhone ✅ · Tests **333 de 333** ✅ (332 + 1 de strokes; 8 + 1 nuevas de este cambio en `CorridasPuttsTests`). Un primer intento de ejecutar los tests salió "no ejecutado" tras cambiar de destino (iPhone físico → simulador); se repitió y corrió completo. Una prueba mía tenía el sentido del neto al revés (el neto se mide del lado de DAN); se corrigió la prueba, no el código.
No pude verificar: tu frase exacta ("del 12 al 15 Roberto tiró 4 5 3 6, putts 2 1 2 3") con el modelo real; el reloj (comparte el pipeline pero no se compiló ni probó su tarjeta con corridas de varios hoyos); ni nada en el iPhone o el reloj físicos. **Pendiente (paso 2 propuesto):** botón "Varios hoyos" en la hoja del micrófono con interpretación local (sin depender del modelo).

**Integración y TestFlight (11-dic):** integrado en `main` (commit separado por cambio, merge `46a2bd5`), subido a GitHub y a TestFlight 1.0.3 ("Upload succeeded", archivo con el número de build 3; Xcode lo sube con el siguiente al exportar: confirmarlo en App Store Connect). Etiqueta `testflight-1.0.3-2026-12-11` en `8e37b84`. Las ramas se hicieron una por cambio y se integraron en un solo merge porque el primer intento de cambiar de rama falló con archivos a medias.

## 3. Revisión
_(lo llena Claude chat)_

## 4. Decisión de Daniel
- 11-dic-2026 — Pide el dictado seguido (golpes y putts por hoyo, también para corregir), que cambiar un número recalcule los matches, y que el agente defina la regla.
- Confirma que la apuesta de putts en 18 hoyos (individual contra individual, gana el que menos putts hace) **ya existía**.
