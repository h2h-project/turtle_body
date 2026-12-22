# Mediterranean journey visualiser: roadmap to a digital twin

## Purpose

Hope Turtles are launched at sea and meant to reach Gaza. Turtle_Sim can already
float the turtle from its CAD and measurements (roadmap stage 2) and sail it under a
uniform wind and current (stage 3, `docs/sim_roadmap.md`). This roadmap adds the sea
itself. The end goal is a **digital twin of a turtle voyage in the eastern
Mediterranean**. It answers questions like these: from this launch point, on this
date, with this turtle and this sail strategy, where does it land? How often does it
reach Gaza? How long does that take? What could improve the odds?

The work proceeds in stages. Each stage is useful on its own, and each keeps the
engine's existing promises:

- **CAD and measurements stay the master** for the turtle. Geography and weather are
  new *inputs*. They never change the vessel model.
- **Measured vs. estimated stays explicit.** Weather data carries its source and
  resolution. The force coefficients remain placeholders until Wrangler trials
  calibrate them (sim roadmap stage 4). A track over a real sea map is not a
  prediction until both are calibrated.
- **One engine, many front ends.** Scenarios, ensembles, trial replays and live
  navigation all run through `core/sailing.simulate()`.
- **Offline first.** Data is fetched by explicit tools into vendored or cached files.
  The workbench never needs the network to run.

## Stage M1 — Map and landfall (built 2026-11-25)

What exists:

- **Coastline.** `sim/geo/eastern_med.geojson` comes from Natural Earth 1:10m
  (public domain), simplified to ~0.8 km. It covers 79 land polygons from Crete to
  İskenderun, plus 25 place names. `sim/tools/make_coastline.py` regenerates it.
- **Projection.** `core/geography.py` uses a spherical azimuthal-equidistant
  projection centred on the launch point. The engine keeps its flat frame: x east,
  y north, metres, start at 0,0. Every sample also carries `lat`/`lon`, using the
  TurtleOS contract field names.
- **Default launch.** 100 km off Gaza City on bearing 305°, perpendicular to the
  coast: 32.0329° N, 33.5810° E. A scenario can set `start_lat`/`start_lon`. A start
  on land is rejected.
- **Landfall.** The trip stops at the first coastline crossing. Status is `landfall`,
  and the record gives the time, position and the nearest named place.
- **Voyages.** Trips run up to 30 days, or `until_landfall`. Output is thinned to at
  most 20000 samples. After the transient, the solver switches to LSODA so that
  multi-day runs take seconds to minutes.
- **The environment seam.** `simulate()` asks an environment object for
  `wind(x, y, t)` and `current(x, y, t)`. Today the only implementation is
  `UniformEnvironment`.
- **Map view.** The overhead canvas draws land, coast, place names and a km grid.
  The + / − / ⤢ buttons zoom from the whole eastern basin down to about 50 m around
  the turtle.

Limits: wind and current are uniform and steady. The coastline is accurate only to
about 1 km. There is no shelf, surf or beaching physics. The coefficients are
uncalibrated.

## Stage M2 — Launch points, destinations and the voyage card (built 2026-12-22)

What exists (Journey Sim tab, a full-width page of its own):

- **Launch** from five named sites (`sim/geo/launch_sites.yaml`) or **Pick on map**;
  a start on land is refused. The launch → Gaza distance and bearing are shown.
- **Destinations:** the Gaza coast segment (a hand-drawn polygon in
  `sim/geo/coast_segments.geojson`; reached = landfall within 1.5 km of it), the
  point destinations Al Mawasi, Deir al-Balah and Gaza City, a dropped map pin, or
  none. Scenario fields `destination`, `destination_lat/lon`, `destination_name`;
  the older bearing + distance form still works.
- **Launch time:** `start_time_utc`, set in the Journey timing drawer (the gear on
  this tab), recorded with every run; the physics ignores it.
