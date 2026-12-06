# 2026-12-06 — Presiones: solo abre otra cuando la última abierta llega al umbral, y se pinta el cero
Estado: EN REVISIÓN (aprobado por Daniel en chat el 6-dic-2026: "ok", después de explicar el cambio en dinero de "B9 ×2" de +$400 a +$300 en su foto IMG_8996)
Rama: cambio/2026-12-06-presiones-ultima-abierta
Foco AIDOG: SUMA — corrige una regla de cálculo que Daniel describió; **cambia dinero** (aprobado por Daniel).

## 1. Encargo

**Objetivo:** que las presiones sigan la regla de Daniel y que la pantalla muestre lo que de verdad hay.

**La regla (Daniel, 6-dic)**
- La primera presión se abre cuando la vuelta llega al umbral (2 en individual, 3 en parejas).
- **Una nueva solo se abre cuando la ÚLTIMA presión abierta llega al umbral.** Cada presión abre una sola nueva en toda su vida.
- Hoy el código cuenta cada vez que cualquier presión cruza el umbral desde abajo, así que una presión que sube a 2, baja y vuelve a subir abre otra de más. Ejemplo medido: gana 4, pierde 1, gana 2 → hoy vuelta 5, presiones 3 · 1 · 1; con la regla: 3 · 1 (es el "+5 +3 +1 +1" de la foto IMG_8996).
- Ejemplo de Daniel (individual): 0 · −2 → pierde → −1 · −3 · −1 → gana → 0 · −2 · 0 → gana → 1 · −1 · 1 → gana → 2 · 0 · 2 → gana → 3 · 1 · 3 · 1. Los números ya los da el cálculo de hoy; la regla no los cambia.

**Qué se hace**
1. `pressureStates` (`MatchManager.swift`): solo la última presión abierta, al cruzar el umbral, abre una nueva. Misma función para individual, parejas, Carry y dinero.
2. **Pintar el cero:** `pressureValues` deja de descartar todos los ceros; solo oculta la presión recién abierta en el último hoyo (todavía no ha jugado ninguno). Ejemplo: hoyo 8 de la secuencia queda "2 · 0 2", no "2 · 2". Los ceros no suman ni restan dinero.
3. La tarjeta del Carry (`carryCard`) usa la misma función para sus presiones.
4. Pruebas nuevas con las secuencias de arriba, individual (umbral 2) y parejas (umbral 3).

**Qué NO se toca:** vuelta, match, Carry, Ajuste 50, Doble B9, Oyes, unidades, strokes. Solo cuándo se abre una presión nueva y qué ceros se pintan.

**Efecto en dinero (conocido):** las rondas con una presión que baje del umbral y vuelva a subir pierden la presión repetida. En la foto, B9 ×2 pasa de +$400 a +$300 (cuenta con presión de $50; supuesto del agente, no verificado en la app).

**Cómo se prueba (pasa / no pasa)**
- Build iPhone y reloj ✅; todos los tests pasan (los que cambien por pintar ceros se revisan uno por uno y se explican en el reporte).
- Secuencias: W W W W L W W → presiones 3 · 1; W W L L L W W W → hoyo 8 "2 · 0 2 (0 oculto)", hoyo 9 "3 · 1 3 1"; 7 ganados seguidos → 5 · 3 · 1; parejas (umbral 3) con las mismas formas.
- Sin una presión que baje del umbral y vuelva a subir, el dinero del demo de 18 hoyos queda igual que antes.

## 2. Reporte de Xcode
| Punto | Hecho | Archivos | Verificado cómo |
| --- | --- | --- | --- |
| 1. Regla "última abierta" | Sí. En `pressureStates` solo la última presión abierta, al cruzar el umbral desde abajo, abre una nueva. La vuelta sigue abriendo la primera una sola vez | `Caddy_Score/MatchManager.swift` | Pruebas nuevas ✅; además, antes de tocar el código, se compararon la regla vieja y la nueva en las 19,683 secuencias de 9 hoyos (ganar/perder/empatar): la nueva coincide siempre con "cada presión abre una sola nueva" |
| 2. Pintar el cero | Sí. `pressureValues` ya no descarta los ceros: solo omite la presión que se abrió en el último hoyo (todavía no ha jugado ninguno). Ejemplo: hoyo 8 de tu secuencia → "2 · 0 2" | `Caddy_Score/MatchManager.swift` | Pruebas nuevas ✅ |
| 3. Carry card | Sí. La tarjeta del Carry usa la misma función (`pressureValues`) en vez de su propio filtro | `Caddy_Score/MatchManager.swift` | Build ✅ |
| 4. Pruebas | `PresionesUltimaAbiertaTests`: 6 pruebas (rachas, el caso "gana 4, pierde 1, gana 2" → 3 · 1, tu ejemplo hoyo por hoyo, el cero pintado y el recién abierto oculto, parejas con umbral 3, y que sin rebote da lo mismo) | `Caddy_ScoreTests/PresionesUltimaAbiertaTests.swift` | ✅ |

