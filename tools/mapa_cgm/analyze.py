#!/usr/bin/env python3
"""Resumen geométrico de docs/mapa/cgm_osm_raw.json: tamaños, posiciones y eje largo de cada elemento (en yardas)."""
import json, math, os
raw = json.load(open(os.path.join(os.path.dirname(__file__), "..", "..", "docs", "mapa", "cgm_osm_raw.json")))
els = raw["elements"]
lat0 = sum(p["lat"] for p in raw["cgm_polygon"]) / len(raw["cgm_polygon"])
lon0 = sum(p["lon"] for p in raw["cgm_polygon"]) / len(raw["cgm_polygon"])
KX = 111320 * math.cos(math.radians(lat0)); KY = 110540
YD = 1.09361
def xy(p): return ((p["lon"] - lon0) * KX, (p["lat"] - lat0) * KY)   # metros: x este, y norte
def pts(e): return [xy(p) for p in e["geometry"]]
def long_axis(P):
    best = (0, None, None)
    for i in range(len(P)):
        for j in range(i + 1, len(P)):
            d = math.dist(P[i], P[j])
            if d > best[0]: best = (d, P[i], P[j])
    return best
def area(P):
    return abs(sum(P[i][0] * P[(i + 1) % len(P)][1] - P[(i + 1) % len(P)][0] * P[i][1] for i in range(len(P)))) / 2
for kind in ["green", "water_hazard", "fairway"]:
    print(f"\n== {kind}")
    for e in sorted((e for e in els if e["tags"].get("golf") == kind), key=lambda e: e["id"]):
        P = pts(e); L, a, b = long_axis(P); c = xy(e["_centroid"])
        print(f"  {e['type']} {e['id']:>11}  centro=({c[0]:7.0f},{c[1]:7.0f}) m  eje largo={L*YD:5.0f} yd  área={area(P)*1.196:7.0f} yd²  tags={ {k:v for k,v in e['tags'].items() if k!='golf'} }")
b = [e for e in els if e["tags"].get("golf") == "bunker"]
print(f"\n== bunker: {len(b)}; áreas yd² min/med/max:", sorted(round(area(pts(e)) * 1.196) for e in b)[0], sorted(round(area(pts(e)) * 1.196) for e in b)[len(b)//2], sorted(round(area(pts(e)) * 1.196) for e in b)[-1])
print("tags distintos en elementos:", sorted({k for e in els for k in e["tags"]}))
