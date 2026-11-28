# Encargo: Marcador CGM (iPhone) — para el agente de Xcode

2026-11-13 · Daniel Olivares · APROBADO por Daniel el 2026-11-13 · Rama: `gps/cgm`
Complementa `docs/GPS_SPEC.md` y responde varias de sus decisiones pendientes (ver §9).

## 0. Roles

- **Agente de Xcode:** desarrolla.
- **Claude (chat de revisión):** tester independiente. Revisa los datos marcados y corre las validaciones de §7.
- **Daniel:** decide y aprueba. Instalar en dispositivos, subir a TestFlight y hacer commit: **preguntar antes**.

Reglas de `docs/GPS_SPEC.md` §0 siguen vigentes (solo GPS, no tocar apuestas, textos en español, decir qué no se verificó).

## 1. Por qué

Ninguna fuente trae la geometría completa de CGM: GolfCourseAPI solo trae la tarjeta, OpenGolfAPI no tiene CGM e iGolf está pendiente de respuesta. **OpenStreetMap sí se usa como base** (Daniel, 2026-11-13): según `docs/mapa/` trae 50 bunkers, 19 calles, 3 aguas y 6 de 18 greens, sin tees ni líneas de hoyo. **Decisión de Daniel (2026-11-13): los caddies de CGM completan y corrigen caminando, con su iPhone** lo que OSM no tiene (tees, 12 greens, entrada/centro/fondo/lados, ríos, árboles, bandera). Si iGolf responde con datos, se cargan en el mismo formato.

Licencia OSM (ODbL): mostrar "© OpenStreetMap contributors" en la app y, si se distribuye la base derivada, compartirla con la misma licencia. Revisar antes de TestFlight externo.

## 2. Qué es

Una app de iPhone **aparte y sencilla** (nombre de trabajo "Marcador CGM"), distribuida a los caddies por **TestFlight externo**. No es Caddie Score: sin apuestas, tarjeta ni `caddie.env`. Usa el paquete `Packages/CaddieGPS` para que los datos salgan en el mismo formato que usará Caddie Score.

Dos modos:
1. **Marcar** (prioridad).
2. **Distancias** (segunda etapa): el caddie ve, sin láser, las yardas desde donde está.

## 3. Modo Marcar — funciones

| # | Función | Detalle |
|---|---|---|
| M1 | Quién marca | Nombre del caddie, se pide una vez y se guarda. |
| M2 | Hoyo | Selector 1–18. Se puede empezar en cualquiera (ej. el 10); avanza circular 18 → 1. |
| M3 | Tipo de punto (scroll) | Ver lista en §4. |
| M4 | Instrucción por tipo | Una línea bajo el selector que dice dónde pararse (textos en §4). |
| M5 | Marcar | Promedia el GPS ~5 s. Guarda solo si la precisión horizontal es ≤ 5 m; si no, dice "Espera, GPS impreciso (X m)". |
| M6 | Obstáculos | Bunker, agua y árbol piden **inicio** y **fin** (dos toques). Se ligan con un mismo `hazard_id`. |
| M7 | Lista del hoyo | Lo marcado y lo que falta (palomitas). Deshacer el último; borrar uno. |
| M8 | Guardar sin red | Todo queda en el teléfono. |
| M9 | Enviar | Botón "Enviar a Daniel": comparte el archivo GeoJSON (§5) por la hoja de compartir (WhatsApp, correo). Sin servidor en esta etapa. |
| M10 | Permiso de ubicación | "Al usar la app". La ubicación solo se lee al marcar o en Distancias. |

## 4. Tipos de punto e instrucciones

| Tipo (`type`) | Pantalla | Instrucción para el caddie |
|---|---|---|
| `tee` + `tee_color` | Tee (Azules, Blancas, Doradas, Verdes, Plateadas, Rojas) | Párate al centro de las marcas del tee. |
| `green_front` | Entrada del green | Borde delantero del green, en línea con el centro del fairway. |
| `green_center` | Centro del green | Centro del green. |
| `green_back` | Fondo del green | Borde trasero del green, en la misma línea. |
| `green_left` | Izquierda del green | Borde izquierdo, mirando desde el fairway. |
| `green_right` | Derecha del green | Borde derecho, mirando desde el fairway. |
| `pin` | Bandera del día | Junto a la bandera. Vale solo ese día. |
| `bunker` (`part`: start/end) | Bunker | Inicio: borde más cercano al tee. Fin: borde más lejano. |
| `water` (`part`: start/end) | Río / agua | Igual: donde empieza y donde se libra. |
| `tree` (`part`: start/end) | Árbol | Igual. |
| `other` | Otro | Con nota corta opcional. |

## 5. Formato de datos (marcas crudas)

GeoJSON `FeatureCollection`, un `Point` por marca. Coordenadas `[lon, lat]` (WGS84).

