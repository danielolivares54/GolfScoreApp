# 2026-12-13 — Ajuste 50: paga como vuelta (valor original o doble); B9 original en $0
Estado: EN REVISIÓN (aprobado por Daniel en chat el 13-dic-2026: respuestas A, B, C y los puntos 2 a 5)
Rama: cambio/2026-12-13-ajuste50-sin-apuesta
Foco AIDOG: SUMA — **cambia dinero** (aprobado por Daniel).

## 1. Encargo (decisiones de Daniel, 13-dic)
1. **Ajuste 50 paga como una vuelta normal del B9 ajustado** (±1 vuelta + presiones de ese B9) y su valor es el original o el doble ("Doble B9"). El B9 original paga **$0** mientras haya Ajuste. El F9 y el Match no cambian.
2. Carry, Ajuste 50 y "B9 sin apuesta" son excluyentes entre sí.
3. La tarjeta debe mostrar los strokes del Ajuste (hoy no se ven).
4. Resultados por parejas: los signos +/− van en relación a **mi** apuesta; si no soy parte de la pareja, los montos quedan en 0.
5. Un tag "Sin apuesta" y la opción "B9 sin apuesta".
6. Al editar una apuesta (p. ej. match de 100 a 50) queda escrito en el tag.
7. Al cierre, si hubo Ajuste 50, se menciona y se guarda el total de strokes.
(Fuera de este cambio: editar unidades dentro de la lista — Daniel dijo que está bien como está; strokes con .5 — el Ajuste ya usa medios strokes.)

## 2. Reporte de Xcode
| Punto | Hecho | Archivos | Verificado cómo |
| --- | --- | --- | --- |
| 1. Pago del Ajuste | Sí, individual y parejas. `aMoney = (±1 × vuelta + presiones del B9 ajustado × presión) × (2 si Doble B9)`; vuelta y presión del B9 original y `b9Money` en 0 con Ajuste | `Caddy_Score/MatchManager.swift` (`walletSnapshot`, `individualAdjust50ValuesB9`, `pairAdjust50ValuesB9`; `pressureNet` pasó a interno) | 3 pruebas nuevas ✅ (`Ajuste50PagoTests`); el de Doble B9 sale sin comprobar si la demo no deja activarlo |
| 2. Strokes del Ajuste en la tarjeta | Ya estaban: `individualStrokeSummaryLine` muestra "B9 convenio/normal/ajustadoA"; no se cambió | — | Solo lectura del código; **no lo vi en pantalla** |
| 3. Parejas | Signos y dinero siempre respecto a la base de la pareja; si no soy parte, **no** se ponen en 0: se muestra la cuenta de la base (título "BASE1 – BASE2") | `V2/MatchManager+V2.swift` | Tests existentes ✅; **no vi la pantalla** |
| 4. Apuesta editada | Se escribe en el resumen del Directorio al cerrar ("Apuesta TPCH editada: match $50 (tag $100)") y en las notas de cierre | `V2/BetEditV2.swift`, `Caddy_Score/MatchManager.swift` | 1 prueba ✅. Interpretación mía de "se grabe en sustitución": los valores editados reemplazan a los del tag en ese match (ya ocurría) y ahora quedan escritos |
| 5. Nota de cierre del Ajuste | Con Ajuste 50: nota "Ajuste 50: se jugó con <strokes>; ajustar en la siguiente ronda" (hoyo 0, se ve como "Cierre" en Historial) y la misma frase en el Directorio | `V2/BetEditV2.swift`, `Caddy_Score/MatchManager.swift`, `V2/HistorialV2.swift` | 1 prueba ✅ |
| 6. Tag "Sin apuesta" | Tag `SINAP` con todo en 0 (sin Carry ni Ajuste); se agrega solo si no existe | `Caddy_Score/BetCatalog.swift` | 1 prueba ✅ |
| 7. "B9 sin apuesta" como opción aparte | **No se hizo**: Daniel aclaró que el B9 no cuenta con Ajuste (hecho) y sí con Carry | — | — |

Tests **340 de 340** ✅ (334 + 6 nuevas). La prueba de Doble B9 con Ajuste se salta sola si la demo no deja activarlo.

Antes del cambio ninguna prueba cubría el dinero del Ajuste: el total de las rondas con Ajuste ya jugadas cambia al abrirlas (antes pagaba de más).

## 3. Revisión
_(lo llena Claude chat)_

## 4. Decisión de Daniel
- 13-dic-2026 — A: el valor del Ajuste es el original o el doble; B: el Match queda igual; C: B9 sin apuesta excluyente con Carry y Ajuste. Pide además los puntos 4 a 7.
