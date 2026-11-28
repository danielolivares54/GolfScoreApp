# GPS y mapa del campo — spec para el chat de desarrollo

2026-11-12 · Daniel Olivares · Idioma: español · Rama: `gps/cgm` (solo en la Mac, sin remoto)

## 0. Reglas de este trabajo

- **Solo GPS y datos del campo.** No tocar apuestas, Skins, Medal, catálogo ni el cálculo del dinero.
- **No probar la app en el iPhone ni en el reloj por ahora.** Se verifica con pruebas unitarias, ubicaciones simuladas y el simulador. Instalar en dispositivos, subir a TestFlight y hacer commit: preguntar antes.
- Respuestas cortas; textos de la app en español; si algo no se verificó, decirlo.
- Antes de tocar el reloj (`CaddieWatch Watch App/`, `WatchShared/`): leer `docs/WATCH_EXPERIENCIA_MATCH_SPEC.md`, `docs/WATCH_VOZ_CONTRATO.md` y `docs/BRIEF_DESDE_PROTOTIPO_CADDIE_WATCH.md`, y decirle a Daniel qué se entendió.

## 1. Objetivo

1. **Primero, los datos del mapa de CGM en su lugar:** por hoyo, el tee, el frente, centro y fondo del green, y los bunkers, el agua y las calles.
2. Después, **distancias por hoyo** desde la posición del jugador (iPhone y reloj), en yardas.
3. Aparte, y no en este chat: un agente de reglas USGA y locales (`docs/REGLAS_LOCALES_CGM.md` es el punto de partida).

## 2. Lo ya averiguado (2026-11-12)

- **GolfCourseAPI no trae mapa.** Su especificación (`docs/golfcourseapi_openapi_1.3.0.yml`) solo tiene búsqueda, `proximity` (Pro), detalle de campo, `POST` y `PATCH` (Pro) y `healthcheck`. El detalle da tees, rating, slope y, por hoyo, par, yardage y handicap; la ubicación es un solo punto del club. Free: 35 llamadas al día; Pro: $9.99 al mes. Términos: sin extracción masiva ni redistribución. Sirve para agregar campos nuevos, no para el mapa.
- **OpenStreetMap sí tiene parte de CGM** (licencia ODbL: atribución y compartir lo derivado). Club de Golf México es `way 52462071`, en 19.2802, −99.1542. En un recuadro de unos 4 km se contaron: 50 bunkers (`golf=bunker`), 19 calles (`golf=fairway`), 3 aguas (`golf=water_hazard`), **6 greens de 18** (`golf=green`), **0 tees** (`golf=tee`) y **0 líneas de hoyo** (`golf=hole`). El recuadro pudo incluir otro campo: acotar al polígono de CGM antes de fiarse.
- La API de Overpass (`https://overpass-api.de/api/interpreter`) devuelve 406 si la petición no trae un `User-Agent` propio (por ejemplo `CaddieScore-research/1.0 (correo)`). La consulta usada:

```
[out:json][timeout:60];
(way["golf"](19.262,-99.172,19.298,-99.136););
out tags;
```

- La tarjeta impresa de CGM (`docs/CGM_TARJETA_POR_TEE.json`, `CourseCatalog.cgm`) es la fuente de verdad de pares, índices y distancias del tee. Los números de GolfCourseAPI para CGM no coinciden con ella (Azules 7,489 yd y 75.3/150 contra 7,349 yd y 73.3/137).
- **No hay código de GPS en el proyecto:** ni `CoreLocation`, ni permisos de ubicación en `Info.plist`.

## 3. Modelo propuesto (a confirmar con Daniel)

Por campo, un archivo JSON local (y uno de semilla en el repo para CGM):

```json
{
  "courseId": "CGM",
  "source": "OpenStreetMap (ODbL) + marcado propio",
  "holes": [
    {
      "hole": 1,
      "tees": { "azules-h": {"lat": 0, "lon": 0} },
      "green": { "front": {"lat": 0, "lon": 0}, "center": {"lat": 0, "lon": 0}, "back": {"lat": 0, "lon": 0} },
      "bunkers": [ { "kind": "greenside|fairway", "polygon": [[0, 0]] } ],
      "water": [ { "polygon": [[0, 0]] } ]
    }
  ]
}
```

- `CourseModel`, `HoleModel` y `TeeModel` viven en `Caddy_Score/MatchManager.swift` (alrededor de las líneas 29–60 y el `CourseCatalog` en la 393). La geometría debería vivir aparte, ligada por `courseId` y número de hoyo, sin ensuchar esos modelos.
- Distancia: Haversine; yardas = metros × 1.09361.

## 4. Plan por etapas

1. **Datos de CGM:** consulta a OpenStreetMap acotada al polígono de CGM, guardada como JSON en el repo; asignar cada elemento a su hoyo por cercanía; informe de qué falta.
2. **Completar lo que falta** (12 greens, tees, líneas): marcar tocando un mapa satelital desde casa, o con "marcar aquí" caminando. Decidir si se sube a OpenStreetMap o se queda en la app.
3. **Distancias:** cálculo con pruebas, ubicación "al usar la app" en el iPhone y el reloj (permiso en `Info.plist` y del reloj), y mostrar frente, centro y fondo del green en el hoyo actual. El hoyo en juego es del iPhone (`AppKeys.currentHoleIndex`); el reloj lo recibe por `WatchContextDTO`.
4. **Campos nuevos desde GolfCourseAPI** (buscar y agregar), si Daniel lo pide.

## 5. Archivos relevantes

| Para qué | Dónde |
| --- | --- |
| Plan y hallazgos de datos | `docs/PLAN_GOLFCOURSEAPI.md` |
| Especificación de la API | `docs/golfcourseapi_openapi_1.3.0.yml` |
| Pendientes y roadmap | `docs/TODO_ROADMAP.md` |
| Tarjeta de CGM por tee | `docs/CGM_TARJETA_POR_TEE.json` |
| Reglas locales de CGM | `docs/REGLAS_LOCALES_CGM.md` |
| Campos, hoyos y tees | `Caddy_Score/MatchManager.swift` (`CourseCatalog`, `CourseModel`, `HoleModel`, `TeeModel`) |
| Selector de campo | `Caddy_Score/CoursePickerView.swift` |
| Tee elegido y distancia del tee | `V2/SetupV2.swift`, `V2/MatchManager+V2.swift` (`myTeeYardsV2`) |
| Hoyo en pantalla (iPhone) | `V2/HoleScreenV2.swift` |
| Reloj: contexto del hoyo | `WatchShared/WatchShared.swift` (`WatchContextDTO`), `V2/WatchCardCoordinatorV2.swift` (`context`), `V2/WatchBridgeV2.swift` |
| Reloj: pantalla | `CaddieWatch Watch App/ContentView.swift`, `WatchModel.swift` |
| Claves (`caddie.env`) | `Caddy_Score/OpenAIService.swift` (`AppConfig`) |
| Permisos | `Caddy_Score/Info.plist` |

En el Drive: `My Drive/golfcourseapi-xcode.md` (guía original, con la nota de que dice que solo sirve `Key`; la especificación dice que `Bearer` es el preferido) y `My Drive/CaddieScore/GPS/`.

## 6. Decisiones pendientes

- [ ] ¿Completar el mapa de CGM en OpenStreetMap (público) o solo en la app?
- [ ] ¿Greens y tees se marcan en el mapa satelital desde casa o caminando en la cancha?
- [ ] ¿Se busca un proveedor comercial de mapas de golf, o se arma el de CGM a mano?
- [ ] ¿Suscripción Pro de GolfCourseAPI solo si se necesita `proximity`?