```json
{
  "type": "Feature",
  "geometry": { "type": "Point", "coordinates": [-99.1542, 19.2802] },
  "properties": {
    "course_id": "cgm",
    "hole": 10,
    "type": "bunker",
    "part": "start",
    "hazard_id": "h10-b2",
    "tee_color": null,
    "note": null,
    "caddie": "Juan",
    "timestamp": "2026-11-14T08:12:03-06:00",
    "h_accuracy_m": 3.2,
    "altitude_m": 2291.4,
    "v_accuracy_m": 4.0,
    "samples": 5,
    "device": "iPhone15,2",
    "app_version": "0.1 (3)"
  }
}
```

- `course_id` = `cgm`, igual que `docs/CGM_TARJETA_POR_TEE.json`. Llave entre tarjeta y geometría: `course_id` + `hole`.
- Las marcas crudas **no se corrigen en el teléfono más allá de borrar**; la consolidación (promediar duplicados, descartar malos) se hace después, fuera de la app (§7).

## 6. Cambios en `Packages/CaddieGPS`

Hoy `Hole` tiene tee, green front/center/back y hazards. Falta para la carátula aprobada en diseño:

- `green.left`, `green.right` y sus distancias en `GreenDistances`.
- Tamaño del green: fondo (front→back) y ancho (left→right), en yardas.
- Altitud por punto (`GeoPoint.altitude` opcional) y **"juega"**: distancia + diferencia de altura en yardas (regla 1:1; dejarla como función aparte para ajustarla).
- `hcp` (índice) y `par` vienen de la tarjeta, no del GeoJSON.
- Varios tees por hoyo (`tees: [color: GeoPoint]`).
- Lector de GeoJSON crudo → `Course` (agrupa por hoyo, obstáculos por `hazard_id`).

Todo puro y probado con `swift test`, sin CoreLocation dentro del paquete.

## 7. Validación (la hace Claude con el archivo que manden)

Por hoyo y tee:
1. **Tee → centro del green** contra las yardas de `docs/CGM_TARJETA_POR_TEE.json`: diferencia ≤ 10 yd, si no se marca para revisar.
2. **Completo:** tee(s), entrada, centro, fondo, izquierda, derecha.
3. **Green razonable:** fondo entre 15 y 50 yd; entrada < centro < fondo desde el tee.
4. **Obstáculos:** cada `hazard_id` con inicio y fin; fin más lejos que inicio desde el tee.
5. **Fuera de lugar:** puntos a más de 600 yd del tee de su hoyo, o más cerca de otro hoyo.
6. **Precisión:** `h_accuracy_m` ≤ 5.
7. **Duplicados** (varios caddies): promediar si están a ≤ 5 m; si no, reportar.

Resultado: informe por hoyo (OK / revisar / falta) y un `cgm_geometria_vN.geojson` consolidado.

## 8. Modo Distancias (segunda etapa)

Para el caddie, sin láser: elige hoyo y ve entrada, centro, fondo, izquierda y derecha del green, la bandera del día si existe, y obstáculos (llegar / librar / lado). Mismo diseño que la pantalla 1 y 2 del reloj (ver memoria de diseño). Después, este modo pasa a Caddie Score y al reloj.

## 9. Respuestas a `GPS_SPEC.md` §6

- Mapa en OpenStreetMap o solo en la app → **OSM como base de lectura; lo que marcan los caddies queda en la app**. Subir correcciones a OSM: no decidido.
- Uso de OSM en el paquete: lector de `docs/mapa/cgm_osm_raw.json` acotado al polígono de CGM (`way 52462071`), asignando cada elemento a su hoyo; los greens de OSM dan contorno → entrada/centro/fondo/lados se calculan, y el caddie solo confirma.
- Greens y tees desde casa o caminando → **caminando, los caddies con iPhone**.
- Proveedor comercial → **iGolf consultado, esperando respuesta**; si da datos, se cargan con el formato de §5.

## 10. Pendientes de Daniel

- [x] Aprobar este encargo (2026-11-13).
- [ ] Nombre de la app.
- [ ] Avisar al club que los caddies usarán el celular para marcar.
- [ ] TestFlight externo: primer build pasa revisión de Apple; aviso de privacidad (nombre del caddie y ubicación al marcar).
- [ ] Dónde viven los documentos AIDOG de Caddie Score: `docs/AIDOG/` o `My Drive/CaddieScore/`.

## 11. Orden

1. CaddieGPS: cambios de §6 + lector GeoJSON + lector OSM de CGM + pruebas. Informe de qué trae OSM por hoyo, para que los caddies marquen solo lo que falta.
2. Marcador: modo Marcar en simulador con ubicaciones simuladas (GPX).
3. Daniel prueba un hoyo en CGM; Claude valida.
4. TestFlight externo a caddies.
5. Modo Distancias.
6. Integración en Caddie Score y reloj.