- **Voyage card** (`core/voyage.py`): a one-line verdict ("Landed at Deir
  al-Balah, Gaza, after 3 d 7 h." / "Landed near Ashdod, Israel, 26 km north-east
  of Gaza, after …" / "Still at sea after …"), launch, landfall, duration, distance
  made good and sailed, closest approach to Gaza and time within 20 km of it.
  Places carry a country (`PLACES` in `sim/tools/make_coastline.py`).
- **Map:** drag to pan, wheel zoom about the pointer, + / − / ⤢, **Follow turtle**,
  the Gaza segment drawn on the map, and long tracks drawn from at most ~4000
  points.

Limits: landfall elsewhere is named by its nearest place and country, not by a coast
segment for every country (only Gaza has a segment). The Gaza polygon and the
launch sites are approximate. Wind and current are still uniform, so verdicts are
illustrations of the geography, not predictions.

The plan as written before it was built:

Make the map the place where a voyage is set up.

1. **Pick the launch point on the map.** Click to set it, or choose from named
   launch sites saved in `sim/geo/launch_sites.yaml`. Each site is a lat/lon, a
   description and a source (for example "Cyprus, Larnaca 20 km offshore",
   "Port Said approach", "northern Sinai"). Show the distance and bearing to
   Gaza.
2. **Destinations as places, not bearings.** Add `destination_lat`/`destination_lon`
   and a named **Gaza coast segment** (Beit Lahia → Rafah) as an arrival *line*.
   "Reached Gaza" means landfall on that segment. Landfall elsewhere is reported by
   country or coast segment (`sim/geo/coast_segments.geojson`).
3. **Launch time.** Add a `start_time_utc` field to the scenario. It is unused by the
   physics until M4, but it is recorded with every run so that results stay
   comparable later.
4. **Voyage card.** Show launch → landfall, the duration, the distance made good, the
   closest approach to Gaza, and the time spent within 20 km of the Gaza coast.
5. **Map interaction.** Pan by drag, wheel zoom, and a "follow turtle" toggle. Add
   tile-free rendering of the track at basin scale: decimate the track for drawing
   and keep the full record.

**Milestone:** set a launch point anywhere at sea and a Gaza destination, run, and
read a one-line verdict: "landed at Deir al-Balah, Gaza, after 3 d 7 h" or
"landed near Ashdod, 31 km north of Gaza".

## Stage M3 — Climatological fields (seasonal "typical" sea)

Implement environments that vary in space and by month, without real-time data.

1. **`GriddedEnvironment`.** Bilinear interpolation in lon/lat and linear
   interpolation in time over a regular grid (NetCDF-free: compressed `.npz` with
   axes, u/v, source metadata). Query it at the CG, and later at each plate centre.
   Mask it with land, and fade the current to zero across a coastal band.
2. **Surface currents.** Use monthly mean surface currents from the Copernicus
   Marine Mediterranean physics reanalysis (CMEMS MEDSEA, ~1/24°), averaged over
   recent years. These show the basin's anticlockwise circulation: the Libyo-
   Egyptian coastal current flowing east, the northward Levantine coastal current
   past Gaza–Haifa–Beirut, the westward Asia Minor current along Turkey, and the
   Mersa-Matruh and Shikmona/Cyprus eddies.
3. **Winds.** Use monthly mean 10 m winds from ERA5, plus a monthly
   **wind-rose distribution** per grid cell, so that M5 can sample realistic
   variability rather than a single mean.
4. **Fetch tooling.** `sim/tools/fetch_climatology.py` downloads with the user's own
   Copernicus/CDS credentials. It writes `sim/data/env/` (git-ignored, personal
   cache), with a small checked-in sample grid for tests. It records the source,
   licence and retrieval date with every field.
5. **Visualise the fields.** Add a toggleable arrow layer (current: teal, wind:
   blue) and a colour-scaled speed layer on the map, at the scenario's month.
6. **Solver.** The steady-state shortcut no longer applies. Keep LSODA with a step
   cap tied to the field resolution (cell size ÷ speed). Vectorise `forces()` if a
   30-day run exceeds a minute.

**Milestone:** "launch 100 km off Gaza in July with a square sail" produces a
different, explainable track from the same launch in January, driven by the
climatological current and wind.

## Stage M4 — Historical replays (a specific week at sea)

Replay what the sea actually did on a past date.

1. **Hourly reanalysis.** Load hourly ERA5 10 m wind and hourly CMEMS surface
   currents (including tides and Stokes drift where the product provides them) for
   a chosen window. Cache them per date range in `sim/data/env/`.
2. **Time-aware scenarios.** `start_time_utc` from M2 now drives the environment.
3. **Gusts and sea state.** Use ERA5 gust and significant wave height as *diagnostic
   overlays* first (warn when Hs exceeds what the stage-2 pose assumes). Wave forces
   and dynamic heel come later; see M7.
4. **Validation hook.** Where a real turtle voyage exists (from Wrangler, below),
   replay it against the same dates' reanalysis.

**Milestone:** pick a date, launch, and watch the turtle respond to that week's
real weather, with the wind and current layers animating on the map.

## Stage M5 — Ensembles and landfall probability

One track is an anecdote; launch decisions need distributions.

1. **Ensemble runner.** Run many voyages in the worker pool, varying the launch time
   across a season, the launch position (jittered within a radius), the sail
   strategy, and the coefficient uncertainty (sampled from their stated ranges).
   Each run is cheap (seconds), so 1000 runs is a coffee break.
2. **Outputs.** A **landfall heat map** along the coast, P(reach Gaza segment), the
   distribution of voyage durations, and the share that were still at sea at 30 days.
3. **Launch-point maps.** Run a grid of launch points and colour each one by
   P(reach Gaza). This is the map that answers "where should turtles be launched
   from, and when?"
4. **Reproducibility.** Every ensemble stores its seeds, input files, environment
   source hashes, CAD fingerprint and coefficient set (sim roadmap stage 7).

**Milestone:** a seasonal launch-point map with the Gaza-landing probability, and
its uncertainty band from the coefficient ranges.

## Stage M6 — Navigation in the loop

The real turtle steers itself with TurtleOS. The twin should too.

1. **Sail strategies as policies.** Begin with simple Python policies: hold a fixed
   sail, keep the destination downwind, or bang-bang on cross-track error. They run
   at the turtle's real control rate, limited by the servo model.
2. **TurtleOS adapter (sim roadmap stage 5).** Feed GNSS, heading and AS5600 into the
   real navigation controller and take `servo_pos` back. Use the contract's field
   names and its noise, dropout and fix-age behaviour.
3. **Compare strategies in ensembles.** Ask whether active sailing raises
   P(reach Gaza) over passive drift, and in which seasons.

**Milestone:** the TurtleOS controller and passive drift compared on the same
1000-voyage ensemble.

## Stage M7 — Calibrated digital twin

Close the loop with reality.

1. **Wrangler trials (sim roadmap stage 4).** Short, near-shore trials calibrate the
   sail, hull and fin coefficients. Use separate calibration and validation sets.
2. **Long-voyage tracks.** GNSS tracks from turtles at sea (from turtle logs
   recovered at landfall, or from satellite trackers if fitted) are replayed against
   that period's reanalysis (M4). The residual drift measures the remaining model
   error, especially windage and fouling.
3. **Sea-state physics.** Add wave drift force and heel feedback from Hs and period,
   once trials show they matter. Fouling grows drag over weeks.
4. **Data assimilation (stretch goal).** While a turtle is at sea, re-launch the
   ensemble from its latest reported fix with forecast fields. That gives a live,
   updating landfall forecast.

**Milestone:** for a recorded voyage, the twin's ensemble envelope contains the real
track, and its landfall forecast narrows as the turtle reports in.

## Stage M8 — Sharing

- Export voyages and ensembles as GeoJSON/KML for the website and for partners.
- Add a public read-only "voyage explorer" on hopeturtles.org, fed with ensemble
  summaries (never personal measurement data).
- Add a print-friendly launch briefing: season, recommended launch zone and expected
  duration, with the model's calibration status shown as prominently as the
  numbers.

## Cross-cutting rules

- **Frames:** the engine stays in local metres about the launch point. Geography and
  fields convert at the boundary, as CAD millimetres convert in `build/export_sim.py`.
- **Field names:** use the TurtleOS contract names (`lat`, `lon`, `imu_heading`,
  `sail_angle`, `servo_pos`…) for anything that may meet real trial data.
- **Licences:** Natural Earth is public domain. Copernicus Marine and ERA5 are free,
  with attribution and their own terms. Fetched data stays in git-ignored
  `sim/data/env/` unless its licence and size allow vendoring.
- **Honesty in the UI:** every track shows its environment source ("uniform",
  "July climatology", "ERA5 + CMEMS 2026-07-14…") and the coefficients' calibration
  status beside it.
