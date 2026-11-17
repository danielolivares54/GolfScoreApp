# Revisión detallada, captura por captura (17-nov-2026)

Todas son renders de **Xcode Preview con la ronda demo** en el canvas de iPhone 18 Pro (402 pt de ancho), no en iPhone 16 ni SE. Cada render muestra **solo la primera pantalla**: lo que queda abajo (scroll) no lo vi en captura. Para el texto de todos los hoyos usé además una ejecución directa sobre la demo (sección 12).

Criterios de Daniel: (a) nada encimado ni cortado, sobre todo con letra grande; (b) Resultado sin dinero; (c) el porqué coincide con la demo; (d) el reporte dice qué se borró y los tests pasan.

## Veredicto por criterio

| Criterio | Estado |
|---|---|
| (a) Nada encimado ni cortado | ✅ en lo revisado, **después de corregir 2 cortes** que encontré en esta ronda (log de unidades y Resultado a letra grande). Falta: iPhone SE y AX1 o mayor en las pantallas nuevas. |
| (b) Resultado sin dinero | ❌ **parcial**: sin columna $ ni total, pero siguen "vuelta $50 · presión $50 · match $50 · unidad $25" y "Carry +$100". |
| (c) Porqué = demo | ✅ F9 +2, H10 por stroke, H12 empate, H13 6 a 7; verificado en las 72 filas (4 rivales × 18 hoyos). |
| (d) Reporte y tests | ✅ 293 de 293; reporte lista lo borrado y lo modificado. |

## 01 · Hoyo
- **Se ve:** "CGM · Sale en H1"; fila con el semáforo "● Putts DAN" (ancho) y a su derecha **un solo botón "⋯"** (círculo de 44 pt); tarjeta verde "HOYO 1 · P4 · HCP 13"; tira de rivales; lista de jugadores; **barra de 4**: Tarjeta · Unidades · Mic · Resultado.
- **Correcto:** ya no hay íconos Setup/Historial/Cerrar ni chip "Apuestas"; la barra no tiene Reglas/Notas.
- **Sin defectos de encimado.** La tira de rivales corta el chip de ANS en el borde derecho: es scroll horizontal, ya era así.
- **Marcado:** los chips de la tira muestran dinero ("5↓ −$300", "4↑ +$425"); el encargo no los toca. El semáforo dice "Putts DAN" pero ahora abre la Tarjeta, que no marca ese hoyo.
- **No verificado:** que el "⋯" abra el menú y que el semáforo abra la Tarjeta (solo por código).

## 02 · Menú "⋯" abierto — **sin captura**
Un `Menu` de SwiftUI no aparece en un render estático. Por código contiene Setup, Historial, Skins (solo si `isSkinsEnabled`), Apuestas de la ronda y Cerrar ronda (rol destructivo). No lo vi.

## 03 · Tarjeta (destino del semáforo)
- **Se ve:** selector F9/B9, alias, chips de match, leyenda, tabla con HCP en recuadro, resaltado del hoyo actual, total F9 en barra negra.
- **Sin cambios** respecto a antes. **Marcado:** no hay indicador de hoyo con faltantes (lo daba la Auditoría).

## 04 · Corrección desde la Tarjeta (hoja `CorrectionSheetV2`)
- **Se ve:** "HOYO 5 · PAR 3 · Daniel · DAN", Score y Putts con +/−, **Oye · puesto 1–5** (por ser par 3), "Guardar corrección".
- **Verificado en código:** corrige score, putts, oye en par 3 y unidades (`unitTiles`).
- **Límite de la captura:** no salen unidades porque el catálogo del preview no tiene manuales activas.
- **Lo que se pierde de la Auditoría:** la lista de hoyos con faltantes y la advertencia naranja de putts.

