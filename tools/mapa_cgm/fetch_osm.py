#!/usr/bin/env python3
"""Baja de OpenStreetMap (Overpass) todo lo de golf que cae DENTRO del polígono del Club de Golf México (way 52462071).

Uso: python3 tools/mapa_cgm/fetch_osm.py  →  escribe docs/mapa/cgm_osm_raw.json
Datos © colaboradores de OpenStreetMap, licencia ODbL (atribución obligatoria; lo derivado se comparte igual).
"""
import json, sys, urllib.parse, urllib.request, os

OVERPASS = "https://overpass-api.de/api/interpreter"
UA = "CaddieScore-research/1.0 (daniel.olivares@me.com)"   # sin User-Agent propio Overpass responde 406
CGM_WAY = 52462071

MIRRORS = [OVERPASS, "https://lz4.overpass-api.de/api/interpreter", "https://z.overpass-api.de/api/interpreter"]

def overpass(query):
    """Overpass a veces responde 502/504 por carga: se reintenta con espera y otros espejos oficiales."""
    import time
    last = None
    for attempt in range(6):
        url = MIRRORS[attempt % len(MIRRORS)]
        req = urllib.request.Request(url, data=urllib.parse.urlencode({"data": query}).encode(),
                                     headers={"User-Agent": UA, "Accept": "*/*"})
        try:
            with urllib.request.urlopen(req, timeout=150) as r:
                return json.load(r)
        except Exception as e:   # 429, 502, 504, tiempo agotado
            last = e
            print("reintento", attempt + 1, url, e, file=sys.stderr)
            time.sleep(8 * (attempt + 1))
    raise last

def point_in_polygon(lat, lon, poly):
    inside = False
    j = len(poly) - 1
    for i in range(len(poly)):
        yi, xi = poly[i]; yj, xj = poly[j]
        if (xi > lon) != (xj > lon) and lat < (yj - yi) * (lon - xi) / (xj - xi) + yi:
            inside = not inside
        j = i
    return inside

def centroid(geom):
    return (sum(p["lat"] for p in geom) / len(geom), sum(p["lon"] for p in geom) / len(geom))

def main():
    cgm = overpass(f"[out:json][timeout:60];way({CGM_WAY});out geom tags;")["elements"][0]
    poly = [(p["lat"], p["lon"]) for p in cgm["geometry"]]
    lats = [p[0] for p in poly]; lons = [p[1] for p in poly]
    m = 0.002
    bbox = f"{min(lats)-m},{min(lons)-m},{max(lats)+m},{max(lons)+m}"
    print("polígono CGM:", len(poly), "puntos; bbox", bbox, "; tags:", cgm.get("tags"))
    data = overpass(f'[out:json][timeout:90];(way["golf"]({bbox});node["golf"]({bbox});relation["golf"]({bbox}););out geom tags;')
    keep = []
    for e in data["elements"]:
        if e["type"] == "node":
            lat, lon = e["lat"], e["lon"]
        elif e.get("geometry"):
            lat, lon = centroid(e["geometry"])
        elif e["type"] == "relation" and e.get("members"):
            pts = [p for mem in e["members"] for p in (mem.get("geometry") or [])]
            if not pts: continue
            lat, lon = centroid(pts)
        else:
            continue
        e["_centroid"] = {"lat": lat, "lon": lon}
        e["_inside_cgm"] = point_in_polygon(lat, lon, poly)
        keep.append(e)
    inside = [e for e in keep if e["_inside_cgm"]]
    out = {"source": "OpenStreetMap (ODbL)", "fetched": "2026-11-12", "cgm_way": CGM_WAY,
           "cgm_polygon": [{"lat": a, "lon": b} for a, b in poly], "elements": inside,
           "discarded_outside": len(keep) - len(inside)}
    path = os.path.join(os.path.dirname(__file__), "..", "..", "docs", "mapa", "cgm_osm_raw.json")
    json.dump(out, open(path, "w"), ensure_ascii=False)
    from collections import Counter
    print("dentro de CGM:", dict(Counter(e["tags"].get("golf") for e in inside)), "| descartados fuera del polígono:", len(keep) - len(inside))

main()
