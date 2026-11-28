# Plan: datos del campo (mapa de CGM con bunkers y hazards) y GolfCourseAPI

2026-11-12 · Daniel Olivares · Sale de `golfcourseapi-xcode.md` (Drive ▸ My Drive), de la especificación OpenAPI oficial (`https://api.golfcourseapi.com/docs/api/openapi.yml`, versión 1.3.0), de `golfcourseapi.com` (planes y términos) y de una consulta a OpenStreetMap. Nada de esto está construido.

## 1. Lo principal: GolfCourseAPI NO trae el mapa

Revisé la especificación completa. Los únicos endpoints son:

| Método y ruta | Para qué | Plan |
| --- | --- | --- |
| `GET /v1/search?search_query=` | buscar campos por nombre del campo o del club | Free |
| `GET /v1/proximity?latitude=&longitude=&radius=&unit=&limit=` | campos cerca de un punto (máx. 50 mi / 80 km, 25 resultados) | Pro |
| `GET /v1/courses/{id}` | un campo: tees, rating, slope, yardas, y por hoyo par, yardage, meters y handicap | Free |
| `POST /v1/courses` | **crear** un campo (nombre, ubicación, tees y hoyos) | Pro |
| `PATCH /v1/courses/{id}` | **editar** un campo (mismos datos) | Pro |
| `GET /v1/healthcheck` | estado del servicio | Free |

- **No hay ningún campo de geometría:** ni coordenadas de tee o green, ni bunkers, hazards, agua, calles, polígonos o mapa. Lo único geográfico es un punto del club (`location.latitude`, `location.longitude`), opcional.
- El `POST` y el `PATCH` solo cargan datos de tarjeta (nombre, tees, hoyos). **No sirven para subir un mapa.**
- **Planes:** Free 35 llamadas al día; Pro $9.99 al mes, 10,000 al día; Enterprise $24.99 al mes, 100,000 al día. `proximity`, `POST` y `PATCH` requieren Pro.
- **Términos (resumen, de `golfcourseapi.com/terms`):** se puede guardar en caché lo que pida el uso normal de tu app. Está prohibida la extracción masiva ("compilar todos los campos") y compartir, revender o exponer los datos a otra app o por tu propia API. La llave es personal.
- **Diferencia con el documento del Drive:** el Drive dice que la API solo responde con `Authorization: Key …` y no con `Bearer`. La especificación 1.3.0 dice lo contrario: `Bearer` es el preferido y `Key` es el legado, que sigue funcionando. No lo probé (no tengo la llave); hay que probar los dos antes de escribir el cliente.

**Para qué sí sirve la API:** nombre, tees, pares, índices, rating y slope de campos que no tienes en el catálogo. Para el mapa hay que usar otra fuente.

## 2. De dónde sale el mapa de CGM

Consulté OpenStreetMap (sin llave; licencia ODbL: hay que dar atribución y, si se publica una base derivada, compartirla igual). El Club de Golf México está mapeado (`way 52462071`, 19.280, −99.154). En un recuadro de unos 4 km alrededor hay:

| Elemento | Cantidad en OpenStreetMap | Lo que se necesita |
| --- | --- | --- |
| bunkers (`golf=bunker`) | 50 | los de CGM, por hoyo |
| calles (`golf=fairway`) | 19 | 18 |
| agua (`golf=water_hazard`) | 3 | los que haya |
| greens (`golf=green`) | **6** | 18 |
| tees (`golf=tee`) | **0** | 18 por tee |
| línea de cada hoyo (`golf=hole`) | **0** | 18 |

- **Lo que hay es parcial:** bunkers y calles están bastante dibujados; **faltan 12 de los 18 greens, todos los tees y las líneas de hoyo.** Sin el green de cada hoyo no hay distancia al green.
- Reserva: el recuadro de la consulta pudo incluir otro campo cercano. Hay que acotar el conteo con el polígono de CGM antes de fiarse de los números.
- Para completar lo que falta: dibujarlo en OpenStreetMap (queda público y mejora el mapa para todos) o guardarlo solo en la app. Decisión pendiente.
- Otras fuentes (no revisadas): proveedores comerciales de mapas de golf con licencia de pago. Antes de elegir, comparar precio y licencia.

## 2b. Proveedores externos que sí traen el mapa (revisados el 2026-11-12, sin probar ninguno)

OpenStreetMap no alcanza para CGM (ver arriba y `docs/mapa/README.md`). Estos proveedores venden o dan polígonos de golf. **Ninguno confirma tener CGM**; hay que verificarlo antes de pagar.

