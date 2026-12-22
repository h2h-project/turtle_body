# Turtle Sim

A local calm-water workbench and voyage simulator. It requires real masses and
explicit displacement classification before showing flotation. The CAD centre
plane is only a datum.

**Layout (2026-12-22).** The app is titled **Turtle Sim**. Under the header a
sticky row holds two tabs, the status line and a settings gear:

- **Buoyancy Workbench**: the 3D view and waterline cards, *Calculated
  equilibrium*, *Self-righting check* and *Compare Real World Flotation*. The gear
  opens **Components & measurements**, which also holds the measurement guide link.
- **Journey Sim**: the full-width map with the voyage set-up above it, and the
  verdict, voyage card, dials and plots beside it. The gear opens **Journey
  timing**: launch date/time (UTC) and trip length.

The header shows one next step for the open tab (Generate Model, Calculate
Flotation, Open Journey Sim, Run Scenario). The tab is remembered, and
`#journey` in the URL opens Journey Sim.

**Compare Real World Flotation** takes bow and stern fin-ruler readings and port
and starboard readings from new bottle-bottom labels. It is a placeholder: the
values stay in the page, and Compare only says the comparison is not built.
Roadmap stage 2.5 (`docs/sim_roadmap.md`) plans it.

## Start

From the repository root (Ubuntu, Python 3.14 tested, OpenSCAD 2021.01 tested):

```bash
python3 -m venv .venv
.venv/bin/pip install -r sim/requirements.txt
./run_sim.sh
```

OpenSCAD must be on PATH, in `~/.local/bin/openscad`, or selected with `OPENSCAD`.
The launcher binds only to `127.0.0.1:8765`. Use `--no-browser` or `--port 8766`
if needed. Installation needs internet; the running app and vendored Three.js
0.180.0 assets need none. Stop with Ctrl+C. Python packages live in the local
virtual environment; the existing CAD build commands remain standard-library only.

1. Press **Generate Model**. Installed meshes and exact ruler positions are generated
   from `src/Full_Turtle.scad`. This can take several minutes. Only one export or
   solve runs at a time; the browser stays responsive.
2. Follow [the measurement guide](../docs/buoyancy_measurements.md). Enter masses,
   balance points, displacement status and water density; confirm geometry. These
   forms live in the **Components & measurements** drawer: on the Buoyancy
   Workbench tab, the gear at the right of the tab row opens and closes it (Escape also closes it). A dot on the gear
   means unsaved edits or missing measurements inside.
3. Save measurements (top of the drawer) and calculate. Water appears only after a
   successful solve.
4. Record signed ruler observations under the exact configuration name. Compare
   independent validation trials with the predictions. No automatic parameter fit.

Double-click a component to focus the view and inspect its ruler. Red marks the
centre of mass, blue the centre of buoyancy, and a fuchsia band the waterline:
where the calm water surface cuts the turtle at the solved pose (a legend appears
after a solve). The tilted bottle-centre plane (body Z=0, ruler zero) is hidden
by default; **Centre plane** toggles it. Sails (white) and the solar panel (dark grey)
are coloured from display-only face tags the CAD export writes; physics is unchanged.
The waterline cards always show the predicted reading; they turn red when it is
beyond the bottle radius at that fin (bottle under water, or clear of it) and say
when it is past the engraved scale. The export records the bottle diameter for this.
Each waterline card shows one reading in centimetres to one decimal (e.g.
+2.9cm) at the middle of the fin (the mean of its port and starboard face rulers;
the engraved rulers are in mm); positive = above bottle centre. Behind each
number a small gauge draws the bottle side-on: the card is three bottle diameters
tall, the grey lines at 1/3 and 2/3 are the bottle's bottom and top, the dotted
line its centre, and light blue water rises to the predicted level. The Roll
(seen from astern, port on the left) and Pitch (seen from starboard, bow on the
right) cards draw the same three lines tilted by the solved angle about the
turtle's middle, with level water at the mean of the front and rear readings.
Positive roll raises port; positive mathematical pitch lowers the bow.

Unknowns remain null in `physics/components.yaml`, the distributed input template.
The browser writes only `sim/data/`; generated meshes are in `sim/generated/`.
Both are ignored by Git. Download/load YAML and back up data, including uploaded
meshes. A CAD/source fingerprint prevents using stale exports.

## Fin fabrication

```bash
.venv/bin/python build/export_fin_dxf.py
```

