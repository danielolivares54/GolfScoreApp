# 2026-11-30 — Unidades al final: más claras y editables, y rank de Oyes editable desde ahí
Estado: EN REVISIÓN (aprobado por Daniel en chat el 1-dic-2026: "aprobado"; "no hay que cambiar reglas, solo tener los datos accesibles por errores de captura")
Rama: cambio/2026-11-30-unidades-rank-editables (se crea al aprobarse)
Foco AIDOG: SUMA — es el pendiente "Unidades editables al final" del TODO; las reglas no cambian.

## 1. Encargo

**Objetivo:** que la lista que se abre con "Ver unidades" (Detalle del match y Resultado) diga con claridad qué unidad es, de quién, en qué hoyo y cuánto vale, y que desde ahí se puedan corregir las unidades y el rank (puesto) de Oyes sin ir hoyo por hoyo a la Tarjeta.

**Hoy** (revisado en el código, 30-nov)
- `UnitLogDetailView` (`Caddy_Score/MatchZoomView.swift:632`) es **solo lectura**: Total arriba, desglose Campo / Oyes, y una línea por evento con el hoyo.
- El rank de Oyes se edita solo en la Tarjeta, hoyo por hoyo (`V2/TarjetaV2.swift`, "Oye · puesto").
- Ya existen las acciones: `addUnitEvent`, `removeUnitEvent`, `setOyesRanks`, `clearOyeRank` (`Caddy_Score/MatchManager.swift:1178-1209`).

**Qué se hace (propuesta, a confirmar)**
1. **Aclarar:** cada línea dice unidad + quién + hoyo + valor, por ejemplo "H5 · Sandy · Rob → +1 unidad = +$25". Las líneas de Oyes se agrupan por hoyo: "H5 Oyes: FER 1º, tú 3º → pierdes 1".
2. **Editar unidades:** tocar una línea abre un editor para quitar la unidad o cambiar quién la hizo; botón "Agregar unidad" (hoyo, jugador, unidad del catálogo).
3. **Editar el rank de Oyes** (hoyo en par 3): en la línea de Oyes, los puestos 1…N tocables, igual que en la Tarjeta, con las mismas funciones (`setOyesRanks`, `clearOyeRank`).
4. Todo recalcula con las mismas reglas: la lista solo llama a las acciones que ya existen.

**Qué NO se toca:** reglas de Oyes, cálculo del dinero, catálogo, tags, hoja del B9, reloj, GPS.

**Por decidir con Daniel (antes de aprobar)**
- ¿"Aclarar" es el formato de arriba (con el valor en $), o algo distinto?
- ¿Editar desde la lista abre una hoja o se edita en la misma línea?
- Regla de Oyes en par 3 con un solo puesto capturado (hoy el match no cuenta): pendiente del TODO, no se resuelve aquí salvo que Daniel lo pida.

**Cómo se prueba (pasa / no pasa)**
- Build iPhone y reloj ✅; todos los tests pasan.
- Prueba nueva: cambiar un rank de Oyes o quitar/agregar una unidad desde la lista deja el mismo estado y el mismo dinero que hacerlo desde la Tarjeta.
- Vista previa de la lista con el demo de 18 hoyos.

## 2. Reporte de Xcode
| Punto | Hecho | Archivos | Verificado cómo |
| --- | --- | --- | --- |
| 1. Aclarar | Parcial. Arriba de la lista de "Ver unidades" dice "En este match, 1 unidad vale $X" (valor del match, `betValuesV2`). Las líneas de cada evento se quedan con el texto que ya tenían (`partsV2`: "FER birdie → pierdes 1", "Oyes: FER 1º, tú 3º → pierdes 1"); no las reescribí | `V2/UnidadesEditV2.swift` (`UnitLogEditableV2`) | Build ✅; no la vi en pantalla (el preview solo cubre el editor) |
| 2. Editar unidades | Sí. Lista de unidades capturadas a mano en orden de juego, con quitar (`removeUnitEvent`) y cambiar quién la hizo (`moveUnitEventV2`: quita y vuelve a poner con otro jugador, mismo valor y nota), y "Agregar unidad" (hoyo, jugador, unidad; `upsertUnitEvent`) | `V2/UnidadesEditV2.swift` | 2 pruebas nuevas ✅. **No vi estas filas en pantalla**: en el preview y en los tests el catálogo de unidades manuales viene vacío |
| 3. Editar rank de Oyes | Sí. Cada par 3 muestra sus puestos y se abre para elegir 1…N por jugador, igual que en la Tarjeta (`toggleOyesRankV2` → `setOyesRanks` / `clearOyeRank`). Avisa si hay un puesto repetido (solo aviso, no bloquea) | `V2/UnidadesEditV2.swift` | 2 pruebas nuevas ✅ (mismo estado y mismo dinero que hacerlo por la Tarjeta); preview con el demo de 18 hoyos ✅ |
| 4. Dónde se abre | Botón "Corregir unidades y puestos de Oyes" bajo la lista de "Ver unidades", en el Detalle del match y en Resultado | `V2/MatchDetailV2.swift`, `V2/ResultadoV2.swift` | Build ✅ |

Build iPhone ✅ · Build reloj ✅ · Tests **311 de 311** ✅ (307 + 4 nuevos, `Caddy_ScoreTests/UnidadesEditV2Tests.swift`). Incidencias: el primer build tras crear los archivos falló por orden de compilación y se repitió; una ejecución completa de tests salió "no ejecutada" y se repitió; 2 pruebas mías fallaron porque el catálogo manual está vacío en tests y las cambié a un código fijo ("SANDY").
Lo editable es a nivel de ronda (las unidades y los puestos son por hoyo y jugador, no por match): corregir uno cambia el dinero de todos los matches a los que afecta. Las unidades de campo calculadas (birdie, eagle…) siguen sin editarse aquí; se corrigen en el golpe, en la Tarjeta.
No pude verificar: el flujo completo en pantalla (abrir "Ver unidades" ▸ "Corregir…"), las filas de unidades capturadas, Dynamic Type grande, modo oscuro, ni nada en el iPhone o el reloj físicos. El hook de Bash falló varias veces durante este trabajo y por eso la rama se creó al final.

**Integración y TestFlight (1-dic):** commit `dee3883`, integrado en `main` como `44769ac`, subido a GitHub y rama borrada. Build 1.0.3 (el archivo trae el número 3; Xcode lo sube con el siguiente al exportar, confirmarlo en App Store Connect) subido a TestFlight el 1-dic con "Upload succeeded". Etiqueta `testflight-1.0.3-2026-12-01` en `44769ac`. Este build lleva la hoja "Empieza el B9" y este cambio. No verificado: que Apple ya lo muestre "listo para probar", ni el recorrido en una ronda real.

## 3. Revisión
_(lo llena Claude chat)_

## 4. Decisión de Daniel
- 30-nov-2026 — Pide estos dos cambios ("aclarar las unidades al final" y "poder editar lugares"); confirma que "lugares" es el rank de Oyes. Falta aprobar el encargo.
