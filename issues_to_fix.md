# Turtle Body — open issues

Last updated **2026-09-07**. Read `CLAUDE.md` for design rationale, the build
workflow (§15) and current dimensions. Resolved items have been removed; their
history is in `VERSION.json` and the `CLAUDE.md` changelog.

## Resolved (for the record)

The shared-library refactor (M0–M8) is complete. **TB-01, TB-02, TB-03, TB-04,
TB-07 are applied to both the standalone components and the full assembly** — all
geometry now flows from `lib/` and `build/build.py`. TB-05's core (a real
OpenSCAD 2021.01 regression baseline + `build/test.py` enforcement) is in place.
The one recorded intentional bounds change is the TB-03 cap roof 8 → 5 mm, which
drops `full_turtle` / `top_sail` Z-max to 306.5 (noted in
`tests/expected_bounds.json`). No source drift remains; open items below are
physical / interface checks, an external hookup, and an STL release.

---

## V12 — Turtle v1.2 cage-less top: open physical checks (added 2026-12-09)  — P1

Ported from `sandbox/control_tower_sail_sandbox.scad` in v8.0.0. Nothing below is
built, fitted or tested.

- **V12-1 Hugger gap.** 2.42 mm radial running gap at the *nominal* Ø85 pipe. Caliper
  the real pipe OD (and ovality) before printing; the bore stays Ø90 by user decision.
- **V12-2 UHMW tape.** Wear, adhesion in the 0.2 mm groove, and whether the butt joint
  catches when the ring rubs.
- **V12-3 Hugger above the Ecojoiner.** Only `p_hugger_eco_clearance()` = 3 mm, set from
  `p_ctrl_cap_face_above_eco()` (188). A real bottle/plug seating that differs (CLAUDE.md
  §13: the bottle mock-ups seat on `port_height`, not the ring stop) eats it.
- **V12-4 End-grain screws.** The tip screw eyes and the top-bar M3 go into end grain of
  12 mm stock: glue them, and check pull-out under cord tension.
- **V12-5 Bought axle hardware.** Flange coupling (Ø22 × 3, hub Ø10 × 9, PCD 16), PTFE
  washer 5 × 22 × 1, lower collar Ø10 × 7 and the NBR 5 × 1.5 O-ring are typical listing
  sizes. Measure the parts you buy and update `p_flange_*()` / `p_ptfe_washer_*()` /
  `p_lower_collar_*()` / `p_axle_oring_*()`.
- **V12-6 Axle seal.** 15 % squeeze on a 1.5 CS ring in the Ø7.7 gland: friction against
  the servo/sail torque and leakage both need a bench test.
- **V12-7 Mesh baseline.** `tests/expected_bounds.json` still holds the v1.1 bounds for
  `full_turtle`, `top_sail`, `sail_apparatus`, `control_cap`, `control_tower`,
  `sail_shaft`, `silicone_ring_mold`, and has no `hugger` entry. The maintainer should run
  `build/test.py` and re-record with `build/baseline.py`, with a note on each.
- **V12-8 Website.** The HopeTurtles.org sails generator still emits the v1.1 frame
  (cage constants, non-sail battens, C pieces, strengtheners) until the v1.2 sync.

---

## CH-2 — Verify rotating-assembly retention (physical + inspection)  — P2

`hope_turtle_sail_apparatus` still has no modelled axial lock. A hex fit
transmits torque but does not stop the cage/axle separating.

- Inspect the centre clip pocket and identify (or add) the retaining feature.
- Confirm hex angular phase and full engagement between axle, cage bore and
  sail-bar hole after the CH-1 transforms.
- Record the magnet-face and AS5600 sensor-plane positions once CH-1 fixes the
  cap/axle datum.

---

## TB-06 (residual) — Build the generator sync mechanism (S-5)  — P3, external

Every recorded drift item is fixed as of 2026-09-08 (list below, for the record). What
remains is S-5 only: the automatic sync mechanism, deliberately deferred in favor of
hand-fixing directly. Without it, the next turtle_body release needs this same manual
comparison redone by hand — see the closing paragraph below.

The generators live in `../hopeTurtles.org/generator/` (`objects/ecojoiner_6fc.py`,
`objects/back_fin.py`, `objects/ballast.py`, `objects/sails.py` + their reference
scripts). The bridge contract is `CLAUDE.md` §19 here and "Turtle Generator" in
that repository's `CLAUDE.md`; the ordered work plan is
`../hopeTurtles.org/generator/SYNC_PLAN.md` (S-1…S-6) and the running log is
`generator/SYNC_LOG.md`. Recorded drift as of 2026-09-08 (lib wins):

- ~~Rear fin~~ **fixed 2026-09-08**: shaft hole Ø6.0 → 6.4; hole 50 mm from front →
  TB-07 formula (103), now derived rather than a constant.
- ~~Ballast~~ **fixed 2026-09-08**: defaults 15/320/35 → 12/305/31; slat 4.5·t → 6·t;
  also found and fixed a missing M6 mount hole (none existed) and a latent bug where
  the shoulder cut read `port_length` instead of `bottle_diameter`.
- ~~Sails~~ **fixed 2026-09-08**: bottle diameter and cap/collar/dome heights are now
  real inputs (the SCAD already accepted them; only the Python wrapper never passed
  them through). SVG/DXF/PDF writers were also missing entirely for all 7 part
  shapes — added and verified against real OpenSCAD-rendered bounding boxes.
- ~~6FC Ecojoiner~~ **fixed 2026-09-08**: Master John + 5 Little Johns → 6 Little
  Johns; cap/collar/port height 32/32/85 → 31/34/82; screw 4.5 → Ø6.4. `objects/six_fc.py`
  renamed `objects/ecojoiner_6fc.py` (internal only — object_type and job-slug unchanged).
- ~~Port length~~ **fixed in v1.7.2**: lib had flattened it to a constant 82; it is
  now `p_top_dome_h() + p_port_allowance()`, the same rule the generators use.

This repository's share (S-5, the automatic sync mechanism): still open, deliberately
deferred in favor of hand-fixing the drift directly (2026-09-08). Would add
`build/export_params.py` writing `build/params.json` from every `p_*()`, hooked into
`build/build.py`, so the next turtle_body release doesn't need this comparison redone
by hand.

---

## TB-08 — Choose and validate the silicone-ring prototype  — P2, physical

Committed mold: Ø75 ID, Ø85 OD, 1.5 mm axial, 5 mm radial width. Ø85 inside an
assumed Ø81 bottle needs 2 mm radial deflection — may wrinkle/roll/distort. A
milder alternative (3.5 mm radial width → Ø82 OD, 0.5 mm interference) was
suggested but not implemented (`p_seal_ring_radial_w()` still 5).

Before treating the mold as final: measure the real bottle interior at both
groove positions on two perpendicular axes; identify the actual silicone product
and cured hardness; test demolding, insertion, retention and leakage; then set
`p_seal_ring_radial_w()`. The ring is not the whole seal — the axle and button
openings are separate interfaces.

---

## TB-05 (residual) — Release STLs from current sources  — P1 before a fabrication release

`stls_v1/` still holds the original four exports. Before publishing a matched
set, regenerate with `python3 build/export_stl.py` (writes
`<name>_v<version>.stl`) and keep the `VERSION.json` version + `source_commit`
current so each STL's provenance is recorded.