Writes `fabrication/fins/{head,rear}_fin_face_{a,b}.dxf`. A: CUT + ENGRAVE;
B: ENGRAVE only. Millimetres; see the generated README for flipping/registration.
Engraving depth is 0.3 mm on each broad face; it is not a through-cut. Test CAM
and inspect face alignment before fabricating. The website exporters are
[synchronized](../docs/generator_sync_pending.md); that record identifies the
correct adjacent checkout and explicit upstream path for future syncs.

## Verification

```bash
PYTHONPATH=sim .venv/bin/pytest sim/tests -q
python3 build/build.py --check
python3 build/lint.py
```

The optional browser test uses Playwright and a local Chrome installation:

```bash
.venv/bin/pip install -r sim/requirements-dev.txt
.venv/bin/python sim/tests/browser_smoke.py
```

It starts its own local server, blocks external browser requests, and tests the
real missing-measurement survey and persistence using a temporary data directory.
The existing slow CAD mesh regression remains maintainer-run under CLAUDE.md.

## Model and interfaces

Engine code is independent of HTTP in `turtle_sim/core/`. Manifold unions solid
displacement and closes water-plane cuts; Trimesh supplies mass properties;
SciPy solves force/moment balance. Engraved recesses enter the displacement model.
CGAL coincident seams may be reconstructed only if Manifold accepts the topology,
produces a valid mesh and changes volume by at most 0.1%; deltas and original CAD
warnings are preserved in the manifest. Other bad meshes stop export/calculation.

API: `/api/geometry`, `/api/config`, `/api/validate`, `/api/import`, `/api/export`,
`/api/solve`, `/api/jobs/{id}`, `/api/mesh-upload/{component}`, `/api/config.yaml`,
and for sailing `/api/scenarios`, `/api/hydrodynamics` and `/api/sail/run`.
FastAPI's `/docs` describes validated measurement types. Jobs run in a separate
process and results retain the configuration and CAD fingerprint. The UI discards
results if measurements changed during the calculation.

**Sand ballast container** (section 05, `sand_ballast` in the configuration). The printed
U box under the bottom bottle (`lib/sand_ballast.scad`) is not a weighed component group,
so it is exported beside `COMPONENTS` as two meshes: its closed envelope (displacement)
and its inside fill space. The user picks *not attached*, *attached, empty* or
*attached, filled with sand*; a 0–100 % slider scales a full load of saturated sand
(`full_sand_mass_kg`, 0.75 kg). The sand settles to the floor as a level layer in the
CAD attitude: the solver cuts the fill space at the height that holds that fraction and
uses the layer's centroid. It does not re-settle the sand when the turtle heels. A fourth
choice, *attached, filled with cement*, casts the box solid: its mass is the CAD fill
volume × `cement_density_kg_m3` (default 2300 kg/m³, typical concrete; weigh a test cast),
so it follows the box's real size instead of a fixed kg. A partial cast cures as a level
layer from the floor, like the sand. The empty
box's mass is the measured `box_mass_kg`, or else an estimate from its CAD plastic volume ×
1240 kg/m³, which the result flags. By default the box is sealed: the whole envelope
displaces water and the space above the sand holds air. `floods: true` fills that space
with water mass instead. The box needs the ballast frame installed. The sailing model
does not include the box's drag or yaw inertia yet.

**Self-righting check** (button under the calculated equilibrium; needs a successful
flotation calculation). `turtle_sim/core/righting.py` tips the turtle to ~600 body "up"
directions (a Fibonacci sphere, about 8° apart), floats it at each, and records the energy
m g (z_G − z_B). The righting moment is the slope of that energy, so every local minimum is
a pose the turtle can rest in; basins are found by flooding the grid in rising energy. The
verdict is *self-rights* (upright is the only resting pose), *traps* (other resting poses
exist, each listed with the energy needed to roll out of it) or *tipped* (no upright resting
pose at all). The map shows the energy over every orientation: centre upright, edge upside
down, direction = the side that went down. Calm water and slow motion only; a trap narrower
than the grid spacing can be missed. Results are saved as `sim/data/runs/righting_*.json`.
Port and starboard are treated as mirror images: only the port-up half of the orientations
is computed and mirrored, with the centre of mass's small sideways offset set to zero (the
result reports that offset). Front and back are always computed separately, because the
rear solar panel makes them differ. A run takes about 2.5 minutes on the full turtle.

