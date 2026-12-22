# Geography data

`eastern_med.geojson` is the coastline the sailing model uses for the map and for
landfall.

- **Source:** Natural Earth 1:10m `land` + `minor_islands`, v5.1.2. Public
  domain (https://www.naturalearthdata.com/about/terms-of-use/).
- **Processing:** `sim/tools/make_coastline.py` clips to lon 23.5–37.5° E,
  lat 29.5–38.5° N. It simplifies to 0.008° (~0.8 km) with topology preserved,
  drops islets under 0.5 km², and rounds coordinates to 4 decimals.
- **Properties:** `view_bbox` is the largest map view (lon 24.5–36.5° E,
  lat 30.5–37.5° N). `places` are approximate city centres, each with a
  `country`, used for labels and for "landfall near …" only. Al Mawasi and the
  countries were added on 2026-12-22 by editing `PLACES` and rewriting only the
  `places` property of the existing file (the coastline features are unchanged,
  byte for byte); a full regeneration gives the same result.
- Coordinates are lon/lat in degrees. The simulator projects them about the run's
  start (`turtle_sim/core/geography.py`).

Regenerate with `.venv/bin/python sim/tools/make_coastline.py`. This needs the
network and downloads about 15 MB.

## Launch sites and the Gaza segment (journey stage M2, 2026-12-22)

- `launch_sites.yaml`: named launch points for the Journey Sim map (id, name,
  lat/lon, description, source). Chosen by eye on the simplified coastline; not
  surveyed or recommended. `sim/tests/test_geography.py` checks that every one is
  at sea.
- `coast_segments.geojson`: the **Gaza segment**, a hand-drawn polygon along the
  Strip's land borders and about 3 km out to sea between the Zikim and Rafah
  borders, and named destination points (Al Mawasi, Deir al-Balah, Gaza City)
  placed on the simplified coastline nearest each place. Landfall within 1.5 km of
  the polygon counts as reaching Gaza.
