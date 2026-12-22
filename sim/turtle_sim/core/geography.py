"""Geography for the sailing model: coastline, projection and landfall.

The sailing engine works in a flat local frame: x east, y north, metres, with
the start of the run at the origin. This module places that frame on the Earth
with a spherical azimuthal-equidistant projection centred on the start. It
loads a simplified coastline (sim/geo/, from Natural Earth) projected into the
same frame, and finds where a track first reaches land.

The coastline is simplified to about 1 km, so landfall positions are good to
about that. Landfall is a stop rule only. There is no beach, surf or shallow-
water physics.
"""
from functools import lru_cache
from pathlib import Path
import json
import math
import numpy as np
import yaml
import shapely
import shapely.ops
from shapely.geometry import LineString, Point, MultiPolygon, shape
from shapely.prepared import prep

GEO_DIR = Path(__file__).resolve().parents[2] / 'geo'
EARTH_RADIUS_M = 6371008.8
GEOGRAPHIES = ('eastern_med',)

# Default launch: 100 km off Gaza City, out to sea on bearing 305 deg. That
# bearing is perpendicular to the coast there, which runs about 035 deg from
# Rafah to Ashkelon.
GAZA = (31.52, 34.45)
DEFAULT_OFFSHORE_BEARING_DEG = 305.0
DEFAULT_OFFSHORE_DISTANCE_M = 100_000.0


def destination_point(lat, lon, bearing_deg, distance_m):
    """Great-circle point `distance_m` from (lat, lon) on `bearing_deg`."""
    p1, l1, b = math.radians(lat), math.radians(lon), math.radians(bearing_deg)
    d = distance_m / EARTH_RADIUS_M
    p2 = math.asin(math.sin(p1) * math.cos(d) + math.cos(p1) * math.sin(d) * math.cos(b))
    l2 = l1 + math.atan2(math.sin(b) * math.sin(d) * math.cos(p1), math.cos(d) - math.sin(p1) * math.sin(p2))
    return math.degrees(p2), (math.degrees(l2) + 540) % 360 - 180


DEFAULT_START = tuple(round(v, 5) for v in
                      destination_point(*GAZA, DEFAULT_OFFSHORE_BEARING_DEG, DEFAULT_OFFSHORE_DISTANCE_M))


def great_circle_m(lat1, lon1, lat2, lon2):
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dp, dl = p2 - p1, math.radians(lon2 - lon1)
    a = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * EARTH_RADIUS_M * math.asin(min(1.0, math.sqrt(a)))


class Projection:
    """Spherical azimuthal equidistant about (lat0, lon0): x east, y north, metres.

    Distances and bearings from the centre are exact on the sphere; elsewhere
    the error stays well under 1 % across the eastern Mediterranean.
    """

    def __init__(self, lat0, lon0):
        self.lat0, self.lon0 = float(lat0), float(lon0)
        self._p0 = math.radians(self.lat0)
        self._l0 = math.radians(self.lon0)

    def to_local(self, lat, lon):
        p, dl = math.radians(lat), math.radians(lon) - self._l0
        cos_c = math.sin(self._p0) * math.sin(p) + math.cos(self._p0) * math.cos(p) * math.cos(dl)
        c = math.acos(max(-1.0, min(1.0, cos_c)))
        k = 1.0 if c < 1e-12 else c / math.sin(c)
        x = EARTH_RADIUS_M * k * math.cos(p) * math.sin(dl)
        y = EARTH_RADIUS_M * k * (math.cos(self._p0) * math.sin(p) - math.sin(self._p0) * math.cos(p) * math.cos(dl))
        return x, y

    def to_latlon(self, x, y):
        rho = math.hypot(x, y)
        if rho < 1e-9:
            return self.lat0, self.lon0
        c = rho / EARTH_RADIUS_M
        p = math.asin(math.cos(c) * math.sin(self._p0) + y * math.sin(c) * math.cos(self._p0) / rho)
        l = self._l0 + math.atan2(x * math.sin(c),
                                  rho * math.cos(self._p0) * math.cos(c) - y * math.sin(self._p0) * math.sin(c))
        return math.degrees(p), (math.degrees(l) + 540) % 360 - 180


# Landfall counts as "on the Gaza coast" within this distance of the Gaza
# segment polygon: about the simplified coastline's accuracy.
GAZA_TOLERANCE_M = 1500.0
# The voyage card reports the time spent within this distance of Gaza.
GAZA_NEAR_M = 20_000.0
COMPASS_8 = ('north', 'north-east', 'east', 'south-east', 'south', 'south-west', 'west', 'north-west')


def compass_word(bearing_deg):
    return COMPASS_8[int(round((bearing_deg % 360) / 45)) % 8]


def bearing_deg(lat1, lon1, lat2, lon2):
    """Initial great-circle bearing from point 1 to point 2, compass degrees."""
    p1, p2, dl = math.radians(lat1), math.radians(lat2), math.radians(lon2 - lon1)
    y = math.sin(dl) * math.cos(p2)
    x = math.cos(p1) * math.sin(p2) - math.sin(p1) * math.cos(p2) * math.cos(dl)
    return math.degrees(math.atan2(y, x)) % 360


@lru_cache(maxsize=1)
def launch_sites():
    """Named launch sites (sim/geo/launch_sites.yaml)."""
    return yaml.safe_load((GEO_DIR / 'launch_sites.yaml').read_text())['sites']


