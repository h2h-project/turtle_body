# Geography data

`eastern_med.geojson` is the coastline the sailing model uses for the map and for
landfall.

- **Source:** Natural Earth 1:10m `land` + `minor_islands`, v5.1.2. Public
  domain (https://www.naturalearthdata.com/about/terms-of-use/).
- **Processing:** `sim/tools/make_coastline.py` clips to lon 23.5–37.5° E,
  lat 29.5–38.5° N. It simplifies to 0.008° (~0.8 km) with topology preserved,
  drops islets under 0.5 km², and rounds coordinates to 4 decimals.
- **Properties:** `view_bbox` is the largest map view (lon 24.5–36.5° E,
  lat 30.5–37.5° N). `places` are approximate city centres, used for labels and
  for "landfall near …" only.
- Coordinates are lon/lat in degrees. The simulator projects them about the run's
  start (`turtle_sim/core/geography.py`).

Regenerate with `.venv/bin/python sim/tools/make_coastline.py`. This needs the
network and downloads about 15 MB.
