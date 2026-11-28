# Prompt para el agente de Xcode — simplificación, segunda vuelta (17-nov-2026)

Copia lo que está debajo de la línea y pégalo en el agente de Xcode.

---

Responde en español. Revisé tu entrega del 17-nov (`docs/DISENO_V3/REPORTE_XCODE_2026-11-17.md` y las capturas). Está bien hecha: barra de 4, menú "⋯", Auditoría fuera, Notas desde Unidades, columna Match, el porqué en el zoom y el log de FER. Faltan estos ajustes. Son las mismas reglas del primer prompt (`PROMPT_XCODE_SIMPLIFICACION.md`): no se toca el cálculo ni el V2T, no hay pantallas nuevas y no se hace commit.

## Ajustes

1. **Resultado sin dinero (tu punto 6.1).** En `ResultadoV2` quita de cada fila la línea de valores (`betText`: "vuelta $50 · presión $50 · …") y el monto del Carry ("Carry +$100"). Si el Carry está activo, deja solo "Carry" sin monto. Quita también "$X por unidad" del caso "F9 en cero · salió Carry". Esa información sigue en el detalle del match.

2. **Encabezado de Resultado con la ronda terminada.** Hoy, con los 18 hoyos, dice "Al hoyo 18 · B9 en juego". Si ya no queda ningún hoyo por jugar, que diga "Ronda completa · 18 hoyos". Mientras se juega, como está.

3. **Tira de matches del Hoyo sin dinero (tu punto 6.2).** En los chips de `HoleScreenV2` ("FER 5↓ −$300") deja solo el estado del match ("FER 5↓"). Durante el hoyo importa el marcador. No toques las respuestas por voz ni las del reloj.

4. **Oyes en el log de unidades.** Hoy dice "FER rank 3 vs 1 → pierdes 1", y el 3 es tuyo, no de FER. Que se lea "Oyes: FER 1º, tú 3º → pierdes 1". Usa lo que ya trae `detail`.

5. **El mismo arreglo en el detalle del match (tu punto 6.5).** El desplegable "Unidades" de `MatchDetailV2` (las líneas que arma `matchResumenV2`) todavía dice "H14 · DAN · Birdie (−1)". Usa ahí el mismo formato que ya hiciste en `UnitLogDetailView`. Solo cambia el texto; no cambies los números.

6. **Semáforo → Tarjeta: que se vea qué falta (tu punto 6.6).** En `TarjetaV2`, marca con un punto naranja (`CSV2.warning`) las celdas que `HoleAudit` da por incompletas, y abre la Tarjeta en el nueve donde está el primer faltante. Es solo una marca; la corrección sigue con `CorrectionSheetV2`.

7. **Reloj (tu punto 6.9).** Sí: parte el `Text` largo de `CardView` en 2 o 3 partes con el mismo resultado en pantalla. Después toma las capturas 17 (conectado) y 18 (sin iPhone) en 42 mm y 46 mm, y revisa que `ConnectionBadge` no tape nada en 42 mm.

## Sin cambios (de acuerdo con lo que hiciste)

- El porqué del zoom en una función propia (`holeWhyV2`), sin tocar `watchWhyV2`.
- Parejas sin porqué, con su nota.

## Verificación

- Build de los dos targets y los 293 tests en verde. Agrega una prueba para el punto 2 (ronda completa) y otra para el texto de oyes del punto 4.
- Capturas nuevas en la misma carpeta de Drive (`Revision_Xcode_2026-11-17/capturas/`), con los mismos nombres más `_r2`: 01, 03 (con la marca de faltantes), 09, 10 (desplegable Unidades abierto), 14, 16, 17 y 18.
- Agrega al `REPORTE.md` una sección "Segunda vuelta" con lo que cambió y lo que no pudiste probar.

## Al terminar

Propón la entrada de log AIDOG `docs/AIDOG/log/2026-11-17_simplificacion-pantallas.md`. No la escribas ni hagas commit hasta que yo lo apruebe. Cuando lo apruebe, haz dos commits separados:
1. El borrado de la v1 del 15-nov (con su log `2026-11-15_revision-pantallas.md`).
2. Esta simplificación.

Antes del commit, abre el proyecto en Xcode y confirma que carga limpio.