@lru_cache(maxsize=1)
def coast_segments():
    """Gaza segment polygon (lon/lat) and named destination points."""
    doc = json.loads((GEO_DIR / 'coast_segments.geojson').read_text())
    segments = {f['properties']['id']: {**f['properties'], 'geometry': f['geometry']}
                for f in doc['features'] if f['properties']['kind'] == 'segment'}
    destinations = [{**{k: v for k, v in f['properties'].items() if k != 'kind'},
                     'lon': f['geometry']['coordinates'][0], 'lat': f['geometry']['coordinates'][1]}
                    for f in doc['features'] if f['properties']['kind'] == 'destination']
    return segments, destinations


@lru_cache(maxsize=4)
def load_geojson(name='eastern_med'):
    if name not in GEOGRAPHIES:
        raise ValueError(f'Unknown geography {name!r}')
    return json.loads((GEO_DIR / f'{name}.geojson').read_text())


class Coast:
    """A geography projected about one start point."""

    def __init__(self, name, lat0, lon0):
        doc = load_geojson(name)
        self.name = name
        self.projection = Projection(lat0, lon0)
        props = doc['properties']
        self.view_bbox = props['view_bbox']
        self.places = props['places']
        self.source = props['source']
        polys = [shapely.transform(shape(f['geometry']), self._fwd) for f in doc['features']]
        self.land = MultiPolygon([p for g in polys for p in (g.geoms if hasattr(g, 'geoms') else [g])])
        self._land = prep(self.land)
        self._boundary = self.land.boundary
        segments, self.destinations = coast_segments()
        self.gaza = shapely.transform(shape(segments['gaza']['geometry']), self._fwd)

    def _fwd(self, lonlat):
        """(N, 2) lon/lat array -> (N, 2) local x/y metres."""
        return np.array([self.projection.to_local(la, lo) for lo, la in lonlat]).reshape(-1, 2)

    def is_land(self, x, y):
        return self._land.contains(Point(x, y))

    def first_landfall(self, xs, ys, start=0):
        """First track segment from index `start` that reaches land.

        Returns (i, x, y): the crossing lies on the segment from sample i-1 to i,
        at the coastline point closest to sample i-1. None if the track stays at
        sea.
        """
        if len(xs) - start < 2 and not (len(xs) == 1 and self.is_land(xs[0], ys[0])):
            return None
        pts = list(zip(xs, ys))
        line = LineString(pts[start:]) if len(pts) - start >= 2 else None
        if line is not None and not self._land.intersects(line):
            return None
        for i in range(max(start, 1), len(pts)):
            seg = LineString([pts[i - 1], pts[i]])
            if self._land.intersects(seg):
                hit = seg.intersection(self._boundary)
                a = Point(pts[i - 1])
                candidates = list(getattr(hit, 'geoms', [hit])) if not hit.is_empty else [Point(pts[i])]
                p = min(candidates, key=a.distance)
                p = p if isinstance(p, Point) else Point(p.coords[0])
                return i, p.x, p.y
        return None

    def nearest_place(self, lat, lon, country=None):
        pool = [p for p in self.places if country is None or p.get('country') == country]
        best = min(pool, key=lambda p: great_circle_m(lat, lon, p['lat'], p['lon']))
        return {'name': best['name'], 'country': best.get('country'),
                'distance_m': great_circle_m(lat, lon, best['lat'], best['lon'])}

    def distance_to_gaza(self, xs, ys):
        """Distance (m) from each local point to the Gaza segment polygon; 0 inside."""
        pts = shapely.points(np.asarray(xs, float), np.asarray(ys, float))
        return shapely.distance(self.gaza, pts)

    def gaza_relation(self, x, y):
        """Distance (m) of one point from Gaza and its compass direction from
        the nearest point of the Gaza segment (None when inside it)."""
        d = float(self.distance_to_gaza([x], [y])[0])
        if d <= 0:
            return d, None
        near = shapely.ops.nearest_points(self.gaza, Point(x, y))[0]
        lat0, lon0 = self.projection.to_latlon(near.x, near.y)
        lat1, lon1 = self.projection.to_latlon(x, y)
        return d, compass_word(bearing_deg(lat0, lon0, lat1, lon1))

    def view_extent_local(self):
        """The largest map view (the view_bbox) as local x/y limits, metres."""
        lo0, la0, lo1, la1 = self.view_bbox
        corners = [self.projection.to_local(la, lo) for la in (la0, la1) for lo in (lo0, lo1)]
        edges = [self.projection.to_local(la, (lo0 + lo1) / 2) for la in (la0, la1)]
        edges += [self.projection.to_local((la0 + la1) / 2, lo) for lo in (lo0, lo1)]
        pts = corners + edges
        return [min(p[0] for p in pts), min(p[1] for p in pts), max(p[0] for p in pts), max(p[1] for p in pts)]

    def to_json(self):
        """Projected land and places for the browser (metres about the start)."""
        def ring(r):
            return [[round(x, 1), round(y, 1)] for x, y in r.coords]
        land = [[ring(p.exterior)] + [ring(h) for h in p.interiors] for p in self.land.geoms]
        places = []
        for p in self.places:
            x, y = self.projection.to_local(p['lat'], p['lon'])
            places.append({**p, 'x_m': round(x, 1), 'y_m': round(y, 1)})
        def located(p):
            x, y = self.projection.to_local(p['lat'], p['lon'])
            return {**p, 'x_m': round(x, 1), 'y_m': round(y, 1)}
        return {'name': self.name, 'source': self.source,
                'start': {'lat': self.projection.lat0, 'lon': self.projection.lon0},
                'view_extent_m': [round(v, 1) for v in self.view_extent_local()],
                'land': land, 'places': places,
                'gaza': [ring(self.gaza.exterior)],
                'destinations': [located(d) for d in self.destinations],
                'launch_sites': [located(s) for s in launch_sites()]}


@lru_cache(maxsize=16)
def coast(name, lat0, lon0):
    return Coast(name, round(float(lat0), 6), round(float(lon0), 6))
