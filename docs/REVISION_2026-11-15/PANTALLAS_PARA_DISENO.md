# Caddie Score — Pantallas y funcionalidad (para revisión de Diseño)

15-nov-2026 · Daniel Olivares · Idioma de la app: español

**Qué se pide a Diseño:** revisar las pantallas activas (iPhone V2 y Apple Watch), decir cuáles se pueden
fusionar o quitar y proponer una vista más simple. El zip adjunto trae el código de cada pantalla (`V2/`), la
spec del reloj y los documentos de diseño V2 (`DISENO_V2/`). No hay capturas nuevas en este paquete.

**Contexto:** app de marcador y apuestas de golf operada por voz en el campo. Se actualiza la tarjeta en un intento
("lápiz y goma"). Pantalla de inicio = el hoyo actual; todo lo demás se abre desde su barra inferior.

## 1. iPhone — pantallas activas (V2)

### Hoyo (inicio)
| Pantalla | Archivo | Qué hace | Se abre desde |
|---|---|---|---|
| Hoyo | `HoleScreenV2` | Captura a mano del hoyo actual: golpes, putts, oyes. Barra inferior: mic, Evento, Nota, Tarjeta, Resultado. | Raíz |
| Dictar el hoyo | `VoiceSheetV2` (+ `VoiceHolePipelineV2`) | Dictas el hoyo completo → ves qué entendió y qué falta → Anotar → banner con Deshacer. | Mic |
| Respuestas por voz | `CardReadbackV2`, `CardAnswersV2` | "¿Qué llevo?", "¿Cómo vamos?", "¿Qué falta?", "¿Cómo quedó el hoyo 8 vs Rob?". Solo lectura. | Hoja de voz |
| Evento | `EventSheetV2` | Unidades manuales del hoyo (sandy, chip-in, hole out…). | Barra |
| Nota | `NoteSheetV2` | Penalidad o comentario del hoyo (0 unidades). | Barra |

### Tarjeta y consulta
| Pantalla | Archivo | Qué hace | Se abre desde |
|---|---|---|---|
| Tarjeta | `TarjetaV2` | 18 hoyos, marcas de golf (círculo = birdie, cuadro = bogey), dots de stroke, oyes/eventos en dorado. Tocar un hoyo = corregirlo. | Barra |
| Contraste | `ContrastV2` | Lista hoyo por hoyo de UN jugador para comparar con la tarjeta de papel; corregir o leer en voz alta. | Tarjeta |
| Auditoría | `AuditV2` | Lista de hoyos jugados para corregir golpes, oyes y unidades. | Botón en la pantalla del hoyo |
| Skins | `SkinsV2` | Skin por hoyo, empate acumula, valor por hoyo. | Botón en la pantalla del hoyo |

### Dinero
| Pantalla | Archivo | Qué hace | Se abre desde |
|---|---|---|---|
| Resultado | `ResultadoV2` | Una fila por rival o pareja con el dinero total y el estado. | Barra |
| Detalle del match | `MatchDetailV2` | F9, B9, Match, Carry, Ajuste 50, Unidades, Total; refresh de B9; quién paga a quién. | Fila de Resultado |
| Editar apuesta | `BetEditV2` | Tag y valores del match (Vuelta, Presión, Match, Unidad) y qué cuenta. | Tag del detalle |
| Switches de apuestas | `BetSwitchesV2` | Enciende/apaga Vuelta, Presión, Carry, Ajuste 50, Match, Oyes, Unidades por match. | Botón en la pantalla del hoyo |
| Aviso de parejas | `PairsNoticeV2` | Dice por qué una pareja no se calcula (falta pareja base o un score). | Hoyo, Resultado, Switches |

### Configuración e historial
| Pantalla | Archivo | Qué hace | Se abre desde |
|---|---|---|---|
| Setup | `SetupV2` | Campo, hoyo de salida, jugadores, strokes, parejas, apuestas. | Botón en la pantalla del hoyo |
| Catálogo | `CatalogoV2` | Qué unidades cuentan y cuántas unidades valen; crear/renombrar/borrar las propias. | Setup |
| Directorio / Apuestas | `PlayerDirectoryView`, `BetsHubView` (v1 reutilizadas) | Alta de jugadores; hub de apuestas. Estilo distinto al resto (v1). | Setup |
| Historial | `HistorialV2` | Rondas cerradas con dinero, F9/B9 y strokes por rival. | Botón del hoyo |
| Mis estadísticas | `MyHistoryV2` | Histograma de resultados, golpes y putts por nueve, vs par, oyes y dinero acumulados. | Historial |

## 2. Apple Watch

| Pantalla | Qué hace |
|---|---|
| Inicio | Hoyo, par, hcp y distancia; botón grande de mic. Avisa si falta configurar el match o elegir tee. |
| Grabando → Trabajando | Graba la frase; el iPhone la interpreta. |
| Tarjeta (propuesta) | Filas por jugador; lo dudoso en dorado; **Aceptar** abajo. Nada se anota sin tocar Aceptar. |
| Respuesta | Pregunta en modo lectura (hoyo vs rival, strokes, unidades, cómo voy). Solo Cerrar. |
| Resultado | Qué se anotó, con Deshacer. |

Falta (ver `WATCH_EXPERIENCIA_MATCH_SPEC.md`): que la tarjeta del reloj sea el mismo componente que la del iPhone, a escala; botón del mic en complicación y Double Tap (el Series 10 no tiene Action Button); cuántas columnas caben con 5 jugadores en 42/46 mm.

## 3. Redundancias que vemos (a confirmar con Diseño)

1. **Corregir un hoyo se hace en tres lugares:** Tarjeta (tocar el hoyo), Contraste y Auditoría. Propuesta: una sola puerta, la Tarjeta.
2. **Editar apuestas en dos lugares:** `BetEditV2` (desde el detalle del match) y `BetSwitchesV2` (desde la pantalla del hoyo). Ambos prenden y apagan los mismos conceptos.
3. **El hoyo abre 10 hojas** desde una sola pantalla. `REORG_VOICESHEET_V2.md` propone 3 zonas para la hoja de voz.
4. **Directorio y Apuestas se ven distinto** (son de la v1) frente al resto de la V2.
5. **Respuestas por voz repiten lo que ya muestran** Tarjeta y Resultado.

## 4. Preguntas para Diseño

- ¿Qué pantallas quedan como destino propio y cuáles se vuelven una sección de otra?
- ¿Se puede unir Contraste + Auditoría dentro de la Tarjeta (modo "revisar un jugador")?
- ¿Un solo lugar para "qué cuenta en este match" (switches + editar)?
- ¿Qué lleva la fila de iconos del hoyo (Skins, Setup, Historial) y qué la barra inferior?
- Reloj: ¿qué columnas con 5 jugadores en 42/46 mm?; ¿"mostrar solo lo que cambia" ("Rob 5 → 6")?

## 5. Contenido del zip (`CaddieScore_revision_diseno_2026-11-15.zip`)

- `PANTALLAS_PARA_DISENO.md` (este documento) y `ANALISIS_CODIGO_SIMPLIFICACION.md`
- `V2/` — código de las pantallas activas
- `Watch/` — pantallas del reloj y estilo
- `docs/` — spec del reloj, contrato de voz, `DISENO_V2/` (spec, revisión, paleta, reorganización de la hoja de voz)