Build iPhone ✅ · Build reloj ✅ · Tests **317 de 317** ✅.
**Cuatro pruebas existentes se actualizaron** (`MatchDetailV2DataTests` ×2, `ResultadoV2DataTests` ×2) porque ahora se pintan ceros que antes se omitían, p. ej. ROB: F9 `+2` pasó a `+2 · 0`, B9 `+4 · +2` pasó a `+4 · +2 · 0`. **Los montos y totales de esas pruebas no cambiaron** (ROB $425, pareja RIC–ANS $200, etc.): en el demo de 18 hoyos ninguna presión baja y vuelve a subir, así que el demo no ejercita el cambio de dinero.
Efecto en dinero: **no verificado de punta a punta en la app**. Por lectura de `pressureNet` (+1 por presión positiva, −1 por negativa), quitar una presión repetida positiva baja el pago en una presión (×2 con Doble B9); la cifra de la foto (+$400 → +$300) es una cuenta mía.
No pude verificar: la pantalla con los ceros nuevos en el iPhone, ni una ronda real con el caso del rebote, ni el reloj físico. Los ceros se ven ahora en más lugares de los que Daniel mencionó (6 de las 14 listas de presiones del demo tienen un 0): confirmar que se ve bien.

**Integración y TestFlight (6-dic):** commit `3526113`, integrado en `main` como `70b32c7`, subido a GitHub y rama borrada. Build 1.0.3 subido a TestFlight el 6-dic ("Upload succeeded"; el archivo trae el número 3, Xcode lo sube con el siguiente al exportar). Etiqueta `testflight-1.0.3-2026-12-06` en `70b32c7`.

### Vuelta 2 (6-dic) — "¿qué arreglaste de que imprima el 2 0 2? hace 2 2"
Daniel vio "2 2" donde esperaba "2 0 2". Revisión: el cálculo de pantalla ya pintaba el cero en el resumen del match (`pressureValues`), pero **el acumulado del Carry hoyo por hoyo** (`carryAccumByHole`, `MatchManager.swift`) conservaba su propio filtro `filter { $0 != 0 }` y seguía descartando todos los ceros, y la regla de ocultar solo la presión recién abierta no estaba compartida.
- Se agregó `visiblePressures(_:at:)` (regla única: todas las presiones menos las abiertas en ese hoyo) y la usan `pressureValues` y `carryAccumByHole`.
- Prueba nueva `theHoleByHoleAndCarryLinesUseTheSameVisibleRule` (hoyo 4 → −2; hoyo 6 → −2 · 0; hoyo 8 → 0 · 2; hoyo 9 → 1 · 3 · 1).
- Build iPhone ✅ · Tests **318 de 318** ✅. El reloj no se volvió a compilar con este ajuste.
- **No verificado:** en qué pantalla exacta vio Daniel el "2 2" (pudo ser el build de TestFlight del 1-dic, que no incluía el cambio, o el Carry). Tampoco vi la pantalla en el iPhone.

**Vuelta 2, integración y TestFlight (6-dic):** commit `b5a199b`, integrado en `main` como `468a3d5`, subido a GitHub y rama borrada. Segundo build 1.0.3 del día subido a TestFlight ("Upload succeeded"); etiqueta `testflight-1.0.3-2026-12-06b` en `468a3d5`. Este build ya incluye el cero en el resumen, en el acumulado del Carry y la regla de la última presión abierta.
Comprobación posterior: el preview de la pantalla **Resultado** con el demo (código actual) pinta los ceros: ROB "B9 presiones +2 0", RIC "F9 presiones +1 −1 · B9 presiones 0", pareja ROB–RIC "F9 presiones +3 0". Esa línea muestra **solo las presiones, no la vuelta**: si Daniel espera "2 0 2" con la vuelta incluida, ahí no sale.
Pendiente de confirmar con Daniel: en qué pantalla y en qué build vio "2 2" (reporte de 6-dic: "en resumen de resultados imprime 2 2").

## 3. Revisión
_(lo llena Claude chat)_

## 4. Decisión de Daniel
- 6-dic-2026 — Describe la regla ("no debe abrir otra hasta que la última abierta sea 2 en individuales o 3 en parejas") y aprueba los dos arreglos (regla y pintar el cero) sabiendo que cambia el dinero.
