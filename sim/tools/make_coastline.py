"""Build sim/geo/eastern_med.geojson from Natural Earth (public domain).

Run once (needs network) from the repository root:

    .venv/bin/python sim/tools/make_coastline.py

Downloads the Natural Earth 1:10m land and minor-islands layers, clips them to
the eastern Mediterranean, simplifies them to about 1 km and writes a small
GeoJSON that the simulator reads offline. The output is committed; re-run this
only to change the extent, the simplification or the place list.
"""
from pathlib import Path
import json
import urllib.request
from shapely.geometry import box, shape, mapping, MultiPolygon, Polygon
from shapely.ops import unary_union

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'sim/geo/eastern_med.geojson'
NE = 'https://raw.githubusercontent.com/nvkelso/natural-earth-vector/v5.1.2/geojson/'
LAYERS = ['ne_10m_land.geojson', 'ne_10m_minor_islands.geojson']

# Largest view (the "whole sea" zoom): Crete to Iskenderun, Antalya to Sinai.
VIEW_BBOX = [24.5, 30.5, 36.5, 37.5]          # lon_min, lat_min, lon_max, lat_max
CLIP_MARGIN_DEG = 1.0                          # keep land just beyond the view
SIMPLIFY_DEG = 0.008                           # ~0.8 km
MIN_AREA_KM2 = 0.5                             # drop islets smaller than this

PLACES = [  # name, lat, lon, country (approximate centres, for labels and "landfall near ..." only)
    ('Gaza', 31.52, 34.45, 'Gaza'), ('Rafah', 31.29, 34.25, 'Gaza'),
    ('Beit Lahia', 31.55, 34.50, 'Gaza'), ('Deir al-Balah', 31.42, 34.35, 'Gaza'),
    ('Khan Younis', 31.35, 34.30, 'Gaza'), ('Al Mawasi', 31.34, 34.26, 'Gaza'),
    ('Ashkelon', 31.67, 34.57, 'Israel'), ('Ashdod', 31.80, 34.65, 'Israel'),
    ('Tel Aviv', 32.08, 34.78, 'Israel'), ('Netanya', 32.33, 34.86, 'Israel'),
    ('Haifa', 32.82, 34.99, 'Israel'), ('Beirut', 33.89, 35.50, 'Lebanon'),
    ('Tripoli', 34.44, 35.84, 'Lebanon'), ('Latakia', 35.52, 35.79, 'Syria'),
    ('Iskenderun', 36.59, 36.17, 'Turkey'), ('Mersin', 36.80, 34.63, 'Turkey'),
    ('Alanya', 36.54, 32.00, 'Turkey'), ('Antalya', 36.90, 30.70, 'Turkey'),
    ('Fethiye', 36.62, 29.12, 'Turkey'), ('Rhodes', 36.43, 28.22, 'Greece'),
    ('Heraklion', 35.34, 25.13, 'Greece'), ('Limassol', 34.68, 33.04, 'Cyprus'),
    ('Paphos', 34.77, 32.42, 'Cyprus'), ('Larnaca', 34.92, 33.63, 'Cyprus'),
    ('Famagusta', 35.12, 33.94, 'Cyprus'), ('Kyrenia', 35.34, 33.32, 'Cyprus'),
    ('Port Said', 31.26, 32.30, 'Egypt'), ('Damietta', 31.42, 31.81, 'Egypt'),
    ('Alexandria', 31.20, 29.92, 'Egypt'), ('Marsa Matruh', 31.35, 27.24, 'Egypt'),
    ('El Arish', 31.13, 33.80, 'Egypt'),
]


def fetch(name):
    with urllib.request.urlopen(NE + name, timeout=120) as r:
        return json.load(r)


def polygons(geom):
    if isinstance(geom, Polygon):
        return [geom]
    if isinstance(geom, MultiPolygon):
        return list(geom.geoms)
    return [g for part in getattr(geom, 'geoms', []) for g in polygons(part)]


def main():
    lo0, la0, lo1, la1 = VIEW_BBOX
    clip = box(lo0 - CLIP_MARGIN_DEG, la0 - CLIP_MARGIN_DEG, lo1 + CLIP_MARGIN_DEG, la1 + CLIP_MARGIN_DEG)
    parts = []
    for layer in LAYERS:
        for f in fetch(layer)['features']:
            g = shape(f['geometry'])
            if g.intersects(clip):
                parts.append(g.buffer(0).intersection(clip))
    land = unary_union(parts).simplify(SIMPLIFY_DEG, preserve_topology=True)
    km2_per_deg2 = 111.32 * 111.32 * 0.82      # cos(34.5 deg)
    kept = [p for p in polygons(land) if p.area * km2_per_deg2 >= MIN_AREA_KM2]
    kept.sort(key=lambda p: -p.area)

    def rounded(p):
        m = mapping(p)
        return {'type': 'Polygon',
                'coordinates': [[[round(x, 4), round(y, 4)] for x, y in ring] for ring in m['coordinates']]}

    doc = {
        'type': 'FeatureCollection',
        'name': 'eastern_med',
        'properties': {
            'source': 'Natural Earth 1:10m land + minor islands, v5.1.2 (public domain)',
            'simplify_deg': SIMPLIFY_DEG, 'min_area_km2': MIN_AREA_KM2,
            'view_bbox': VIEW_BBOX,
            'places': [{'name': n, 'lat': la, 'lon': lo, 'country': c} for n, la, lo, c in PLACES],
            'generated_by': 'sim/tools/make_coastline.py',
        },
        'features': [{'type': 'Feature', 'properties': {'kind': 'land'}, 'geometry': rounded(p)}
                     for p in kept],
    }
    OUT.write_text(json.dumps(doc, separators=(',', ':')))
    n = sum(len(r.coords) for p in kept for r in [p.exterior, *p.interiors])
    print(f'{OUT.relative_to(ROOT)}: {len(kept)} polygons, {n} vertices, {OUT.stat().st_size // 1024} KB')


if __name__ == '__main__':
    main()
