#!/usr/bin/env python3
"""Dibuja docs/mapa/cgm_osm_raw.json como SVG (norte arriba) con el id de OpenStreetMap de cada polígono: docs/mapa/cgm_osm_preview.svg."""
import json, math, os
here = os.path.dirname(__file__)
raw = json.load(open(os.path.join(here, "..", "..", "docs", "mapa", "cgm_osm_raw.json")))
poly = raw["cgm_polygon"]
lat0 = sum(p["lat"] for p in poly) / len(poly); lon0 = sum(p["lon"] for p in poly) / len(poly)
KX = 111320 * math.cos(math.radians(lat0)); KY = 110540
def xy(p): return ((p["lon"] - lon0) * KX, -(p["lat"] - lat0) * KY)
allp = [xy(p) for p in poly]
minx = min(p[0] for p in allp) - 20; maxx = max(p[0] for p in allp) + 20
miny = min(p[1] for p in allp) - 20; maxy = max(p[1] for p in allp) + 20
S = 1.6
W = (maxx - minx) * S; H = (maxy - miny) * S
def pt(p): return f"{(p[0]-minx)*S:.1f},{(p[1]-miny)*S:.1f}"
colors = {"fairway": ("#cfe8c0", "#6aa84f"), "green": ("#5fbf5f", "#1d6b1d"), "bunker": ("#f3e2a9", "#b8962e"), "water_hazard": ("#9cc9f0", "#2f6fa8")}
out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W:.0f}" height="{H:.0f}" viewBox="0 0 {W:.0f} {H:.0f}" font-family="Helvetica">',
       f'<rect width="100%" height="100%" fill="#f5f6f2"/>',
       f'<polygon points="{" ".join(pt(p) for p in allp)}" fill="#eef3e6" stroke="#888" stroke-width="2" stroke-dasharray="8 6"/>']
# Etiquetas legibles y estables (por id de OpenStreetMap): calles A, B, C…; greens g1…; agua w1…
labels = {}
for kind, prefix in (("fairway", None), ("green", "g"), ("water_hazard", "w")):
    ids = sorted(e["id"] for e in raw["elements"] if e["tags"].get("golf") == kind)
    for i, eid in enumerate(ids):
        labels[eid] = chr(ord("A") + i) if prefix is None else f"{prefix}{i+1}"
json.dump({str(k): v for k, v in labels.items()}, open(os.path.join(here, "..", "..", "docs", "mapa", "cgm_labels.json"), "w"), indent=1)
for kind in ["fairway", "water_hazard", "bunker", "green"]:
    fill, stroke = colors[kind]
    for e in raw["elements"]:
        if e["tags"].get("golf") != kind: continue
        P = [xy(p) for p in e["geometry"]]
        out.append(f'<polygon points="{" ".join(pt(p) for p in P)}" fill="{fill}" stroke="{stroke}" stroke-width="1.5" fill-opacity="0.85"/>')
        if kind in ("fairway", "green", "water_hazard"):
            c = xy(e["_centroid"])
            out.append(f'<text x="{(c[0]-minx)*S:.0f}" y="{(c[1]-miny)*S:.0f}" font-size="{30 if kind=="fairway" else 22}" font-weight="bold" fill="#111" text-anchor="middle">{labels[e["id"]]}</text>')
out.append("</svg>")
open(os.path.join(here, "..", "..", "docs", "mapa", "cgm_osm_preview.svg"), "w").write("\n".join(out))
print("ok", round(W), "x", round(H))