Force balance uses a level water plane at world Z=0. Multiple initial poses search
within ±85° roll/pitch; found alternatives are retained in run JSON. Local one-axis
restoring moments are not a full coupled-stability analysis or capsize limit.
Waves, dynamic capsize, slosh, sensor emulation, online services and
website-generator changes are outside the workbench.

## Sailing and turning (roadmap stage 3, first version)

The **Journey Sim** tab sails the turtle from its calculated float pose.
Pick a scenario from `sim/scenarios/*.yaml`, set the launch and destination above
the map, adjust the compass dials (start heading, wind from, current from, sail
and sail change) and the trip length in the Journey timing drawer, then **Run
Scenario**. (The destination dial was replaced by the map pins on 2026-12-22;
the text below describes it where it says "destination card".) Nobody steers: the
sail schedule is the only control. The result is an overhead track (north up,
green start, red end, amber destination ring; each turtle symbol is a circle with
an arrow at the bow and a line for the sail), a time slider, a destination
summary (arrived, or closest approach), and plots of speed, heading and sail
angle. The overhead view sits beside the 3D view and is always shown: before a
run it previews the dials (turtle at its start on the map, bow and starting sail, wind and
current flowing in toward it, the destination's direction as a dashed amber line);
each flow arrow's length scales with the square root of its speed, full length at
the panel's caps of 30 m/s wind and 3 m/s current (the engine accepts up to 30 and 5);
changing a dial after a run drops that run and returns to the preview. A
**Conditions** menu above each speed field fills it in: wind from "No wind" to
"Storm" (mid-range Beaufort speeds), current from "Still water" to "Fast tidal
race". A typed speed that matches none shows "Your own". The timer dials
show the chosen time in seconds under the minutes. Strong winds are far outside
what this model is trusted for: it holds the float pose fixed, so it cannot heel
or capsize. Each dial's explanation is a tooltip on its title.
Scenario defaults: bow north, wind from the south, current from the north.
Touching any dial or field switches the menu to **Custom**, which runs exactly
what the dials show. The destination card sets the distance, the arrival circle
(default 20 m) and, optionally, **End the trip when it arrives**
(`stop_at_destination`); otherwise the turtle sails on past it.
Runs are saved as `sim/data/runs/sail_<id>.json`. The first run for a
given set of measurements builds the model (equilibrium solve + silhouettes,
about a minute); later runs take under a second.

### Launch points, destinations and the voyage card (journey stage M2, 2026-12-22)

- **Launch.** The *Launch* menu above the map lists the named sites in
  `sim/geo/launch_sites.yaml` (100 km off Gaza, Antalya, Larnaca, Port Said, El
  Arish; approximate). **Pick on map…** turns the cursor into a crosshair: the
  next click on the sea sets the launch. A point on land is refused. The line
  beside the menus gives the launch → Gaza distance and bearing.
- **Destination.** *Gaza coast (Beit Lahia → Rafah)* (default): reached = landfall
  on the Gaza segment, a hand-drawn polygon in `sim/geo/coast_segments.geojson`,
  within 1.5 km (`GAZA_TOLERANCE_M`). Al Mawasi, Deir al-Balah and Gaza City are
  point destinations on the coastline, reached within *Arrival within · km*
  (default 2, up to 50); a point destination ends the trip on arrival. **Pick on
  map…** drops your own point. *None* sets no destination.
- **Map.** Drag to pan, wheel to zoom about the pointer, + / − / ⤢ as before;
  **Follow turtle** keeps the turtle at the slider's time centred. Changing the
  launch re-projects the map about it without moving the view. Tracks over 4000
  samples are drawn from every n-th sample; the run keeps all of them.
- **Verdict and voyage card** (`core/voyage.py`, `run.voyage`): a one-line verdict,
  such as "Landed at Deir al-Balah, Gaza, after 3 d 7 h." or "Landed near Ashdod,
  Israel, 26 km north-east of Gaza, after 2 d 4 h.", then the launch (and launch
  time), landfall or end position, duration, distance made good and sailed, the
  closest approach to Gaza and the time spent within 20 km of it. Distances to
  Gaza are to the segment polygon; the direction is from its nearest point.
- **Scenario fields:** `destination` (`none` / `gaza_coast` / `point`),
  `destination_lat`, `destination_lon`, `destination_name`, `start_time_utc` (ISO
  8601 UTC, recorded only). `arrival_radius_m` goes up to 50 km. The older
  `destination_bearing_deg` / `destination_distance_m` still work in scenario
  files; the page shows them as a point destination at the same spot.