## 05 · Unidades
- **Se ve:** jugador, "Unidades activas", "Editar el catálogo de unidades" y, **al final, "Reglas / Notas ›"** (botón de ancho completo, 48 pt de alto, con lápiz y chevron).
- **Correcto.** A letra XX Large (extra d) el botón sigue en una línea y el texto de ayuda pasa a 3 líneas sin cortarse.

## 06 · Notas
- **Se ve:** "Reglas / Notas · hoyo 14", selector de jugador, nota ("Penalidad: bola al agua"), "Notas de la ronda" y **"Reglas locales"**.
- **Importante:** la hoja ya traía las dos cosas; al moverla a Unidades **no se pierden las Reglas locales**.

## 07 · Contraste
- **Se ve:** DAN, F9/B9/18, "Leer F9", una fila por hoyo con −/+ y "sin putts", puntos azules de stroke. **Sin cambios.** Se abre desde la Tarjeta y desde la voz (por código).

## 08 · Dictar el hoyo
- **Sin cambios.** Mic, "Revisar", "Apuestas", "Acumulado" ("Cómo vamos", "Dinero", "Por qué").
- **Observación:** "Dinero" y "Cómo vamos" siguen dando dinero por voz; el encargo no los toca.

## 09 · Resultado (normal)
- **Se ve:** "‹ Hoyo 1", título **"Al hoyo 18 · B9 en juego"** en grande, encabezados **INDIVIDUAL · F9 · B9 · MATCH · UNID**.
- **Match = F9+B9 y cuadra:** FER 7↓ (2↓+5↓), ROB 6↑ (2↑+4↑), RIC 1↑ (3↑+2↓), ANS 2↑ (2↑+E). Coincide con el concepto "Match" del Detalle.
- **No hay total ni columna $.**
- **Dinero que sigue a la vista:** "vuelta $50 · presión $50 · match $50 · unidad $25" (4 veces) y "Carry +$100" en ROB.
- **Observación de texto:** dice "B9 en juego" con la ronda de 18 hoyos ya completa en la demo; con una ronda terminada "en juego" no es exacto.

## 10 · Detalle del match vs ROB
- **Sin cambios.** Tag "Apuesta ✎", línea de valores, chips "Apuestas activas", STROKES, Refresh de B9 (Carry y Doble B9 activos, Ajuste 50 apagado), filas F9 +2 / B9 ×2 +4 +2 / Match. **Aquí vive el dinero.**

## 11 · Hoyo por hoyo vs ROB · F9
- **Se ve:** línea de strokes, selector F9|B9, tabla con una línea de texto bajo cada hoyo.
- **Textos:** H1 "Ganas 4 a 5"; **H2 "Empate por tu stroke (neto 8 a 8)"** (idéntico al ejemplo del encargo); H3 "Pierdes 4 a 3"; H4 "Empate por tu stroke (neto 5 a 5)"; H5 "Ganas 2 a 4"; H6 "Ganas 6 a 7. Vas 2 arriba: abre presión".
- **Coherencia:** el H6 abre presión y la columna Acum muestra el desglose a partir del H8 (+3 y +1).

## 12 · Hoyo por hoyo vs ROB · B9
- **Textos:** **H10 "Ganas por tu stroke"**; H11 "Ganas por tu stroke. Vas 2 arriba: abre presión"; **H12 "Empate 9 a 9"**; **H13 "Ganas 6 a 7"**; H14 "Empate 3 a 3"; H15 "Ganas por tu stroke. Vas 4 arriba: abre presión"; H16 "Empate 4 a 4".
- **Sin encimado:** la línea entra bajo el hoyo y no toca la columna Acum, ni en los hoyos con 3 líneas de acumulado (H15, H16).
- **Ejecución sobre toda la demo (72 filas):** ningún hoyo salió sin texto. Se ven los tres tipos de empate/ganancia/pérdida. **No apareció en la demo** el caso "Pierdes por su stroke" ni "Empate por su stroke": ese código no se ha visto con datos reales.
- **Un caso curioso, correcto pero raro de leer:** ANS B9 H18 dice "Pierdes 6 a 5. Vuelta pareja: abre presión" (la vuelta queda en cero y se abre una presión por la lógica del juego).

