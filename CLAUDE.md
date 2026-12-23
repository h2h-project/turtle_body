# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository...


# Turtle Sim — project instructions and mechanical design context

This repository contains the parametric mechanical designs for Hope Turtle. Read this file before changing geometry, dimensions, generators, or fabrication outputs. It records design decisions from the development conversation and the repository state inspected on **2026-09-06**.

Repository snapshot inspected: `main`, commit `015a162f2bcac592a70c50a740c1671a10352732`. Recheck the working tree and subsequent commits before treating the dimensions below as current. This document is project guidance, not evidence of successful fabrication or physical validation.

See `issues_to_fix.md` for the accompanying prioritized repair and verification backlog. It separates confirmed source drift from design decisions and unverified physical risks.

> **2026-12-09 — Turtle v1.2: the cage-less top (VERSION 8.0.0).** v1.1 is frozen at
> tag **`turtle-v1.1`** (origin/main `67d0c04`). v1.2 is developed on branch
> `turtle-v1.2`; its outputs are `Full_Turtle_v1.2.scad`, `scads_v1.2/`, `stls_v1.2/`
> (paths in this file use those names). The design came from the git-ignored
> `sandbox/control_tower_sail_sandbox.scad`. What changed: the **rotating control
> cage is retired** (`lib/control_cage.scad` and `Control_Tower_Cage.scad` still build
> and lint, but nothing uses or exports them); the sail frame rides on a **100 mm Ø5
> axle** through a new **Ø93 × 7 master cap**, gripped by a bought **flange
> coupling** under the crossbar connector (section 9); the **sail frame is reworked**
> (section 10); a printed **Hugger** ring keeps the frame centred on the pipe (section
> 10a). The text of sections 6 and 10's tables describes v1.1 unless it says
> otherwise. The HopeTurtles.org sails generator has not followed yet (see section 19).
> None of the v1.2 top is built, fitted or tested.