### Map, voyages and landfall (eastern Mediterranean, 2026-11-25)

Every run now starts at a real place: by default 100 km off Gaza City on bearing
305°, out to sea and perpendicular to the coast (32.0329° N, 33.5810° E). The
overhead view draws the eastern Mediterranean under the track: land, coast, a km
grid and place names. The **+ / − / ⤢** buttons on its right edge zoom from the
whole basin (Crete to İskenderun, the largest view) down to about 50 m around the
turtle. ⤢ returns to the whole sea. After a run the view first fits the track, as
before. Zoomed in, it follows the turtle at the time slider's position.

- **Voyages.** The Trip length card has a **Voyage** menu: 6 hours to 14 days,
  or **Until landfall** (30 days at most). Long trips keep at most 20000 samples,
  so the output step grows (about 130 s on a 30-day run). Once the motion has
  settled under a fixed sail, the solver switches from RK45 to LSODA.
- **Landfall.** A trip ends where the track first crosses the coastline. The
  status is `landfall`, and `run.landfall` gives the time, x/y, lat/lon and the
  nearest named place. Every sample carries `lat`/`lon`, using the TurtleOS
  contract field names.
- **Scenario fields:** `start_lat`, `start_lon`, `geography` (`eastern_med` or
  `none`), `until_landfall`. A start on land is rejected. `duration_s` goes up to
  30 days, and destinations up to 500 km.
- **Data:** `sim/geo/eastern_med.geojson` comes from Natural Earth, simplified to
  ~0.8 km (see `sim/geo/README.md`). `GET /api/geography?lat=&lon=` returns it
  projected to metres about the start (spherical azimuthal equidistant, in
  `core/geography.py`).
- **Not modelled:** wind and current are still uniform and steady everywhere. There
  are no real Mediterranean currents or weather, and no beach, surf or shelf
  physics. `simulate()` already takes an environment object
  (`wind(x, y, t)` / `current(x, y, t)`; today only `UniformEnvironment`). Plan:
  `docs/med_journey_visualer-roadmap.md`.

Model (`turtle_sim/core/sailing.py`, `core/sail_geometry.py`, `sailing_setup.py`):

- Horizontal motion only: surge, sway and yaw. Heave, roll and pitch stay at the
  stage-2 equilibrium. Heel is reported as a quasi-static estimate (sail roll
  moment ÷ the stage-2 roll restoring slope), not fed back; a warning appears
  above 10°.
- Sails: the two CAD-tagged sail faces as flat plates (lift with a finite-span
  slope below stall, normal force above), rotated about the shaft. Front and rear
  fins: the same plate model on their submerged area. Everything else: bluff
  drag on the projected area above and below the water, plus strip-theory yaw
  damping. Each force acts at its own point.
- Sail actuator: `servo_pos` 0–180 spans the ~270° travel (direct drive); 90 is
  the sail square across the hull (the CAD pose) until Wrangler W4 calibrates it;
  rate-limited. Commands change forces, never the heading. Launch with servo 90
  (crossbar square across, mid-travel) so the sail can trim ±135° either way. The
  sail dials' dot shows the way the sail faces (bow at 0°), so the ~90° dead zone is
  drawn directly behind the bow. A flat sail turned 180° lies on the same line, so
  the dead zone costs no sail setting.
- Conventions: heading in compass degrees true; world x east, y north; heading,
  course over ground, speed over ground and speed through water are separate.
  Wind and current are both given as the direction they come **from**. A
  destination is a bearing and distance from the start; arrival means coming
  within `arrival_radius_m` (default 20 m).
- Coefficients: `physics/hydrodynamics.yaml` (template). A copy at
  `sim/data/hydrodynamics.yaml` takes precedence. Each value says whether it is a
  placeholder, literature, calibrated, measured or user value, and every run
  warns while placeholders remain.

Limits: the ballast fin is drag only (no lift); sail-frame windage does not
rotate with the sail; the Munk moment is absent (isotropic added mass); no waves
or gusts. The outputs are true state, not sensor readings. The analytic tests
check equations and sign conventions only. Speeds and turn rates stay indicative
until recorded trials (stage 4) calibrate the coefficients.

Use measured geometry and separate physical trials to calibrate and validate.
A plausible rendering or analytic-shape test does not establish accuracy for the
real turtle. The third-party Three.js license is in `web/vendor/`; the Aleo and Mulish
fonts (SIL OFL 1.1) and their license are in `web/vendor/fonts/`.