## 13 · Hoyo por hoyo de una pareja
- **Se ve:** misma tabla con colores por compañero; **sin línea del porqué**; al final del subtotal, la nota "El porqué de cada hoyo solo está en los matches individuales."
- **Marcado:** es una carencia declarada, no un bug.

## 14 · Log de unidades vs FER
- **Se ve (después de mi corrección):** "Total −2 · Campo 0 · Oyes −2"; H5 "**DAN** birdie → ganas 1" (verde); H14 "**FER** birdie → pierdes 1" y "**FER** rank 3 vs 1 → pierdes 1"; H16 "**FER** rank 3 vs 1 → pierdes 1" (rojo).
- **Cuadra:** Campo 0 = +1 (H5) −1 (H14); Oyes −2 = H14 y H16.
- **Defecto encontrado y corregido:** a XX Large "H14" se partía en dos líneas ("H1 / 4") por un ancho fijo de 30 pt. Ahora no se parte (extra b).
- **Marcado:** el autor sale del signo; "rank 3 vs 1" mantiene el orden tú-vs-rival del dato original; el Detalle del match sigue con el formato viejo.

## 15 · Hoyo a letra XX Large
- Todo escala sin encimarse: semáforo y "⋯" en una línea, "HOYO 1" y las etiquetas P4/HCP 13 enteras, +/− de 44 pt, barra de 4 con etiquetas completas. Chip de RIC cortado por el scroll horizontal (de siempre).
- A **AX 2** (extra c, tope de la pantalla) tampoco se encima nada.

## 16 · Resultado a letra XX Large
- **Defectos encontrados y corregidos en mi columna:** a XX Large "MATCH" se partía ("MATC/H"); a XXX Large "UNID" se partía ("UNI/D") y luego quedaba pegado a MATCH ("MATCHUNID"). Corregí con una línea y escala mínima en F9/B9/Match/Unid, y columnas de 72 pt (Match) y 56 pt (Unid).
- **Estado final (XX Large y XXX Large, extra a):** los cuatro encabezados en una línea y separados; "DAN recibe 8" baja a dos líneas pero no se corta.

## Extras que tomé al estresar
| Archivo | Qué prueba | Resultado |
|---|---|---|
| `extra_a_resultado_xxxl` | Resultado al tope de su tipo (XXX Large) | ✅ tras la corrección |
| `extra_b_log_unidades_xxl` | Log a XX Large | ✅ tras la corrección |
| `extra_c_hoyo_ax2` | Hoyo al tope (AX 2) | ✅ |
| `extra_d_unidades_xxl` | Unidades con el botón nuevo a XX Large | ✅ |
| `extra_e_hoyo_por_hoyo_b9_xxl` | Zoom a XX Large | ⚠️ se ve **idéntico al normal**: el zoom usa tamaños de letra fijos y **no escala** con la letra del sistema (ya era así; mi línea del porqué también es fija, 12 pt). No se encima nada, pero tampoco crece. |

## Lo que sigue sin revisar
- Capturas 17 y 18 (reloj, 42 mm) y 02 (menú).
- iPhone SE y iPhone 16: no hay renders de esos dispositivos.
- Contenido que queda **debajo** de la primera pantalla en cada render.
- Toques reales en la app corriendo.
- Parejas con porqué (no existe), y los casos "por su stroke" (no salen en la demo).

## Cambios que hice en esta ronda (además de los del reporte)
1. `UnitLogDetailView`: el número de hoyo ya no tiene ancho fijo (`fixedSize` + `minWidth: 30`).
2. `ResultadoV2`: encabezados F9/B9/Match/Unid con `lineLimit(1)` y `minimumScaleFactor(0.6)`; columna Unid de 44 a 56 pt; Match de 56 a 72 pt.
Build iPhone y reloj compilan; tests 293 de 293.