> **2026-12-01 — Turtle v1.1 started (two design generations).** Turtle **v1** is
> frozen at git tag **`turtle-v1`** (commit `7fe0d65`, VERSION 7.3.0) — the only
> place v1 lives. Turtle **v1.1** is developed on **`main`** (branch `turtle-v1.1`
> merged in PR #1), where the
> generated outputs are `Full_Turtle_v1.1.scad`, `scads_v1.1/` and `stls_v1.1/`.
> The editable `lib/` + `src/` layout and the build workflow (section 15) are
> unchanged; only the output names carry the generation. `VERSION.json`
> `turtle_version` names the generation, and `version` keeps counting per the bump
> rules. Output paths in this file use the v1.1 names; at tag `turtle-v1`
> they are `Full_Turtle_v1.scad`, `scads_v1/`, `stls_v1/`. **Since 2026-12-02 the
> HopeTurtles.org website serves v1.1:** its sync (`generator/sync_from_turtle_sim.py`,
> `BUNDLE_SRC_DIR = "scads_v1.1"`) vendors from this repo's `main`/v1.1 tree, and the
> rear-fin generator now writes the vendored `Turtle_Rear_Fin.scad` bundle (no hand
> template). Older entries below describe v1.

> **2026-12-02 — "control bottle" → "control tower" (v7.11.0).** The control
> unit is a 10 in (254 mm) PVC tube, not a cut bottle, so it is now the
> **control tower** everywhere: `lib/control_tower.scad` (`control_tower()`,
> `ct_*()` functions; was `control_container` / `cc_*`), wrapper and bundle
> `control_tower.scad`, manifest id `control_tower`, `fixed_control_tower_unit()`,
> `positioned_control_tower()`, sail `show_control_tower`. The tower's printed parts
> were renamed too: `Bottle_Control_Cap.scad` → `Control_Tower_Cap.scad`,
> `Bottle_Control_Cage.scad` → `Control_Tower_Cage.scad`, `Bottle_Sail_Shaft.scad`
> → `Sail_Shaft.scad` (src, bundles and STL names). Text describing the old
> v1 *cut control bottle* (history, changelog, `cut_bottle()`) is kept as written.
> The sim component id stays `control_housing`; its label is now "Control tower,
> cap and buttons". Do not reintroduce the old names.

> **2026-09-07 — build system + shared-library refactor COMPLETE (M0–M8).**
> Editable geometry lives in `lib/` (parametric modules + `params.scad`, the
> shared dimension contract) and `src/` (thin wrappers). `Full_Turtle_v1.2.scad`
> and `scads_v1.2/*.scad` are **generated bundles** — never hand-edit them; run
> `python3 build/build.py`. See **section 15** for the workflow and
> `build/README.md`.
>
> **Every subsystem in the full turtle now flows from `lib/`** — bottle + cut
> bottle, `wood_color`/`m6_bolt_placeholder`, Ecojoiner, ballast, rear-fin wood,
> sail frame, control cap, control axle, control cage. `src/Full_Turtle.scad`
> went 4656 → 2749 lines. **TB-01, TB-02, TB-03, TB-04, TB-07 are all applied to
> the full assembly.** The one recorded intentional bounds change: the cap roof
> 8 → 5 mm (TB-03) drops the sail head 3 mm via `control_assembly_z`, so
> `full_turtle` / `top_sail` Z-max is 306.5 (was 309.5) — noted in
> `tests/expected_bounds.json`. Everything else matches the pre-refactor baseline.
> Remaining `issues_to_fix.md` items are physical / interface checks and the
> generator sync — no source drift left in this repository.
>
> **2026-09-08 — downstream bridge to the HopeTurtles.org generators.** The
> Python generators that turn a builder's measurements into cutting files live
> in the HopeTurtles.org repository `/home/russs/Repositories/WebstormProjects/hopeTurtles.org/generator/`. **`lib/params.scad`
> is authoritative; they follow it.** Any change to a shared value or a wooden
> component must be propagated (or logged) there — see **section 19** and step 8
> of the section 15 workflow.

## 1. Start here

- Use millimetres throughout. Distinguish diameter from radius, axial height from radial depth, and across-flats from across-corners dimensions.
- Read the current source before editing. New user instructions and deliberate repository edits take precedence over older conversation values.
- Preserve working geometry outside the requested change. Identify affected mating parts and report any resulting incompatibility.
- Keep standalone components, Python generator templates, the full assembly, and regenerated STLs consistent when the task requests synchronization. A standalone edit has not automatically updated the full assembly.
- Do not assume a larger filename version number means newer geometry. Files were renamed during repository import.
- Turtle v1.2 has **no cage, no non-sail battens, no C pieces and no strengtheners** (v8.0.0). Do not bring them back into the turtle. The retired cage file keeps its own rules (section 6): the open bottom, eight solid bearing hemispheres, four continuous sine-wall peaks and the mounting grooves centred on those peaks.
- Every sail-frame joint screw is M3 and `sail_frame()` asserts that no two screws come within `p_sail_screw_min_gap()` (1.5 mm) of each other (`seg_dist()` in `lib/util.scad`). Add any new screw to that check.
- Do not claim “watertight,” “print-ready,” “stronger,” or “tested” solely from a plausible rendering or balanced SCAD delimiters. State what was actually checked.
- Quote paths containing spaces. Prefer `rg` for searching source and `git diff` for reviewing changes.
- Preserve the repository's CERN-OHL-S-2.0 notices and existing `LICENSE`.

## 2. Project purpose and related systems

Hope Turtle is a wind-powered marine vessel built around ordinary bottles, locally available wooden stock, and accessible fabrication. Turtle Sim provides the bottle interfaces, Ecojoiner frame, control cap, rotating cage, magnetic sensing axle, sail frame, rear solar-panel support/fin, and ballast attachment.

Related projects:

| Project | Responsibility |
| --- | --- |
| [Turtle Sim](https://github.com/h2h-project/turtle_sim) | Mechanical source models and fabrication files |
| [TurtleOS](https://github.com/h2h-project/turtleOS) | Sensing, actuation and navigation software. Local checkout: `/home/russs/Repositories/PycharmProjects/turtleOS` (`../turtleOS`) |
| [TurtleShell PCB](https://github.com/h2h-project/turtle_Shells) | Electronics interconnection and power hardware. Local checkout: `/home/russs/Repositories/PycharmProjects/turtle_Shells` (`../turtle_Shells`) |
| [Turtle Wrangler](https://github.com/h2h-project/turtle_wrangler) | Android app (Kotlin/Compose) that talks to a turtle over Bluetooth LE from a few metres away. Planned field-trial recorder for the sim (roadmap stage 4) and home of the luff tests. See **Turtle Wrangler** below. Local checkout: `/home/russs/Repositories/PycharmProjects/turtle_wrangler` (`../turtle_wrangler`) |
| [Turtle Labels](https://github.com/h2h-project/turtle_labels) | Multilingual SVG labels/iconography printed or laser-engraved on turtles. Receives `turtle_sim_full_inventory_<version>.svg` from this repo (section 21). Local checkout: `/home/russs/Repositories/WebstormProjects/turtle_labels` |
| [HopeTurtles.org source](https://github.com/h2h-project/hopeTurtles.org) | Builder-facing website; hosts the Python turtle generators in `generator/` that are downstream of this repository's `lib/` (section 19). Local checkout: `/home/russs/Repositories/WebstormProjects/hopeTurtles.org`. |
| [HopeTurtles.org](https://hopeturtles.org) | Public project website; `/ecojoiners/generate` is the live generator form |

The generator accepts a builder's bottle, board and solar-panel dimensions and produces cutting files (SCAD, SVG, DXF, PDF) for the wooden components. It runs as Python inside the HopeTurtles.org Node app, not as a service this repository calls. Do not invent a deployed geometry API, CI workflow, package manager, or frontend build process here.

### Turtle Wrangler (inspected 2026-11-17, app v0.3.0, turtleOS GATT contract v1)

Wrangler is the BLE central for turtles running TurtleOS. It complements the turtle's OLED
and button; the turtle never needs a phone to navigate. Its screens are Dashboard (live values,
battery and bottle graphs), Navigate (destination, journey start/end, map), GPS (manual
position stamps) and Diagnostics (servo dial, **Find the Wind**: the luff bench sweep with
step/hold settings, shown against the turtle's heading and the phone's compass). It also
reads read-only shore data from hopeturtles.org. Commands go only over Bluetooth.

- **The wire format is owned by TurtleOS**, not by Wrangler or this repo:
  `../turtleOS/docs/wrangler/README.md` (GATT contract v1, with a field-meaning table shared
  with the telemetry JSON and the server). The app plan is
  `../turtleOS/docs/wrangler/02_android_app.md`. A new field starts in that contract, then
  both sides follow. The sim must use the contract's field names and units (`imu_heading`,
  `sail_angle`, `servo_pos`, `imu_pitch`/`imu_roll`, `lat`/`lon`, `fix_quality`,
  `fix_age_s`, `machine_state`…) and its sentinel = "no data" rule. Do not invent parallel
  names.
- **Telemetry rates:** Position, Nav and IMU notify at 1 Hz; Sail at 1 Hz (2 Hz while
  sweeping); Power and Environment at 0.2 Hz. Fine for tracks; coarse for turning dynamics.
- **What Wrangler keeps today:** per-turtle journey records (`data/JourneyStore.kt`). These
  hold departure, destination, arrival, end time, and a route of `(t, lat, lon)` points merged
  from what the phone saw and the turtle's own `JOURNEY_TRACK`. The turtle's track points hold
  only time, position and `machine_state`. Heading, sail angle, servo command and
  pitch/roll are shown live and **not recorded**. Battery and environment histories exist
  only in memory for one connection. There is no file export yet.
- **Conventions to respect:** `servo_pos` is the *command* (0–180 spanning the servo's ~270°
  full travel), `sail_angle` is the AS5600 *measurement* in encoder degrees with no defined
  hull-relative zero. `ina_current_ma` is raw (negative = charging). The app never uses the
  phone's location: "here" means the turtle's GPS. Wrangler is GPL-3.0; this repo is
  CERN-OHL-S. Exchange data files between them, never code.
- **Sim relationship:** the changes Wrangler (and TurtleOS) need before the sim can import a
  trial are in the Wrangler roadmap, `../turtleOS/docs/wrangler/02_android_app.md` →
  *Phase 11 — trial recording for Turtle_Sim* (moved there from `docs/sim_roadmap.md` on
  2026-11-19). They are planned, not built.

## 3. Actual repository map

Paths below were verified in the inspected GitHub tree.

| Path | Role |
| --- | --- |
| `lib/params.scad` | **Editable.** Shared dimension contract — every cross-subsystem value as a `function p_*()`. One definition per concept; derived values are functions of other `p_*()`. |
| `lib/util.scad` | **Editable.** `wood_color()`, `m6_bolt_placeholder()`, `clamp()`, `hex_prism_af()`. |
| `lib/<subsystem>.scad` | **Editable.** One parametric module per subsystem: `control_cap` (+ `control_cap_master()`, v7.1.0), `control_tower` (v7.1.0), `control_board` + `control_board_spacer` (the tower's board sandwich, v7.12.1), `control_cage` (retired v8.0.0), `hugger` (v8.0.0), `sail_shaft` (`sail_shaft` + `axle_hardware`; TB-08: was `hex_shaft` / `control_axle`), `silicone_ring_mold`, `ecojoiner`, `ballast_fin`, `rear_fin`, `head_fin` (v5.8.0, experimental), `pressor` (v6.6.1, experimental), `sand_ballast` (v6.7.0, experimental), `sail_frame`, `bottle_mockup`. Module args default to `p_*()`; wrappers override individually. Definitions only — no top-level geometry or assignments. |
| `src/components/*.scad` | **Editable.** Thin wrappers: customizer block + `use <../../lib/...>` + a `part=` dispatch → one lib call. |
| `src/Full_Turtle.scad` | **Editable.** The full-assembly source (git-renamed from `Full_Turtle_v1.1.scad`). M7 pending: still holds embedded geometry, not yet `use`-ing lib. |
| `Full_Turtle_v1.2.scad` | **GENERATED** by `build/build.py` from `src/Full_Turtle.scad`. Self-contained, committed, downloadable. Do not hand-edit (a banner says so). |
| `scads_v1.2/*.scad` | **GENERATED** bundles from `src/components/*.scad` + `lib/`. Eight files named after their `src/components/` wrapper (no `_v1` suffix — the folder carries it); each is a self-contained single-file download. |
| `build/` | `scad_lib.py` (helpers), `bundle.py` (inline `use`/`include`), `build.py` (regenerate all bundles = the sync step), `lint.py`, `test.py`, `baseline.py`, `export_stl.py`, `manifest.json`, `README.md` — Python 3 stdlib only. Exceptions (need the sim venv, section 20): `export_sim.py` (installed meshes + ruler datums → `sim/generated/`) and `export_fin_dxf.py` (fin CUT/ENGRAVE DXFs → `fabrication/fins/`). |
| `lib/labels/*.scad` | **GENERATED** by `build/sync_labels.py` from turtle_labels master SVGs (section 21a): outline functions + one module per label. Do not hand-edit; `build/build.py` refreshes them. |
| `lib/fin_ruler.scad` | **Editable.** Shared 0.3 mm-deep vector ruler engraving (font-free digits) used by `lib/head_fin.scad` and `lib/rear_fin.scad`, and by `src/Full_Turtle.scad` for ruler datums (v6.6.0). |
| `sim/`, `physics/`, `run_sim.sh` | Turtle_Sim buoyancy workbench (v6.6.0) — see **section 20**. `physics/components.yaml` is the distributed measurement template (unknowns null). |
| `docs/` | `sim_roadmap.md` (Turtle_Sim plan), `buoyancy_measurements.md` (physical survey), `generator_sync_pending.md` (record of the v6.6.0 website sync). |
| `tests/expected_bounds.json` | Regression baseline (per-render bounding box + tris + known warnings) checked by `build/test.py`. `tests/baseline/` holds the full per-render dumps. |
| `VERSION.json` | Single set-level version + bump rules + changelog. STL exports carry this version in their filename. |
| `turtle_sim_full_inventory_<version>.svg` | **GENERATED** by `build/export_inventory.py`: every wooden piece in one Turtle, 1:1, labelled. Only the current version is kept here; a copy goes to turtle_labels (section 21). Do not hand-edit. |
| `stls_v1.2/` | Fabrication exports, written on demand by `build/export_stl.py` as `<name>_v<version>.stl`. The pre-refactor un-versioned STLs were deleted at v1.6.0; the v1.7.0/v1.7.1 set was cleared at v1.10.0 so only the current version's files remain. Current printable set (all `_v8.0.0`): `Control_Tower_Cap`, `Hugger` (v8.0.0), `Bottom_Plug` (v8.4.0, was `Control_Plug`), the combined mold layout (`Silicone_Ring_Mold`) and its two plates (`Silicone_Ring_Mold_bottom` / `_top`), `Sand_Ballast_Container_Bottom` / `_Lid`, plus the experimental `Turtle_Pressor` (printed prototype of a part meant to be cut from board, section 13a). No sail shaft STL — the shaft is an Ø5 steel rod since v6.4.0 (manifest `export_stl: false`). No cage STL since v8.0.0 (retired). `stls_v1.2/gear_housing/` holds gear-housing STLs that the build scripts do not generate or manage. F6-verified, not physically validated. |
| `fixed_components/` | **Editable, outside the build system.** Standalone parts whose geometry does not change when the turtle's design changes (bought-in hardware interfaces): `8. Shaft-Magnet-Holder.scad`, `oled_bezel_v1.1/` (current OLED bezel: foundation + facade), `oled_bezel_v1/` and `OLED_bezel_beta/` (superseded). Edit the `.scad` directly; see **section 22**. |
| `README.md` | Project overview and generator intent |
| `LICENSE` | CERN Open Hardware Licence v2, Strongly Reciprocal |

OpenSCAD is required for `build/lint.py`, `build/test.py`, `build/baseline.py` and
`build/export_stl.py` (2021.01 was used for the baseline). Scripts find it via
`$OPENSCAD` → `PATH` → `~/.local/bin/openscad` → the macOS app bundle. `build/build.py`
and `build/bundle.py` are pure Python. There is no CI service — everything runs locally.
The Python geometry generators described in section 14 live in the HopeTurtles.org
repository (`/home/russs/Repositories/WebstormProjects/hopeTurtles.org/generator/`), not here; section 19 is the contract between
the two.

## 4. Important differences to reconcile

These are observations, not permission to overwrite the repository with older versions.

| Component | Conversation's latest delivered standalone state | Inspected repository state |
| --- | --- | --- |
| Cap roof and boss | 4 mm roof + 6 mm boss, 10 mm bearing length | Standalone cap has **5 mm roof + 2 mm boss**, 7 mm bearing length |
| Axle interface assumptions | 4 mm cap roof, 6 mm boss, 58 mm overall axle | Standalone axle still has these assumptions; it has not followed the cap's 5/2 mm settings |
| Full assembly cap | Standalone evolved to twin narrow grooves and a boss | Full assembly still uses 8 mm roof, no corresponding internal boss, and one 13 mm-wide × 1.1 mm-deep band channel |
| Full assembly axle | Standalone shortened to 58 mm and has magnet pocket | Embedded full-model axle still uses the older roof-based length and lacks the standalone magnet recess |
| Sail attachment details | No C-piece bores, no non-sail-batten bottom bores, brown bottom rails | Standalone sail file incorporates these changes; full assembly still has old bores and orange bottom rails |
| Seal ring | Implemented 5 mm radial width; 3.5 mm later suggested | Mold still uses **5 mm radial width**; the narrower suggestion was not implemented |
| Python generators | Delivered for rear fin, ballast and sails | Present in `/home/russs/Repositories/WebstormProjects/hopeTurtles.org/generator/` (plus a 6FC Ecojoiner generator), but drifted from `lib/params.scad` — see section 19 |

The repository's 5 mm roof/2 mm boss appears to be a later edit outside the conversation. Preserve it unless the user requests otherwise. It changes the cap-to-axle relationship: the 58 mm axle's round end is 34 mm below the bearing face, so it extends 29 mm beyond a 5 mm roof, rather than the 30 mm assumed by its parameter comments. This is a dimension mismatch to evaluate, not proof that it cannot assemble.

The standalone sail SCAD contains inherited cap-related variables even though cap geometry is not emitted. Do not interpret those unused settings as the current manufactured cap specification.

## 5. Shared dimensions and reference rules

Current principal foundation values:

| Parameter | Value | Meaning |
| --- | ---: | --- |
| Bottle outside diameter | 82 | Shared body/port sizing reference |
| Bottle total height | 305 | Includes the ordinary bottle cap |
| Ordinary bottle-cap diameter | 31 | Distinct from the large control-cap disk |
| Ordinary bottle-cap height | 17 | Used in rear-fin and ballast formulas |
| Collar diameter | 34 | Independent of cap diameter |
| Top / bottom dome heights | 62 / 25 | Canonical bottle profile |
| Wooden stock thickness | 12 | Shared stock; do not create conflicting subsystem defaults |
| Fin-board width | 95 | Shared fin-system stock dimension = the website form's **"Max board width"** (`boardMaxWidth` → `fin_board_width`). 93 until v7.8.0. Since v7.8.0 it also sets both solar holders' height |
| Ecojoiner port length / height | 82 / 82 | Axial port length and opening height are separate concepts. **Port length is derived**: `p_port_length() = p_top_dome_h() + p_port_allowance()` (62 + 20). It was a fixed 82 until 2026-09-08 (v1.7.2), which was wrong for any bottle whose taper differs from the reference |
| Rear solar panel W × H × T | 148 × 223 × 2.5 | Actual panel dimensions, not wooden holder thickness |

For the current control-cap insertion model:

```text
bottle nominal inside diameter = 82 - 2 × 0.5 = 81
control-cap insert diameter = 81 - 2 × 1 = 79
control-cap disk diameter = 100
cage inner diameter = 100 + 2 × 1 = 102
cage outer diameter = 102 + 2 × 6.5 = 115
```

The 0.5 mm bottle wall and circular 81 mm interior are modelling assumptions. Real bottles may be oval or vary with axial position. Do not treat nominal dimensions as caliper measurements.

An earlier standalone cage used a 94.5 mm cap and 96.5 mm cavity. That is a different sizing family. Do not combine it silently with the current 100/102 mm pair.

## 6. Control cage: geometry and history — RETIRED in v8.0.0

> **Retired with turtle v1.2.** The cage is no longer in the full turtle, the control
> tower (`show_cage` defaults to false) or the STL set (manifest `export_stl: false`).
> `lib/control_cage.scad`, its wrapper and its `p_cage_*()` values stay so the file
> still builds; nothing else may read a `p_cage_*()` value. The rest of this section
> describes the cage as it was.

> **FABRICATION CONSTRAINT — the cage is 3D-printed ROOF-FACE-DOWN.** The flat
> top surface goes on the printer bed (the wrapper's `part="print"` pose flips
> it). Every change to the roof top must stay self-supporting in that
> orientation: bevels/chamfers on the roof-top edge must flare **outward** as
> they rise from the bed (≤ 45° from vertical), never undercut; do not add a
> downward-facing pocket, lip or overhang to the roof top. A change that would
> need support material in the roof-down pose must be **flagged to the user**,
> not silently made. The horizontal M3 bores bridge in the slicer. The
> recessed clip pocket around the axle is OFF by default since v1.10.0
> (`control_cage(top_pocket = false)`) — no shaft clip at this prototype
> stage. `p_cage_roof_bevel()` (default 3 mm) is a true 45°
> outward chamfer that runs the full roof-top outer edge — the four batten
> grooves are chamfered along with everything else, not masked out, so no
> groove wall stands proud of the bevel. Printable as-is (single
> `rotate_extrude` cutter, radius only grows from the bed upward).

The cage is an inverted, open-bottom rotating cup. The circular roof is supported above the fixed cap by eight downward-facing hemispherical bumps. Those bumps were initially misread from the drawing as holes in a bottom plate. **There is no bottom plate and those eight features are solid hemispheres.**

The design evolved from a continuous cylindrical skirt with four grooves to a continuous sinusoidal annular wall. Separate extended tabs, widened shoulders and triangular gussets were intermediate designs. The user ultimately requested that the wall peaks stand on their own, with the batten mounts centred on them. Do not reintroduce separate tab components by default.

| Current cage dimension | Value |
| --- | ---: |
| Inner / outer diameter | 102 / 115 |
| Radial wall thickness | 6.5 |
| Roof thickness | 4 (was 6 through v1.9.1; roof underside fixed, top dropped 2 mm) |
| Original skirt depth | 44 |
| Extra peak extension | 20 |
| Maximum wall depth below roof | 64 |
| Minimum wall depth between mounts | 10 |
| Roof-to-tip overall height | 68 (was 70) |
| Groove count / width / depth | 4 / 22.5 / 3.7 |
| Mount holes | Two Ø3.2 holes per groove, eight total |
| Mount-hole vertical pitch | 32 |
| Lower hole distance from peak tip | 10 |
| Bearing bumps | Eight Ø9 hemispheres |
| Bearing pitch-circle diameter | 91.5 |
| Centre shaft hole (round; Ø8.2 for the old PLA shaft, a 10.3 AF hex before TB-08) | 5.4 (Ø5 steel rod + 0.4) |
| Set screw (TB-08) | **OFF since v6.0.0** (`p_cage_setscrew_enabled()` / wrapper `setscrew`, which also drops the recess) — the sail crossbar connector's M3 clamps the shaft instead. When on: single radial M3, pilot Ø2.5, aimed at the centre of the roof button opening (follows `button_angle`), at the vertical centre of the access recess (Z 4.75 installed) — v4.1.2 |
| Centre hub / top pocket diameter | 29 / 26 (top pocket OFF by default since v1.10.0 — `control_cage(top_pocket=false)`) |
| Pocket depth | 4 (only when `top_pocket=true`) |
| Button opening / centre radius | 18 / 25 in `lib/params.scad`; the standalone cage wrapper uses r 23.2 to match the cap (v6.5.2: opening back to Ø18 from Ø22 — the Ø22 only existed to uncover the hub's set-screw face, and the set screw is off; the hub-bite assert now applies only when `setscrew = true`) |
| Set-screw access recess | 5 wide × 3 deep, flat floor at r 11, full hub height Z 1 → 8.5, open end to end (`p_cage_setscrew_recess_*()`) — v4.1.2 |
| Hub bottom above cap face | 1 mm gap (bearing tips carry the cage; hub is a tilt backstop — keep) |

The wave uses `cos(4*a)`: maxima in wall depth align with 0°, 90°, 180° and 270°; minimum wall depth is halfway between. Cosine is simply the chosen phase of the sinusoidal profile.

The standalone cage uses an installed reference where bearing tips touch cap Z=0. Roof underside Z=4.5, roof top Z=8.5 (was 10.5 before the 4 mm roof), longest wall tip Z=-59.5. Hole centres are Z=-17.5 and -49.5. The print view flips the model so the roof faces the bed. Its other view raises the longest wall tips to Z=0.

The recessed clip pocket that used to sit around the axle in the roof top is gone by default — `control_cage(top_pocket = false)`. It was there for a shaft retaining clip that this prototype stage does not use; `p_cage_pocket_d()` / `p_cage_pocket_depth()` and the wrapper's `top_pocket` checkbox bring it back. Removing it also let the roof drop to 4 mm without tripping the old "shaft / clip axial clearance" assert.

The full assembly and sail frame use different native translations. Compare physical interfaces after transforms, not raw Z values from different files. The cage's standalone button angle is 90°; the full model may apply a 90° installation rotation to a local 0° opening.

The wave mesh has four vertices per angular station, triangulated faces and consistent OpenSCAD face winding. Keep it closed, preserve the bore, and use a small Boolean overlap at the roof junction. Numerical topology checks were performed previously; this does not establish structural strength or F6 validity.

Historical Ø2.8 M3 pilot holes, three-hole asymmetric patterns and M3 countersinks belong to earlier cage revisions. The current cage uses **two Ø3.2 clearance holes per mount**. Do not confuse a clearance hole with a thread-biting pilot hole.

## 7. Control cap and centre boss

The large cap disk is stationary; the cage rotates above it. Its insert goes into the cut bottle body. Do not confuse this control cap with the bottle's original Ø31 mm screw cap.

Current repository standalone dimensions:

| Feature | Value |
| --- | ---: |
| Disk diameter / roof thickness | 100 / 5 |
| Boss outside diameter / inward projection | 18 / **0 — removed in v6.5.1, cavity ceiling is flat** (was 2, then 1.5) |
| Nominal total axle-bearing length | 5 (roof only; was 7) |
| Axle bore diameter | 6 (0.5 mm radial clearance to the Ø5 steel rod, v6.4.0; was 8.6/8.7 for the Ø8 PLA shaft) |
| Insert outside diameter / length | 79 / 35 |
| Insert wall thickness | 4 |
| Nominal total cap height | 40 |
| Button holes | Two Ø17 at ±24 along Y |
| Entry chamfer height / diameter reduction | 1 / 1 (plain `control_cap()` and the plug); **0 on the master cap** since v7.5.1: it left a step at the lip where the legs meet the body |
| Axle O-ring gland (in the bore) | Ø8.5 groove root × 2.6 wide, centred 2.5 mm below the outer face (mid-roof since v6.5.1; was 3.5) |

The boss is an integral cylindrical collar on the hollow underside. It does not protrude onto the flat surface facing the cage. The centre bore must pass through both roof and boss, and the cavity subtraction must not erase the boss. Ensure a positive overlap connects it to the roof.

Rationale from the conversation: an 8 mm roof resists flex and provides a longer axle bearing, but distributes material across the entire disk. A thinner roof plus a local boss concentrates support around the axle. A longer bore does not eliminate the 0.5 mm radial clearance between the Ø5 steel rod and the Ø6 bore. No stiffness or wear optimization has been physically verified.

**Axle O-ring gland (rotary seal).** The bore now carries an annular groove
(`oring_gland`, default on) that seats a round-section O-ring against the
spinning Ø5 steel rod, closing the 0.5 mm radial bore gap as a water path. The
gland root is Ø8.5, 2.6 mm axial, centred 2.5 mm below the cap outer face
(mid-roof) — lands of ~1.2 mm remain each side within the 5 mm bore column.
Parameters: `p_axle_oring_cs()` (2.0), `p_axle_oring_id()` = `p_axle_round_d()`
(5 — tied to the shaft), `p_axle_oring_od()` (9), `p_cap_oring_gland_*()`. `control_cap()`
asserts the gland OD sits between the bore and the boss wall and that the
groove + lands fit the bore column — a change that violates either is flagged,
not silently made. The O-ring is cast in the two-part mold (section 8). Not
physically validated: squeeze (0.25 mm radial), dynamic friction on the
rotating shaft, and silicone durometer all need a real test.

## 7b. Control tower (v7.1.0) — replaces the cut control bottle

> **v8.0.0 master cap (turtle v1.2):** disk **Ø93** = pipe OD + 2 × `p_cap_master_lip()`
> (4; it was 102 to carry the cage), roof **7** (`p_cap_master_roof_t()`; the plug keeps
> `p_cap_roof_t()` = 5). `control_cap_master()` takes these as its defaults, so
> `ct_overall_len()` now has separate plug and cap roofs (289) and the head sits 2 mm
> higher. The shaft gland takes a **bought NBR 5 ID × 1.5 CS O-ring**: root Ø7.7 × 2.0 wide,
> mid-roof (`p_cap_oring_*()`, 15 % squeeze). The tower draws the axle hardware
> (`show_axle_hardware`). The full cap is 70 tall (disk 7 + insert 35 + legs 28).

`lib/control_tower.scad` + wrapper `src/components/control_tower.scad` → `scads_v1.2/control_tower.scad` (parts `assembly` / `section` / `plug` / `pipe` / `boards`; the plug is its own file since v8.4.0, section 7b-2). The full turtle shows it in the top port in place of the cut 1.5 L control bottle (`positioned_control_tower()` in `src/Full_Turtle.scad`). Not built, fitted or tested.

- **Pipe:** transparent PVC, `p_ctrl_pipe_od()` / `_id()` / `_len()` = 85 / 81 / 254 (10 in), nominal, not calipered. The master cap (`control_cap_master()`) closes the top, insert and legs pointing down. Since v7.7.0 the container file draws it, with the control cage on it (`show_cap` / `show_cage`, same relative pose as the full turtle). The full turtle passes both false because its head units draw them. The cap and plug inserts are `p_insert_shaft_d()` = pipe ID − 2 = 79. Since v7.1.0 that follows the **pipe, not the bottle** (it was 81 at the Ø84 bottle), and the pipe-seal O-ring grooves are cut into it (root Ø76.2, set by the pipe bore; v7.4.0/v7.5.0, section 8).
- **Own files since v7.12.1:** the board is `lib/control_board.scad` (`ct_board_fitted()`, wrapper `Control_Board.scad`, parts `board_pos_x` / `board_neg_x` / `pair` / `flat`, plus the flat print poses `print_pos_x` / `print_neg_x` since v7.14.3) and the wooden spacer is `lib/control_board_spacer.scad` (`ct_wood_spacer()`, wrapper `Control_Board_Spacer.scad`, print pose `part="print"`). `lib/control_tower.scad` uses both. They are the foundation files for the HopeTurtles.org control tower generator. The board's long edges are curved to the pipe bore less `ct_board_bore_clearance()` (0.5), centred on the pipe axis: the v7.7.0 shave, now part of the board. The +X board is curved (72 wide at its inner face, 65.5 at its outer face); the −X board fits uncut at the defaults. Only ~1.1 mm of the 6 mm envelope is left outside the M3 holes at the +X board's outer face (echoed as a NOTE).
- **Circuit boards** ("Turtle Board Design" v2.3): two 72 × 200 boards, **5 mm thick since v7.15.0** (user; 6 mm envelopes before, so the outer-face widths, reach and cheek figures in this section are 1 mm-per-board stale), inner faces `p_cap_tab_width()` (22) apart, running along Y and centred on the cap's legs, so they sandwich them. Since v7.2.0 the boards and the plug's board spacer follow the legs' sideways slide, `ct_board_x()` = `p_cap_tab_side_offset()`. The tops sit 1 mm below the cap insert's lip; the 72 mm boards cannot enter the Ø72.5 cavity (Ø73 in v7.14.0, Ø71 before). Board reach is r 39.8 against the 40.5 bore. The drawing's hole pitch sums to 210, not 200; 200 was used.
- **Master cap legs and cavity (v7.14.0, user, 2026-12-02):** copied from the earlier printed cap `stls_v1.2/gear_housing/6. ctrl-cap.stl` (Ø81-insert era, not generated here), measured from its mesh and placed exactly as on it (sections match to ~0.25 mm²). Cavity **Ø73** (`p_cap_master_cavity_d()`, wall 3; was Ø71), which leaves **1.6 mm** of wall under each O-ring groove (root Ø76.2; asserted ≥ 1.2, echoed as a NOTE). Legs: `cap_channel_legs()` (`p_cap_leg_style()` = `"channel"`; `"solid"` restores the v7.1.0–v7.13.1 tapered legs with the Ø5 drilled wire hole). Same 22 width, 6 slide and 28 overhang; flat inner face at r 28.25 (`p_cap_leg_inner_r()`); an **open Ø17 wire groove** down each leg's inner face from the cavity ceiling to the tip, axis on the inner face plane, floor = the cavity wall, so past the lip a 3 mm plate stays behind it; walls at r 34 inside the cavity, cut back past the lip by **one surface of revolution** (`p_cap_leg_relief_*()`: R6 arc to r 36 at 6 mm past the lip, then tapers through (13.90, 32.71) and (20.15, 28.25) [h past the lip, r]). The two walls look uneven only because the +X wall is further from the axis; it is one revolved cut. The cut-back clears the boards' top M3 screws (7 mm past the lip, r 30 ± 1.6). No wire hole, no root fillets. The one deliberate difference from the old legs: the outer face stays flush with this Ø79 insert (r 39.5; old r 40.4, 0.1 mm off the Ø81 pipe bore). Plain `control_cap()` and the plug keep their 4 mm wall. Not printed or fitted.
- **Master cap wall (v7.14.1, user, 2026-12-02):** insert **Ø79.5** (`p_cap_master_insert_d()` = `p_insert_shaft_d()`, 0.75 mm radial clearance to the Ø81 pipe; since **v7.14.2 the plug is Ø79.5 too**, `p_insert_shaft_radial_clearance()` = 0.75), cavity **Ø72.5**, wall 3.5. The O-ring squeeze went 20 → **25 %** (`p_cap_seal_squeeze()`), so the groove root is **Ø76.5** (1.5 deep in both the cap and the plug) and **2.0 mm** of wall stays under each groove (asserted ≥ `p_cap_master_groove_min_wall()` = 2). Stretch 3.4 %, gland fill ~79 %. The legs keep their positions; their groove floor is now r 36.25 and outer face r 39.75. This supersedes the Ø79 / Ø73 / Ø76.2 / 1.4 / 20 % values in the v7.4.0–v7.14.0 notes in this section and section 8.
- **Master cap grooves and cavity (v8.2.2, user, 2026-12-16):** on the printed master cap only, the O-ring grooves are 0.4 deeper (`p_cap_master_groove_extra_depth()`): **1.9 deep, root Ø75.7**, squeeze ~11.7 %, stretch ~2.3 %. Cavity **Ø72.4**, wall 3.55, **1.65 mm** left under each groove (`p_cap_master_groove_min_wall()` lowered 2 → 1.65). The plug and the wooden parts keep the Ø76.5 root (25 % squeeze). Supersedes the v7.14.1 cap figures above. Not printed or tested.
- **Master cap test grooves, no USB hole, 6.5 disk (v8.3.0, user, 2026-12-16):** the earlier 1.5-deep grooves with the user's 80 × 74 × 3 nitrile ring protruded too far for the cap to enter the pipe. To test two rings on one cap, only **groove 1** (12 mm, disk side) keeps the 1.9 depth (for a 72 × 3 ring); **groove 2** (25 mm, lip side) is back at **1.5, root Ø76.5** (`p_cap_master_seal_groove2_depth()`, `band_depth2`; for a 73 × 2.65 ring, 2.05 mm of wall). The cap's USB-C hole is removed (the plug keeps its own). Disk `p_cap_master_roof_t()` **7 → 6.5**, gland still mid-roof; the cap face drops 0.5, so `p_ctrl_cap_face_above_eco()` = 187.5, the sail battens are **215.5** and the wooden cap's rod `wcc_shaft_len()` = 103.5. Older text giving 7 / 188 / 216 / 103 is superseded. Not printed or tested.
- **Control plug** (`control_plug()`; the cap body without legs, buttons or shaft bore): Ø85 disk flush with the pipe, so the container slides into an Ecojoiner port like a bottle body. The port must be **filed open by hand** for the Ø85 pipe. The insert is solid and its height is derived from the board stack (17 mm, `ct_plug_insert_h()`); it carries one pipe-seal O-ring groove (v7.5.0, section 8). Since v7.6.0 the plug has no spacer between the boards. Two printed **cheeks** stand outside the boards to 11 mm above the board bottoms (`ct_cheek_rise()`), 0.5 mm per side (1 mm total over the sandwich, v7.6.2) off the 6 mm board envelopes (`ct_cheek_clearance()`), with full-height 6.5 × 1 mm slots in their board-facing sides for the M3 screw heads (v7.6.1; the heads stand ~1 mm proud), and press the sandwich together. The plug has no entry chamfer (v7.6.1), so its insert carries only the one O-ring slot. Between the boards, as in the board drawing, sits a **wooden spacer** (`ct_wood_spacer()`, part `wood_spacer`): 71 × 22 × 12, flush with the board bottoms, corners at the board end rounded r 6. Each board's bottom M3 pair screws into the block. It has a USB-C Ø11 hole that the drawing lacks. The block is in the slat inventory as `CT-BS` since v8.2.1 (section 21); it has no website generator yet. Below the disk is a bottle-exact mouth from the bottle `p_*()`: neck Ø28 × 5 (the Ecojoiner M5 collar-lock seat, zero axial margin), ring Ø34 × 1, cap Ø31 × 17. The USB-C Ø11 hole runs the 45 mm through mouth, disk and insert under the middle of the board gap (6 mm off the plug axis, following the boards' slide; the neck keeps 2.5 mm of wall), then on through the wood spacer. Printed cap-end down; the disk needs support.
- **Full-turtle datum:** the plug mouth replaces the bottle mouth, so its tip stays at the old cap tip and `control_assembly_z = bottle_height − ct_overall_len()` (18; was the cut plane − roof, 25). The cap, cage, shaft and sails sit 7 mm higher than with the bottle.
- **Open conflict (user decisions 2026-11-27: keep the 6 mm leg slide, and let the boards follow it into the wall):** with the 6 mm slide the boards' outer corners reach r 42.7, 2.2 mm into the pipe wall. This is echoed as a WARNING, not an assert. **Interim (v7.7.0):** the user knife-trimmed the prototype boards, so the model shaves the boards along their length to the bore less 0.5 mm (`board_shave`, `ct_board_shave_clearance()`), removing up to 2.7 mm. The user will fix the root cause later. With the shave on, the echo is an INTERIM note instead of the warning. (The USB-C hole moved with the spacer in v7.2.1, so it no longer breaks out of the spacer.) Everything fits with |offset| ≤ ~1.55.
- **Colours (v7.12.2):** `ct_color_*()` in `lib/control_tower.scad`: cap pink, cage purple, plug green, boards brown, wood spacer light oak, pipe clear (alpha 0.22). Display only. The pipe is a `rotate_extrude` of its wall section, not `cylinder()` minus `cylinder()`: the F5 preview broke a translucent `difference()` into stripes. Keep clip and cutter faces off other parts' faces (the board's bore clip once ended on the plug insert top and z-fought).
- **Preview:** the translucent pipe must be drawn **last** in `control_tower()`. OpenSCAD's preview hides anything drawn after a transparent part behind it, which is how the boards vanished in v7.1.0. In the full turtle, the sand-ballast box is drawn as its envelope (v7.1.1): its stepped snap rings alone pushed preview CSG normalization past 100000 elements. Since v7.2.0 the full turtle's display resolution is `$fn` 48, `printed_part_fn` 48 (cap, cage, container), `sail_curve_segments` 90 and `cage_wave_segments` 120. Fabrication files come from the component bundles, at their own resolution.
- The master cap's legs, buttons, USB-C hole and pipe-seal O-ring grooves (v7.4.0; a band groove before) are now `p_cap_*()` values in `lib/params.scad`. `src/components/Control_Tower_Cap.scad` keeps its customizer copy (change both together). The full turtle's cage still uses `p_button_radius()` (25) for its button openings, not the cap's 23.2 / 6 mm offset positions; this mismatch predates v7.1.0. `lib/sail_frame.scad`'s inert `control_reference_native()` still draws the cut bottle and the plain `control_cap()`.

## 7b-2. Printed bottom plug (v8.4.0, user, 2026-12-16)

`lib/bottom_plug.scad` + `src/components/bottom_plug.scad` → `scads_v1.2/bottom_plug.scad` (`print` / `plug`), STL `Bottom_Plug_v<version>.stl` (was `Control_Plug`). It holds `control_plug()`, `control_tower_plug()` and the `ct_*` layout functions, which `lib/control_tower.scad` uses from there. This section supersedes the plug figures in section 7b:

- **Disk Ø83.6** (`p_plug_disk_d()` = port height 84 − 2 × `p_plug_port_clearance()` 0.2), was the Ø85 pipe OD, which cut 0.5 mm into two of the port's faces. Mouth cap **Ø30.6** in its Ø31 hole. The ring stays Ø34 (the stop).
- **Neck 7** (`p_plug_neck_h()`; the user wrote "0.7mm", read as 0.7 cm). A bottle's is 5, but the collar-lock M5 sits 77 deep (v7.12.0, biased toward a bottle's sloping dome) and hit the plug's flat disk. Asserted ≥ 6.5 with the ring seated at `p_port_length()`. Do not shorten it.
- **Sloped port side (v8.5.10, user):** one straight slope from the neck (r 14, `p_plug_flat_r()`) to the rim, rising **4.5** toward the pipe (`p_plug_slope_rise()`; the angle follows, ~9.2°), so a collar-lock screw that comes in high slides down to the neck. It replaces v8.5.0's flat to r 25 + 15°; do not restore that step. The disk is **6.5** thick at the neck (`p_plug_disk_t()`, was `p_cap_roof_t()` 5), 2.0 at the rim under the pipe end (asserted ≥ `p_plug_min_rim()` 1.5). The floor under the hollows thins to ~3.0 at their outer edge.
- **Hollow neck and cap (v8.5.1, user):** 2 mm walls (`p_plug_mouth_wall()`; bore Ø24 in the neck, widening at 45° below the ring to Ø26.6 in the cap), **open at the cap end**. The Ø11 USB-C hole runs through the solid insert and disk into it, 0.5 mm inside the neck's bore. Neck strength against the lock screws is untested.
- **Pocket between the boards (v8.5.2, user):** the insert is hollow in the 22 mm board gap, 17 deep down to the disk, with a 5 mm outside wall (`p_plug_pocket_wall()`; 3.5 under the O-ring groove). The solid left under each board is its seat. The disk is the floor, 6.5 thick at the centre, ≥ 3.9 over the slope.
- **Through-hollow, closed end (v8.5.3, user; supersedes the open end, pocket floor, 5 mm wall and off-centre hole above):** the pocket opens into the neck's full Ø24 bore; the cap's end is a **3 mm** face (`p_plug_mouth_floor()`) with the Ø11 USB-C hole **on the axis**; pocket outside wall **4** (2.5 under the O-ring groove). Where the bore runs under the solid beside the pocket a 45° cone roofs it. The USB connector in that face is now the only barrier between the sea and the electronics.
- **Hollow block, straight bore (v8.5.4, user):** the larger (−X) cheek block is hollow from its top to the disk, 29 deep, 4 mm walls outside and toward the board. The Ø24 bore runs straight up through the −X board seat and 1.5 into that cheek's face (replaces the 45° cone), leaving 2.5 to the hollow block. The −X board rests on its seat either side of the bore.
- **Smaller block hollow too (v8.5.5, user):** the +X cheek block has the same 29 deep, 4 mm-walled hollow.
- **Solar gland in the cap, USB-C in the hollow (v8.5.7, user; swaps v8.5.6's PG9 and supersedes the USB-C hole in the end face above):** the cap's 3 mm end face carries a centred **Ø15.5** hole (`p_plug_gland_d()`, v8.5.8; Ø12.8 for a PG7 in v8.5.7) for a **PG9** gland. The user will not cut the Voltaic cable: its plug (8 mm, user-measured) must pass the gland, which rules out PG7 / M10. The cable is only ~Ø3.2 (measured off Voltaic's 1:1 P105 drawing), so it is built up to 5–6 mm with adhesive-lined heat shrink where the PG9 (4–8 mm) grips. The gland's nut goes in through the Ø24 neck bore. Untested. The USB-C hole is **Ø12.2** (`p_plug_usbc_d()`, v8.5.9: the size the user test-fitted with their port on the `gear_housing/6. ctrl-cap.stl` cap; the Ø11 of `p_cap_usbc_d()` is too small for it and now only sizes the board spacer's wire hole), in the larger hollow's floor at X −25.1, with a Ø22 nut recess outside (`p_plug_usbc_nut_d()`) leaving 3 mm. The crossing John is 11.5 mm from that floor, so the USB port is reachable only with the tower out of the port, and a collar-lock screw crosses it in the full turtle's pose (a quarter turn clears it; the CAD pose is unchanged).
- The tower is longer: `ct_mouth_len()` 25, disk 6.5, so `p_ctrl_cap_face_above_eco()` **191** and the sail battens are **219** (supersedes 187.5 / 215.5).
- **O-ring groove 1.7 deep (v8.6.1, user, 2026-12-18):** `p_plug_seal_groove_depth()`, root Ø76.1 (was the shared 1.5 / Ø76.5; supersedes the v8.2.2 note that the plug keeps that root). A 74 × 3 ring gets ~18 % squeeze, ~2.8 % stretch; 2.3 mm of wall stays under the groove. The cap's grooves are unchanged (1.9 / 1.5). Not printed or tested.
- **Compass tray (v8.6.2, user, 2026-12-18):** `plug_compass_tray()`, a 19.2 × 16.2 tray on the pocket floor beside the bore (centre X 6, Y 21.5) for the GY-273 magnetometer, moved here from the circuit boards. The cap was rejected: the encoder magnet, steel axle and servo there disturb it by an amount that changes with sail angle. Two 3 mm rails, four corner fences, no screws (board sizes vary by seller). Keep steel away: A4 collar-lock screws, twisted solar pair, batteries ≥ 100 mm off. TurtleOS still has only `compass_offset_deg`, no hard/soft-iron calibration. Not printed, fitted or tested.
- **25 mm under the boards (v8.7.0, user, 2026-12-18):** from the boards' bottom edges to the pocket floor, was 18, to move the compass away from the electronics. The boards hang from the cap and the pipe stays 254, so the **disk is 13.5 thick** (`p_plug_disk_t()` = `p_plug_floor_t()` 6.5 + `p_plug_pocket_drop()` 7; 9.0 at the rim) and the pocket and both cheek hollows sink 7 into it. The floor, USB-C recess, gland, insert and groove are unchanged. The tower is 7 longer: `p_ctrl_cap_face_above_eco()` **198**, sail battens **226** (supersedes 191 / 219). Not printed or tested.
- **Open:** the bought Ø85 pipe still cuts 0.5 mm into the same two port faces, so the port must be filed there. The full turtle also seats the tower 84 deep, 2 mm past the ring stop (the section 13 open question), so the render still shows the lock screws up to 1.5 mm into the disk's flat part. Not printed or fitted.

## 7c. Wooden control cap and bottom plug (v7.15.0)

> **The wooden bottom plug is FROZEN since v8.4.0** (user: focus on 3D printing, return to wood later). `scads_v1.2/wood_bottom_plug.scad` is now a hand-owned standalone file, not a build target; `lib/wood_bottom_plug.scad` and its wrapper are gone (git history). Changes in `lib/` do not reach it. Its PDF is rewritten only with `export_wood_drawings.py --frozen-plug`. The wooden cap is still built.

Carpentry versions of the two printed tower ends, for a lathe and router (user, 2026-12-04). Keep them free of legs and fine details. Both inserts are **Ø80** (`wcc_insert_d()`, 0.5 per side in the Ø81 pipe) with square O-ring grooves on the printed parts' Ø76.5 root.

- **Cap:** `lib/wood_control_cap.scad` → `scads_v1.2/wood_control_cap.scad` (`cap` / `section`). One turned profile plus the shaft and two button holes, **in the printed cap's positions** (user; do not re-centre them). Disk 10 thick, button holes Ø17. Hollow Ø71 (4.5 mm wall, user, v7.14.8) and **one** O-ring groove, mid-wall, with 2.75 mm of wood under it. The thicker disk lifts the cage 5 mm, so the steel shaft is **64** long with this cap (`wcc_shaft_len()`), not 59. No USB-C hole, and no shaft O-ring gland, so the bore is unsealed. Nothing holds the tops of the circuit boards.
- **Plug:** `lib/wood_bottom_plug.scad` → `scads_v1.2/wood_bottom_plug.scad` (`assembly` / `plug` / `cheek_thin` / `cheek_wide` / `spacer` / `section`). It calls `control_plug()`, so the solid insert and O-ring groove follow the printed plug. Since v7.14.6 (user) the Ø11 USB-C hole is **on the centre**, with a Ø6 wire hole 20 mm from it along the board gap, and the cheeks have no screw-head slots but 1 mm of clearance per side for the screw heads (opening 34 at the 5 mm boards). The boards and cheeks still sit 6 mm off centre, so this plug has its **own board spacer** (`wood_bottom_plug_spacer()`, part `spacer`, v7.14.9) with a wire hole and a USB slot over the plug's holes. The slot is open on the side facing the wide cheek, because the hole runs past the block there. `Control_Board_Spacer.scad` stays matched to the printed plug. Since v7.14.5 (user) it has a plain Ø85 × 20 base (`wbp_base_t()`) and **no bottle mouth**; do not restore it. So the port's M5 × 55 collar-lock screws have no neck to lock behind, and the tower's retention in the port is an open question. The two board cheeks are separate pieces glued on top.

- **Carpentry drawings:** `scads_v1.2/wood_control_cap.pdf`, `wood_bottom_plug.pdf` and `circuit_board_and_spacer.pdf` (A4, 1:1) are written by `python3 build/export_wood_drawings.py` (needs pycairo; dimensions are read from `lib/`). Not run by `build.py`: re-run it after any change to either part, and do not hand-edit the PDFs.

**Standalone only:** the tower and full turtle still show the printed parts; no website generator, slat inventory entry or regression baseline yet. Not built, fitted or tested.

## 8. Silicone grooves, rings and mold

> **v8.0.0:** the mold no longer casts the axle O-ring (user, 2026-12-09). The axle ring
> is a bought NBR 5 × 1.5 (section 7b); each station casts only the 74 × 3 pipe-seal
> ring. The `oring` part is gone.

> **v7.4.0 (turtle v1.1): the master cap now seals with two standard O-rings.**
> In the cylindrical PVC pipe, `control_cap_master()` has two O-ring grooves
> instead of the single 10 × 2 mm silicone band groove. The O-ring is a bought-in
> **74 ID × 3 CS** (80 OD), NBR/EPDM 70 Shore A. Each groove is 4 mm wide
> (`p_cap_seal_groove_w()`), centred 12 and 25 mm below the insert shoulder.
> The root is Ø76.2: `p_cap_seal_groove_root_d()` = pipe ID − 2 × CS × (1 − 0.20
> squeeze), so the **pipe bore**, not the insert, sets it. In the Ø79 insert that is
> 1.4 mm deep, leaving 2.6 mm of wall. The ring is stretched 3 % onto the root.
> Asserts in `control_cap_master()` keep the squeeze at 10–30 %, the stretch at 0–6 %
> and the width ≥ 1.2 × CS. Since v7.7.1 both outer edges of every groove have a 0.4 mm × 45° chamfer
> (`p_cap_seal_groove_chamfer()`, the `band_chamfer` argument) so the ring is not nicked
> when it is rolled on. The floor is still 4 mm and the mouth 4.8. Keep the grooves
> **rectangular**: a round groove matching the ring leaves no room for the squeezed
> ring to spread (gland fill now ~74 %).
>
> **v7.5.0:** the **control plug** has **one** groove of the same O-ring spec, centred
> 8 mm from its shoulder (`p_plug_seal_groove_z()`, the middle of its 16 mm straight
> insert). `p_cap_band_*()` is removed. The plug insert is 17 mm only because the boards
> are 200 mm. If they are really 210 (the drawing's hole pitch), the insert drops to 7 mm and
> the container assert fails (the groove needs ≥ 12 mm). The **mold**
> (`lib/silicone_ring_mold.scad`) now casts round O-rings only. Each station casts one
> pipe-seal ring (`p_cap_seal_oring_*()`, 74 × 3, wrapper `seal_oring_id/cs`) with the
> 5 × 2 axle O-ring nested inside. Each torus is split across the plates, and the seal
> cavity has one fill and three vents. The flat-ring channels and
> `p_seal_ring_*()` use are gone (`p_seal_*()` remain only for the plain v1
> `control_cap()`). Parts: `mold`, `mold_bottom`, `mold_top`, `rings`, `seal_oring`,
> `oring`. 2 stations = a 200 × 212 print layout (220 bed). One turtle needs 3 seal + 1
> axle ring. A cast silicone-caulk ring is far softer (~20–25 A) than a bought 70 A ring,
> and a 3 mm section curing in a closed mold is slow. Neither is tested. Nominal pipe ID,
> not calipered. Not built or tested. The text below describes the v1 silicone system.

Two grooves are required on the insert body:

- Axial height: 2 mm each.
- Radial depth: 2 mm each.
- Centres: 12 and 25 mm from the insert shoulder, not from the disk's outer face.
- Groove root diameter: 79 - 2 × 2 = 75 mm.
- Remaining nominal insert wall at each groove: 4 - 2 = 2 mm.

Current mold geometry produces two flat annular rings:

| Dimension | Implemented value |
| --- | ---: |
| Inside diameter | 75 |
| Radial width | 5 |
| Outside diameter | 85 |
| Axial thickness | 1.5 |
| Projection beyond Ø79 insert | 3 radially |
| Mold floor / outer wall thickness | 3 / 3 |
| Two-mold layout envelope | 190 × 91 × 4.5 |

The molds are open on top. Their centre islands and outer rims share a scraping plane. The user intends to fill them with commercial silicone from a caulking gun. No shrinkage correction is applied. Cure time, release compatibility, adhesion and final hardness depend on the actual product and need checking before fabrication instructions become definitive.

The proposed seal is **not validated**. An Ø85 ring inside the assumed Ø81 bottle requires 2 mm radial deflection. It may bend into a lip, wrinkle, roll or distort the bottle. A 3.5 mm radial-width ring, giving Ø82 outside diameter and 0.5 mm radial interference, was suggested as a less aggressive prototype. The user did not ask to implement that reduction, and the committed mold still has 5 mm width. Do not report the narrower ring as built or tested.

Measure the actual bottle interior at both groove positions and along perpendicular axes before concluding the seal is suitable. This ring does not make the entire cap watertight: the axle and button openings are separate interfaces.

### One two-part pressed mold — flat rings + the axle O-ring together

`lib/silicone_ring_mold.scad` is a single **two-part pressed mold** that casts
in one session:

- `ring_count` **flat insert-seal rings** — Ø75 ID / Ø85 OD × 1.5, tied to
  `p_seal_groove_root_d()`, scrape-filled in the bottom plate.
- **`ring_count` axle O-rings** — round cross-section, one nested in the centre
  of **every** flat-ring mold ("an additional mold circle" per ring), so the
  default 2-ring mold casts **two** O-rings and you get two chances at a good
  one. ID = `p_axle_oring_id()` = `p_axle_round_d()` (**5 — tied to the Ø5
  steel sail-shaft rod, v6.4.0**), CS `p_axle_oring_cs()` (2), OD 9.
  Each torus is split across the two plates (lower half in the bottom, upper
  half in the top).

`part` values: `mold` = **the printable layout** — both plates laid flat and
side by side, working faces up, so the single exported STL prints both halves
in one job (no support); `mold_bottom` / `mold_top` = the same plates alone
(channels/pegs/holes up); `rings` = every cast ring; `oring` = a bare O-ring
torus. **Three male pegs** on the bottom plate (in the 8 mm rim, 120° around
the first mold) seat in **three female holes** in the top plate so the halves
cannot shift when pressed; each O-ring fill + vent runs through the top plate.
Process: scrape-fill the flat channels, fill each O-ring lower half, press the
top plate on (pegs → holes), cure, split, peel out `ring_count` flat rings +
`ring_count` O-rings.

Neither seal is validated. The O-ring's radial squeeze, the dynamic friction
of a silicone lip on a rotating steel rod, and demoulding a round ring from a
pressed mold without flash all need real testing. Casting two O-rings per
session is a yield hedge, not a fix for any of those.

## 9. Sail shaft and magnetic sensing

> **v8.0.0 (turtle v1.2): 100 mm axle + bought hardware.** `p_axle_len()` = 100, Ø5
> steel, top `p_axle_top_above_cap()` = 20 above the master cap face, bottom 80 below
> it (magnet end). From the cap face up: a **PTFE washer** 5 × 22 × 1
> (`p_ptfe_washer_*()`), then a bought **rigid flange coupling** (Ø22 × 3 flange, Ø10 ×
> 9 hub up into the connector's hub bore, PCD 16, four M3 × 14 into the connector,
> `p_flange_*()`), whose grub screw grips the axle through the connector's side
> hex-key hole. Under the roof a **lower collar** Ø10 × 7 (`p_lower_collar_*()`, 0.5
> float) stops the axle lifting out. `lib/sail_shaft.scad`: `sail_shaft()`,
> `axle_hardware()`, `flange_coupling()`, `ptfe_washer()`, `lower_collar()`; wrapper
> `Sail_Shaft.scad` parts `shaft` / `hardware`. The bought-part sizes are typical
> listings: measure yours. The old 59 mm length and the cage-hub values below (and
> `p_axle_upper_len()` etc.) belong to v1.1 and the retired cage. The wooden cap's rod
> is `wcc_shaft_len()` = 103 (its 10 mm disk). Not built or tested.

> **v6.4.0 — the shaft is an Ø5 steel rod, not a printed part.** `p_axle_round_d()`
> = 5 (was an Ø8 printed PLA shaft). `lib/sail_shaft.scad` / `Sail_Shaft.scad`
> now only document the rod's **cut length (59 mm)** and the magnet-recess
> position; the model is a reference, not a print. Its manifest render has
> `export_stl: false`, so `build/export_stl.py` does not write a shaft STL — do
> not add one back to the printable set. Mating holes followed the rod: cap bore
> Ø6, cage hub bore Ø5.4 (`p_axle_shaft_hole_d()` = 5 + 0.4 diametral clearance),
> sail crossbar connector Ø6 (`p_sail_connector_axle_hole_d()`), axle O-ring ID 5.
> The TB-08 note below is kept for history; its Ø8 / Ø8.2 / 0.2 mm values are
> superseded.

> **TB-08 (2026-09-22) — the axle is now a uniform round shaft, no hex.**
> `lib/hex_shaft.scad` / `control_axle()` were renamed to `lib/sail_shaft.scad`
> / `sail_shaft()` (wrapper: `Bottle_Hex_Shaft.scad` → `Bottle_Sail_Shaft.scad`, renamed `Sail_Shaft.scad` in v7.11.0).
> The shaft free-spins in the cap's bore (unchanged, `p_cap_axle_bore_d()`)
> and passes with a light **0.2 mm diametral running clearance**
> (`p_axle_shaft_clearance()`) through both the cage hub bore and the top
> sail bar's own hole — both now `p_axle_shaft_hole_d()` = shaft diameter +
> that clearance = **Ø8.2**, replacing the old Ø12 hex-corner clearance hole
> and the Ø10.3 hex cage bore. The shaft no longer *keys* into the cage by
> shape; instead it is locked to the (rotating) cage by a single radial M3
> **set screw** through the cage hub wall (`p_cage_setscrew_pilot_d()` /
> `lib/control_cage.scad`; since v4.1.0 it points into the roof button opening) that presses directly
> against the shaft. This is a **hardware interface break**: an
> old hex shaft will not engage a new cage (no more hex bore), and a new
> round shaft will not stay put in an old cage (nothing to press against
> without the set-screw hole). The cap needed no change — its axle bore was
> already round and already sized only for the shaft's uniform diameter.

The earlier 100 mm hex shaft, coupler ideas and 50 mm stepped axle are historical, as is the 10 mm-AF hex section itself (TB-08 removed it). The latest delivered shaft:

| Feature | Value |
| --- | ---: |
| Material | Ø5 steel rod (v6.4.0) — cut to length, not printed |
| Diameter (uniform, whole shaft) | 5 |
| Nominal length inside cap | 35 |
| Upper length (through cage hub + sail crossbar connector) | 23 |
| Overall (cut) length | 59 |
| Magnet recess | Ø3 × 1 deep in the lower end, adjustable (must be drilled into the steel end; how the AS5600 magnet behaves on a steel rod is an installation check) |
| Cap bore | 6 (0.5 mm radial clearance) |
| Cage hub bore | 5.4 (shaft + 0.4 mm diametral clearance) |
| Sail crossbar connector hole | 6 (clearance, not a bearing) |
| Frame / cage lock | v6.0.0: M3 through the side of the sail crossbar connector, Ø2.8 pilot, pressing on the rod (the cage hub set screw is switched off; untested) |

The nominal round-in-cap length is `30 inside cap + 5 roof + 1 external extension` (TB-03/TB-04 datum). The 30 mm measurement starts at the roof underside and includes the boss; do not add the boss again. The magnet recess opens at the lower end for an AS5600 sensing magnet. Sensor-to-magnet distance and orientation remain installation checks.

The 23 mm upper length (unchanged from the old hex length) was originally lengthened from 20 mm when the cage roof increased from 3 to 6 mm, and the stack check that sizes it (shaft must reach through the cage roof + sail bar) is unchanged by TB-08 — only the cross-section changed from hex to round. The centre hub is not proof of a complete axial retention mechanism; the set screw provides rotational lock, not axial retention, and neither has been physically validated (thread engagement into printed PLA, torque before stripping, and how much axial float remains all need a real test).

## 10. Sail apparatus and mounting-hole rules

> **v8.0.0 (turtle v1.2): cage-less frame — this block is current; the table and
> paragraphs after it describe v1.1.** `lib/sail_frame.scad`, native frame **Z = 0 on
> the master cap's outer face**, sail plane along X. Values at the defaults (echoed):
>
> - **Crossbar connector** 191 × 22 × 12 on top, Z 4..16 (`p_sail_connector_gap()` =
>   washer 1 + flange 3 under it), hub bore + four flange M3 holes underneath, a side
>   hex-key hole for the coupling's grub screw.
> - **Crossbar halves** below it beside the cap disk, Z −8..4, r 48.5..265.7 (217.2 long;
>   `p_sail_half_disk_clear()` 2 to the disk, `p_sail_half_tab()` 20 under the connector).
> - **Sail battens** ×2, 12 × 20 × 216, centred at r 74.5 (`p_sail_batten_r()`), top 31
>   (15 above the connector), bottom −185.
> - **Bottom rails** ×2, Z −165..−153, r 49..320.7 (271.7 long): they run in to the
>   Hugger ring (`p_sail_rail_inner_r()` = `p_hugger_r_out()`). The tips are shifted out
>   (`p_sail_tip_shift()`) so the sail bay keeps v1.1's width.
> - **Braces** ×2, 45°, 22 × 12, M3 into batten and rail, counterbored.
> - **Screw eyes** in the rail and half end faces with a **tie cord** (166.4 eye to eye)
>   instead of outer battens. Sails run out to the tips.
> - **The frame's low end follows the Ecojoiner:** `sail_frame(cap_above_eco =
>   p_ctrl_cap_face_above_eco())` (188 = cap face above the Ecojoiner top face, from
>   the plug, pipe and cap). The full turtle passes its own seating and asserts that it matches.
>   The Hugger hangs `p_hugger_eco_clearance()` (3) above the Ecojoiner.
> - **All joints M3**: rail→batten (`p_sail_rb_*`), batten→Hugger lug (via the rail,
>   section 10a), two connector↔half screws per side (`hc` outboard of the batten, up from
>   under the half; `hci` inboard at r 58.5, down from the connector top; both M3 × 20,
>   8 mm into the second bar), braces. **No screw goes into the batten at the top** (v8.2.0,
>   user: the v8.0.0 M3 × 35 top-bar → batten screw is removed; the half-lap notch holds the
>   batten there). 14 screws per side, checked pairwise; the closest pair is 2.69 mm apart
>   (min 1.5). Screw lengths: M3 × 20 everywhere except the two Hugger joints (M3 × 25).
> - `part`: `assembly`, `native_assembly`, `top_bar_half`, `top_bar_connector`,
>   `sail_batten`, `bottom_bars`, `braces`, `sails`. The `non_sail_batten`,
>   `strengtheners` and `c_end_pieces` parts are gone.
>
> Unverified: screw eyes in end grain (glue them), the 12 mm
> stock taking M3 bites, the brace stiffness, sail tension from the cord.

The standalone sail apparatus emits the wooden frame, four battens, reinforcements, C ends, sails and optional hardware previews. It emits no cage, cap, bottle or axle. The default assembly is an inspection view, not a fabrication layout.

| Feature | Current value or rule |
| --- | --- |
| Wood thickness | 12 mm |
| Batten height / width / radial thickness | sail 217 (205 + t) · non-sail 178 (top flush with the cage roof top) — v6.1.0 / 20 / t = 12 mm (board stock since v6.5.0; separate 10 mm stock before) |
| Top crossbar span (tip to tip) / width / thickness | 504 (`p_top_crossbar_len()` = 6 × bottle d; 843.6 in v6.1.0 only) / 22 / 12 mm — **three pieces since v6.0.0**, see below |
| Crossbar halves (×2) | 212.2 mm (derived from the span; v6.1.0's 382 reverted in v6.2.0), on top of the connector, from 15 mm inboard of each sail batten out to the tip |
| Sail crossbar connector | 163.6 mm (159.6 before v6.5.0), on the cage roof, 15 mm past each sail batten's outer face; Ø6 shaft hole (v6.4.0) (clearance, not a bearing) |
| Shaft clamp | one M3 self-tapped from the connector's +Y side face into a Ø2.8 pilot, pressing on the shaft (untested in wood) |
| Half-to-connector screws | one M3 per side, Ø3.2 clearance in the half, Ø2.8 pilot in the connector, centred in the connector overhang |
| Sail-batten upper notch | 2t = 24 mm tall (connector + half), 15 mm of batten above it (v6.1.0; 27 in v6.0.0) |
| Bottom rail length | 264 mm = 3 × bottle diameter + t (`p_bottom_rail_len()`, v6.3.0; 252 in v6.2.0, 360 in v6.1.0) |
| Bottom rails' bottle clearance | 1 mm nominal |
| Cage mounting holes | Two Ø3.2 per batten, 32 mm pitch |
| Hole centres from batten top | sail battens 65 and 97 mm; non-sail 26 and 58 mm (v6.1.0) |
| Hole centres from batten bottom | 152 and 120 mm (unchanged by v6.0.0) |
| Top and bottom rail colour | Brown `[0.56, 0.39, 0.39]` |
| C-piece colour | Orange, retained |

**Split crossbar (v6.0.0).** The 504 mm one-piece top bar was too long a board. It is now two halves plus a centre *sail crossbar connector*. The connector lies on the cage roof and spans the two sail battens; the halves sit on top of it, and both layers half-lap into the same 24 mm sail-batten notch. The batten bottoms, cage M3 holes and lower rails did not move — the battens grew 24 mm at the top (12 for the second layer, 12 extra above). The sails grew 12 mm taller (top edge follows the half underside). v6.1.0 tried shared cut lengths (halves 382 = head-fin slats, bottom rails 360 = ballast slats); v6.2.0 reverted them — the sails came out too big and top-heavy. Non-sail battens end flush with the cage roof top (kept from v6.1.0). The connector's side M3 is now the frame-to-shaft lock; the cage hub set screw is switched off (section 6). Sail `part` values `top_bar_half` / `top_bar_connector` replace `top_bar`. Not built or tested.

The two sail battens have upper and lower interlocking slots. The perpendicular non-sail battens retain their lower slots and C retainers, but no upper sail-crossbar slot.

Final screw-hole decisions:

1. Retain both M3 cage holes in all four battens.
2. Remove the tangential M6 bores from the orange C pieces.
3. Remove the corresponding bottom bores from the non-sail battens in both assembly and individual-part outputs.
4. Preserve unrelated M6 reinforcement joints unless explicitly changed.

Some source functions still accept `include_non_sail_joint_hole`; current output calls pass false. Unused optional cutters are not proof that a hole is emitted. Inspect call sites and rendered output.

The cage and frame must use common radial and vertical datums. For the current native sail coordinates, roof top is Z=50, original skirt underside reference is Z=44, mount holes are Z=22 and -10, and the batten bottom is Z=-128. Translating the standalone frame for display must move every mating part equally.

## 10a. Hugger (v8.0.0, turtle v1.2)

`lib/hugger.scad` + wrapper `src/components/Hugger.scad` → `scads_v1.2/Hugger.scad`
(parts `print` / `hugger` / `assembly`), STL `Hugger_v<version>.stl`. A printed ring that
turns with the sail frame, hanging under the two bottom rails, a running fit around the
fixed Ø85 PVC pipe, so wind load on the sails cannot rock the frame on the short axle.

- Bore **Ø90** (`p_hugger_id()`), wall 4 (Ø98), 20 tall. Four identical lugs with 3 mm
  chamfers, joined by 4 mm webs, out to r 67.5, a diamond outline.
- **Lined bore** (user, over four bumps or tape on the pipe): one strip of UHMW-PE tape
  0.28 × 9.5 in a 10 × 0.2 groove in the bore, ends butted on a diagonal cut. The bore
  stays Ø90 on purpose: the radial running gap is **2.42 mm** at the nominal pipe, so
  the ring only touches the pipe when the frame leans.
- **Wood screws, no nuts (v8.1.0, user):** one **M3 × 25** per lug at r 58.25, down
  through a Ø3.2 hole in the rail into a **Ø2.5 pilot** printed through the lug: 13 mm of
  thread in the PLA, tip 7 mm above the underside (nothing may hang below the Hugger,
  which sits only 3 mm above the Ecojoiner). The batten→lug M3 × 25 goes in at mid-band,
  offset 6 mm (`p_sail_bl_screw_y()`) to miss it, 12 mm into its own Ø2.5 pilot. Both are
  asserted ≥ `p_hugger_min_bite()` (6) in the PLA. Print with 4+ walls. The old M3 × 30
  bolt + captive nut pocket is gone; do not restore it. The frame's other joints cannot
  use 25 mm screws (rail→batten and half→connector would break through), so a builder
  needs M3 × 20 as well (since v8.2.0 nothing else).
- Printed web side down (`part="print"`).

Not printed, fitted or tested: the real pipe OD, the tape's wear, and whether 2.42 mm
of gap is too loose or too tight.

## 11. Rear fin and rear solar support

The rear assembly consists of one yellow vertical fin, two green bottle-holder shafts and one red solar crossbar. The separate panel is reference geometry in the standalone rear-fin file; its F5 background display is excluded from F6/STL there. The full assembly uses a visible panel and visual fasteners instead.

**Shafts and head slats shortened (v8.8.0, user, 2026-12-18; supersedes the formula and every 406 / 403 / 383 / 382 / 334 length and 113 / 114 hole figure below).** `p_rear_shaft_len()` = `p_rear_shaft_reach()` + `shaft_rear_x`, with reach = bottle h − cap h − port height + `p_eco_slat_depth()` (port length + t = 94): **369**, head slat **346**, clamp hole **77** and lock hole **17** from the front end, the ballast slats' rule. The old (2/3)(board − 2t) term ignored the port length and drove the boards 37 mm into the Ecojoiner's crossing boards (44 at a 55 mm taper; measured by intersecting them with `lib/ecojoiner.scad`). The clamp hole → fin distance did not change. **Open:** it still assumes the bottle sits one port *height* deep, not on the ring stop (port *length*): the bottle base is port height − port length further out (2 mm at defaults, 9 at a 55 mm taper).

Shaft formula (v5.3.0, user-directed — supersedes the earlier "approved" 334 mm; v5.7.0 fin width):

```text
fin_width    = fin_board_width = 95            (93 before v7.8.0; v5.7.0: was board + 15 mm "rear tab" = 108,
                                                 wider than the board it is cut from — do not restore)
shaft_rear_x = fin_width - 2*wood_thickness = 95 - 24 = 71
shaft_length = bottle_height + (2/3)*(fin_board_width - 2*wood_thickness) - cap_height + shaft_rear_x
             = 305 + (2/3)*(95 - 24) - 17 + 71 = 406.33 mm   (403 at the old 93 board)
```

Every sawn wooden part must fit within the builder's max board width; the HopeTurtles.org
generators enforce this (`common.board_width_errors()`).

**The bottle base abuts the yellow fin's front edge (rear-local X = 0)** — the fin holds the bottle in its port. Until v5.3.0 the full turtle seated the bottle base at the shafts' rear end (X = 84), which put the first 84 mm of the fin inside the bottle; the shafts were lengthened by exactly that overlap (84 then, 69 since v5.7.0) so their front end and John hole pair did not move (`p_rear_shaft_hole_from_front()` stays 113). Do not re-seat the bottle at `rear_shaft_rear_x`. The 334 mm, 310.5 mm and other older results are superseded.

The green/yellow common overlap is X=0..71 (0..69 at the 93 board, 0..84 before v5.7.0). Split it at the middle (X=35.5): yellow slots open from the front, green slots open from the rear. Two slots cut into the same end do not form a functioning interlock. The nominal engagement depth is 35.5 mm (`p_rear_half_lap_engagement()`; 34.5 at the 93 board, was 42).

Both half-lap clearance and solar-joint clearance are 0.2 mm **total** extra width, centred on the mating 12 mm board. Thus slot openings are 12.2 mm, not 12.4 mm. Root clearances are also symmetric. Do not add clearance to the wooden part's thickness or move the nominal installation datum.

**Green shaft width = Ecojoiner John height** (`p_rear_shaft_width()` = port height − 2 × stock, 60 mm at defaults; v5.4.0 — was a fixed 59). The shaft bolts flush against a Little John, so their edges and M5 pairs must line up; a full-turtle assert enforces it. Downstream, the fin generator derives it from the fit-adjusted port height (57 mm at "Very Tight").

The red crossbar is 148 mm long, 36 mm high and 12 mm thick. The actual panel is 148 × 223 × 2.5 mm: width along local Y, length/height along local X, thickness along Z. It extends forward from the crossbar. Panel thickness is independent of stock thickness.

Standalone rear shafts use a 50 mm mounting-hole offset from their front. The full assembly computes the offset from the mating John, yielding 103 mm at current defaults. Preserve that distinction until the standalone/full mounting interface is deliberately unified. (Since TB-07 both use the derived value, 113 mm after v4.2.0. Since v7.0.0 that position carries **one centred Ø5.2 M5 clamp hole**, plus a centred **collar-lock hole** `p_eco_lock_from_clamp()` (60 mm since v7.12.0, was 61.5) nearer the shaft front, matching the Little John; see section 13. The ±18 mm pair (v5.0.0–v6.7.7) is gone.)

**Shaft gap follows the port height (v7.11.1).** `rf_lower_shaft_z0()` and `rf_ruler_zero()` use `p_port_height()` (bottle + the builder's connection fit), not `p_bottle_d()`, so the shafts stay flush with the Little Johns. This was the website's rule, lifted upstream; the two are equal at defaults.

**HopeTurtles.org logo (v8.9.0 – v8.10.0 only):** it was engraved on the upper green shaft; v8.11.0 moved it to the upper head-fin slat (section 11a). Both shafts are plain and identical again.

**Solar slot moved forward (v8.6.0, user, 2026-12-18; supersedes the slot, crossbar and fin-top figures below).** The yellow fin keeps **2t = 24** of wood behind the red crossbar's slot (`p_solar_slot_rear_wood()`; it was t = 12, a thin tab), so the slot is at X = 59..71 and no longer shares its position with the shafts' rear end (71, unchanged). The crossbar now stands **on the upper green shaft's top face** (`rf_solar_holder_z0()` = 228, was 216) and is t shorter: `p_solar_holder_h()` = board width − 10 − t = **73**. Its slot is 36.5 deep (`rf_solar_slot_depth()`, kept ≥ t/2 below the band for thick stock). The panel pivot height stays 301, but the panel moves 12 forward (pivot X = 65); the fin top runs 318.4 → 293.0. Not built or tested.

**Panel tilt reversed: rear edge lowest (v7.13.0, user, 2026-12-02).** Tilted front-down, the panel faced the body, where the sails shade it, so it now tilts the other way. `p_solar_panel_tilt_dir()` = −1 sets the direction (+1 = the v7.10.0 front-down tilt); `rf_panel_tilt()` is now the **signed** slope (−15, positive rising aft). The yellow fin's top runs **321.6 at its front edge down to 296.2 at its rear**; the crossbar's bevel and the pilots follow (hole line 78.6, ~1.6 mm aft of the crossbar centre). The panel's low edge is its rear edge, 272.1 (`rf_panel_low_z()`, asserted clear of the upper shaft); plan extent X −27.7..184.8. The fin's solar slot is cut up to `rf_fin_top_at_slot()`. Asserts use the tilt's magnitude. The paragraphs below give the front-down numbers of v7.10.0–v7.12.2; their rules (pivot, square screws, bevel) still hold. Not tested: runoff and the sun angle on the real panel.

**v7.10.3 refinements (user, 2026-12-02).** (1) The fin and the T are **10 mm lower**: `p_solar_holder_h()` = board width − 10 = 85, so `rf_fin_height()` (panel pivot) is 301 and the fin top runs 280.4 → 305.8. The shafts don't move. (2) Each band arm's outer bottom corner is cut off at **45°, t = 12 each way** (`p_solar_holder_end_cut()`), so the band ends are 12 tall. (3) The two stem/band inside corners get an **r 6 radius** (`p_solar_holder_corner_r()`, t/2: drill Ø12 tangent to both edges, then saw to it). (4) Because the end cuts leave less wood under the screws 5 mm from each end, the panel screws are now **M3 × 12** (`p_solar_panel_screw_len()` = panel + 0.75t rounded up to 4 mm; pilot 11.5, 9.5 into the wood). An assert keeps ≥ 2 mm between the pilot and the cut.

**T-shaped red crossbar (v7.10.2; the v7.10.1 angled taper is superseded).** To cut its wind profile (user, 2026-12-02: "dual L"), the red crossbar is a T with square cuts. A full-length band `p_solar_holder_band_h()` (2t = 24) deep runs under the panel. A central stem runs down to the bottom edge, `p_solar_holder_stem_margin()` (2t = 24, raised from v7.10.1's t for strength) wide beside each fin-slot wall, so it is 60.2 wide overall (`rf_solar_stem_half()` × 2), about the width of the green shaft below. The fin slot (47.5 deep) ends 23.5 below the band. The panel pilots (15.5 deep) stay in the band (asserted). The old 1.5t bottom chamfers are gone. Not built or tested: stiffness of the band's 44 mm overhangs (each side of the stem) under the panel's screws, and of the stem-to-band corners (sharp inside corners in wood).

**Panel tilted 15° forward (v7.10.0).** Water pooled on the flat textured panel and blocked it (user report, 2026-12-02). The panel now tilts `p_solar_panel_tilt()` = 15° with its **edge toward the body (rear-local −X) lowest**. It pivots about the red crossbar's centre line at `rf_fin_height()` (311, now the panel-plane height over the crossbar, not the fin's top). The yellow fin's top edge is cut to the plane: 290.4 at its front edge, 315.8 at its rear (`rf_fin_top_front/_rear()`). The crossbar's 12 mm top edge is bevelled to it (±1.6 mm). The two M3s stay square to the panel, so they lean 15° in the crossbar. The hole line sits `rf_panel_hole_x()` = 75, ~2 mm forward of the crossbar centre, so each pilot crosses the centre at mid-depth (≥ 2.6 mm of wood each side, asserted). `rf_panel_frame()` places anything in the panel's frame (the full turtle's panel + screws, the wrapper's reference). Panel plan extent X −32.7..190.3; its low edge is ~291 − 29 = 262 high, well clear of the upper shaft (228). Why 15°: ~10° is the usual solar rain-shedding minimum, but single drops pin on a textured ETFE/PET front sheet and salt builds up; 15° was the user's choice. Not tested: check runoff with a spray bottle on the real panel and tune the one parameter. The tilt also changes the panel's sun angle and windage.

**Centre-mounted panel on one full-board slat (v7.9.0; supersedes v7.8.0's two-slat layout).** User decisions 2026-12-01/02: raise the panel off the body, but two full-board slats caught too much wind, so the **front solar holder is gone** (part `front_solar_holder`, inventory code `RF-FSOL`, its screws and the shaft pilots were all removed). The panel's own mounting holes are used instead. These are **one M3 hole at the middle of each long (223 mm) side, 5 mm in from the edge** (`p_solar_panel_hole_inset()`, user-measured), so they lie on one line across the panel, 138 mm apart. The panel keeps its orientation, but it is now **centred** on the red crossbar (`rf_panel_cx()` = crossbar centre, X = 77; panel X −34.5..188.5, overhanging the fin's rear edge by ~93 mm). Two **M3 × 16** (`p_solar_panel_screw_len()`) go down through those holes into Ø2.8 pilots, 15.5 deep, in the crossbar's top edge at Y = ±69 (5 mm from the crossbar ends). The four corner screws (`p_solar_panel_m3_inset()`) are gone. The red crossbar stays **one board tall**, `p_solar_holder_h()` = `p_fin_board_w()` = 95 (3t = 36 before v7.8.0), so the panel sits 59 mm higher than in v7.7. The yellow fin's top follows (`rf_fin_height()` = `rf_upper_shaft_z0()` + holder h = 311, was 3 × bottle d = 252). The shafts keep their datum (3d − 3t = 216), so the bottle and install do not move. Red/yellow slots are half the holder height (47.5). Not built or tested: an M3 in a 12 mm board edge 5 mm from the end grain may split it; the panel balancing on one slat, and its windage and leverage on the half-lap, are unverified. The paragraph below describes the superseded v7.3.0 front holder; do not restore it.

**Front solar holder (v7.3.0 – v7.8.0, removed in v7.9.0).** A fifth wooden piece, `front_solar_panel_holder()` (wrapper `part="front_solar_holder"`, inventory `RF-FSOL`): the same 148 × 3t × t board as the red crossbar, flush under the panel's **front** edge (rear-local X = −142..−130 at defaults), with a bottom notch (shaft width + 0.2 total × t + 0.1) that straddles the upper green shaft and leaves a 2t bridge up to the panel. The panel now has four corner M3s (front pair into the holder's legs, `p_solar_panel_m3_inset()` 8 mm in). Two Ø3.2 holes at Y = ±`p_solar_front_hole_y()` (±15), counterbored Ø6.5 × 3 so the heads sit under the panel, take M3 screws (`p_solar_front_screw_len()`, 30 at t = 12, derived: 2.75t − counterbore rounded up to 5 mm) down through the bridge into Ø2.8 pilots drilled through **both** green shafts (kept interchangeable), 198 mm from the shaft front (`rf_front_pilot_from_front()`). Asserts keep it aft of the Little John and forward of the half-lap slot. Not built or tested: the edge-drilled 12 mm board and the M3 bite are unverified.

In the full Turtle, the rear assembly belongs at the physical 3-o'clock/back port and is rotated 180° around the bottle axis so the yellow fin points downward. Earlier 9-o'clock placements were corrected. Do not infer the port from a screenshot alone.

**Fin rulers (v6.6.0).** Both the rear fin and the head fin carry a signed-millimetre ruler engraved 0.3 mm deep on **both** broad faces (`lib/fin_ruler.scad`, `fin_ruler_recess()`). Zero is the horizontal bottle-axis centre plane; values increase physically upward. Rear zero is `rf_ruler_zero()` (lower shaft top + bottle radius); head zero is local Z = 0. Ruler columns follow joint placement (`fr_x()`, `fr_joint_margin()`). The scale runs **past** the bottle radius: ±(bottle radius + 10 mm + a 5 mm margin), rounded up to the next 5 mm mark so it ends on a half-centimetre tick (`fr_half_range()`, `fr_range_beyond()` = 15; ±60 at Ø84 and Ø90, v6.6.9). The workbench predicted a stern waterline above the bottle top (a heavy or stern-heavy turtle), so the earlier assumption that the waterline stays within one radius (v6.6.5 ±32, v6.6.8 ±35) was wrong; do not restore it. Marks that do not fit the fin are dropped (both fins fit ±60 at Ø84/Ø90). Do not restore the old "every mark that fits the fin" scale either. The unit sits beside the zero as one label, "0 mm" (`fr_value_text()`, v6.6.8), so it reads correctly on the mirrored face B too. The engraved digits are seven-segment strokes on purpose: they need no installed font, so OpenSCAD on any machine and the website's pure-Python port (`generator/fin_rulers.py`) produce identical vector paths. A printable 1:1 paper copy of the same scale, `scads_v1.2/fin_ruler_scale_v<version>.svg`, is written by `python3 build/export_ruler_svg.py` from `fin_ruler_scale_2d()` (v6.6.6). It has no fin-fit rules, so one print serves both fins. Since v6.6.8 its numbers are set in **Mulish Regular** from the vendored `build/fonts/Mulish-Regular.ttf` (SIL OFL, `build/fonts/OFL.txt`) and OpenSCAD outlines them, so the SVG prints without the font installed. The file must be loaded explicitly: on the maintainer's machine fontconfig resolves "Mulish Regular" to the installed Medium. Only the paper ruler uses Mulish (user decision, 2026-11-17); do not move the engraving to a font. Only the current version is kept; it is not a bundle, so do not hand-edit it. The engravings are the buoyancy workbench's calibration datum (section 20); keep `lib/fin_ruler.scad`, `build/export_fin_dxf.py`, `build/export_sim.py` and the website's shared ruler geometry in step if a fin outline, a joint or the bottle-axis datum moves. `build/export_fin_dxf.py` writes face A (CUT + ENGRAVE) and face B (ENGRAVE only, mirrored about X = 0) for each fin. Engraving depth and face registration are not physically tested.

## 11a. Head fin (front fin) — v5.8.0; raked profile since v6.3.1; tested and kept (v7.3.0)

`lib/head_fin.scad` + wrapper `src/components/Turtle_Head_Fin.scad` → `scads_v1.2/Turtle_Head_Fin.scad` (parts `assembly` / `fin` / `slat`). The rear fin's mirror on the front port (pre-orientation −X, physical 9 o'clock): two purple flat slats above and below the front bottle and one blue vertical raked fin. The user reported on 2026-11-28 that it has been built and tested and will be kept; it is no longer experimental. Exported by the HopeTurtles.org generator (`object_type: "head_fin"`) since 2026-10-22, which renders this bundle with the builder's dimensions — so the slats follow `p_port_height()` (the generator adds the fit offset) and **the profile needs 7·t < board width** (4t top edge + 3t cut).

| Feature | Default |
| --- | ---: |
| Slat length × width × t | 382 × 60 (= John height) × 12 |
| Slat reach, bottle base → slat front | 334 (`p_head_slat_reach()` = rear shaft length − rear overlap, so the M5 pair is at the same 113 mm, `p_head_slat_hole_from_front()`) |
| Slat run into the fin / half-lap engagement | 48 (4t) / 24 |
| Fin width (forward) × height | 95 (= `p_fin_board_w()`, cut across one board; 93 before v7.8.0) × 192: 156 (bottle_d + 6t, 2t beyond each slat) + a 36 mm (3t, `p_head_fin_drop()`) extension below, v6.3.2 |
| Profile (v6.3.1) | top edge runs out to X = 48 (`p_head_fin_heel_x()`, the slat ends); the leading edge slopes down and **forward** to a 36 mm (3t, `p_head_fin_toe_h()`, v6.3.4; 2t before) vertical flat nose at the full width; full-width bottom edge; below the toe the fin drops a further 36 mm with a 45° cut at the bottom front, 36 × 36 mm (`p_head_fin_forefoot_setback()` = `p_head_fin_drop()`, v6.3.3; 18 mm setback in v6.3.2). Superseded: v5.8.0 symmetric spear head, v6.3.0 the mirror slope (full width on top) — do not restore either |

**HopeTurtles.org logo on the upper slat (v8.11.0, user, 2026-12-22).** `head_slat(logo = true)` engraves the turtle_labels logo `p_label_engrave_depth()` (0.3) deep in the **upper** slat's top face, which faces the sky over the bow bottle. It fills the whole open stretch from where the slat leaves the Ecojoiner (`p_eco_slat_depth()` from its front end) to the fin's rear edge (X = 0), `p_head_logo_end_gap()` (4) short of each: **196 × 22.9**, X −200..−4, length-limited (asserted ≥ `p_head_logo_min_w()` 100 and clear of the half-lap). Turned 180° so it reads for someone on the port side (head-local +Y): runs toward the stern, top toward starboard. Wrapper `part="upper_slat"` (logo) vs `"slat"` (plain); `head_fin_assembly(logo =)`; full turtle `show_labels`. Upper slat F6 ~2.4 s. Not engraved.

Head-local frame: X = 0 is the fin's rear edge = the bottle base (abutting, like the rear fin since v5.3.0), +X outward; bottle axis at Y = Z = 0; **+Z is physically up** (v6.3.0 — the fin is no longer up/down symmetric, so the full-turtle install maps local +Z to pre −Y). Fin slots open from its rear edge, slat slots from their outer ends, meeting at X = 24; 0.2 mm total clearance as the rear fin. In the full turtle, frame 1 now through-bolts (no acorn) its −X clamp pairs as well as +X, and asserts check the slat clamp hole coincides with the −X John clamp hole (the lock hole follows at the shared `p_eco_lock_from_clamp()` offset, 60 mm since v7.12.0) and that each slat sits flush against its Little John.

## 12. Ballast attachment

Six wooden components: two green core slats, one orange bottom board, two red lock feet and one yellow ballast fin. No bottle is included in the standalone artifact.

| Feature | Default |
| --- | ---: |
| Core slat width | 82 - 2 × 12 = 58 |
| Core slat length | 305 - 17 + 6 × 12 = 360 |
| Clear gap between core slats | 82 |
| Slat centre spacing | 82 + 12 = 94 |
| Mount holes (v7.0.0) | Two centred Ø5.2 M5 bite holes: clamp at 77 from the top, collar lock 60 nearer the top (17 from the top, v7.12.0; was 61.5 / 15.5), matching the Little John |
| Mount-pair distance from top | port_length + 12 - 17 = 77 |
| Upper 45° shoulder cut from top (v5.6.0) | max(port_height, port_length) + 12 = 96 — starts at/below the outer John's port end (94); was port_height (84), 10 mm inside the John |
| Bottom board length × width | 3.5 × bottle_d + 2 × 12 (318 at Ø84) × 95 (93 before v7.8.0); 3t solid past each foot slot, 20 × 20 mm 45° chamfers on both front (foot-slot-edge) corners — v5.5.0 |
| Lock-foot width × height | 60 × 60 |
| Yellow fin length × height | 246 × 93 |

Use clear inner-face spacing, not centre spacing, when checking bottle clearance. The yellow fin's bottle-seat cut was enlarged by one stock thickness to stop it intersecting the bottle. Preserve that correction.

Ballast mounting transforms reference the Ecojoiner port entrance and insertion length. Do not replace them with a visually estimated translation. The standalone output preserves local assembly relationships and raises the lowest component to Z=0.

Slots in the ballast extraction retain nominal stock widths; the rear fin's 0.2 mm fit allowance was not automatically added to ballast joints.

## 12a. Sand ballast container — EXPERIMENTAL, v6.7.0

`lib/sand_ballast.scad` + wrappers `src/components/Sand_Ballast_Container_Bottom.scad` / `_Lid.scad` → `scads_v1.2/Sand_Ballast_Container_Bottom.scad` / `_Lid.scad` (parts `print` (default) / `closed`). It is a 3D-printed U-shaped box, a tray plus a snap-on lid, that the builder fills with sand, clicks shut and slides into the gap between the bottom (+Y) bottle's base and the ballast's orange board. Its two arms pass either side of the yellow ballast fin, and it is meant to hold the bottle in place. It is shown in the full turtle (`show_sand_ballast`, placed inside `installed_ballast_on_positive_y_port()`). Since v6.7.2 the sim sees it through `sim_component = "sand_ballast"` (the closed envelope, `sand_ballast_envelope()`) and `"sand_ballast_fill"` (the sand space). These are exported beside `COMPONENTS`, not in it, because the box's mass comes from the workbench's section 05 choice (not attached / empty / sand + fill %) rather than from a weighed group. See `sim/README.md`. Not built, filled or tested.

| Feature | Default |
| --- | ---: |
| Bottle-base-to-board gap | 26 = `sb_bottle_gap()` = port height + 2t − port length. The ballast is inserted one port length into the port (`ballast_vertical_lift`). The full turtle asserts its placed gap equals this. (The 108 mm pre-insertion distance is **not** the gap.) |
| Box L × W × H (closed) | 202 × 82 × 25.5 (length follows the ballast board width: 200 at the 93 board; width 83 before v7.7.2, 81 in v7.7.2): 47.5 past the bottle's fin-side edge to 47.5 past the board's back edge (Y = board width). v6.7.5 cut both overhangs 60 → 47.5 so the box fits the print bed (225 long before). Front and back overhangs are equal since v6.7.3. 1 clearance per side to the green slats (0.5 before v7.7.2, 1.5 in v7.7.2); 0.5 total below the bottle |
| End cuts (v6.7.3) | **both** ends cut 45° upward from the floor (bottom edges), 12.5 mm each, leaving 13 mm vertical end faces (`sb_end_face_h()`; 17.5 / 8 before v6.7.7, raised so the 3 mm lid + rim + 3 mm floor fit the end face). Both cuts stay in the overhangs. The top and the lid are flat. v6.7.1 cut the front **top** edge, which put a sloped panel on the lid; do not restore it (user decision: a flat lid prints and attaches more easily) |
| Fin slot | 13 wide (t + 2 × 0.5), open at the fin-side end, root 1 mm past the fin's inner end (144.5 long since v6.7.5). The arms are 34.5 wide (35 before v7.7.2, 34 in v7.7.2) and the closed bridge is 55.5 long |
| Walls / floor / lid plate | 2 / 2 / 2 (`sb_wall_t()`, `sb_floor_t()`, `sb_lid_t()`; walls 0.4 → 3 in v6.7.6, floor and lid 0.4 → 3 in v6.7.7, all 3 → 2 in v7.7.2) |
| Click seal | tray rim band `sb_wall_t()` + 0.8 = 2.8 thick (3.8 at 3 mm walls, 1.2 before v6.7.6) × 5 tall, with a 45° support-free shoulder below it and a V groove 0.4 deep × 1.6 tall centred 2.5 below the top. The lid skirt is 0.8 thick with a 0.15 fit to the band and carries a V bead 0.4 high (0.25 interference) |
| Sand space / plastic | **stale since v7.7.2 (2 mm shells, now 82 wide), not re-measured**: 223 cm³ inside at 3 mm shells (mesh-measured, `sand_ballast_fill()`, v6.7.7; 326 with all-0.4 shells); PLA tray 92.6 + lid 47.4 cm³ (~174 g solid). Packed with wet sand (1.9–2.1 g/cm³) the closed box weighs ~0.60–0.64 kg in air |

Print the tray floor-down (its end cuts rise off the bed at 45°) and the flat lid plate-down (both `print` poses). Unverified: whether the 3 mm shells hold the sand load and the bottle's weight, whether the click engages and stays sealed, and whether real bottles leave the nominal 26 mm.

## 13. Ecojoiner-only output

The standalone extraction (`eco_ecojoiner_only()`) contains six Long Johns, six Little Johns — one of which is the **Master John** — four Final Keys and the visual M5 clamp hardware (see below). The Master John is a Little John whose two top slots are cut to `eco_master_slot_depth()` (34 mm at reference params) rather than the standard `eco_slot_depth()` (29 mm); everything else — outline, collar hole, M5 holes, placement — is identical. It is the piece fitted last, and the deeper slots are what let it drop past the already-seated Johns into the almost-closed frame. Restored in v1.8.1 (it had been flattened to a plain Little John in the v1.7.1 generator sync). The full-Turtle assembly (`ecojoiner_and_bottles()` in `src/Full_Turtle.scad`) does not flag a Master John, so its six Little Johns stay uniform; only the standalone artifact carries one. Talk of additional Saddlers still refers to other revisions, not this file.

**Aid label on the upper flat Long John (v8.10.0, user, 2026-12-22).** The third frame's two Long Johns lie flat and run port to starboard; the upper one (`eco_little_slot_1_x()`) has its local z = 0 face to the sky, and its x = L end span (past the slot at `eco_long_slot_2_x()`) lies over the port-side (pre −Z) bottle. `eco_long_john(aid_label = true)` engraves turtle_labels `aid.svg` there (section 21a), `p_label_engrave_depth()` deep, centred in that span `p_label_margin()` clear: **44 × 57** (scale 0.91, never enlarged; asserted ≥ `p_eco_aid_min_scale()` 0.6), top toward the turtle's centre, mirrored so it reads from the −z side. **v8.11.0 (user): a second copy on the first frame's front Long John** (`eco_little_slot_1_x()`, pre X 94..106), same face (local z = 0, facing the bow) and same end span, which there is its **upper** end, beside the control-tower pipe above the front bottle. `aid_flip = true` turns it 180° so its top points up. Threaded as `aid_label` / `aid_flip` through `eco_standing_flipped_long_john()` / `eco_john_rectangle()` / `eco_centered_rectangle()`; `eco_ecojoiner_only(labels =)`, wrapper `engrave_labels`, full turtle `show_labels`. The six Long Johns are no longer identical. The website's 6FC generator writes its own SCAD and does not show it. Not engraved.

**Collar lock moved to a slot-referenced, rounded-up position (v7.12.0, user, 2026-12-02).** `p_eco_lock_x()` is now set from the Little John's top slot: lock centre → near slot edge = `p_eco_lock_slot_clear()` = t + `p_eco_lock_collar_allow()` (2, the 1 mm collar rounded up) + `p_m5_hole_d()`/2 (2.6) = 16.6, **rounded up to a whole millimetre (17) as a rule** (`ceil()`), so the lock is 77 from the John end (was 78.5) and `p_eco_lock_from_clamp()` is 60. Every step is rounded up deliberately, the terms and the total: the screw may sit slightly high, toward the dome, and the bottle's natural slope guides it onto the neck as it is turned in, but it must never land on the support ring. `eco_assert_valid()` checks only the ring side now. This answers the zero-axial-margin concern in the next paragraph; the 78.5 figure there is the superseded v7.0.0 value.

**Collar lock + single clamp (v7.0.0, 2026-11-22) — supersedes the pair described in the next paragraph.** User design. Each Little/Master John port end now carries **one** clamp screw, **M5 × 25** (`p_m5_bolt_len()`), **centred** across the John height at `p_screw_side_offset()` (17 mm), with the acorn on open ports (reach = the 12 mm port gap, head ~4 mm off the face). On the four slat-filled ports the slat fills the whole gap on the centreline, so the tip sits flush with the slat face (head ~1 mm off) and the screw only fastens the slat. A second, bare **M5 × 55 collar-lock screw** (`p_eco_lock_bolt_len()`), also centred, sits at `p_eco_lock_x()` = `p_port_length()` − collar h − neck h/2 (78.5 mm) from the John end, on the bottle's neck between the dome and the Ø34 support ring. The ring rests on the outer face of the crossing Little John, which is exactly `p_port_length()` in (asserted). The tip stops `p_eco_lock_tip_gap()` (0.5) short of the neck, and its shank overlaps the ring 2.5 mm, so with a lock on each side the ring cannot pass back out. This is a positive stop, not friction. **No acorn on the lock screw**: an 8 mm acorn cannot enter the 5 mm neck gap, and the bare shank is the pin. It is the same screw on every port, passing through the fin/ballast slat where there is one. Four Ø5.2 holes per John (2 clamp + 2 lock), 12 + 12 screws. `p_eco_screw_pair_offset()` survives **only** for the experimental pressor, which follows later. **Unverified:** the nominal neck gap (5) equals the M5 diameter, so there is zero axial margin; measure a real bottle (ring underside to where the shoulder exceeds Ø34). The shank's bending under a pull-out load (cantilever ~40 mm on open ports, ~28 mm through a slat) and the bite in 12 mm wood are also untested. **Open question:** `src/Full_Turtle.scad` seats its bottle mock-ups one `port_height` deep, not on the ring stop (`port_length`). They match only at an 82 mm bottle, so at the 84 default the rendered neck sits 2 mm deeper than the lock (reported by an echo).

**Bottle clamp (v5.0.0 → v5.1.0, 2026-10-09) — the Presser is gone. (Pair layout superseded by v7.0.0 above.)** Each Little/Master John port end carries **two black M5 × 30 socket-head cap screws** (`p_m5_bolt_len()`), stacked across the John height at ±`p_eco_screw_pair_offset()` (±18 mm; 12 mm in from each long edge, `p_eco_screw_edge_inset()` — 10 until v5.2.0) and still `p_screw_side_offset()` (17 mm) from the John end — four holes per John, 24 screws total. **There is no nut.** Each screw bites into a **Ø5.2** hole (`p_m5_hole_d()`, the builder's own research; slightly over the 5 mm nominal, so the hold relies on fibre springback — unverified here). The screw therefore holds its own position and is adjusted with a hex key from outside. A **black acorn nut** run fully onto the tip bears on the bottle. Off-centre, the round bottle has curved away, so the acorn reach is 16.05 mm (not the 12 mm centreline gap) and the head stands ~5 mm off the John's outer face. Asserts in `eco_assert_valid()` check head/acorn footprint fit and that the screw reaches. Hardware is visual only (ISO 4762 / DIN 1587 nominals) and **kept deliberately plain for fast renders** (v5.1.1): the screw is two cylinders, no thread, no socket, no chamfer; holes are $fn 16. Do not add cosmetic threads. Do not reintroduce the presser disk, the jam nut or the wing head (v5.0.0's interim hardware).

On the four ports where the rear-fin shafts / ballast core slats fill the gap (the `suppress_*_port_pressers` flags, names kept from the presser era), the screw pair bites through John + slat with **no acorn**, backed out so the bare tip just meets the bottle (4.05 mm past the slat; head stands off ~1.95 mm). This resolved v5.0.0's 35 mm-bolt interference. Not physically tested.

Current references: 12 mm stock, 82 mm port length (derived: top dome 62 + 20 mm allowance), 82 mm port height, 31 mm cap diameter, 34 mm collar diameter, Ø5.2 M5 bite holes (centred clamp + collar lock per John end, v7.0.0) and 0.2 mm slot fit allowance. Bottle dimensions are sizing inputs only; the Ecojoiner-only model must not emit bottle solids.

## 13a. Pressor — EXPERIMENTAL, v6.6.1

`lib/pressor.scad` + wrapper `src/components/Turtle_Pressor.scad` → `scads_v1.2/Turtle_Pressor.scad` (parts `assembly` / `pressor` / `profile`). The file always outputs ONE piece (v6.6.3): the default is `part="pressor"`, and the assembly view shows one pressor in its port, with the bottle and John as F5-only references. It does not model the M5 screws (v6.6.2). `part="pressor"` is exported as `stls_v1.2/Turtle_Pressor_v<version>.stl` for a 3D-printed prototype, printed flat on its board face; the edge holes print as horizontal bores. The first v6.6.3 print was 3 mm too long for the port and its holes did not line up with the John's screws; v6.6.4 fixed both (trim + pill slots), and v6.7.4 swapped the slots for plain Ø6 clearance holes and the board for 15 mm. A 1:1 carpenter's drawing can be made with a pycairo script (not in `build/`) into git-ignored `fabrication/pressor/`. This is meant to replace the acorn nut on each Little John's M5 pair. **Still on the old ±18 mm pair since v7.0.0 (Johns now have one centred clamp screw); moving it to the centred screw is deferred.** Two pressors per port, one each side of the bottle, hug it between them. Not built, fitted or tested. **Standalone only:** the Ecojoiner and full-turtle assemblies still show acorns (section 13), no website generator emits it, and it is not in the slat inventory (section 21).

| Feature | Default |
| --- | ---: |
| Stock | one **15 mm** board (`p_pressor_t()`, v6.7.4; the Johns stay on 12 mm `p_wood_t()`); the sketched shape is the board face, thickness runs along the bottle axis, centred on the screw pair 17 mm in from the John end |
| Width (back edge → inner edge) | 32 = port gap 12 − travel 1 + wrap 21 |
| Height | 80.8 = port height − 0.2 fit clearance − 2 × 1.5 end trim (`p_pressor_end_trim()`, v6.6.4: the 83.8 print was 3 mm too long to enter the port) |
| Inner cut | concave arc, bottle radius, centred on the bottle axis; symmetric top/bottom (no diagonal); runs out at ±36.4, corners beyond stay square |
| Wrap past the bottle tangent | `p_pressor_wrap()` = d/4 = 21 |
| Screw travel | `p_pressor_travel()` = 1: pressed, the back edge stands 1 mm off the John face |
| M5 openings | two plain **Ø6 clearance holes** (`p_pressor_hole_d()`, v6.7.4; the Johns keep Ø5.2) on ±18 (`p_eco_screw_pair_offset()`), mid-thickness, 8 deep (`p_pressor_hole_depth()`). v6.6.4's ±10 mm pill slots (5.3 wide) are gone; do not restore them |
| Wood around a hole / behind it | 4.5 each face / 5.77 to the bottle at the hole's inner edge, the thinnest point (asserted ≥ `p_pressor_min_wall()` = 3) |
| M5 × 30 head standoff (pressed) | 9 mm off the John's outer face |

How it works: each screw bites into the John and pushes on the floor of its Ø6 hole, so turning it in drives the pressor onto the bottle. The hole clears the M5, so the screw does not bite the pressor and backing it out does not pull the pressor back. Local frame: X = 0 at the pressor's back edge, +X toward the bottle; Y across the port, centred on the bottle axis; Z = board thickness (0..15). `pressor_assert_valid()` checks the travel leaves wood on the centreline, the arc stays inside the block and covers the screw lines, there is enough wood around and beyond the holes, the screw reaches, and the width fits the board. Unverified: whether the Ø6 holes in the 15 mm edge split the board, whether a plain Ø6 hole (no slot) lines up with real John screw positions, how much clamping force the pair gives, and whether 1 mm of travel is enough for real bottle variation.

## 14. Python generation logic

The generators live in the HopeTurtles.org repository at `/home/russs/Repositories/WebstormProjects/hopeTurtles.org/generator/` (renamed from `ecojoiner/` on 2026-09-08). There is no `generators/` directory in this repository. Section 19 holds the component-to-generator map and the propagation rule; this section records how the scripts themselves behave.

| File in `/home/russs/Repositories/WebstormProjects/hopeTurtles.org/generator/` | Geometry |
| --- | --- |
| `generate_exports.py` | CLI dispatcher the website runs; no geometry; `OBJECT_MODULES` maps `object_type` → module |
| `objects/ecojoiner_6fc.py` | 6FC Ecojoiner core — self-contained SCAD f-string plus SVG/DXF/PDF writers (renamed from `six_fc.py` 2026-09-08) |
| `objects/back_fin.py` + `back_fin_generator.py` | Rear fin, shafts and solar holder; the reference script owns `build_scad()` |
| `objects/ballast.py` + `bottom_ballast_fin_generator.py` | Ballast assembly and parts (`bottom_fin_raw.py` is an orphan variant) |
| `objects/sails.py` + `generate_sails.py` | Sail apparatus; SCAD only, other formats reported as unsupported |

The reference scripts embed their SCAD source/templates and expose `build_scad(...)` plus a CLI. They do not require a remote file or another SCAD include. Output files use UTF-8; existing output is protected unless `--force` is supplied. The rear-fin generator uses `--defaults` for noninteractive default generation. Consult each script's `--help` before changing CLI contracts. Example commands, run from the HopeTurtles.org root:

```bash
python3 generator/back_fin_generator.py --defaults --output /tmp/rear_fin.scad
python3 generator/bottom_ballast_fin_generator.py --output /tmp/ballast.scad
python3 generator/generate_sails.py --output /tmp/sails.scad
generator/.venv/bin/python3 generator/generate_exports.py --json payload.json --dry-run
```

Maintain one authoritative definition of an input within each generated file. Reject NaN, infinity, nonpositive dimensions and known invalid geometry. Keep Boolean tolerances distinct from fit clearances. When editing an emitted SCAD and its generator, update both and verify generation reproduces the intended source, including comments and selectors where byte-for-byte reproducibility is expected.

The sail generator currently uses targeted first-occurrence replacements for a few top-level controls. Renaming those controls without updating the template replacement logic can silently break parameterization. Its detailed geometry assertions remain in the SCAD; Python validation is not a full geometric solver.

## 15. Editing and verification workflow

**Geometry lives in `lib/` and `src/` only. Never hand-edit a generated bundle**
(`Full_Turtle_v1.2.scad`, `scads_v1.2/*.scad`) — a banner in each says so, and
`build/lint.py` fails if one is stale. Editing the full turtle and editing a
component are the same operation: change the shared source, then rebuild
regenerates every dependent bundle. There is no hand-porting between copies.

**Testing policy.** `build/build.py` and `build/lint.py` run on every geometry
change — they are fast and do no meshing. The slow mesh regression
(`build/test.py` and `build/baseline.py`) is **never run automatically by an
agent.** It exists to catch changes in renders you did not open — a new
ERROR/WARNING, an empty mesh, a timeout, or a bounding box that drifted past
tolerance — not to prove geometry is correct. So an agent leaves it to the
maintainer's own visual inspection in OpenSCAD, and only **recommends** a run
(then waits) in the two cases in step 5: a shared-contract edit, or a
pre-commit / STL-release change. A self-contained change whose effect is fully
visible in one OpenSCAD view needs neither the run nor the recommendation.

On **any** geometry change:

1. **Locate the source.** A shared dimension → `lib/params.scad` (as a `function
   p_*()`; add it there once, derive from other `p_*()`). Subsystem geometry →
   `lib/<subsystem>.scad`. A component's customizer surface or `part` dispatch →
   `src/components/<Name>.scad`. Assembly placement / world transform / view
   dispatch → `src/Full_Turtle.scad`.
2. **Edit the source layer only.** Keep derived relationships explicit; keep the
   in-SCAD `assert()`s meaningful.
3. `python3 build/build.py` — regenerates `Full_Turtle_v1.2.scad` and every
   `scads_v1.2/*.scad` from `lib/` + `src/`. This is the sync step.
4. `python3 build/lint.py` — bundle freshness, `git diff --check`, `lib/`
   hygiene (no top-level side effects), and an OpenSCAD CSG parse of every
   `lib/`, `src/` and bundle file (catches undefined vars, failed asserts,
   unexpected warnings). Seconds, no meshing.
5. **Decide whether the mesh regression is warranted — do not run it
   reflexively, and never run it automatically.** `python3 build/test.py` meshes
   every component `part` and every `assembly_view` headless and checks each
   against `tests/expected_bounds.json` (nonzero exit / timeout / empty mesh /
   new ERROR line / a WARNING not already in the baseline / bounding box moved
   more than the tolerance all fail it). It is slow (see below) and it detects
   *change in the renders you did not open* — it is not a correctness proof.

   - **Change confined to one subsystem, effect fully visible in an OpenSCAD
     view** (no shared value touched): `lint.py` plus your own visual
     inspection is enough. Do **not** run `build/test.py`, and do **not**
     recommend it — just state what you inspected.
   - **The edit touched the shared contract** (`lib/params.scad`,
     `lib/util.scad`, a shared module's signature, or any value feeding more
     than one subsystem) **or** the change is about to be committed / STLs
     others rely on are about to be cut: **recommend that the maintainer run
     `python3 build/test.py`** — and `python3 build/baseline.py <target>` if the
     dimensional change is intentional — **then wait.** Do not run either
     yourself unless the user asks. If the user declines, record in the report
     that the cross-subsystem regression was not run.

   When a baseline *is* re-recorded, review the `tests/expected_bounds.json`
   diff as the sign-off and add a `note` to each changed entry saying why.
6. **Bump `VERSION.json`.** `+0.0.1` for a component-scoped change (one
   `lib/<subsystem>.scad` or one `src/components/*.scad`); `+0.1.0` for a
   full-turtle-scoped change (`src/Full_Turtle.scad`, a world transform, the
   `assembly_view` dispatch, or a `lib/params.scad` value that moves a mating
   interface); `+1.0.0` for a bottle / board / hardware interface break. Append
   a `changelog` entry: version, date, files, one-line reason.
7. **Report** what changed, which bundles regenerated (`git diff --stat`), the
   `build/lint.py` result, what you inspected visually, and — per step 5 —
   either that no cross-subsystem regression was needed, or that you have
   recommended the maintainer run `build/test.py` (with the result if they ran
   it). STLs are **not** auto-exported — run `python3 build/export_stl.py`
   (writes `stls_v1.2/<name>_v<version>.stl`) only when new fabrication files
   are actually needed.

8. **Propagate to the HopeTurtles.org generators (section 19).** If the change
   touched `lib/params.scad`, `lib/util.scad`, `lib/ecojoiner.scad`,
   `lib/rear_fin.scad`, `lib/ballast_fin.scad`, `lib/sail_frame.scad`, a wooden
   component's wrapper customizer / `part` surface, or bumped `VERSION.json` by
   a minor or major step: `build/build.py` has already refreshed `build/params.json`;
   in `/home/russs/Repositories/WebstormProjects/hopeTurtles.org` run `python3 generator/sync_from_turtle_sim.py --turtle-sim /home/russs/Repositories/PycharmProjects/turtle_sim &&
   python3 generator/check_params_sync.py`, fix any default the checker flags, and
   eyeball each affected `derive_dimensions()` against the vendored bundle (the
   checker does not cover the formula layer).
   If that is out of the task's scope, append an `open` entry to
   `/home/russs/Repositories/WebstormProjects/hopeTurtles.org/generator/SYNC_LOG.md` and say so in the report. PLA-only
   changes (cap, cage, axle, mold) need neither.

9. **Refresh the label inventory (section 21).** If the change touched any wooden
   part's outline, holes, count or code (`lib/ecojoiner.scad`, `lib/rear_fin.scad`,
   `lib/ballast_fin.scad`, `lib/head_fin.scad`, `lib/sail_frame.scad`, a `p_*()` that
   feeds them, or `INVENTORY` in `build/export_inventory.py`), **or** `VERSION.json` was
   bumped and the change is being released/committed, run
   `python3 build/export_inventory.py`. It renders every wooden part (~20 s) and
   writes `turtle_sim_full_inventory_<version>.svg` here and in turtle_labels. If it is out
   of the task's scope, say in the report that the inventory is still at the old version.

Commands from the repository root:

```bash
python3 build/build.py                 # regenerate all bundles + build/params.json — every change
python3 build/build.py --check         # fail if any bundle or params.json is stale
python3 build/export_params.py         # just the p_*() -> build/params.json snapshot (build.py runs this)
python3 build/lint.py                  # parse + freshness (incl. params.json), no meshing — every change
python3 build/test.py                  # cross-subsystem mesh regression — maintainer-run; shared-contract or pre-commit only. accepts target ids: build/test.py control_cap ecojoiner ...
python3 build/baseline.py <target>     # re-record baseline (intentional changes only; maintainer-run)
python3 build/export_stl.py            # versioned PLA-part STLs
python3 build/export_inventory.py      # versioned wooden-slat inventory SVG -> here + turtle_labels (~20 s)
python3 build/sync_labels.py           # re-vendor changed turtle_labels artwork -> lib/labels/ (build.py runs it)
python3 build/export_ruler_svg.py      # printable 1:1 fin ruler scale -> scads_v1.2/fin_ruler_scale_v<version>.svg
openscad -D 'part="braces"' -o /tmp/x.stl 'scads_v1.2/Turtle_Sail_Apparatus.scad'
git diff --stat && git diff --check
```

Renders are slow under OpenSCAD 2021.01 — the cage is ~90 s per view and a full
turtle view is 2–10 min. This slowness is the reason `build/test.py` is
maintainer-run and scoped (step 5), not part of the automatic loop; it accepts
target ids so a run can cover just the affected subsystem. `rg` may be absent;
use `grep -rn`.

### M7 — wire `src/Full_Turtle.scad` to the lib modules  (COMPLETE)

Every subsystem in the full turtle now flows from `lib/`. `src/Full_Turtle.scad`
went 4656 → 2749 lines. All `assembly_view` and component renders match
`tests/expected_bounds.json` except the one recorded TB-03 change below. What
changed, in order:

- bottle mock-up → `lib/bottle_mockup.scad`; `wood_color` / `m6_bolt_placeholder`
  → `lib/util.scad` (call sites now pass `enable_color_coding`).
- Ecojoiner → `lib/ecojoiner.scad` (`ecojoiner_and_bottles()` calls
  `eco_centered_rectangle(rot, s_pos, s_neg, ecc)` + `eco_inserted_final_key`).
- ballast → `lib/ballast_fin.scad` (`installed_ballast_on_positive_y_port()`
  keeps its transform, calls `local_ballast_assembly(pullout, ecc)`).
- **sail wooden frame → `lib/sail_frame.scad`.** Added `part = "native_assembly"`
  (→ `sail_frame_native_group()`, the frame without the Z=0 raise that
  `"assembly"` applies). The full turtle deleted its 24 frame modules +
  `positioned_*` chain and now calls one `positioned_sail_frame()` that wraps
  `sail_frame(part="native_assembly", …)` in the identical
  `translate(control_assembly_z + cage_bearing_tip_native_z - cage_vertical_position)
  rotate(cage_mount_alignment_angle) rotate(sail_frame_rotation_angle) rotate(180)`
  transform. **TB-01 + TB-02 now apply to the full assembly** (bounds unchanged:
  internal bores + colour; the cage-batten bolt set is 4-fold symmetric so the
  extra 90° in the merged transform is invisible).
- **cut control bottle → `lib/bottle_mockup.scad` `cut_bottle()`** (new; +
  `p_bottle_cut_height()` / `p_bottle_cut_extra()` in params). `positioned_buzdagi_bottle()`
  now calls it; the `buzdagi_*` modules + their dome fns are deleted.
- **rear-fin wooden parts → `lib/rear_fin.scad`.** Deleted `rear_fin_part` /
  `rear_bottle_holder_shaft` / `rear_solar_panel_holder`; the monolith's
  `rear_fin_assembly()` renamed to `full_rear_fin_assembly()` (avoids the
  name clash with `lib/rear_fin.scad`'s `rear_fin_assembly`) and now composes
  `rear_fin()` + `bottle_holder_shaft()` ×2 + `solar_panel_holder()` + the
  kept local `rear_solar_panel()` + `rear_solar_panel_screws()` (the visible
  solid panel + M3 screws — `lib/rear_fin.scad` only carries a `%` panel).
  `solar_panel_width/height/thickness` globals now reference `p_solar_panel_*()`.
  Every derived value verified equal to `lib/rear_fin.scad` first; bounds
  unchanged.

- **control cap → `lib/control_cap.scad`** (TB-03). Deleted `base_body` /
  `plug_outer` / `cup_cavity_cut` / `servo_axle_hole_cut` / `button_holes_cut` /
  the band-channel modules / `control_cap` / `taper_od_at` / local `clamp`; kept
  `button_preview_cylinders`. `top_disk_thickness = p_cap_roof_t()` (was 8.0);
  `control_assembly_z = bottle_cut_height - top_disk_thickness` unchanged, so the
  whole head + sail frame drop 3 mm — **`full_turtle` / `top_sail` Z-max 309.5 →
  306.5**, the only axis that moved, `core` unchanged. Baseline updated with a
  note. The 5 mm roof + 2 mm boss + twin 2×2 mm grooves (replacing the single
  13×1.1) are internal to the cut bottle — no other bounds effect.
- **control axle → `lib/hex_shaft.scad` `control_axle()`** (TB-04, 59 mm +
  Ø3×1 magnet recess). `lib`'s origin is the hex bottom; the embedded axle used
  Z=0 = cap face, so it is placed at
  `control_assembly_z - (p_axle_hex_len() + p_axle_round_ext())`. With that shift
  the lib axle's hex span `[-24, -0.8]` and round span `[-1.2, 35]` match the
  embedded axle exactly; the magnet recess is buried in the bottle → bounds
  unchanged. `printable_turtle_control_axle` gone (`control_axle()`'s hex is
  already on Z=0).
- **control cage → `lib/control_cage.scad`.** Deleted the ten `cage_*` build
  modules; kept `function cage_edge_z` (a live assert reads it). The embedded
  cage-native frame put bearing tips at `cage_bearing_tip_native_z` (39.5);
  `lib/control_cage` puts them at Z = 0 (`cage_under_z()` / `cage_roof_top_z()` /
  `cage_wall_tip_z()` give the references). So `positioned_cage_assembly()` drops
  the `+ cage_bearing_tip_native_z` term:
  `translate([cx,cy, control_assembly_z - cage_vertical_position]) rotate(90)
  rotate(180) control_cage(button_angle = cage_button_angle)`. `button_angle` 0
  + the 90° install rotate nets to 90, as before. Bounds unchanged.

Derived globals (`john_length`, `frame_center`, `ballast_*`, `control_assembly_z`,
`cage_bearing_tip_native_z`, `cage_surface_under_z` …) stay — the placement
transforms and the embedded assert block still read them.

For physical prototypes, separately check bottle fit, cage rubbing, shaft wobble, magnet-to-sensor placement, silicone insertion/sealing, batten joint stiffness and fastener engagement. Material savings or a smoother profile alone do not establish stronger structure.

## 16. Printing, modelling and communication conventions

- Cap: flat bearing face on the bed, open insert and boss pointing upward.
- Sail shaft: **not printed** — an Ø5 steel rod cut to 100 mm (v8.0.0; 59 in v1.1). The SCAD model's pose (magnet end on Z=0) is just the as-modelled reference.
- Hugger: web side down (`part="print"`); the nut pockets open up off the bed.
- Cage (retired in v8.0.0): **printed roof-face-down** (flat top on the bed) — this is a hard fabrication constraint, not a preference. Roof-top features must be self-supporting in that pose (bevels flare outward ≤ 45°, no undercut, no downward pocket/overhang); flag any change that would need support instead of making it. Inspect the clip-pocket bridging and horizontal bores in the slicer. See section 6.
- Mold: openings up. Silicone rings are flexible cast parts, not rigid printed substitutes.
- Sail and wood assemblies: inspection outputs are not automatically flat fabrication layouts.
- Keep colours useful: brown sail rails, green sail battens, tan braces, orange Hugger, distinguishable other wooden components. Colour changes do not change manufacturing material.
- A hardware placeholder has no modelled thread, torque rating or verified engagement unless explicitly implemented.
- Use readable physical parameter groups and keep derived calculations below them. Explain whether a clearance is radial, diametral or total slot allowance.
- Preserve accessible single-file SCAD downloads. If shared modules are introduced later, maintain self-contained release artifacts or document dependencies explicitly.
- Clearly separate implemented changes, suggested experiments and physical test results. Do not promote the narrower silicone ring proposal or historical cap dimensions into current facts.

## 17. Suggested future work, only when in scope

The shared-library refactor (M0–M8) is done — the standalone↔full sync now
happens through `lib/` + `build/build.py`. Open items live in `issues_to_fix.md`.
Remaining scoped clean-ups:

- Trim the inert cap/cage/axle parameter block still carried inside
  `lib/sail_frame.scad` (kept only because a few live frame asserts read from
  it). The embedded `hope_turtle_sail_apparatus` in `src/Full_Turtle.scad` also
  still keeps a cap/cage/axle *variable + assert* block feeding the placement
  transforms; it is inert geometry-wise but could be reduced to just the values
  the transforms need.
- The `src/Full_Turtle.scad` `hope_turtle_sail_apparatus` module could be
  unwrapped now that it emits almost nothing itself — it is essentially just
  `fixed_control_tower_unit()` + `rotating_cage_sail_unit()` around lib calls.
- Add a GitHub Actions job that runs `build/lint.py` + `build/test.py` if the
  project ever wants CI (currently local-only by design).
- The generator sync plan in `/home/russs/Repositories/WebstormProjects/hopeTurtles.org/generator/SYNC_PLAN.md`
  (items S-1…S-6) is done through S-5. This repo's part: `build/export_params.py`
  → `build/params.json` (every `p_*()` + version), regenerated by `build/build.py`
  and gated by `build/lint.py`. S-5b (generators loading from that snapshot rather
  than carrying checked literals) and S-6 (hygiene) remain, deferred.

## 18. Provenance and maintenance

This handoff combines the development conversation with direct inspection of the repository README, license, full assembly and all eight standalone SCAD files at the snapshot above. Repository values are labelled separately wherever they differ from the conversation. No repository source or remote branch was modified while preparing this document.

Keep this file at the repository root as **`CLAUDE.md`**. That is the project-instruction filename documented by [Claude Code](https://code.claude.com/docs/en/memory). This deliberately extensive handoff can later be split into shorter core instructions and subsystem documents if maintaining it as one file becomes cumbersome.

When updating it, change the inspection date/revision, close resolved discrepancies, and retain enough rationale to prevent a future agent from reintroducing a corrected design error.

## 19. Downstream: the HopeTurtles.org generator bridge

> **Checkout locations (2026-11-12).** This repo lives at `/home/russs/Repositories/PycharmProjects/turtle_sim`; the
> website at `/home/russs/Repositories/WebstormProjects/hopeTurtles.org`. They are **not siblings**, so the
> website's `sync_from_turtle_sim.py` default (`../turtle_sim`) does not find this repo. Always pass
> `--turtle-sim /home/russs/Repositories/PycharmProjects/turtle_sim` or set `TURTLE_SIM_DIR`.
> `/home/russs/Repositories/WebstormProjects/turtle_body_OLD- nov11` is a stale older clone. Never sync from it or edit it.

HopeTurtles.org (`/home/russs/Repositories/WebstormProjects/hopeTurtles.org`, a different parent folder from this repo; note the capital T) lets a
builder enter bottle, board and solar-panel measurements at `/ecojoiners/generate` and
download cutting files. Those files come from Python generators in
`/home/russs/Repositories/WebstormProjects/hopeTurtles.org/generator/` (renamed from `ecojoiner/` on 2026-09-08, because the
directory generates the wooden parts of a whole turtle, of which the Ecojoiner is the
central part). The generators were written against the old monolithic `Full_Turtle`
SCAD and **drifted** once geometry moved into `lib/`. This section is the contract that
keeps them in step. The mirror of it lives in `/home/russs/Repositories/WebstormProjects/hopeTurtles.org/CLAUDE.md` →
"Turtle Generator".

**Direction of truth: `lib/params.scad` (and the wooden `lib/*.scad` modules) win.**
The generators are consumers. When a value differs, the generator is wrong. The 6FC
Ecojoiner generator's old cap 32 / port 85 values were legacy from when the website
only generated Ecojoiners; they were drift, not a separate design, and were corrected
to lib in the v1.7.1 sync. The **Master John was the exception**: it was a real
parametric feature the generator had always carried and lib lacked. The v1.7.1 sync
wrongly deleted it from the generator to match lib; v1.8.1 reversed that by lifting the
rule upstream (`eco_master_slot_depth()` in `lib/ecojoiner.scad`) — the "lib owns the
rule" precedent, applied in the generator→lib direction.

### Component map

| Component | Source here | Wrapper / bundle | Generator there (`generator/`) | `object_type` |
| --- | --- | --- | --- | --- |
| Ecojoiner core (Long/Little/Master Johns, Final Keys; M5 clamp holes — no Pressers since v5.0.0) | `lib/ecojoiner.scad` + `lib/params.scad` | `src/components/Turtle_Core_Ecojoiner.scad` → `scads_v1.2/Turtle_Core_Ecojoiner.scad` | `objects/ecojoiner_6fc.py` | `6fc` |
| Rear fin, bottle-holder shafts, solar holder (T crossbar) | `lib/rear_fin.scad` | `Turtle_Rear_Fin.scad` | `objects/back_fin.py` + `back_fin_generator.py` (SCAD = the vendored bundle with `p_*()` overrides since 2026-12-02) | `fin` |
| Ballast (core slats, bottom board, lock feet, fin) | `lib/ballast_fin.scad` | `Turtle_Bottom_Ballast_Fin.scad` | `objects/ballast.py` + `bottom_ballast_fin_generator.py` | `ballast` |
| Pressor (port clamp block) — experimental, v6.6.1 | `lib/pressor.scad` | `Turtle_Pressor.scad` | **none yet**: the 6FC generator still emits the acorn clamp; add a pressor part there if it replaces the acorns | — |
| Head fin (front slats + raked fin) | `lib/head_fin.scad` | `Turtle_Head_Fin.scad` | `head_fin_generator.py` + `objects/head_fin.py` (SCAD = the vendored bundle with `p_*()` overrides) | `head_fin` |
| Sail frame (v1.2: crossbar halves + connector, sail battens, bottom rails, braces, sails; **generator still on v1.1** until the phase-7 sync) | `lib/sail_frame.scad` | `Turtle_Sail_Apparatus.scad` | `objects/sails.py` + `generate_sails.py` (SCAD = the vendored bundle with `p_*()` overrides since 2026-10-22) | `sails` |
| Cap, Hugger, retired cage, shaft + axle hardware, mold, control tower (printed PLA + bought-in pipe; boards + wooden spacer: `lib/control_board*.scad` → `Control_Board.scad` / `Control_Board_Spacer.scad`, v7.12.1, meant for the planned `/turtles/generate_control_tower` generator) | `lib/control_*.scad`, `lib/hugger.scad`, `lib/sail_shaft.scad`, `lib/silicone_ring_mold.scad` | — | **no generator; never needs propagation** | — |

Each generator carries three copies of every formula — the `lib/` module, its embedded
SCAD body, and a Python `derive_dimensions()` that re-derives 2D outlines for SVG/DXF/PDF.
Only the last one has no mechanical fix, which is why the rule below exists.

### Propagation rule (also step 8 of the section 15 workflow)

A change to **any** of the following must be carried to the matching generator in the
same task, or explicitly logged if it cannot be:

- `lib/params.scad` or `lib/util.scad` (any value — check which components consume it);
- `lib/ecojoiner.scad`, `lib/rear_fin.scad`, `lib/ballast_fin.scad`, `lib/sail_frame.scad`;
- a wooden component's wrapper customizer surface or `part` list in `src/components/`;
- a minor (`+0.1.0`) or major (`+1.0.0`) bump of `VERSION.json`.

To carry it: open the generator named in the map, update `DEFAULTS` / `TUNING` /
formula / template, keep the upstream `p_*()` name cited in the comment beside each
constant, and re-run the generator's dry run (section 14). If the task cannot include
that, append an `open` line to `/home/russs/Repositories/WebstormProjects/hopeTurtles.org/generator/SYNC_LOG.md` (format is at
the top of that file) and state it in the report. Never let a `lib/` change go
unrecorded on the generator side.

### Known drift, recorded 2026-09-08 against v1.7.1 — now fully resolved

Rear fin, ballast, sails (including its SVG/DXF/PDF writers) and 6FC were all hand-fixed the
same day (S-5, the automatic sync mechanism, was deliberately deferred — see
`generator/SYNC_PLAN.md`). No open drift remains on the generator side.

Resolved: rear fin's `shaft_hole_diameter` (6.0 → 6.4) and its fixed `shaft_hole_from_front`
(50 → derived via TB-07, no longer a constant — section 11's "preserve the 50 mm standalone
offset" note is superseded); ballast's defaults (15/320/35 → 12/305/31), slat-height formula
(4.5·t → 6·t), a **missing M6 mount hole** (the standalone generator's core slat had none at
all), and a latent bug where the shoulder-cut position read `port_length` instead of
`bottle_diameter`/port height (the two are numerically equal only at the reference bottle's
defaults, so a non-default taper would have silently mis-cut the shoulder); sails' bottle
diameter and cap/collar/dome heights (the SCAD module already accepted them as parameters —
only the Python wrapper never threaded a caller's values through) **plus** its previously
missing SVG/DXF/PDF carpenter-sheet writers, built for all 7 part shapes and verified against
real OpenSCAD-rendered bounding boxes; 6FC's `cap_diameter` 32→31,
`collar_diameter` 32→34, `port_height` 85→82, `screw_diameter` 4.5 (pilot)→6.4 (M6 clearance)
— `objects/six_fc.py` renamed `objects/ecojoiner_6fc.py` in the same pass (internal only;
`object_type`, job-slug prefix and every public identifier are unchanged). Full detail in
`generator/SYNC_PLAN.md` §7 (History) and `SYNC_LOG.md`.

**Corrected in v1.8.1:** the same v1.7.1 sync also flattened the generator's **Master
John** (Little John ×5 + Master John ×1) into six plain Little Johns, to match a lib that
never modelled one. That was the wrong direction — the Master John is a real assembly
feature (the deeper-slotted John fitted last). v1.8.1 lifts the rule into
`lib/ecojoiner.scad` (`eco_master_slot_depth()`, `eco_master_john()`) and the generator's
`master_slot_depth` / part list are being restored downstream. Part list is back to Long
×6 + Little ×5 + Master ×1 + Final Key ×4 + Presser ×12.

**"Lib wins" means lib owns the *rule*, not just the number.** The port-length case
(v1.7.2) is the precedent: lib carried an evaluated constant (82) where the generators
carried the formula (taper + 20). The formula was right and lib was fixed to derive it.
When syncing, compare rules first; if a generator has a parametric rule that lib has
flattened into a constant, lift the rule into `lib/params.scad` rather than hardcoding
the generator.

The assessment and ordered work items (S-1 rear fin, S-2 ballast, S-3 sails, S-4 6FC,
S-5 the sync mechanism, S-6 hygiene) are in `/home/russs/Repositories/WebstormProjects/hopeTurtles.org/generator/SYNC_PLAN.md`.
**S-1…S-5 are done (2026-09-08).** This repo's part of S-5: `build/export_params.py`
renders every `p_*()` and writes `build/params.json` (values + version); `build/build.py`
regenerates it with the bundles and `build/lint.py` fails on a stale one. The generator
side vendors that file plus the four `scads_v1.2/` bundles into
`/home/russs/Repositories/WebstormProjects/hopeTurtles.org/generator/turtle_sim/` (`sync_from_turtle_sim.py`) and
`check_params_sync.py` asserts every generator's shared-input default against it in
`npm run lint`. So a release here is propagated by: `python3 build/build.py`, then in
hopeTurtles.org `python3 generator/sync_from_turtle_sim.py --turtle-sim
/home/russs/Repositories/PycharmProjects/turtle_sim && python3
generator/check_params_sync.py`, then a human review of `derive_dimensions()` against the
vendored bundles. S-5b (generators loading defaults from the snapshot) and S-6 remain.

## 20. Turtle_Sim — buoyancy workbench (v6.6.0, first milestone)

A local Python app for flotation, trim and stability, driven by this CAD. Plan:
`docs/sim_roadmap.md`. How to operate it and its current model limits: `sim/README.md`.
Physical survey: `docs/buoyancy_measurements.md`. Scope today is **calm-water hydrostatics
only** in the workbench, plus a **first stage-3 sailing model** (surge/sway/yaw on the fixed
float pose, placeholder coefficients in `physics/hydrodynamics.yaml`, scenarios in
`sim/scenarios/`; see `sim/README.md`). Its speeds and turn rates are uncalibrated: never
report them as predictions of the real turtle. Note that `sim/turtle_sim/geometry.py` is part
of the CAD fingerprint, so editing it makes every export stale. Next: stage 4,
importing real water-trial logs from **Turtle Wrangler** to calibrate and validate forces;
stage 5, a thin TurtleOS adapter (GNSS, heading, AS5600, servo only) for running the
navigation controller in the loop. Neither is built yet. Waves, dynamic capsize and slosh
come later. **Luff detection is out of the sim's scope.** It is tested on real turtles via
Wrangler, and the sim may only consume its recorded results. Do not emulate INA219, RTC or
environmental sensors unless a specific question needs them.

**UI since 2026-12-22:** the app is titled **Turtle Sim** and has two full-width tabs,
**Buoyancy Workbench** and **Journey Sim**, in a sticky row (`#control-header_row`) with
the status line and a gear that opens the active tab's drawer (Components & measurements /
Journey timing). Journey stage M2 is built: launch sites (`sim/geo/launch_sites.yaml`),
the Gaza segment and destinations (`sim/geo/coast_segments.geojson`), `start_time_utc`
(recorded only) and the voyage verdict (`core/voyage.py`). The Buoyancy tab's **Compare
Real World Flotation** panel is a placeholder; roadmap stage 2.5 plans it, including new
port/starboard bottle-bottom ruler labels.

| Path | Role |
| --- | --- |
| `sim/turtle_sim/core/` | Engine (`hydrostatics.py`), independent of HTTP. Manifold unions displacement; Trimesh mass properties; SciPy force/moment balance |
| `sim/turtle_sim/api/app.py` | FastAPI app (`/api/geometry`, `/api/config`, `/api/solve`, `/api/jobs/{id}` …); jobs run in a separate process |
| `sim/turtle_sim/geometry.py`, `config.py` | Component list / CAD fingerprint / mesh loading; measurement config |
| `sim/web/` | Browser UI + vendored Three.js 0.180.0 (works offline) |
| `sim/tests/` | `pytest` suite (hydrostatics against reference shapes, API, measurements, fin exports) + optional Playwright `browser_smoke.py` |
| `physics/components.yaml` | Distributed measurement template. Unknowns stay **null**. Never fill it with guessed masses |
| `build/export_sim.py` | Renders installed component meshes + ruler datums from `src/Full_Turtle.scad` into `sim/generated/` (metres; sim axes +X forward, +Y port, +Z up). No Python copy of assembly placements |
| `run_sim.sh` | Launcher → `sim/launch.py`, binds `127.0.0.1:8765` only |
| `sim/geo/`, `sim/tools/make_coastline.py`, `turtle_sim/core/geography.py` | Eastern-Mediterranean coastline (Natural Earth, public domain, ~0.8 km), start-centred projection, landfall stop. Runs start 100 km off Gaza by default. Plan: `docs/med_journey_visualer-roadmap.md` |
| `sim/generated/`, `sim/data/`, `fabrication/` | **Git-ignored.** Exported meshes, the user's personal measurements, and fin DXFs |

Setup and checks, from the repository root:

```bash
python3 -m venv .venv && .venv/bin/pip install -r sim/requirements.txt
./run_sim.sh                                   # --no-browser / --port 8766
.venv/bin/python build/export_sim.py           # CAD -> sim/generated/ (minutes; the UI's "Export CAD" does this)
.venv/bin/python build/export_fin_dxf.py       # fin DXFs -> fabrication/fins/
PYTHONPATH=sim .venv/bin/pytest sim/tests -q
```

Rules:

- **The CAD stays the master geometry.** The sim reads installed placements from
  `src/Full_Turtle.scad` through `build/export_sim.py`. Do not hard-code coordinates in Python.
  Convert mm → m only at the export boundary. A CAD/source fingerprint rejects stale exports,
  so after any geometry change, re-export before you trust a solve.
- **The CAD build stays stdlib-only.** NumPy/SciPy/Trimesh/FastAPI/ezdxf live only in the
  `.venv` (`sim/requirements.txt`, pinned). `build/build.py`, `lint.py`, `test.py` and
  `export_stl.py` must not import them.
- **Measured vs estimated is explicit.** Masses, centres of mass and displacement status come
  from the user's measurements. Keep bottle displacement envelopes separate from loaded mass, and
  never count contained equipment twice. The CAD centre plane (body Z = 0) is a datum, **not** a
  predicted waterline. Water appears only after a successful solve.
- **The fin rulers (section 11) are the calibration datum.** The solver predicts where each
  ruler line meets the water after heave, pitch and roll; trial readings validate the
  volume/moment model and do not replace it. Front and rear readings alone do not establish roll.
  There is no automatic parameter fit.
- Sign conventions: positive roll raises port; positive mathematical pitch lowers the bow; ruler
  values are positive above the bottle centre.
- A passing analytic-shape test or a plausible water view does **not** show the real turtle
  floats as predicted. Report what was solved or measured, nothing more.
- Adding a component the sim should see means updating `COMPONENTS` in
  `sim/turtle_sim/geometry.py`, its export in `build/export_sim.py`, and a null entry in
  `physics/components.yaml`, together.

## 21. Downstream: the turtle_labels inventory bridge

[turtle_labels](https://github.com/h2h-project/turtle_labels), checked out at
`/home/russs/Repositories/WebstormProjects/turtle_labels`, is the design source for the printed and
laser-engraved turtle labels. Label artwork for the wooden parts is laid out on the
**full slat inventory** generated here. The direction of truth is the same as for the
website: `lib/` wins, and the labels repo receives a generated copy.

- **Generator:** `build/export_inventory.py` (stdlib + OpenSCAD). The parts, quantities,
  piece codes (`EJ-LJ1`, `RF-FIN` …) and fills are in its `INVENTORY` table. Each
  wooden part is rendered from `lib/`, laid flat, projected top-down at 1:1 (mm), and every
  physical copy is drawn and captioned. Only through-face holes show. Sails are excluded.
- **Output name carries the master version:** `turtle_sim_full_inventory_<VERSION.json
  version>.svg` (e.g. `turtle_sim_full_inventory_6.6.0.svg`). The version also appears in
  the SVG title, header line and generated-file comment.
- **Here:** written to the repo root. Older `turtle_sim_full_inventory*.svg` files are deleted
  so only the current version remains, as in `stls_v1.2/`.
- **turtle_labels:** the same file is copied to that repo's root. **Older versions there are
  never deleted.** Label artwork may have been built on them, so pruning is the labels
  maintainer's decision. The checkout is found from `--labels-dir`, else `$TURTLE_LABELS_DIR`,
  else `~/Repositories/WebstormProjects/turtle_labels`, else `../turtle_labels`. If none is found, the
  script warns and writes only the local copy. `--no-labels` skips the copy deliberately.
- **Sail frame codes since v8.0.0:** SF-CH, SF-CC, SF-SB, SF-BR keep their codes (new sizes); SF-NB,
  SF-ST and SF-CE are retired (the parts are gone) and **SF-BX** (brace, ×2) is new. Do not reuse
  a retired code for a different part.
- **Control tower code since v8.2.1:** CT-BS (board spacer, ×1). The optional wooden control cap and bottom
  plug (section 7c) are not in the inventory.
- **Piece codes are an interface.** Labels reference them. Renaming or renumbering a code
  in `INVENTORY` breaks existing label artwork, so flag it to the user and don't change one
  silently.
- Nothing is committed in turtle_labels by this repo's tooling. The new file shows up there as
  untracked for its maintainer to commit.
- When to run it: workflow step 9 (section 15).

## 21a. Upstream: turtle_labels artwork engraved on wooden parts (v8.9.0)

The reverse direction of section 21: label artwork owned by turtle_labels is engraved on
turtle_sim parts. turtle_labels wins for the artwork; `lib/` decides where it goes.

- **`build/sync_labels.py`** (stdlib + Inkscape + OpenSCAD). Its `LABELS` table maps an id to
  a master (`hopeturtles_org` → `master/hopeturtles-org.svg`). For each it runs Inkscape
  `--export-text-to-path --export-plain-svg` (masters keep live text, which OpenSCAD's
  `import()` drops; the label fonts must be installed), lets OpenSCAD import and re-export it
  (transforms applied, curves flattened, glyphs unioned), thins points to 0.01 mm and writes
  `lib/labels/<id>.scad`: `lbl_<id>_size()`, `_points()`, `_paths()` and module `lbl_<id>()`,
  in mm at the master's size, centred. Being plain functions, the bundler inlines it, so every
  `scads_v1.2/` download and the website's vendored bundles stay single files.
- **The link:** the generated file records the master's SHA-256 and the script's `FORMAT`.
  `build/build.py` runs the sync first (a hash check when nothing changed), so an edited master
  reaches the slat on the next build; `build.py --check` and `lint.py` fail on a stale label.
  The checkout is found like section 21's (`--labels-dir`, `$TURTLE_LABELS_DIR`,
  `~/Repositories/WebstormProjects/turtle_labels`, `../turtle_labels`). Without one, or without Inkscape,
  the vendored file is used as is.
- Snap Inkscape cannot write to `/tmp` or hidden folders, so the script works in a
  `tmp-labels-*` folder in the repo root and removes it.
- **Touching contours:** glyph outlines touch at single points (serif joins, variable-font
  overlaps). Extruded raw they make a non-closed mesh, and CGAL **silently drops** it from a
  `difference()` (an ERROR line, no cut). The generated module applies `offset(delta = 0.001)`;
  keep it.
- Engraved labels do not change the inventory projection (section 21) or the sim export
  (`show_labels` is ignored when `sim_component` is set).
- **Licence:** the artwork is CC BY-SA 4.0, glyphs from OFL fonts; the generated header says so.
- **Strokes:** OpenSCAD's `import()` ignores `fill:none` and fills a stroked outline solid
  (aid.svg's border swallowed its text). Inkscape's `object-stroke-to-path` runs first
  (`FORMAT` 3), so strokes become filled outlines.
- **Colour:** label cutters are wrapped in `color(p_label_color())` (dark grey) and must sit
  **outside** the part's `wood_color()`: an outer `color()` overrides an inner one, so a cutter
  inside it previews in wood colour. F6/STL carry no colour.
- Current users: the upper head-fin slat (`hopeturtles_org`, section 11a; F6 ~2.4 s) and two
  Ecojoiner Long John ends (`aid`, section 13: the upper flat one over the port bottle, the front
  one facing the bow; F6 0.04 → 0.8 s each).

## 22. Fixed components (`fixed_components/`)

Some printed parts are sized only by a bought-in part, not by the turtle's design: the
OLED module, the AS5600 magnet on the shaft end. A change to the bottle, board, Ecojoiner
or any `p_*()` never changes them, so they stay out of the `lib/` → `src/` → bundle system.
They live in `fixed_components/`, one self-contained `.scad` each (or one folder per part
family), with their own parameter block at the top.

Rules:

- **Not part of the build.** `build/build.py`, `build/lint.py`, `build/test.py`,
  `build/export_stl.py`, `build/params.json`, the website generators (section 19) and the
  slat inventory (section 21) do not see these files. Edit the `.scad` directly; there is no
  generated copy. Export STLs by hand next to the source
  (`openscad -D 'part="…"' -o <name>.stl <file>.scad`).
- **Do not `use`/`include` `lib/` from here.** If a part starts to depend on a turtle
  dimension (a `p_*()` value), it is no longer fixed: move it into `lib/` + `src/components/`.
- **Versioning is per part, in the folder or file name** (`oled_bezel_v1/`), not in
  `VERSION.json`. A new design or concept gets a new folder (`_v1.1`, `_v2`); the old one stays
  until the user retires it. Changes here need no `VERSION.json` bump and no generator sync.
- Keep the CERN-OHL-S-2.0 SPDX line and a header saying what is measured vs read off a
  datasheet/photo, and what has not been printed or fitted.

Current contents:

| Path | Part | Status |
| --- | --- | --- |
| `8. Shaft-Magnet-Holder.scad` (+ `.stl`) | Plug joining a hollow Ø5 tube shaft to the Ø4 × 2 AS5600 diametric magnet. Pocket Ø4.4 (Ø4.1 and Ø4.2 printed too tight), body Ø5.4, 0.2 mm proud of the tube per side (user decision 2026-11-26), 0.5 mm cup wall | Ø4.4 / Ø5.4 version not yet printed |
| `oled_bezel_v1.1/OLED_Bezel_v1.1.scad` (+ `_foundation.stl`, `_facade.stl`) | **Current** two-part bezel, 40 × 38 footprint (PCB + 2 per side; 39 × 37 before 2026-12-15), for the primary display, a 1.3" 128×64 SSD1106 I²C OLED. Caliper-measured 2026-11-26: PCB 36 × 34 × 1.0, four Ø3 holes, 30.5 mm centres in X and 28.5 in Y (user value), PCB + glass 3.0 thick, glass top edge 5.8 below the +Y PCB edge and bottom edge 4.0 above the −Y edge (so 24.2 tall), 4.0 of dark glass below the pixels; glass width 34.5 and active area 29.42 × 14.7 from the seller's table. **Foundation** is **4.5 mm tall in total** (3.5 before 2026-12-15, when the user's first print showed the walls were too shallow) and sits **flush on the mounting surface** (user decision): the walls reach 1 mm past the PCB's back (`back_gap`) to clear the parts there (no spacers, no wire exits; wires go through the surface), a 1.96 mm deep pocket in the underside, 0.5 mm clear of the PCB per side and with **square corners** (0.2 mm and r 0.6 hit the PCB's square corners; do not restore), takes the PCB so the pocket ceiling, not the rim, clamps it, and a glass-sized window opens through it. It frames the glass rather than covering it; its flat top stands 0.5 mm above the glass. Blind underside reliefs (inside the PCB outline) clear the header solder joints and the FPC. Four M2.5 pan-head screws go foundation → PCB → surface, heads on its top (the bottom two heads overhang the glass window and bear on a partial ring). Four male snap pegs (Ø3 × 2.0, slit, 0.05 mm V-bump interference: peg_fit 0.15) stand on the bands above and below the window. **Facade** (3.5 mm, thinned from 6 at the user's request) is a solid frame, flush with the foundation's sides (no overhang, user decision), that covers the glass edges with a 0.5 mm gap and prints flat underside down so its top can curve (1.5 mm outer edge round, 1.2 mm window lip round). Pockets in its underside hide the screw heads, and four female holes with matching V grooves click onto the pegs. Printed on an Ender 3 at 0.16 mm layers. Foundation prints top-up; the PCB-pocket ceiling bridges ~36 mm above and below the window. `part` = `assembly` / `foundation` / `facade` / `print` | First foundation print (2026-12) did not fit over the PCB; the 2026-12-15 fix is **not printed or fitted**. Open conflict: these numbers still put the bottom holes' top edges 0.25 mm under the glass, which is impossible (an echo warns); re-measure the bottom hole-to-glass gap |
| `oled_bezel_v1/OLED_Bezel_v1.scad` (+ STLs) | First two-part concept: a foundation frame around the PCB on corner pads, and a facade whose skirt snaps over it with side V beads, printed face-down | Superseded by v1.1 (user wanted the foundation over the OLED and a solid facade on pegs). Kept for reference |
| `OLED_bezel_beta/` | Earlier one-piece bezel for the previous OLED (PCB 35.28 × 33.53). Hard to print and a poor fit | Superseded by `oled_bezel_v1`; kept for reference |
