# Mapa de CGM (OpenStreetMap)

2026-11-12 · Etapa 1 del plan de GPS. **Datos © colaboradores de OpenStreetMap, licencia ODbL**: hay que dar atribución ("© OpenStreetMap contributors") y, si se publica una base derivada, compartirla con la misma licencia.

## Qué hay

| Archivo | Contenido |
| --- | --- |
| `cgm_osm_raw.json` | todo lo de golf que cae dentro del polígono del Club de Golf México (`way 52462071`), con su geometría |
| `cgm_labels.json` | etiqueta legible de cada polígono (calles A–S, greens g1–g6, agua w1–w3) → id de OpenStreetMap |
| `cgm_osm_preview.png` / `.svg` | el mapa dibujado con esas etiquetas (norte arriba; el PNG recorta la parte de abajo, el SVG está completo) |

Se regenera con `python3 tools/mapa_cgm/fetch_osm.py`, luego `analyze.py` (resumen) y `render_svg.py` (dibujo). La API de Overpass exige un `User-Agent` propio y a veces responde 502: el script reintenta.

## Inventario (todo dentro del polígono; nada de otros campos)

| Elemento | En OpenStreetMap | Hace falta |
| --- | --- | --- |
| bunkers (`golf=bunker`) | 50 | los de cada hoyo |
| calles (`golf=fairway`) | 19 polígonos | 14 hoyos con calle (par 4 y 5); P, Q, R, K/L parecen piezas extra o hoyos paralelos |
| agua (`golf=water_hazard`) | 3 | los que haya |
| **greens** (`golf=green`) | **6** (casi todos en el noreste) | 18 |
| **tees** (`golf=tee`) | **0** | 18 por tee |
| **línea de cada hoyo** (`golf=hole`) | **0** | 18 |
| **número de hoyo** | **ninguno** | 18 |

Ningún elemento trae el número del hoyo: OpenStreetMap no lo tiene para CGM. Asignarlos a su hoyo necesita que alguien que conozca el campo diga qué calle es cuál.

## Etiquetas

| Etiqueta | Tipo | id OpenStreetMap | Eje largo (yd) |
| --- | --- | --- | --- |
| A | fairway | 467276201 | 409 |
| B | fairway | 467337787 | 592 |
| C | fairway | 467337998 | 598 |
| D | fairway | 467338618 | 504 |
| E | fairway | 467338624 | 356 |
| F | fairway | 467522526 | 483 |
| G | fairway | 467522534 | 509 |
| H | fairway | 467548343 | 473 |
| I | fairway | 467548349 | 476 |
| J | fairway | 467548353 | 405 |
| K | fairway | 467549665 | 411 |
| L | fairway | 467549666 | 461 |
| M | fairway | 467550586 | 413 |
| N | fairway | 467550593 | 598 |
| O | fairway | 467550684 | 460 |
| P | fairway | 467550686 | 154 |
| Q | fairway | 467550688 | 110 |
| R | fairway | 467550770 | 287 |
| S | fairway | 467550776 | 387 |
| g1 | green | 467337790 | 34 |
| g2 | green | 467337791 | 40 |
| g3 | green | 467338002 | 39 |
| g4 | green | 467338623 | 44 |
| g5 | green | 467338625 | 36 |
| g6 | green | 467338629 | 29 |
| w1 | water_hazard | 467276211 | 59 |
| w2 | water_hazard | 467276214 | 72 |
| w3 | water_hazard | 467276217 | 41 |