| Proveedor | Qué da | Cómo se llama | Precio y términos |
| --- | --- | --- | --- |
| **Golf Intelligence** (`api.golfintelligence.com`, docs en `golfintelligence.com/docs/`) | tees, calles, bunkers, áreas de penalidad, contorno del hoyo y greens como polígonos; tarjeta con par, yardas y handicap por hoyo. No dice si trae frente, centro y fondo del green como puntos (se calculan del polígono) | `POST /auth/authenticateToken` (token Bearer); `POST /courses/searchCourseGroups` (gratis, por palabra, país, región o GPS, devuelve `publicId`); `GET /courses/getCourseGroupDetail` (3 créditos, tarjeta y GPS); `GET /courses/getCourseGroupGPS` (2 créditos, solo GPS); `GET /courses/getCourseGroupScorecard` (1 crédito) | Tester $49 al mes con 100 créditos; Starter $399 al mes con 10,000. Se puede guardar un campo en el dispositivo hasta un año. Prohibido volcar el catálogo, entrenar con los datos o revenderlos. Se permite en apps con licencia (caddie). Cobertura: más fuerte en EE. UU. y Reino Unido; **Mexico sin confirmar**, y la búsqueda gratis permite revisarlo |
| **Golfbert** (`api.golfbert.com/v1`) | GPS de greens, tees, calles y hazards por hoyo | `GET /v1/courses/{id}/holes`, `GET /v1/holes/{id}/polygons` (con `surfacetype`, por ejemplo Green), `GET /v1/holes/{id}/teeboxes`, `GET /v1/courses/{id}/teeboxes` | **No pude abrir su documentación** (`golfbert.com/api/docs` dio 404): precio, cobertura y términos sin verificar |
| golfMapsR | polígonos tomados de OpenStreetMap y Google Earth | paquete de R, no una API | no aporta datos nuevos |
| Zyla "Mexico Golf Locator" | ubicar campos en México (dirección, coordenadas) | API de Zyla | no trae polígonos; no sirve para el mapa |

Cómo verificar la cobertura sin pagar: la búsqueda de Golf Intelligence es gratis. Con una cuenta (token e id de cliente) se busca "Club de Golf Mexico" con país México y se ve si aparece y qué trae. El sitio también pide mandarles la lista de campos para que digan si los cubren.

## 3. Plan por etapas (propuesto)

1. **Los datos del mapa de CGM en su lugar** (lo primero):
   - Acotar la consulta de OpenStreetMap al polígono de CGM y guardar el resultado como JSON en el repo (greens, bunkers, calles, agua), asignando cada elemento a su hoyo por cercanía.
   - Medir qué falta (greens, tees, líneas) y cómo completarlo: mapa satelital tocando puntos, o marcando en la cancha.
   - Definir el modelo: por hoyo, tee, frente, centro y fondo del green, y listas de bunkers y agua.
2. **Distancias:** con el modelo, la distancia desde tu posición al frente, centro y fondo del green, y a cada bunker o agua, en yardas, en el iPhone y en el reloj.
3. **Campos nuevos:** buscar en GolfCourseAPI y agregar un campo al catálogo (pares, índices, tees). El jugador puede corregirlo, porque los datos de la API no coinciden con tu tarjeta.
4. **La llave de la API y la de OpenAI:** para otras personas, por un proxy con la llave en el servidor.

## 4. Hallazgo: la API y tu tarjeta de CGM no coinciden

Contra `CourseCatalog.cgm` (tarjeta impresa, 27-oct-2026): los pares son iguales, el índice del hoyo 1 coincide (13), pero Azules suma 7,489 yd con 75.3/150 en la API, contra 7,349 yd y 73.3/137 en la tarjeta. La tarjeta sigue siendo la fuente de verdad para CGM y los campos de Acapulco.

## 5. Riesgos y lo que no sé

- **Licencia de OpenStreetMap (ODbL):** atribución y compartir lo derivado. No lo he revisado a fondo.
- **Términos de GolfCourseAPI:** prohíben compilar todos los campos y exponer los datos; hay que respetarlo si se importan campos.
- **Calidad del mapa:** depende de lo que otros hayan dibujado; en CGM faltan greens, tees y líneas de hoyo.
- **No probé la API:** sin llave. Los números de OpenStreetMap salen de dos consultas que hice el 2026-11-12.

## 6. Decisiones pendientes

- [ ] ¿Completamos el mapa de CGM en OpenStreetMap (público) o solo en la app?
- [ ] ¿Greens y tees se marcan en el mapa satelital desde casa o caminando en la cancha?
- [ ] ¿Se verifica la cobertura de CGM en Golf Intelligence (búsqueda gratis, requiere una cuenta) y en Golfbert antes de decidir? Si ninguno lo tiene, el mapa de CGM se completa a mano sobre OpenStreetMap.
- [ ] ¿Suscripción Pro de GolfCourseAPI ($9.99 al mes) solo si se necesita `proximity`?
