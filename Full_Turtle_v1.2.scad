// ==========================================================================
//  GENERATED FILE -- DO NOT EDIT.
//  Produced by build/build.py from src/Full_Turtle.scad
//  Turtle Body version 8.0.0
//  Edit lib/ and src/ instead, then run: python3 build/build.py
// ==========================================================================
/*
  Hope Turtle — Comprehensive Parametric Assembly, revision 11 (self-contained)
  Ecojoiner body, shared bottles, ballast, rear fin, and sail apparatus
  Rear-fin update: complementary half-laps and centered 0.2 mm fit clearance.
  Sine cage: four continuous peaks, two M3 mounts per peak, 6 mm roof.
  License: CERN-OHL-S-2.0

  The bottle specification and wood thickness below are the single source
  of truth for every integrated subsystem.

  Open THIS file directly. No companion SCAD files are required.
  The working standalone control-cap file is not loaded or changed.
*/

// v7.2.0: display resolution, halved for render speed (was $fn 96; printed
// parts used their own 120). Fabrication files come from the component
// bundles, which keep their own (higher) resolution.
$fn = 48;
printed_part_fn = 48;   // cap, cage, control tower in this assembly only

// Use top_sail to inspect the installed bottle and sail apparatus by itself.
// Use core to inspect the remaining turtle without the top apparatus.
sim_component = ""; // empty = ordinary CAD assembly; used by export_sim.py
// Display-only: export_sim.py renders a component again without one detail
// ("no_sails" / "no_panel") to find which faces to colour as that detail.
// Empty (the default) changes nothing.
sim_detail = "";
assembly_view = "full_turtle"; // [full_turtle,top_sail,core]
echo("FULL_TURTLE_V11_SELF_CONTAINED", assembly_view);

// Wooden parts only; bottles, hardware, sails and printed parts keep their colors.
enable_color_coding = true;

// EXPERIMENTAL (v6.7.0): printed U-shaped sand box under the bottom bottle,
// around the yellow ballast fin (lib/sand_ballast.scad). Not seen by the sim.
show_sand_ballast = true;   // sim: rendered alone as sim_component "sand_ballast" / "sand_ballast_fill"

// Water is a visual F5 preview layer, excluded from F6 and mesh exports.
// Units are mm: 2000 x 2000 x 2000 = 8 cubic metres.
show_water = true;
water_cube_size = 2000;
water_transparency = 0.63; // 63% transparent = alpha 0.37; increase for a clearer view.

// Top apparatus controls. Full turtle is self-contained; no companion required.
// Rotates only the cage, axle and connected sail frame. Bottle/cap stay fixed.
// 0 preserves the installed pose; positive = counterclockwise viewed from above.
// This is the input for future animation or control code (for example 360*$t).
cage_rotation_angle = 0; // [0:1:360]
side_batten_height = p_side_batten_h();  // 217 sail battens (v6.1.0: 205 + t); non-sail battens are cage-roof flush
cage_vertical_position = 0;
sail_frame_rotation_angle = 90;
cage_exploded_view = 0;
sail_curve_segments = 90;   // v7.2.0: was 180; sets $fn for the whole sail frame

// Continuous sine cage: shared controls passed to the sail apparatus.
cage_wave_segments = 120;   // v7.2.0: was 240 (and the cage itself ignored it)
cage_valley_wall_height = 10;
cage_peak_extension = 20;
cage_lower_hole_from_tip = 10;
cage_mount_hole_diameter = 3.2;
cage_button_angle = 0; // Local angle; installation adds 90 degrees


// ============================================================================
// CANONICAL HOPE TURTLE BOTTLE
// ============================================================================
// Embedded from hope_turtle_bottle.scad.
// The bottle geometry remains the canonical lightweight transparent model.

/*
    Hope Turtle — Lightweight Parametric Bottle Model v6
    Units: millimetres

    Design goal:
      Efficient visual bottle geometry for scenes containing several bottles.

    bottle_height is TOTAL height including cap.

    Colors:
      Bottle body : cyan, 60% transparent
      Collar      : cyan, 90% opaque
      Cap         : blue

    Shape:
      - Top and bottom transitions use mirrored superellipse dome profiles.
      - dome_power controls how much the shoulders "puff out".
      - Bottle body and cap remain simple solid shapes for fast rendering.
*/

// $fn supplied by Ecojoiner assembly
// ============================================================================
// SHARED USER / FORM VARIABLES — SINGLE SOURCE OF TRUTH
// ============================================================================
//
// These values drive every bottle, the Ecojoiner, ballast, rear fin and sails.
// Do not redefine them elsewhere in this file.

bottle_diameter      = p_bottle_d();  // was a hardcoded 82 literal, disconnected from
                                       // lib/params.scad -- drift surfaced when p_bottle_d()
                                       // moved to 86 (rear-fin/John Y-axis assert failed
                                       // because this file's own Ecojoiner-rectangle copy
                                       // stayed on the old literal while lib-derived values
                                       // picked up 86). Now genuinely single-sourced.
bottle_height        = 305;

cap_diameter         = 31;
cap_height           = 17;

// User-set collar diameter.
// This is intentionally independent of cap diameter.
collar_diameter      = 34;

top_dome_height      = 62;
bottom_dome_height   = 25;


// Shared stock / fin-system variables. Solar-panel W/H/T come from the
// shared contract (lib/params.scad) so the rear fin and the visible panel
// agree; the values are 148 / 223 / 2.5 mm.
fin_board_width       = p_fin_board_w();   // 95 (website "Max board width"); was a literal 93 until v7.8.0
solar_panel_width     = p_solar_panel_w(); // across the red crossbar (local Y)
solar_panel_height    = p_solar_panel_h(); // forward length (local X)
solar_panel_thickness = p_solar_panel_t(); // panel only; wooden stock uses slat_thickness

// TOTAL extra slot width, centered on the mating wooden piece (mm).
rear_half_lap_clearance   = 0.2;
rear_solar_slot_clearance = 0.2;


// ============================================================================
// STANDARD / HARD-CODED BOTTLE VALUES
// ============================================================================

// Dome fullness.
// p = 2 gives a quarter ellipse.
// p > 2 stays broad longer before turning inward.
dome_power = 2.5;

// Bottle neck is always 3 mm smaller than the cap and 5 mm high.
bottle_neck_diameter =
    cap_diameter - 3;

bottle_neck_height =
    5;

// Collar remains visible and 1 mm high.
// Diameter is a USER-SET value from the shared bottle specification above.
collar_height =
    1;

// Slightly narrower footprint at the bottle base.
bottom_base_ratio =
    0.88;

bottom_base_diameter =
    bottle_diameter * bottom_base_ratio;


// ============================================================================
// RENDER QUALITY
// ============================================================================

profile_steps = 16;


// ============================================================================
// DERIVED HEIGHTS
// ============================================================================

straight_body_height =
    bottle_height
    - bottom_dome_height
    - top_dome_height
    - bottle_neck_height
    - collar_height
    - cap_height;

body_z0 =
    bottom_dome_height;

top_dome_z0 =
    body_z0 + straight_body_height;

neck_z0 =
    top_dome_z0 + top_dome_height;

collar_z0 =
    neck_z0 + bottle_neck_height;

cap_z0 =
    collar_z0 + collar_height;


// ============================================================================
// SANITY CHECKS
// ============================================================================

assert(bottle_diameter > 0,
       "Bottle diameter must be positive.");

assert(cap_diameter > 3,
       "Cap diameter must be greater than 3 mm.");

assert(bottle_neck_diameter > 0,
       "Derived bottle-neck diameter must be positive.");

assert(collar_diameter > 0,
       "Derived collar diameter must be positive.");

assert(straight_body_height > 0,
       "Bottle height is too short for the selected dimensions.");

assert(abs((cap_z0 + cap_height) - bottle_height) < 0.001,
       "Bottle component heights do not sum to bottle_height.");


// ============================================================================
// BOTTLE MOCK-UP  (visual reference only; from lib/)
// ============================================================================
// parametric_bottle() and its superellipse domes now come from
// lib/bottle_mockup.scad. Its module args default to lib/params.scad, whose
// values equal the SINGLE SOURCE OF TRUTH block above, so bottle_at_port()
// keeps calling parametric_bottle() with no change.
// [bundle] begin use <../lib/params.scad>
// ==========================================================================
//  Turtle Body -- shared dimension contract
// --------------------------------------------------------------------------
//  The single source of truth for every dimension that more than one
//  subsystem depends on. Values are exposed as zero-argument functions so
//  this file can be pulled in with `use <params.scad>` (which ignores
//  top-level variable assignments) without polluting any namespace.
//
//  lib/ modules take these as DEFAULT argument values:
//      module control_cap(roof_t = p_cap_roof_t(), ...) { ... }
//  so a src/ wrapper can still override one value from its customizer block
//  while every other subsystem keeps the shared number.
//
//  Rules:
//   * one function per concept, canonical name (see CLAUDE.md cross-file table)
//   * derived values are functions of other p_*() functions, never re-typed
//   * mm throughout; names say _d (diameter), _r (radius), _t (thickness),
//     _len / _h (axial), _af (hex across-flats)
//   * do NOT add a bare `x = ...;` here -- bundle.py / lint.py will reject it
// ==========================================================================

// ---- tolerances and render quality --------------------------------------
function p_eps()          = 0.02;   // Boolean overlap / cut-through fudge
function p_fit_clearance() = 0.2;   // wood joint: TOTAL extra slot width, centred on the board
function p_fn_plastic()   = 120;    // printed PLA parts (cap, cage, axle, mold)
function p_fn_wood()      = 96;     // cut wooden parts
function p_fn_curve()     = 180;    // fine profile curves (bottle, sails)

// ---- bottle (the foundation reference) ---------------------------------
function p_bottle_d()        = 84;    // outside diameter (was 86, and 82 before that; other bottle dims held)
function p_bottle_h()        = 305;   // total height incl. ordinary screw cap
function p_bottle_wall_t()   = 0.5;   // modelling assumption, not a measurement
function p_bottle_cap_d()    = 31;    // ordinary screw cap (NOT the control-cap disk)
function p_bottle_cap_h()    = 17;    // ordinary screw cap height (rear-fin / ballast formulas)
function p_collar_d()        = 34;    // bottle collar, independent of cap diameter
function p_top_dome_h()      = 62;
function p_bottom_dome_h()   = 25;
function p_dome_power()      = 2.5;   // superellipse exponent
function p_bottle_neck_h()   = 5;
function p_bottle_collar_h() = 1;
function p_bottle_neck_d()   = p_bottle_cap_d() - 3;   // 28: neck is 3 mm under the cap
function p_bottle_base_ratio() = 0.88; // slightly narrower footprint at the base
function p_bottle_profile_steps() = 16;
// cut bottle (control head): the lower dome is removed and a short socket is
// bored so the control-cap insert slides in. Cut plane sits 5 mm above the
// bottom dome height.
function p_bottle_cut_extra()  = 5;
function p_bottle_cut_height() = p_bottom_dome_h() + p_bottle_cut_extra();   // 30

// nominal bottle interior (still used by the cut-bottle mock-up)
function p_bottle_socket_d() = p_bottle_d() - 2 * p_bottle_wall_t();          // 83 at Ø84

// ---- control tower (v7.1.0; CLAUDE.md s7b) ------------------------
// The control unit is a length of transparent PVC pipe (bought-in, nominal,
// not calipered), not a cut bottle. The control cap closes its top end, the
// control plug its bottom end. Independent of the bottle size.
function p_ctrl_pipe_od()  = 85;
function p_ctrl_pipe_id()  = 81;
function p_ctrl_pipe_len() = 254;   // 10 in cut length; the cap and plug disks add to it

// the cap / plug insert that enters the pipe (was the cut bottle's socket
// until v7.1.0 -- 81 at the Ø84 bottle, 79 at Ø82)
// v7.14.2 (user): cap and plug both Ø79.5 (0.75 mm radial clearance; was 1 -> 79)
function p_insert_shaft_radial_clearance() = 0.75;
function p_insert_shaft_d()  = p_ctrl_pipe_id()
                             - 2 * p_insert_shaft_radial_clearance();          // 79.5

// ---- wooden stock -----------------------------------------------------
function p_wood_t()          = 12;    // shared board / slat thickness
function p_fin_board_w()     = 95;    // shared fin-system stock width = the website form's "Max board width"; v7.8.0: 93 -> 95
function p_screw_side_offset() = 17;  // mounting-hole inset from a John end (was 25 until v4.2.0)

// ---- Ecojoiner port --------------------------------------------------
// A port must swallow the bottle's tapered top (the top dome) plus a seating
// allowance, so its axial length is DERIVED from the bottle, not fixed. This
// is the same rule the HopeTurtles.org generators use
// (port_length = taper_height + port_allowance); until 2026-09-08 lib carried
// the evaluated constant 82 instead, which silently broke the rule for any
// bottle other than the reference one. Ballast and Ecojoiner both read it.
function p_port_allowance()  = 20;                 // seating allowance beyond the dome
function p_port_length()     = p_top_dome_h() + p_port_allowance();   // 62 + 20 = 82
function p_port_height()     = p_bottle_d();       // opening height == bottle diameter (asserted)

// ---- M6 hardware ---------------------------------------------------
function p_m6_clearance_d()  = 6.4;   // M6 clearance hole
function p_m6_bolt_shaft_d() = 6;     // visual placeholder only
function p_m6_bolt_head_d()  = 12;
function p_m6_bolt_head_t()  = 4;

// ---- Ecojoiner bottle clamp: M5 cap screws + acorn nuts (v5.0.0/v5.1.0) --
// Replaces the M6 bolt + 12 mm presser disk. Each John port end carries TWO
// black M5 x 30 socket-head cap screws, stacked across the John height (one
// above, one below the centreline). v5.1.0: no nut -- each screw BITES into
// a 5.2 mm hole in the wood (builder's research; not verified here), so the
// screw itself holds its position and is adjusted with a hex key from
// outside. A black acorn (cap) nut, run fully onto the tip, bears on the
// bottle. Hardware sizes are ISO 4762 / DIN 1587 nominals for visual and
// stack checks only -- measure the hardware you buy.
// Bite-fit hole (was 5.5 clearance in v5.0.0). NOTE it is slightly LARGER
// than the 5 mm nominal major diameter: the hold relies on wood fibre
// springback around the thread, per the builder's own tests -- unverified
// here, and likely to vary with species, moisture and drill quality.
function p_m5_hole_d()           = 5.2;
function p_m5_bolt_d()           = 5;     // visual shank (plain cylinder)
function p_m5_bolt_len()         = 25;    // clamp screw shank under the head (v7.0.0: was 30 -- one
                                          // centred screw reaches 12 mm, not the pair's 16.05)
function p_m5_head_d()           = 8.5;   // ISO 4762 socket head
function p_m5_head_h()           = 5;
function p_m5_acorn_af()         = 8;
function p_m5_acorn_h()          = 10;    // overall, hex base to dome tip
function p_m5_acorn_thread_depth() = 7;   // usable thread before the bolt bottoms
// v7.0.0: ONE clamp screw per John port end, centred across the John height
// (was a pair at +-18 mm). The collar lock below now stops pull-out, so the
// clamp only has to snug the bottle. Every board bolted through a John
// (rear-fin shafts, ballast core slats, head-fin slats) follows: one centred
// clamp hole + one centred lock hole.
//
// LEGACY pair layout -- used ONLY by the experimental lib/pressor.scad until
// the pressor is moved to the single centred screw (deferred, user decision
// 2026-11-22). Nothing else may use it.
function p_eco_screw_edge_inset()  = 12;   // was 10 until v5.2.0
function p_eco_screw_pair_offset() =
    (p_port_height() - 2 * p_wood_t()) / 2 - p_eco_screw_edge_inset();   // 18

// ---- Ecojoiner collar lock (v7.0.0) ----------------------------------------
//  A second M5, centred across each Little/Master John, bites through the
//  John at the bottle's NECK (between the top dome and the Ø34 support ring).
//  Its bare shank stands in front of the ring on both sides of the bottle, so
//  the ring cannot pass back out: a positive stop, not friction. No acorn --
//  an 8 mm acorn cannot enter the 5 mm neck gap, and the bare shank is the pin.
//  Datum: the support ring rests on the outer face of the CROSSING Little John
//  (the next rectangle's board whose Ø34 hole the neck enters). That face is
//  exactly p_port_length() in from this John's outer end (L/2 - rect_y/2 - t/2
//  = PL; asserted in lib/ecojoiner.scad), so the ring's underside is
//  p_port_length() - p_bottle_collar_h() in and the lock axis is centred on
//  the neck below it. NOTE src/Full_Turtle.scad still seats its bottle mock-ups
//  one p_port_height() deep -- equal to p_port_length() only at an 82 mm
//  bottle (2 mm deeper at the 84 default). NOMINAL: p_bottle_neck_h() (5) equals
//  the M5 diameter, so there is no axial margin -- measure a real bottle's gap
//  between ring underside and where the shoulder exceeds the ring diameter.
//  v7.12.0 (user, 2026-12-02): the lock is set from the Little John's top
//  slot instead of centred on the nominal neck. Lock centre -> near slot edge
//  = one board (the crossing Little John the ring rests on) + the collar
//  height ROUNDED UP to 2 + half the M5 bite hole (5.2 / 2 = 2.6, rounding the
//  5 mm shank up) = 16.6 at t = 12, and the total is then rounded UP to a whole
//  millimetre (17) -- the rule, so the mark is always a whole mm. Every step
//  rounds up on purpose: the screw may sit slightly HIGHER than the neck
//  (toward the cap / dome) -- the bottle's natural slope guides it into
//  position as it is turned in -- but it must never land on the support ring.
//  Only the ring side is asserted.
function p_eco_lock_collar_allow() = 2;   // p_bottle_collar_h() (1) rounded up
function p_eco_lock_slot_clear() = ceil(p_wood_t() + p_eco_lock_collar_allow()
                                      + p_m5_hole_d() / 2);               // 17 (16.6 rounded up) lock centre -> slot edge
function p_eco_lock_x() = p_port_length() + p_wood_t()
                        - p_eco_lock_slot_clear();                        // 77 from the John's outer end (was 78.5)
function p_eco_lock_from_clamp() = p_eco_lock_x() - p_screw_side_offset(); // 60 inboard of the clamp screw
function p_eco_lock_bolt_len()   = 55;   // M5 x 55: John 12 + reach to the neck, head ~4.5 mm off the face
function p_eco_lock_tip_gap()    = 0.5;  // tip stops this short of the neck -- a pin, not a clamp on the PET

// ---- pressor (EXPERIMENTAL, v6.6.1; lib/pressor.scad, CLAUDE.md s13a) ----
//  A board block in the port gap between a Little John and the bottle,
//  concave-cut to the bottle radius. The John's M5 pair passes into two
//  plain clearance holes in its back edge and pushes it onto the bottle as
//  the screws are turned in -- replaces the acorn nut. Two per port, one
//  each side of the bottle.
function p_pressor_t()          = 15;    // v6.7.4: pressor board thickness (along the bottle axis);
                                          // its own stock, the Johns stay on p_wood_t() 12
function p_pressor_wrap()       = p_bottle_d() / 4;  // 21: inner edge reaches this far past the
                                                      // bottle's tangent line, toward its axis
function p_pressor_travel()     = 1;     // screw-in travel: gap left at the John face when pressed
function p_pressor_hole_d()     = 6;     // v6.7.4: plain Ø6 clearance hole for the John's M5 screw
                                          // (was a 5.3 x 25.3 pill slot; the Johns keep p_m5_hole_d() 5.2)
function p_pressor_hole_depth() = 8;     // hole depth into the pressor's back edge (v6.6.4: was 10)
function p_pressor_min_wall()   = 3;     // least wood around / beyond a screw hole (asserted)
function p_pressor_end_trim()   = 1.5;   // v6.6.4: taken off EACH end (top/bottom edge) -- the printed
                                          // prototype was 3 mm too long to enter the port

// ---- control cap (large stationary disk; see CLAUDE.md s7) ----------
//  TB-03 resolution: repository 5 mm roof / 2 mm boss is authoritative;
//  the axle (below) is derived to this datum.
function p_cap_disk_d()      = 102;   // control-cap disk (independent of p_bottle_cap_d; was 100, +2 mm)
function p_cap_roof_t()      = 5;     // disk / roof thickness
function p_cap_boss_depth()  = 0;     // extra projection of the centre boss into the hollow cap.
                                       // 0 = no boss, flat cavity ceiling (v6.5.1; was 1.5, before that 2)
function p_cap_boss_d()      = 18;
function p_cap_insert_len()  = 35;    // straight insert shaft length
function p_cap_insert_wall_t() = 4;
function p_cap_entry_chamfer_h()     = 1;
function p_cap_entry_chamfer_delta() = 1;
function p_cap_axle_bore_d() = 6;     // loose: 0.5 mm radial clearance to the Ø5 steel shaft (was 8.7 for Ø8 PLA)
function p_cap_cage_radial_clearance() = 1;   // cap disk -> cage inner wall (radial)
function p_cap_total_h()     = p_cap_roof_t() + p_cap_insert_len();           // 40
function p_cap_bearing_len() = p_cap_roof_t() + p_cap_boss_depth();           // 5 (was 6.5, 7)

// master control cap disk and roof (turtle v1.2, v8.0.0; from the cage-less
// sandbox). The PTFE washer and the flange coupling ride on the disk's outer
// face, so the disk only needs a grip lip past the pipe; the roof is thicker
// to hold the shaft O-ring gland. The PLUG keeps p_cap_roof_t() (5).
function p_cap_master_lip()       = 4;    // disk overhang past the pipe OD (grip to pull it)
function p_cap_master_disk_d()    = p_ctrl_pipe_od() + 2 * p_cap_master_lip();   // 93
function p_cap_master_roof_t()    = 7;    // 5 before v8.0.0
function p_cap_master_oring_gland_from_face() = p_cap_master_roof_t() / 2;       // 3.5: centred in the roof

// master control cap -- the side tabs ("legs"), buttons, USB-C hole and
// band groove of the production cap (src/components/Control_Tower_Cap.scad),
// lifted here in v7.1.0 so the cap, the control tower's circuit boards
// and the full turtle read one definition. See control_cap_master().
function p_cap_tab_width()        = 22;   // tangential; the circuit boards sandwich it
function p_cap_tab_wall_inset()   = 6;
function p_cap_tab_overhang()     = 28;   // past the insert lip
function p_cap_tab_fillet()       = 4;
function p_cap_tab_taper_gain()   = 6;
function p_cap_tab_taper_start()  = 10;
function p_cap_tab_side_offset()  = 6;    // both legs slid sideways (boards need ~0 -- see s7b)
function p_cap_tab_wire_hole_d()  = 5;
function p_cap_tab_wire_exit()    = 15;

// v7.14.0: the master cap's cavity and legs are copied from the earlier
// printed cap "stls_v1.2/gear_housing/6. ctrl-cap.stl" (measured from the
// mesh, 2026-12-02; within 0.01 mm). All radii are from the cap axis, all
// heights from the insert lip, so the legs sit exactly where they did on
// that cap. Only the legs' outer face differs: it stays flush with this
// cap's Ø79 insert (that cap's insert was Ø81).
// v7.14.1 (user): the master cap's insert grows to Ø79.5 (0.75 mm radial
// clearance to the Ø81 pipe bore; since v7.14.2 the plug matches it -- both
// are p_insert_shaft_d())
// and its cavity is Ø72.5, so the wall is 3.5 and >= 2 mm under the O-ring grooves.
function p_cap_master_insert_d()  = p_insert_shaft_d();  // 79.5
function p_cap_master_cavity_d()  = 72.5; // 73 in v7.14.0 (the old cap), 71 before
function p_cap_master_wall_t()    = (p_cap_master_insert_d() - p_cap_master_cavity_d()) / 2;  // 3.5
function p_cap_leg_style()        = "channel"; // "channel" (old cap) | "solid" (v7.1.0-v7.13.1)
function p_cap_leg_inner_r()      = 28.25; // the legs' flat inner face, from the axis
function p_cap_leg_groove_d()     = 17;    // open wire groove down each leg's inner face,
                                           // centred on the leg, axis on the inner face plane
function p_cap_leg_land_r()       = 34;    // the legs' walls inside the cavity (revolved)
// cut-back of the leg walls past the lip, revolved about the cap axis:
// an R6 arc peaking at r 36 six mm past the lip (clears the boards' top
// M3 screws, 7 mm past the lip), then two straight tapers to the inner face.
function p_cap_leg_relief_r()     = 6;
function p_cap_leg_relief_crest_r() = 36;
function p_cap_leg_relief_crest_h() = 6;
function p_cap_leg_relief_arc_end_h() = 7.62;
function p_cap_leg_relief_taper()  = [[13.90, 32.71], [20.15, 28.25]];  // [h past the lip, r]
function p_cap_button_d()         = 16.5;
function p_cap_button_center_r()  = 23.2; // true cap centre -> button centre
function p_cap_button_offset()    = 6;    // both buttons slid off the axis line
function p_cap_usbc_d()           = 11;

// ---- control tower pipe seal: standard O-rings (v7.4.0, turtle v1.1) ----
// The control tower is a true cylinder (PVC pipe, bore p_ctrl_pipe_id()),
// so the master cap insert seals with two O-rings and the control plug with
// one (v7.5.0; both replaced wide silicone band grooves): 74 ID x 3 CS (80 OD),
// bought-in NBR/EPDM 70 Shore A or cast in silicone (lib/silicone_ring_mold.scad), in rectangular grooves -- a static radial (piston)
// seal. The groove ROOT is set by the pipe bore and the squeeze, NOT by the
// insert diameter: root = bore - 2 x CS x (1 - squeeze). The insert OD only
// sets how deep the groove is cut (1.4 mm at Ø79). Rule-of-thumb sizing
// (15-25 % static squeeze, 1-5 % ID stretch, width ~1.3 x CS); the pipe ID
// is nominal, not calipered, and the seal is NOT built or tested.
function p_cap_seal_oring_id()      = 74;   // pipe-seal O-ring inside diameter
function p_cap_seal_oring_cs()      = 3;    // pipe-seal O-ring cross-section
function p_cap_seal_squeeze()       = 0.25; // radial squeeze fraction in the pipe bore (v7.14.1; was 0.20 -> root 76.2)
function p_cap_seal_groove_count()  = 2;
function p_cap_seal_groove_w()      = 4;    // axial groove width (~1.33 x CS)
function p_cap_seal_groove_chamfer() = 0.4; // 45-deg break on both outer groove edges (v7.7.1)
function p_cap_seal_groove1_z()     = 12;   // groove centre from the insert shoulder
function p_cap_seal_groove2_z()     = 25;   // groove centre from the insert shoulder
function p_plug_seal_groove_z()     = 8;    // control plug's ONE groove, centre from its shoulder
                                            // (mid straight insert: 17 - 1 chamfer = 16)
function p_cap_seal_groove_root_d() = p_ctrl_pipe_id()
                                    - 2 * p_cap_seal_oring_cs() * (1 - p_cap_seal_squeeze()); // 76.5
function p_cap_seal_groove_depth()  = (p_insert_shaft_d() - p_cap_seal_groove_root_d()) / 2;  // 1.5 (plug, Ø79.5)
function p_cap_master_seal_groove_depth() = (p_cap_master_insert_d() - p_cap_seal_groove_root_d()) / 2;  // 1.5 (master cap, Ø79.5)
function p_cap_master_groove_min_wall() = 2;  // insert wall left under each O-ring groove (user minimum)
function p_cap_seal_oring_stretch() = p_cap_seal_groove_root_d() / p_cap_seal_oring_id() - 1; // 0.034

// buttons (through both cap and cage)
function p_button_upper_d()  = 17;    // clearance hole in the cap
function p_button_axis()     = "y";   // "x" or "y"
function p_button_radius()   = 25;    // radial position of the two button centres (50 mm apart;
                                       // was 24 / 48 mm -- shared with the cage's matching bore)

// ---- silicone seal grooves + rings (CLAUDE.md s8) ------------------
function p_seal_groove_count()      = 2;
function p_seal_groove_axial_h()    = 2.7; // groove height (was 3.5; retuned to just clear
                                            // the 2.6 mm ring axial thickness below, 0.1 mm margin)
function p_seal_groove_radial_depth() = 2; // groove depth
function p_seal_groove1_from_shoulder() = 12;  // groove centre, measured from the insert SHOULDER
function p_seal_groove2_from_shoulder() = 25;
function p_seal_ring_axial_t()      = 2.6;  // cast ring thickness (was 3)
function p_seal_ring_radial_w()     = 10;   // cast ring radial width (was 5; doubled). NOT validated.
function p_seal_ring_elasticity_reduction() = 0.25;
    // Cast the ring's inner diameter this fraction SMALLER than the groove
    // root it mates to, so real (stretchy) silicone is under tension --
    // and therefore actually grips -- once stretched onto the cap, instead
    // of sitting at a 1:1 as-cast fit. Tweak this here as real silicone
    // behaviour is characterized; NOT validated (see lib/silicone_ring_mold.scad).
function p_seal_groove_root_d() = p_insert_shaft_d()
                                - 2 * p_seal_groove_radial_depth();            // 79 at the 86 mm bottle

// ---- sail shaft: uniform round centre axle (CLAUDE.md s9) ----------
//  Derived to the 5/2 cap datum (TB-03/TB-04). round_inside_cap is measured
//  from the roof underside and INCLUDES the boss -- do not add the boss again.
//  TB-08: the shaft is now one uniform round bar top to bottom -- no hex
//  section. It free-spins in the cap bore (p_cap_axle_bore_d) and passes
//  with a light running clearance through the cage hub bore and the top
//  sail bar's own hole (both p_axle_shaft_hole_d()); it locks to the
//  ROTATING cage with a single M3 set screw through the cage hub
//  (p_cage_setscrew_pilot_d()) rather than a shaped (hex) interference fit.
function p_axle_round_d()        = 5;    // Ø5 steel rod (v6.4.0; was an Ø8 printed PLA shaft)
function p_axle_round_ext()      = 1;    // projection above the cap's outer face
function p_axle_round_inside_cap() = p_cap_insert_len() - 5;  // 30: roof underside to round end (incl. boss)
function p_axle_round_len()      = p_axle_round_inside_cap() + p_cap_roof_t() + p_axle_round_ext();  // 36
function p_axle_upper_len()      = 23;   // continues up through the cage hub + sail bar (was the hex length)
function p_axle_total_len()      = p_axle_upper_len() + p_axle_round_len();
// v8.0.0 (turtle v1.2): one 100 mm Ø5 rod, referenced to the master cap's
// outer face: its top stands p_axle_top_above_cap() above it (through the
// flange coupling's hub into the connector). The round_* / upper_len values
// above are the v1.1 cage-era axle; only the retired cage and the plain
// v1 control_cap() still read them.
function p_axle_len()            = 100;  // cut length (the 10 cm trial axle)
function p_axle_top_above_cap()  = 20;   // axle tip above the master cap's outer face
function p_axle_shaft_clearance() = 0.4; // snug fit, diametral (was 0.2 on the Ø8 shaft): any hole the shaft passes
                                          // (but does not bear in) is p_axle_round_d() + this
function p_axle_shaft_hole_d()   = p_axle_round_d() + p_axle_shaft_clearance();  // 5.4 (cage hub bore)
function p_magnet_d()            = 3;    // AS5600 sensing magnet recess
function p_magnet_t()            = 1;

// ---- axle rotary shaft O-ring (waterproofs the axle bore; cast in the mold) ----
//  A round-section O-ring seated in a gland in the control-cap bore, sealing
//  against the spinning round section of the axle. ID is tied to the shaft.
//  v8.0.0: a bought NBR 5 ID x 1.5 CS ring (8 OD), ~10 % squeeze, ~65 % gland
//  fill (was a cast 5 x 2).
function p_axle_oring_cs()     = 1.5;                                   // cross-section (2.0 before v8.0.0)
function p_axle_oring_id()     = p_axle_round_d();                      // 5 -- hugs the shaft
function p_axle_oring_od()     = p_axle_oring_id() + 2 * p_axle_oring_cs();          // 9
function p_axle_oring_mean_r() = (p_axle_oring_id() + p_axle_oring_cs()) / 2;        // 3.5
//  gland cut into the cap bore for it
function p_cap_oring_squeeze()      = 0.15;  // radial squeeze on the seal (0.25 before v8.0.0)
function p_cap_oring_gland_od()     = p_axle_oring_od() - 2 * p_cap_oring_squeeze(); // 7.7 (8.5 before v8.0.0)
function p_cap_oring_gland_w()      = 2.0;                                           // axial (2.6 before v8.0.0)
function p_cap_oring_gland_from_face() = p_cap_bearing_len() / 2; // gland centre, from the cap outer face, along the bore
                                         // (2.5 = mid-roof since the boss went in v6.5.1; was 3.5)

// ---- axle hardware on the master cap (turtle v1.2, v8.0.0) ---------------
// Bought parts. Typical listing sizes -- MEASURE YOURS before cutting wood.
// A 5 mm rigid FLANGE COUPLING grips the axle with its own M3 set screw; its
// hub points up into a bore in the crossbar connector's underside and four
// M3 come down through the connector into the flange. The flange's underside
// rides on a PTFE washer on the cap face and carries the frame. A plain 5 mm
// set-screw collar under the cap roof stops the axle lifting out.
function p_flange_d()            = 22;    // flange diameter
function p_flange_t()            = 3;     // flange thickness
function p_flange_hub_d()        = 10;
function p_flange_hub_h()        = 9;     // hub above the flange's top face (total 12)
function p_flange_hub_screw_z()  = 4.5;   // hub set screw, above the flange's top face
function p_flange_hole_pcd()     = 16;    // the four M3 holes' pitch circle
function p_flange_screw_len()    = 14;    // M3 x 14: 12 of connector + 2 of flange
function p_flange_hub_bore_clear() = 0.25; // radial, connector bore around the hub
function p_flange_hub_key_hole_d() = 4;   // side access in the connector for the hub set screw's hex key
function p_ptfe_washer_id()      = 5;
function p_ptfe_washer_od()      = 22;    // covers the flange underside
function p_ptfe_washer_t()       = 1;
function p_lower_collar_od()     = 10;
function p_lower_collar_h()      = 7;
function p_lower_collar_gap()    = 0.5;   // end float between the collar and the roof underside

// ---- Hugger: anti-wobble ring around the control tower (turtle v1.2) ------
// A printed ring that turns with the sails, a running fit around the
// stationary pipe, hanging UNDER the two bottom sail rails. Four identical
// chamfered lugs at 90 deg joined by straight webs; one M3 per lug goes down
// through the rail and the lug into a nut in a hex pocket in the lug's
// underside. The bore is lined with one strip of UHMW-PE tape in a shallow
// groove; the tape is what touches the pipe.
function p_hugger_id()           = 90;    // bore (2.5 mm radial to the Ø85 pipe before the tape)
function p_hugger_wall()         = 4;     // ring wall (OD 98)
function p_hugger_h()            = 20;    // band height
function p_hugger_lug_gap()      = 1;     // lug end -> sail batten inner face
function p_hugger_lug_chamfer()  = 3;     // 45 deg plan chamfer on each lug's outer corners
function p_hugger_web_h()        = 4;     // the webs joining the lugs: a plate at the band's underside
function p_hugger_tape_t()       = 0.28;  // UHMW tape, adhesive included (seller's figure, not measured)
function p_hugger_tape_w()       = 9.5;
function p_hugger_tape_groove_w() = 10;   // tape + 0.25 per side
function p_hugger_tape_groove_d() = 0.2;  // the tape stands proud of the bore by tape_t - this
function p_hugger_bolt_d()       = 3;     // M3, one per lug, through the rail and the lug
function p_hugger_bolt_len()     = 30;    // M3 x 30, head + washer on the rail top
function p_hugger_bolt_hole()    = 3.4;   // clearance through the printed lug
function p_hugger_bolt_washer()  = 0.5;
function p_hugger_nut_af()       = 5.5;   // M3 hex nut
function p_hugger_nut_t()        = 2.4;
function p_hugger_nut_fit()      = 0.3;   // pocket = nut AF + this
function p_hugger_eco_clearance() = 3;    // Hugger underside above the Ecojoiner's top face
function p_hugger_r_out()        = p_hugger_id() / 2 + p_hugger_wall();   // 49

// ---- rotating control cage (CLAUDE.md s6) -- RETIRED in v8.0.0 -----------
// Turtle v1.2 has no cage. lib/control_cage.scad still builds from these,
// but nothing in the turtle reads them; do not use them in new geometry.
function p_cage_wall_t()     = 6.5;   // radial wall thickness
function p_cage_roof_t()     = 4;     // roof / surface plate thickness
function p_cage_inner_d()    = p_cap_disk_d() + 2 * p_cap_cage_radial_clearance();   // 102
function p_cage_outer_d()    = p_cage_inner_d() + 2 * p_cage_wall_t();               // 115
function p_cage_skirt_depth()   = 44;   // roof underside to the ORIGINAL skirt rim
function p_cage_peak_extension() = 20;  // crest extends this far past the original rim
function p_cage_valley_wall_h()  = 10;  // minimum wall depth between mounts
function p_cage_total_h()    = p_cage_skirt_depth() + p_cage_roof_t();              // 48 (native)
function p_cage_notch_count()   = 4;
function p_cage_notch_w()    = 22.5;  // batten groove width
function p_cage_notch_depth() = 3.7;
function p_cage_wave_segments() = 240;
function p_cage_hub_d()      = 29;
function p_cage_pocket_d()   = 26;    // top clip pocket (control_cage top_pocket, OFF by default)
function p_cage_pocket_depth() = 4;   //   "        "     "
// TB-08: hex bore replaced by a plain round bore (p_axle_shaft_hole_d(),
// shared with the sail bar) + a radial M3 set screw that locks the cage to
// the shaft -- see p_cage_setscrew_*() below.
function p_cage_bearing_d()  = 9;     // hemispherical bearing bump
function p_cage_bearing_count() = 8;
function p_cage_bearing_pcd() = p_cap_disk_d() - p_cage_bearing_d() + 0.5;          // 91.5
function p_cage_top_hole_d() = 18;    // button / access hole through the roof (v6.5.2: back to 18 from 22;
                                       // the 22 opened onto the hub for set-screw access, off since v6.0.0)
function p_cage_mount_hole_d() = 3.2; // two M3 clearance holes per batten / groove
function p_cage_mount_pitch()  = 32;  // vertical pitch of the pair
function p_cage_lower_hole_from_tip() = 10;
// Single radial M3 set (grub) screw through the hub wall, pressing on the
// shaft to lock cage <-> shaft rotation (TB-08). Self-tapping into the
// printed PLA hub -- not a clearance hole for a separate nut, unlike the
// batten/mount M3 holes above. Pilot diameter is an untested starting
// point (typical M3-into-rigid-plastic self-tap pilots run 2.5-2.8 mm) --
// verify real thread engagement and tapping torque before relying on it.
function p_cage_setscrew_pilot_d() = 2.5;
// v6.0.0: the hub set screw (and its access recess) is switched OFF -- the
// M3 in the sail crossbar connector now clamps the shaft. Kept, not deleted,
// so it can be turned back on.
function p_cage_setscrew_enabled() = false;
// Flat-floored access recess around the set screw, cut into the hub face the
// roof button opening uncovers, running the hub's full height (roof top down
// through the hub bottom). Width is tangential, depth is radial (inward from
// the opening's inner edge).
function p_cage_setscrew_recess_w()     = 5;
function p_cage_setscrew_recess_depth() = 3;
// Set-screw angle is no longer a separate parameter: control_cage() aims it
// at the centre of the roof button opening (button_angle) so a hex key can
// reach it through that opening.
// 45-deg outward chamfer on the roof-top outer edge (0 = sharp). The cage
// prints roof-face-down, so this bevel flares OUT from the bed and stays
// printable; it runs the full perimeter, batten grooves included. See
// lib/control_cage.scad.
function p_cage_roof_bevel() = 3;

// ---- sail apparatus (CLAUDE.md s10) ---------------------------
// SAIL battens. v6.0.0: the upper notch holds two stacked layers (connector
// below, crossbar half above), so the batten grew by the extra layer: 205 +
// 2t (229) at first, trimmed back by t to 205 + t (217) in v6.1.0 so 15 mm of
// batten stands above the notch again. Batten bottom, cage M3 holes and the
// lower rails do not move. The NON-sail battens are shorter: their top is
// flush with the cage roof top (derived in lib/sail_frame.scad, 178 mm).
function p_side_batten_h()   = 205 + p_wood_t();       // 217
function p_side_batten_w()   = 20;
// v6.5.0: battens are cut from the same board as every other slat (were a
// separate 20 x 10 stock), so their radial thickness -- and every slot that
// takes a batten -- is the board thickness.
function p_side_batten_radial_t() = p_wood_t();     // 12 (was 10)
// Top crossbar span, tip to tip: 6 x bottle_d (504). v6.1.0 briefly made each
// half a head-fin-slat length (span 843.6); v6.2.0 reverted it -- the sails
// came out too big. The halves are derived from this span.
function p_top_crossbar_len() = 6 * p_bottle_d();   // 504 (halves 212.2 each)
function p_top_crossbar_w()  = 22;
function p_top_crossbar_t()  = p_wood_t();          // 12
// v6.0.0: the top crossbar is split into a LEFT and RIGHT half plus a
// centre "sail crossbar connector". The connector lies on the cage roof and
// spans between the two sail battens; each half lies on top of it and runs
// out to its tip. Both layers half-lap into the same (now 2t tall) sail-batten
// notch, and one M3 per side screws the half down into the connector.
// The shaft passes the connector with generous clearance (no bearing), and an
// M3 self-tapped in from the connector's side face clamps it, locking frame,
// cage and shaft together (replaces the cage hub set screw).
function p_sail_connector_axle_hole_d()  = 6;     // Ø5 steel shaft, 0.5 mm radial clearance (v6.4.0; was 9 for the Ø8 shaft)
function p_sail_m3_pilot_d()             = 2.8;   // self-tap pilot: clamp screw + the half-to-connector screws
function p_sail_m3_clear_d()             = 3.2;   // M3 clearance through wood (was p_cage_mount_hole_d())
function p_sail_connector_overhang()     = 15;    // connector past each sail batten's outer face
function p_sail_bar_half_inboard()       = 15;    // each half runs this far inboard of its batten
function p_bottom_rail_len() = 3 * p_bottle_d() + p_wood_t();   // 264 (v6.3.0: +t; 252 in v6.2.0, 360 in v6.1.0)
function p_bottom_rail_bottle_clearance() = 1;
function p_sail_rail_color()  = [0.56, 0.39, 0.39]; // brown (top AND bottom rails)
function p_c_piece_color()    = [1.0, 0.52, 0.20];  // orange, retained

// ---- cage-less sail frame (turtle v1.2, v8.0.0; CLAUDE.md s10) ------------
// No cage: the crossbar connector sits on the flange coupling, the halves
// hang beside the cap disk below it (layers swapped from v1.1), the sail
// battens stand outboard of the halves' tabs and the bottom rails run in to
// the Hugger ring. Radii from the axle; Z in lib/sail_frame.scad's native
// frame (Z = 0 on the master cap's outer face).
function p_sail_half_disk_clear() = 2;    // halves' inner ends -> cap disk edge (radial)
function p_sail_half_tab()       = 20;    // half wood inboard of its batten slot
function p_sail_half_inner_r()   = p_cap_master_disk_d() / 2 + p_sail_half_disk_clear();        // 48.5
function p_sail_batten_r()       = p_sail_half_inner_r() + p_sail_half_tab() + p_wood_t() / 2;   // 74.5
// v1.1 batten radius (set by the cage notch root); kept ONLY so the sail bay
// keeps the v1.1 width: the tips move out with the battens.
function p_sail_v11_batten_r()   = (p_bottle_d() - 1 - 2 + 21 + 2 + 2 * 6.5) / 2 - 3.7 + p_wood_t() / 2;   // 60.8
function p_sail_tip_shift()      = p_sail_batten_r() - p_sail_v11_batten_r();                  // 13.7
function p_sail_half_tip_r()     = p_top_crossbar_len() / 2 + p_sail_tip_shift();              // 265.7
function p_sail_rail_tip_r()     = p_bottle_d() / 2 + p_bottom_rail_bottle_clearance()
                                   + p_bottom_rail_len() + p_sail_tip_shift();                 // 320.7
function p_sail_rail_inner_r()   = p_hugger_r_out();                                          // 49: to the Hugger ring
function p_sail_batten_top_margin() = 15;  // sail batten above the crossbar notch
function p_sail_connector_gap()  = p_ptfe_washer_t() + p_flange_t();   // 4: cap face -> connector underside
// 45 deg corner braces (rail top -> sail batten outer face), one per side
function p_sail_brace_leg()      = 30;    // corner -> the brace's INNER edge, along rail / batten
function p_sail_brace_w()        = 22;    // across the brace, in the sail plane
function p_sail_brace_screw_len() = 20;   // M3 x 20, one at each end, square to the joint
function p_sail_brace_cb_d()     = 6.5;   // counterbore for the pan head
function p_sail_brace_cb_floor() = 4;     // counterbore floor below the 45 deg face, on the screw axis
// screw eyes in the rail / half END faces, cord tied tight between them
function p_sail_eye_wire_d()     = 3;
function p_sail_eye_id()         = 8;
function p_sail_eye_shank()      = 15;    // into the end grain (glue it)
function p_sail_eye_neck()       = 2;
function p_sail_eye_pilot_d()    = 2;
function p_sail_line_d()         = 2;     // the cord (display)
// M3 joint screws
function p_sail_rb_screw_len()   = 20;    // rail -> batten, along Y through the rail's solid half
function p_sail_bl_screw_len()   = 25;    // batten -> Hugger lug, radial
function p_sail_bl_screw_y()     = 6;     // off the lug centre line (the lug's vertical M3 is on it)
function p_sail_hc_screw_len()   = 20;    // half -> connector, head under the half
function p_sail_tb_screw_len()   = 35;    // top bars -> batten, down through connector + half
function p_sail_tb_screw_y()     = -5;    // +X side, centre of the bars' kept half in the notch
function p_sail_m3_pilot_pla()   = 2.5;   // M3 pilot in printed PLA
function p_sail_screw_min_gap()  = 1.5;   // wood / plastic left between any two screw shanks

// ---- rear fin + solar support (CLAUDE.md s11) ----------------
function p_solar_panel_w() = 148;
function p_solar_panel_h() = 220;   // v7.12.0: was 223 (user, 2026-12-02)
function p_solar_panel_t() = 2;      // real panel, independent of wood thickness (v7.12.0: was 2.5)
// The green shafts overlap the yellow fin over X = 0..p_rear_shaft_rear_x()
// (the half-lap zone, 84 mm). v5.3.0: the bottle base must ABUT the fin's
// front edge (X = 0) so the fin holds the bottle in its port -- previously
// the full turtle seated the bottle base at the shafts' rear end, putting the
// first 84 mm of the fin inside the bottle. The shaft front (and its John
// hole pair) stays where it was, so the shafts grow by exactly that overlap:
//   334 (old approved formula) + 84 = 418.
// v5.7.0: the yellow fin is exactly one board wide (it was board + a 15 mm
// "rear tab", 108 mm -- wider than the 93 mm board it is cut from), so the
// overlap is board width - 2t: 84 -> 69, shaft 418 -> 403, half-lap 42 -> 34.5.
function p_rear_shaft_rear_x() = p_fin_board_w() - 2 * p_wood_t();             // 69
function p_rear_shaft_len() = p_bottle_h()
                            + (2/3) * (p_fin_board_w() - 2 * p_wood_t())
                            - p_bottle_cap_h()
                            + p_rear_shaft_rear_x();                            // 403 (418 v5.3.0-v5.6.0)
function p_rear_half_lap_engagement() = p_rear_shaft_rear_x() / 2;  // 34.5 green/yellow interlock depth
// v5.4.0: the green shaft is as wide as the Ecojoiner John it bolts flush
// against (John height = port height - 2 x stock), so their edges and M5 pair
// line up. Was a fixed 59 -- 1 mm narrower than the 60 mm John, and the M5
// pair (centred on it) sat 11.5 mm in from its edges instead of 12.
function p_rear_shaft_width()   = p_port_height() - 2 * p_wood_t();            // 60
// TB-07: the green-slat mounting hole follows the mating Ecojoiner John, not a
// fixed 50 mm. Derived from the install transform; the john_length/2 terms
// cancel, leaving a pure function of the shared contract (= 113 at defaults).
// v5.3.0: the install now seats the bottle base at fin X = 0 (not at the
// shaft rear, X = p_rear_shaft_rear_x()), so that overlap is subtracted back
// out -- the hole stays 113 mm from the (unmoved) shaft front.
function p_rear_shaft_hole_from_front() =
    p_rear_shaft_len() - p_rear_shaft_rear_x() - p_screw_side_offset()
    - p_bottle_h() + p_bottle_cap_h() + p_port_height();

// ---- solar holder + panel mount (v7.3.0; full board tall v7.8.0; centre-mount v7.9.0)
// The red solar crossbar is one full board tall, p_solar_holder_h() =
// p_fin_board_w() (95; 3t = 36 before v7.8.0), lifting the panel 59 mm off
// the body. The yellow fin's top follows so it stays in the panel plane.
// v7.9.0: the panel is CENTRED on the red crossbar (no front holder, no
// corner screws). It hangs on its own two mounting holes -- one M3 hole at the
// middle of each long (223 mm) side, 5 mm in from the edge (user-measured
// 2026-12-02) -- which lie on one line across the panel, 138 mm apart, right
// over the 148 mm crossbar. Two M3s go down through them into Ø2.8 pilots in
// the crossbar's top edge. Not built or tested: an M3 into a 12 mm board edge
// 5 mm from its end grain may split it; the panel's fore/aft balance on one
// slat and its windage are unverified.
// v7.10.3: 10 mm less than the board width (user: fin + T 1 cm lower); the
// panel and the fin top drop 10, the shafts do not move.
function p_solar_holder_h()        = p_fin_board_w() - 10;                // 85
function p_solar_panel_hole_inset() = 5;    // panel hole centre in from the long edge (measured)
function p_solar_m3_pilot_d()      = p_sail_m3_pilot_d();     // 2.8 in the crossbar's top edge
// M3 length: panel + 3/4 t of bite, rounded UP to 4 mm (12 at defaults).
// v7.10.3: was panel + t (16); the band-end 45 deg cuts leave too little wood
// under a 16 mm screw 5 mm from the crossbar end.
function p_solar_panel_screw_len() = ceil((p_solar_panel_t() + 0.75 * p_wood_t()) / 4) * 4;
// v7.10.0: the panel tilts (v7.13.0: rear edge lowest, p_solar_panel_tilt_dir()) so rain runs off -- water pooled on the flat textured panel. The
// yellow fin's top and the red crossbar's top edge are cut to the panel
// plane; the screws stay square to the panel. 10 deg is the usual minimum
// for rain shedding; 15 chosen (user, 2026-12-02) because single drops pin on
// a textured surface and salt builds up. Not tested: check runoff with a
// spray bottle on the real panel and adjust.
function p_solar_panel_tilt()      = 15;    // degrees from horizontal
// v7.13.0: WHICH edge is lowest (user, 2026-12-02). Tilted front-down
// (v7.10.0-v7.12.2) the panel faced the body, where the sails shade it, so
// it now tilts the other way: -1 = its REAR edge (away from the body,
// rear-local +X) lowest, facing away from the sails; +1 = the front edge
// (toward the body, -X) lowest, as before.
function p_solar_panel_tilt_dir()  = -1;
// v7.10.2: the red crossbar is a T ("dual L", user 2026-12-02) to cut its
// wind profile: a full-length band p_solar_holder_band_h() deep under the
// panel, and a central stem down to the bottom, p_solar_holder_stem_margin()
// wide beside each fin-slot wall. Square (right-angle) cuts. (v7.10.1 cut
// the sides at an angle with a t margin; the 1.5t bottom chamfers before.)
function p_solar_holder_band_h()       = 2 * p_wood_t();   // 24
function p_solar_holder_stem_margin()  = 2 * p_wood_t();   // 24
// v7.10.3: 45 deg cut off each band arm's outer bottom corner, legs one board
// thickness; and a radius in the two stem/band inside corners (drill a Ø2r
// hole tangent to both edges, then saw to it) so they do not start a split.
function p_solar_holder_end_cut()      = p_wood_t();       // 12
function p_solar_holder_corner_r()     = p_wood_t() / 2;   // 6 (Ø12 drill)

// ---- head fin: front fin (v5.8.0; triangle since v6.3.0; tested + kept v7.3.0) ---
// The rear fin's mirror on the front (-X / physical 9 o'clock) port: two
// flat slats above and below the front bottle bolt to the same Little John
// M5 pairs and run the length of the bottle; a vertical triangular fin
// half-laps into their outer ends and abuts the bottle base. Not built or
// tested. See lib/head_fin.scad.
//  * fin width (forward, along the bottle axis) = the widest board, so the
//    fin is cut across one board (its height runs along the board's length)
//  * the slats reach exactly as far into the Ecojoiner as the rear shafts,
//    so their M5 pair lands at the same distance from the slat front
function p_head_fin_w()       = p_fin_board_w();                         // 93
function p_head_fin_h()       = p_bottle_d() + 6 * p_wood_t();           // 156: 2t of fin beyond each slat
function p_head_slat_overlap() = 4 * p_wood_t();                         // 48: slat run into the fin
// v6.3.1 profile (v6.3.0 had the slope the other way): the TOP edge runs
// out only to this X (where the slats end); the leading edge slopes down and
// FORWARD from there to a vertical flat "toe" at the full fin width, which
// meets the bottom edge. Full width along the BOTTOM edge.
function p_head_fin_heel_x()  = p_head_slat_overlap();                   // 48: top-edge length
function p_head_fin_toe_h()   = 3 * p_wood_t();                          // 36: vertical flat nose at the bottom front (v6.3.4; was 2t)
// v6.3.2: the fin extends DOWN below p_head_fin_h()'s bottom by this much (top
// unchanged), and its new bottom-front corner is set back, giving a raked
// forefoot below the toe flat.
function p_head_fin_drop()    = 3 * p_wood_t();                          // 36
function p_head_fin_forefoot_setback() = p_head_fin_drop();             // 36: = drop -> 45 deg cut (v6.3.3; was 18)
function p_head_half_lap_engagement() = p_head_slat_overlap() / 2;       // 24
function p_head_slat_reach()  = p_rear_shaft_len() - p_rear_shaft_rear_x();   // 334: bottle base -> slat front
function p_head_slat_len()    = p_head_slat_reach() + p_head_slat_overlap();  // 382
function p_head_slat_width()  = p_rear_shaft_width();                    // 60 == John height
function p_head_slat_hole_from_front() = p_rear_shaft_hole_from_front(); // 113: same reach -> same John pair

// ---- ballast attachment (CLAUDE.md s12) ---------------------
function p_ballast_core_w()   = p_port_height() - 2 * p_wood_t();               // 60 == John height
function p_ballast_core_len() = p_bottle_h() - p_bottle_cap_h() + 6 * p_wood_t();  // 360
function p_ballast_slat_gap() = p_port_height();       // clear inner-face gap
function p_ballast_slat_spacing() = p_port_height() + p_wood_t();               // 96
function p_ballast_board_len() = 3.5 * p_bottle_d() + 2 * p_wood_t();   // 318 (v5.5.0: +2t, 3t ends past the foot slots)
function p_ballast_fin_len()   = 3 * p_bottle_d();     // 246
function p_ballast_lock_w()    = 5 * p_wood_t();       // 60

// ---- neutral wood shades (used when enable_color_coding = false) -------
// With the full colour code off, every wooden subsystem still renders in its
// OWN shade of brown so the parts stay visually separable. All are warm browns
// (R > G > B) spaced by lightness. The two large fins share one darker shade so
// they read as a matched pair, distinct from the rest of their own assembly.
function p_wood_shade_sail()     = [0.85, 0.66, 0.47]; // sail frame  (lightest)
function p_wood_shade_rear_fin() = [0.72, 0.50, 0.33]; // rear-fin shafts + solar holder
function p_wood_shade_eco()      = [0.62, 0.44, 0.28]; // Ecojoiner core
function p_wood_shade_ballast()  = [0.52, 0.34, 0.22]; // ballast slats / board / locks
function p_wood_shade_fin()      = [0.40, 0.26, 0.17]; // rear fin + ballast fin, shared (darkest)
// [bundle] end   <../lib/params.scad>
// [bundle] begin use <../lib/bottle_mockup.scad>
// ==========================================================================
//  Turtle Body -- lightweight bottle mock-up  (lib module)
// --------------------------------------------------------------------------
//  A translucent visual reference for the full assembly only. The standalone
//  components never emit a bottle. Dedupes the two parallel bottle models
//  that were in the monolith (canonical + "Buzdagi"). See CLAUDE.md s5.
//
//  Local origin at the base; +Z toward the cap. Profile:
//    bottom dome | straight body | top dome | neck | collar | cap
//  summing to bottle_height.
//
//  Definitions only. Geometry is emitted by parametric_bottle().
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>

function bm_top_superellipse_radius(t, body_r, neck_r, p) =
    neck_r + (body_r - neck_r) * pow(max(0, 1 - pow(t, p)), 1 / p);

function bm_bottom_superellipse_radius(t, base_r, body_r, p) =
    base_r + (body_r - base_r) * pow(max(0, 1 - pow(1 - t, p)), 1 / p);

module bm_top_dome(h, body_d, neck_d, steps, p) {
    body_r = body_d / 2; neck_r = neck_d / 2;
    rotate_extrude(convexity = 4)
        polygon(concat([[0, 0]],
            [for (i = [0 : steps]) let(t = i / steps)
                [bm_top_superellipse_radius(t, body_r, neck_r, p), h * t]],
            [[0, h]]));
}

module bm_bottom_dome(h, base_d, body_d, steps, p) {
    base_r = base_d / 2; body_r = body_d / 2;
    rotate_extrude(convexity = 4)
        polygon(concat([[0, 0]],
            [for (i = [0 : steps]) let(t = i / steps)
                [bm_bottom_superellipse_radius(t, base_r, body_r, p), h * t]],
            [[0, h]]));
}

module parametric_bottle(bottle_d   = p_bottle_d(),
                         bottle_h   = p_bottle_h(),
                         cap_d      = p_bottle_cap_d(),
                         cap_h      = p_bottle_cap_h(),
                         collar_d   = p_collar_d(),
                         collar_h   = p_bottle_collar_h(),
                         neck_d     = p_bottle_neck_d(),
                         neck_h     = p_bottle_neck_h(),
                         top_dome_h = p_top_dome_h(),
                         bottom_dome_h = p_bottom_dome_h(),
                         dome_p     = p_dome_power(),
                         base_ratio = p_bottle_base_ratio(),
                         steps      = p_bottle_profile_steps()) {
    straight_h = bottle_h - bottom_dome_h - top_dome_h - neck_h - collar_h - cap_h;
    body_z0    = bottom_dome_h;
    top_dome_z0 = body_z0 + straight_h;
    neck_z0    = top_dome_z0 + top_dome_h;
    collar_z0  = neck_z0 + neck_h;
    cap_z0     = collar_z0 + collar_h;
    assert(straight_h > 0, "parametric_bottle: profile heights exceed bottle_height.");

    color("cyan", 0.40) union() {
        bm_bottom_dome(bottom_dome_h, bottle_d * base_ratio, bottle_d, steps, dome_p);
        translate([0, 0, body_z0])
            cylinder(h = straight_h, d = bottle_d, $fn = 48);
        translate([0, 0, top_dome_z0])
            bm_top_dome(top_dome_h, bottle_d, neck_d, steps, dome_p);
        translate([0, 0, neck_z0])
            cylinder(h = neck_h, d = neck_d, $fn = 36);
    }
    color([0, 1, 1, 0.90])
        translate([0, 0, collar_z0]) cylinder(h = collar_h, d = collar_d, $fn = 36);
    color("blue")
        translate([0, 0, cap_z0]) cylinder(h = cap_h, d = cap_d, $fn = 36);
}

// The bottle as cut for the control head: full body/collar/cap, less the
// lower dome (removed below `cut_height`) and a short internal socket bore
// (diameter `socket_d`, up `socket_h`) that the cap insert enters. See
// CLAUDE.md s5 / the "buzdagi" bottle. Local origin at the (removed) base.
module cut_bottle(bottle_d   = p_bottle_d(),
                  bottle_h   = p_bottle_h(),
                  cap_d      = p_bottle_cap_d(),
                  cap_h      = p_bottle_cap_h(),
                  collar_d   = p_collar_d(),
                  collar_h   = p_bottle_collar_h(),
                  neck_d     = p_bottle_neck_d(),
                  neck_h     = p_bottle_neck_h(),
                  top_dome_h = p_top_dome_h(),
                  bottom_dome_h = p_bottom_dome_h(),
                  dome_p     = p_dome_power(),
                  base_ratio = p_bottle_base_ratio(),
                  steps      = p_bottle_profile_steps(),
                  cut_height = p_bottle_cut_height(),
                  socket_d   = p_bottle_socket_d(),
                  socket_h   = p_cap_insert_len(),
                  body_color = [0.0, 0.85, 0.95, 0.40],
                  cap_color  = [0.10, 0.32, 0.92]) {
    straight_h  = bottle_h - bottom_dome_h - top_dome_h - neck_h - collar_h - cap_h;
    body_z0     = bottom_dome_h;
    top_dome_z0 = body_z0 + straight_h;
    neck_z0     = top_dome_z0 + top_dome_h;
    collar_z0   = neck_z0 + neck_h;
    cap_z0      = collar_z0 + collar_h;
    e = p_eps();
    assert(straight_h > 0, "cut_bottle: profile heights exceed bottle_height.");
    assert(cut_height >= body_z0, "cut_bottle: cut plane is above the straight body.");

    color(body_color) difference() {
        union() {
            bm_bottom_dome(bottom_dome_h, bottle_d * base_ratio, bottle_d, steps, dome_p);
            translate([0, 0, body_z0]) cylinder(h = straight_h, d = bottle_d, $fn = 48);
            translate([0, 0, top_dome_z0])
                bm_top_dome(top_dome_h, bottle_d, neck_d, steps, dome_p);
            translate([0, 0, neck_z0]) cylinder(h = neck_h, d = neck_d, $fn = 36);
        }
        translate([-bottle_d, -bottle_d, -e])
            cube([2 * bottle_d, 2 * bottle_d, cut_height + e]);
        translate([0, 0, cut_height - e])
            cylinder(h = socket_h + 2 * e, d = socket_d, $fn = 96);
    }
    color([0, 1, 1, 0.90])
        translate([0, 0, collar_z0]) cylinder(h = collar_h, d = collar_d, $fn = 36);
    color(cap_color)
        translate([0, 0, cap_z0]) cylinder(h = cap_h, d = cap_d, $fn = 36);
}
// [bundle] end   <../lib/bottle_mockup.scad>
// [bundle] begin use <../lib/ecojoiner.scad>
// ==========================================================================
//  Turtle Body -- Ecojoiner core frame  (lib module)
// --------------------------------------------------------------------------
//  Three interlocked rectangles of Long + Little Johns, four Final Keys and
//  the M5 bottle hardware. v7.0.0: at each Little/Master John port end, ONE
//  black M5 x 25 clamp screw centred across the John height (was a pair),
//  biting into its 5.2 mm hole, with a black acorn nut on the tip bearing on
//  the bottle; plus ONE M5 x 55 COLLAR-LOCK screw, also centred, further in
//  at the bottle's neck. Its bare shank stands in front of the Ø34 support
//  ring, so with a lock on each side of the bottle the ring cannot pass back
//  out (12 clamp + 12 lock screws in all). v5.0.0 replaced the M6 bolt +
//  12 mm presser disk; v5.1.0 dropped the jam nut and wing head. One of the six Little Johns is
//  a "Master John": identical outline, but its two top slots are cut deeper so
//  it can be dropped in last, past the already-seated Johns of the almost-
//  closed frame. Bottle dimensions are sizing inputs only -- this module never
//  emits a bottle. See CLAUDE.md s13.
//
//  Standalone output clamps all six ports. Where the rear-fin shafts and
//  ballast core slats fill the port gap, the full Turtle passes the suppress
//  flags through eco_centered_rectangle(): those clamp screws then bite through
//  John + slat with the bare tip flush at the slat face (on the centreline the
//  slat already meets the bottle); no acorn. The lock screw is the same on
//  every port -- it passes through the slat as well.
//  The suppress_* argument names are kept from the presser era.
//
//  Definitions only. Geometry is emitted by eco_ecojoiner_only() or, for the
//  full assembly, by eco_centered_rectangle() + eco_inserted_final_key().
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>
// [bundle] begin use <util.scad>
// ==========================================================================
//  Turtle Body -- shared helper modules and functions
// --------------------------------------------------------------------------
//  Small pieces that were copy-pasted across the standalone files. Geometry
//  lives in the per-subsystem lib/ modules; this file is only glue.
//
//  Definitions only -- no top-level geometry, no top-level assignments.
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>

// Colour wrapper for wooden parts. When colour coding is off, every wooden
// component renders in one neutral wood tone; bottles, hardware, sails and
// printed parts keep their own colours and never call this.
module wood_color(coded_color, enabled = true, neutral = [0.94, 0.83, 0.62]) {
    color(enabled ? coded_color : neutral) children();
}

// scalar clamp
function clamp(v, lo, hi) = v < lo ? lo : (v > hi ? hi : v);

// Visual-only M6 bolt: plain shaft + hex-less cylindrical head. No thread,
// no torque rating -- a placeholder for fit inspection.
//  Local Z=0 is the underside of the head; the shaft runs toward +Z from Z=0
//  (plus an optional tip_extension), the head sits at Z=-head_t..0. Matches
//  the standalone files.
module m6_bolt_placeholder(grip_length, tip_extension = 1,
                           shaft_d = undef, head_d = undef, head_t = undef,
                           color_rgb = [0.15, 0.15, 0.15], fn = 48) {
    sd = shaft_d == undef ? p_m6_bolt_shaft_d() : shaft_d;
    hd = head_d  == undef ? p_m6_bolt_head_d()  : head_d;
    ht = head_t  == undef ? p_m6_bolt_head_t()  : head_t;
    assert(grip_length > 0, "m6_bolt_placeholder: grip_length must be positive.");
    color(color_rgb)
        union() {
            cylinder(d = sd, h = grip_length + tip_extension, $fn = fn);
            translate([0, 0, -ht])
                cylinder(d = hd, h = ht, $fn = fn);
        }
}

// Regular hexagonal prism specified by across-flats width (OpenSCAD's
// cylinder($fn=6) is specified across corners, which is the usual trap).
module hex_prism_af(across_flats, h, center = false) {
    cylinder(d = across_flats / cos(30), h = h, $fn = 6, center = center);
}
// [bundle] end   <util.scad>

// ---- derived dimensions (shared contract in, one definition each) -------
function eco_slat_t()        = p_wood_t();
function eco_port_length()   = p_port_length();
function eco_port_height()   = p_port_height();
function eco_john_height()   = eco_port_height() - 2 * eco_slat_t();          // 58
function eco_john_length()   = 2 * eco_port_length() + eco_port_height()
                             + 4 * eco_slat_t();                             // 294
function eco_slot_width()    = eco_slat_t() + p_fit_clearance();             // 12.2
function eco_slot_depth()    = ceil(eco_john_height() / 2);                  // 29
// The Master John is inserted last, into an almost-closed frame, so its two
// top slots run deeper than a standard John's -- normally half the port
// height, capped at 60% of the slat's own height so enough material stays
// below the groove. Rule lifted from the HopeTurtles.org 6FC generator
// (objects/ecojoiner_6fc.py :: master_slot_depth) -- see CLAUDE.md s19.
function eco_master_slot_depth() = min(floor(eco_port_height() / 2),
                                      floor(eco_john_height() * 0.6));      // 34
function eco_long_end_span()   = eco_port_length();
function eco_little_end_span()  = eco_port_length() + eco_slat_t();
function eco_screw_y_center()  = eco_john_height() / 2;
function eco_final_key_length() = eco_port_height() + 4 * eco_slat_t();      // 130
function eco_final_key_width()  = 2 * eco_slat_t();                          // 24
function eco_little_slot_1_x() = eco_little_end_span() + eco_slat_t() / 2;
function eco_little_slot_2_x() = eco_john_length() - eco_little_end_span() - eco_slat_t() / 2;
function eco_long_slot_2_x()   = eco_john_length() - eco_long_end_span() - eco_slat_t() / 2;
function eco_rectangle_y()     = eco_long_slot_2_x()
                               - (eco_long_end_span() + eco_slat_t() / 2);
function eco_frame_center()    = [eco_john_length() / 2, eco_rectangle_y() / 2,
                                  eco_john_height() / 2];
function eco_final_key_x_offset() = eco_john_height() / 2 + eco_final_key_width() / 2;
function eco_final_key_z_offset() = eco_john_height() / 2 + eco_slat_t() / 2;

// ---- M5 clamp + collar-lock stack (see p_m5_*() / p_eco_lock_*()) -------
// Both screws sit on the John centreline (v7.0.0), aimed at the bottle axis.
// Hole positions along the John, measured from its outer (port) ends.
function eco_clamp_xs() = [p_screw_side_offset(), eco_john_length() - p_screw_side_offset()];
function eco_lock_xs()  = [p_eco_lock_x(), eco_john_length() - p_eco_lock_x()];
// Clear gap between a Little John's port-side face and the bottle at its
// closest point (the bottle is centred between the two Little Johns).
function eco_port_gap() = (eco_rectangle_y() - eco_slat_t() - p_bottle_d()) / 2;   // 12
// Centred screw: distance along the bolt from the John's port face to the
// bottle surface is just the port gap (v7.0.0; the off-centre pair was 16.05).
function eco_clamp_reach() = eco_port_gap();                                    // 12
// Open port, acorn run fully down the thread, dome tip touching the bottle:
// shank tip measured inward from the John's port face, and how far the cap
// screw head then stands off the John's outer face (the adjustable part --
// the screw holds by its bite in the wood).
function eco_clamp_tip()  = eco_clamp_reach() - p_m5_acorn_h() + p_m5_acorn_thread_depth();
function eco_clamp_head_standoff() = p_m5_bolt_len() - eco_slat_t() - eco_clamp_tip();
// Through port (John + rear-fin / ballast slat, no acorn): the bare tip is set
// to just meet the bottle, so the head stands off by whatever is left over.
// On the centreline the slat fills the whole port gap (12 = 12), so the tip
// sits flush with the slat face -- the screw only fastens slat to John there.
function eco_through_room() = eco_port_gap() - eco_slat_t();                   // 0
function eco_through_tip() = min(p_m5_bolt_len() - 2 * eco_slat_t(), eco_through_room());
function eco_through_head_standoff() = p_m5_bolt_len() - 2 * eco_slat_t() - eco_through_tip();
// Footprint that must fit on a John face: the larger of the screw head and
// the acorn's across-corners hex.
function eco_clamp_footprint_d() = max(p_m5_head_d(), p_m5_acorn_af() / cos(30));
// Collar lock: John port face -> neck surface on the centreline, the shank
// tip (stopped p_eco_lock_tip_gap() short), and the head stand-off. The
// fin/ballast slat sits in the gap but does not change the stack: the screw
// passes through it.
function eco_lock_reach() = eco_port_gap() + (p_bottle_d() - p_bottle_neck_d()) / 2;   // 39
function eco_lock_tip()   = eco_lock_reach() - p_eco_lock_tip_gap();                   // 38.5
function eco_lock_head_standoff() = p_eco_lock_bolt_len() - eco_slat_t() - eco_lock_tip();  // 4.5
// Outer face of the crossing Little John (next rectangle), measured from this
// John's outer end: the support ring rests on it. Derived from the frame
// layout, independently of p_eco_lock_x(), which assumes it equals PL.
function eco_ring_stop_x() = eco_john_length() / 2 - eco_rectangle_y() / 2 - eco_slat_t() / 2;  // 82
// Neck span along the John, from its outer end (ring underside = neck end).
function eco_neck_x1() = eco_ring_stop_x() - p_bottle_collar_h();                    // 81
function eco_neck_x0() = eco_neck_x1() - p_bottle_neck_h();                           // 76
// Radial overlap of the lock shank over the support ring.
function eco_lock_ring_overlap() = (p_collar_d() - p_bottle_neck_d()) / 2 - p_eco_lock_tip_gap();  // 2.5

module eco_assert_valid() {
    assert(eco_john_height() > 0,
           "Ecojoiner: bottle diameter must exceed twice the wood thickness.");
    assert(eco_port_height() == p_bottle_d(),
           "Ecojoiner: port_height must equal canonical bottle_diameter.");
    assert(p_bottle_cap_d() < eco_john_height(), "Ecojoiner: cap hole too large for John height.");
    assert(p_collar_d() < eco_john_height(), "Ecojoiner: collar hole too large for John height.");
    assert(eco_master_slot_depth() >= eco_slot_depth(),
           "Ecojoiner: Master John slot must be at least as deep as a standard slot.");
    assert(eco_master_slot_depth() < eco_john_height(),
           "Ecojoiner: Master John slot would cut through the slat.");
    // M5 clamp screw (centred, one per John end)
    assert(eco_clamp_footprint_d() <= eco_john_height(),
           "Ecojoiner: M5 screw head / acorn is wider than the John.");
    assert(p_screw_side_offset() >= eco_clamp_footprint_d() / 2,
           "Ecojoiner: M5 screw head overhangs the John end.");
    assert(eco_clamp_reach() - p_m5_acorn_h() >= 0,
           "Ecojoiner: acorn nut would sit inside the John -- no room in the port gap.");
    assert(eco_clamp_head_standoff() >= 0,
           "Ecojoiner: M5 screw too short to reach the bottle through the John.");
    assert(eco_through_room() >= 0,
           "Ecojoiner: a fin/ballast slat is thicker than the port gap -- it would press into the bottle.");
    assert(eco_through_tip() >= 0,
           "Ecojoiner: M5 screw too short to pass through John + fin/ballast slat.");
    // M5 collar lock (centred, one per John end, at the bottle neck)
    assert(abs(eco_ring_stop_x() - eco_port_length()) < 0.001,
           "Ecojoiner: crossing Little John face is not at p_port_length() -- p_eco_lock_x() datum is wrong.");
    assert(p_collar_d() > p_bottle_neck_d(),
           "Ecojoiner: support ring is no wider than the neck -- nothing for the lock to catch.");
    // v7.12.0: only the ring side is checked. The lock may ride slightly
    // high, onto the dome's slope (which guides it down onto the neck).
    assert(p_eco_lock_x() + p_m5_bolt_d() / 2 <= eco_neck_x1() + 0.001,
           "Ecojoiner: collar-lock shank lands on the support ring -- it must sit on the neck side.");
    assert(eco_lock_ring_overlap() > 0,
           "Ecojoiner: collar-lock tip does not overlap the support ring -- it cannot stop the bottle.");
    assert(eco_lock_head_standoff() >= 0,
           "Ecojoiner: collar-lock screw too short to reach the neck.");
    assert(p_eco_lock_x() + p_m5_head_d() / 2 < eco_little_end_span(),
           "Ecojoiner: collar-lock screw runs into the Little John's top slot.");
    assert(p_eco_lock_from_clamp() >= eco_clamp_footprint_d() / 2 + p_m5_head_d() / 2,
           "Ecojoiner: collar-lock and clamp screws are too close for their heads.");
}

// ---- 2D profiles ------------------------------------------------------
module eco_top_slot(center_x, depth)
    translate([center_x - eco_slot_width() / 2, eco_john_height() - depth])
        square([eco_slot_width(), depth + 1]);

module eco_center_hole(diameter)
    translate([eco_john_length() / 2, eco_john_height() / 2]) circle(d = diameter);

// v7.0.0: at each end one centred M5 clamp hole + one centred collar-lock
// hole, all Ø p_m5_hole_d() bite holes: 4 per Little / Master John.
module eco_screw_holes_2d()
    for (x = concat(eco_clamp_xs(), eco_lock_xs()))
        translate([x, eco_screw_y_center()]) circle(d = p_m5_hole_d(), $fn = 16);

module eco_long_john_2d()
    difference() {
        square([eco_john_length(), eco_john_height()]);
        eco_top_slot(eco_long_end_span() + eco_slat_t() / 2, eco_slot_depth());
        eco_top_slot(eco_john_length() - eco_long_end_span() - eco_slat_t() / 2, eco_slot_depth());
        eco_center_hole(p_bottle_cap_d());
    }

module eco_little_john_2d()
    difference() {
        square([eco_john_length(), eco_john_height()]);
        eco_top_slot(eco_little_end_span() + eco_slat_t() / 2, eco_slot_depth());
        eco_top_slot(eco_john_length() - eco_little_end_span() - eco_slat_t() / 2, eco_slot_depth());
        eco_center_hole(p_collar_d());
        eco_screw_holes_2d();
    }

// A Little John with deeper top slots -- the last piece fitted to the frame.
module eco_master_john_2d()
    difference() {
        square([eco_john_length(), eco_john_height()]);
        eco_top_slot(eco_little_end_span() + eco_slat_t() / 2, eco_master_slot_depth());
        eco_top_slot(eco_john_length() - eco_little_end_span() - eco_slat_t() / 2, eco_master_slot_depth());
        eco_center_hole(p_collar_d());
        eco_screw_holes_2d();
    }

// ---- 3D parts -------------------------------------------------------
module eco_long_john(colored = true)
    wood_color("yellow", colored, p_wood_shade_eco())
        linear_extrude(height = eco_slat_t()) eco_long_john_2d();

module eco_little_john(colored = true)
    wood_color("seagreen", colored, p_wood_shade_eco())
        linear_extrude(height = eco_slat_t()) eco_little_john_2d();

// Same family as the Little John; darker tint marks the deeper-slotted one.
module eco_master_john(colored = true)
    wood_color([0.13, 0.42, 0.28], colored, p_wood_shade_eco())
        linear_extrude(height = eco_slat_t()) eco_master_john_2d();

module eco_final_key(colored = true)
    wood_color([0.82, 0.78, 0.05], colored, p_wood_shade_eco())
        cube([eco_final_key_length(), eco_final_key_width(), eco_slat_t()]);

// ---- M5 clamp hardware (visual only: no thread, no torque rating) -------
// Local frame: Z = 0 is the John's port-side face, +Z points into the port
// (toward the bottle), the John occupies Z = -slat_t..0.
function eco_m5_black() = [0.07, 0.07, 0.08];

module eco_m5_hex(af, h) cylinder(d = af / cos(30), h = h, $fn = 6);

// Black socket-head cap screw, kept deliberately plain for fast renders:
// one cylinder for the shank, one for the head. tip_z is the shank tip; the
// head sits below tip_z - bolt_len.
module eco_m5_cap_screw(tip_z, len = undef) color(eco_m5_black()) {
    L  = len == undef ? p_m5_bolt_len() : len;
    z0 = tip_z - L;                              // underside of the head
    translate([0, 0, z0]) cylinder(d = p_m5_bolt_d(), h = L, $fn = 12);
    translate([0, 0, z0 - p_m5_head_h()]) cylinder(d = p_m5_head_d(), h = p_m5_head_h(), $fn = 16);
}

// Black acorn nut whose dome tip is at tip_z: hex body + hemispherical dome.
module eco_m5_acorn(tip_z) color(eco_m5_black()) {
    r = p_m5_acorn_af() / 2;
    base = tip_z - p_m5_acorn_h();
    translate([0, 0, base]) eco_m5_hex(p_m5_acorn_af(), p_m5_acorn_h() - r);
    translate([0, 0, tip_z - r]) intersection() {
        sphere(r = r, $fn = 12);
        translate([-r, -r, 0]) cube([2 * r, 2 * r, r]);
    }
}

// Open port: screw bites through the John, acorn on the tip bears on the
// bottle. Through port: screw bites through John + the fin/ballast slat that
// fills the gap, bare tip just meeting the bottle, no acorn.
module eco_m5_clamp(through = false) {
    if (through) eco_m5_cap_screw(tip_z = eco_slat_t() + eco_through_tip());
    else {
        eco_m5_cap_screw(tip_z = eco_clamp_tip());
        eco_m5_acorn(tip_z = eco_clamp_reach());
    }
}

// Collar lock: bare M5 x 55, tip just short of the neck, same on every port
// (a fin/ballast slat in the gap is simply passed through).
module eco_m5_collar_lock()
    eco_m5_cap_screw(tip_z = eco_lock_tip(), len = p_eco_lock_bolt_len());

// ---- vertical Johns + rectangle -----------------------------------
module eco_standing_little_john(target_y = 0, inside_sign = 1,
                               suppress_far_hole_presser = false,
                               suppress_near_hole_presser = false,
                               colored = true,
                               is_master = false) {
    multmatrix([[1, 0, 0, 0],
                [0, 0, 1, target_y - eco_slat_t() / 2],
                [0, 1, 0, 0],
                [0, 0, 0, 1]])
        if (is_master) eco_master_john(colored);
        else eco_little_john(colored);

    // "suppressed" ports are the ones a rear-fin / ballast slat fills: the
    // clamp screw there bites through John + slat (see eco_m5_clamp()).
    inner_face_y = target_y + inside_sign * eco_slat_t() / 2;
    for (hole_x = eco_clamp_xs()) {
        through = (suppress_far_hole_presser  && hole_x > eco_john_length() / 2)
               || (suppress_near_hole_presser && hole_x < eco_john_length() / 2);
        translate([hole_x, inner_face_y, eco_screw_y_center()])
            rotate([inside_sign > 0 ? -90 : 90, 0, 0])
                eco_m5_clamp(through);
    }
    for (hole_x = eco_lock_xs())
        translate([hole_x, inner_face_y, eco_screw_y_center()])
            rotate([inside_sign > 0 ? -90 : 90, 0, 0])
                eco_m5_collar_lock();
}

module eco_standing_flipped_long_john(target_x = 0, colored = true)
    multmatrix([[0, 0, 1, target_x - eco_slat_t() / 2],
                [-1, 0, 0, eco_long_slot_2_x()],
                [0, -1, 0, eco_john_height()],
                [0, 0, 0, 1]])
        eco_long_john(colored);

// master_first_john turns this rectangle's first standing Little John (the one
// at target_y = 0) into the deeper-slotted Master John. Exactly one of the
// three rectangles in eco_ecojoiner_only() sets it.
module eco_john_rectangle(suppress_positive_port_pressers = false,
                          suppress_negative_port_pressers = false,
                          colored = true,
                          master_first_john = false) {
    eco_standing_little_john(0, +1, suppress_positive_port_pressers,
                             suppress_negative_port_pressers, colored,
                             is_master = master_first_john);
    eco_standing_little_john(eco_rectangle_y(), -1, suppress_positive_port_pressers,
                             suppress_negative_port_pressers, colored);
    eco_standing_flipped_long_john(eco_little_slot_1_x(), colored);
    eco_standing_flipped_long_john(eco_little_slot_2_x(), colored);
}

// master_first_john is last so the four positional callers in src/Full_Turtle.scad
// (rot, suppress+, suppress-, colored) are unaffected.
module eco_centered_rectangle(rot = [0, 0, 0],
                              suppress_positive_port_pressers = false,
                              suppress_negative_port_pressers = false,
                              colored = true,
                              master_first_john = false) {
    fc = eco_frame_center();
    translate(fc) rotate(rot) translate([-fc[0], -fc[1], -fc[2]])
        eco_john_rectangle(suppress_positive_port_pressers,
                           suppress_negative_port_pressers, colored,
                           master_first_john = master_first_john);
}

module eco_inserted_final_key(x_offset, z_offset, colored = true) {
    fc = eco_frame_center();
    translate([fc[0] + x_offset - eco_final_key_width() / 2,
               fc[1] - eco_final_key_length() / 2,
               fc[2] + z_offset - eco_slat_t() / 2])
        multmatrix([[0, 1, 0, 0], [1, 0, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]])
            eco_final_key(colored);
}

// ---- the standalone artifact --------------------------------------
module eco_ecojoiner_only(colored = true) {
    eco_assert_valid();
    eco_centered_rectangle([0, 0, 0], colored = colored);
    eco_centered_rectangle([0, 90, 90], colored = colored);
    // Third (last-seated) rectangle: its first standing John is the Master John.
    eco_centered_rectangle([90, 0, 90], colored = colored, master_first_john = true);
    for (x = [-eco_final_key_x_offset(), eco_final_key_x_offset()])
        for (z = [-eco_final_key_z_offset(), eco_final_key_z_offset()])
            eco_inserted_final_key(x, z, colored);

    echo("ECOJOINER: John L/H = ", eco_john_length(), eco_john_height(),
         " | slot depth std/master = ", eco_slot_depth(), eco_master_slot_depth(),
         " | slot w = ", eco_slot_width());
    echo("ECOJOINER: final key L/W/T = ", eco_final_key_length(),
         eco_final_key_width(), eco_slat_t());
    eco_echo_clamp();
}

module eco_echo_clamp() {
    echo("ECOJOINER M5 clamp: black M5x", p_m5_bolt_len(), " cap screw, 1 per John end, centred",
         " | bite hole d = ", p_m5_hole_d(),
         " | port gap = ", eco_port_gap(), " | acorn reach = ", eco_clamp_reach(),
         " | head stand-off = ", eco_clamp_head_standoff(),
         " | fin/ballast ports: tip past slat = ", eco_through_tip(),
         ", head stand-off = ", eco_through_head_standoff());
    echo("ECOJOINER M5 collar lock: black M5x", p_eco_lock_bolt_len(), " cap screw, 1 per John end, centred, ",
         p_eco_lock_x(), " mm from the John end (neck ", eco_neck_x0(), "..", eco_neck_x1(), ")",
         " | reach to neck = ", eco_lock_reach(), " | tip = ", eco_lock_tip(),
         " | ring overlap = ", eco_lock_ring_overlap(),
         " | head stand-off = ", eco_lock_head_standoff());
}
// [bundle] end   <../lib/ecojoiner.scad>
// [bundle] begin use <../lib/ballast_fin.scad>
// ==========================================================================
//  Turtle Body -- bottom ballast attachment  (lib module)
// --------------------------------------------------------------------------
//  Two green core slats, one orange bottom board, two red lock feet, one
//  yellow ballast fin. No bottle. See CLAUDE.md s12.
//
//  Use clear inner-face spacing (= bottle_diameter), not centre spacing, for
//  bottle clearance. The yellow fin's bottle-seat cut is enlarged by one
//  stock thickness so the bottle clears it -- preserved here. Ballast joints
//  keep nominal stock slot widths (the rear fin's 0.2 mm allowance is NOT
//  added here).
//
//  Definitions only. Geometry is emitted by local_ballast_assembly() or the
//  individual part modules.
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>
// [bundle] begin use <util.scad>
// [bundle] already inlined: util.scad
// [bundle] end   <util.scad>

function bl_t()            = p_wood_t();
// The green core slats bolt flush against the Ecojoiner's Little Johns and
// clamp the bottle between them, so they follow the PORT height (== bottle
// diameter here; the HopeTurtles.org generator adds the form's fit offset):
// width == John height, inner-face gap == port height. v5.4.1: written in
// p_port_height() terms (same values) to make that tie explicit.
function bl_core_w()       = p_port_height() - 2 * bl_t();                       // 60 == John height
function bl_core_h()       = p_bottle_h() - p_bottle_cap_h() + 6.0 * bl_t();     // 360
function bl_lower_lobe()   = 2 * bl_t();
function bl_upper_lobe()   = 2 * bl_t();
function bl_core_slot_h()  = bl_t();
function bl_core_slot_depth() = bl_core_w() / 2;
function bl_neck_w()       = p_port_height() - 3 * bl_t();                       // 48
function bl_shoulder_step()   = bl_core_w() - bl_neck_w();                       // 12
// Distance from the slat top down to where the upper 45-degree shoulder cut
// begins. The seated slat top is port_length + t inside the outer John's
// port end, so the cut must start at least that far down or it bites into
// the slat while still inside the John. v5.6.0: was one port_height (84,
// 10 mm inside the John); now one board width lower and never above the
// John end -- max(port_height, port_length) + t (96 at defaults).
function bl_upper_diag_from_top() = max(p_port_height(), p_port_length()) + bl_t();
function bl_upper_diag_start() = bl_core_h() - bl_upper_diag_from_top();
function bl_upper_neck_start() = bl_upper_diag_start() - bl_shoulder_step();
function bl_core_slot_z0() = bl_lower_lobe();
function bl_core_slot_z1() = bl_core_slot_z0() + bl_core_slot_h();
function bl_lower_full_return() = bl_core_slot_z1() + bl_upper_lobe();
function bl_lower_neck_start()  = bl_lower_full_return() + bl_shoulder_step();
function bl_mount_hole_from_top() = p_port_length() + bl_t() - p_screw_side_offset();  // 77
function bl_mount_hole_x()  = bl_core_w() / 2;
function bl_mount_hole_y()  = bl_core_h() - bl_mount_hole_from_top();
// v7.0.0 collar-lock hole: centred, p_eco_lock_from_clamp() nearer the slat
// top (= the core) than the clamp hole -- 15.5 mm from the top at defaults.
function bl_lock_hole_from_top() = bl_mount_hole_from_top() - p_eco_lock_from_clamp();
function bl_lock_hole_y()   = bl_core_h() - bl_lock_hole_from_top();

function bl_board_len()    = p_ballast_board_len();                              // 318
function bl_board_w()      = p_fin_board_w();                                    // 93
function bl_board_slot_w() = bl_t();
function bl_board_slot_depth()  = p_fin_board_w() / 3;
function bl_center_slot_depth() = p_bottle_d() / 2;
function bl_center_slot()  = bl_board_len() / 2;
function bl_slat_spacing() = p_port_height() + bl_t();                          // 96
function bl_left_slot()    = bl_center_slot() - bl_slat_spacing() / 2;
function bl_right_slot()   = bl_center_slot() + bl_slat_spacing() / 2;
// Solid wood outboard of each red-foot slot. v5.5.0: 2 -> 3 board thicknesses
// (the board grew by 2*t to keep every slot where it was relative to centre)
// so the ends past the foot slots are less likely to split off.
function bl_end_slot_offset() = 3 * bl_t();                                      // 36
function bl_left_end_slot_x0()  = bl_end_slot_offset();
function bl_right_end_slot_x0() = bl_board_len() - bl_end_slot_offset() - bl_board_slot_w();
// 45-degree plan-view chamfer on both corners of the FRONT edge (y = board
// width, the red-foot-slot edge; the yellow fin trails aft from y = 0 in the
// full turtle). Legs are this long along each edge. v5.5.0.
function bl_board_front_chamfer() = 20;

function bl_lock_w()       = 5 * bl_t();                                         // 60
function bl_lock_h()       = 5 * bl_t();
function bl_lock_t()       = bl_t();
function bl_lock_slot_depth() = bl_lock_w() / 2;
function bl_lock_slot_h()  = bl_t();
function bl_lock_chamfer() = 1.5 * bl_t();

function bl_fin_len()      = 3 * p_bottle_d();                                   // 246
function bl_fin_h()        = p_fin_board_w();                                    // 93
function bl_fin_t()        = bl_t();
function bl_fin_lower_protrusion() = 2 * bl_t();
function bl_fin_slot_h()   = bl_t();
function bl_fin_slot_depth()   = p_bottle_d() / 2;
function bl_fin_upper_cut_depth() = p_bottle_d() + bl_t();   // +1 stock thickness so the bottle clears
function bl_fin_upper_cut_z0()    = bl_fin_lower_protrusion() + bl_fin_slot_h() + 1.5 * bl_t();
// One full board thickness of solid material between the chamfer and the
// slot above it (bl_fin_lower_protrusion() - bl_fin_front_chamfer() ==
// bl_t()): was 1.5*bl_t(), leaving only 0.5*bl_t() there -- a thin sliver
// right at the corner between two cuts, weaker than it needs to be.
function bl_fin_front_chamfer()   = bl_fin_lower_protrusion() - bl_t();   // = bl_t()

module bl_assert_valid() {
    t = bl_t();
    assert(p_bottle_h() > p_bottle_cap_h() && t > 0 && p_bottle_d() > 3 * t);
    assert(bl_core_h() - p_bottle_d() - t > 6 * t, "ballast: slat shoulders overlap.");
    assert(p_m5_hole_d() > 0 && p_m5_hole_d() < bl_core_w(),
           "ballast: M5 hole wider than the core slat.");
    assert(bl_lock_hole_from_top() > p_m5_hole_d() / 2,
           "ballast: collar-lock hole breaks out of the slat top.");
    assert(bl_mount_hole_from_top() > p_m5_hole_d() / 2
           && bl_mount_hole_from_top() < p_bottle_d() - p_m5_hole_d() / 2,
           "ballast: mount holes miss the upper slat end.");
    assert(p_fin_board_w() > max(4.5 * t, p_bottle_d() / 2), "ballast: fin board too narrow.");
    assert(bl_core_w() == p_port_height() - 2 * t,
           "ballast: slat width must use the shared bottle diameter.");
    assert(bl_core_h() - bl_upper_diag_start() >= p_port_length() + t - 0.001,
           "ballast: top shoulder cut must begin at or below the John's port end.");
    assert(bl_upper_neck_start() > bl_lower_neck_start(),
           "ballast: upper and lower shoulder cuts overlap.");
    assert(abs((bl_slat_spacing() - bl_t()) - p_bottle_d()) < 0.001,
           "ballast: slat inner-face gap must equal the shared bottle diameter.");
    assert(bl_board_front_chamfer() >= 0
           && bl_board_front_chamfer() < bl_end_slot_offset()
           && bl_board_front_chamfer() < bl_board_slot_depth(),
           "ballast: board front chamfer would cut into a red-foot slot.");
    assert(abs(bl_center_slot_depth() - bl_fin_slot_depth()) < 0.001,
           "ballast: orange-base and yellow-fin slots must have equal depth.");
}

// ---- 2D profiles + parts -------------------------------------------
module bl_core_profile_2d()
    polygon([[0, 0], [bl_core_w(), 0],
             [bl_core_w(), bl_core_h()], [0, bl_core_h()],
             [0, bl_upper_diag_start()],
             [bl_shoulder_step(), bl_upper_neck_start()],
             [bl_shoulder_step(), bl_lower_neck_start()],
             [0, bl_lower_full_return()],
             [0, bl_core_slot_z1()],
             [bl_core_slot_depth(), bl_core_slot_z1()],
             [bl_core_slot_depth(), bl_core_slot_z0()],
             [0, bl_core_slot_z0()]]);

module ballast_core_slat_part(colored = true)
    wood_color([0.12, 0.38, 0.20], colored, p_wood_shade_ballast())
        linear_extrude(height = bl_t()) difference() {
            bl_core_profile_2d();
            // v7.0.0: centred M5 clamp hole + collar-lock hole, matching the Little John
            for (y = [bl_mount_hole_y(), bl_lock_hole_y()])
                translate([bl_mount_hole_x(), y])
                    circle(d = p_m5_hole_d(), $fn = 16);
        }

module ballast_bottom_board_part(colored = true) {
    e = 0.01;
    wood_color([0.90, 0.38, 0.06], colored, p_wood_shade_ballast())
    linear_extrude(height = bl_t()) difference() {
        let(L = bl_board_len(), W = bl_board_w(), ch = bl_board_front_chamfer())
            polygon([[0, 0], [L, 0], [L, W - ch], [L - ch, W],
                     [ch, W], [0, W - ch]]);
        translate([bl_left_slot() - bl_board_slot_w() / 2, -e])
            square([bl_board_slot_w(), bl_board_slot_depth() + e]);
        translate([bl_center_slot() - bl_board_slot_w() / 2, -e])
            square([bl_board_slot_w(), bl_center_slot_depth() + e]);
        translate([bl_right_slot() - bl_board_slot_w() / 2, -e])
            square([bl_board_slot_w(), bl_board_slot_depth() + e]);
        translate([bl_left_end_slot_x0(), bl_board_w() - bl_board_slot_depth()])
            square([bl_board_slot_w(), bl_board_slot_depth() + e]);
        translate([bl_right_end_slot_x0(), bl_board_w() - bl_board_slot_depth()])
            square([bl_board_slot_w(), bl_board_slot_depth() + e]);
    }
}

module bl_lock_profile_2d() {
    y0 = (bl_lock_h() - bl_lock_slot_h()) / 2;
    y1 = y0 + bl_lock_slot_h();
    ch = bl_lock_chamfer();
    polygon([[0, 0], [bl_lock_w() - ch, 0], [bl_lock_w(), ch],
             [bl_lock_w(), bl_lock_h() - ch], [bl_lock_w() - ch, bl_lock_h()],
             [0, bl_lock_h()], [0, y1], [bl_lock_slot_depth(), y1],
             [bl_lock_slot_depth(), y0], [0, y0]]);
}

module ballast_lock_part(colored = true)
    wood_color([0.70, 0.12, 0.10], colored, p_wood_shade_ballast())
        linear_extrude(height = bl_lock_t()) bl_lock_profile_2d();

module bl_fin_profile_2d() {
    e = 0.01; ch = bl_fin_front_chamfer();
    difference() {
        polygon([[ch, 0], [bl_fin_len(), 0], [bl_fin_len(), bl_fin_h()],
                 [0, bl_fin_h()], [0, ch]]);
        translate([-e, bl_fin_lower_protrusion()])
            square([bl_fin_slot_depth() + e, bl_fin_slot_h()]);
        translate([-e, bl_fin_upper_cut_z0()])
            square([bl_fin_upper_cut_depth() + e, bl_fin_h() - bl_fin_upper_cut_z0() + e]);
    }
}

// Shares p_wood_shade_fin() with the rear fin so the two large fins read as a
// matched pair, distinct from the rest of the ballast.
module ballast_fin_part(colored = true)
    wood_color([0.95, 0.72, 0.02], colored, p_wood_shade_fin())
        linear_extrude(height = bl_fin_t()) bl_fin_profile_2d();

// ---- local assembly ------------------------------------------------
module bl_installed_green_slat(slot_center_x, colored = true)
    multmatrix([[0, 0, 1, slot_center_x - bl_t() / 2],
                [-1, 0, 0, bl_core_w()],
                [0, 1, 0, -bl_core_slot_z0()],
                [0, 0, 0, 1]])
        ballast_core_slat_part(colored);

module bl_installed_lock(slot_x0, colored = true) {
    lock_center_x = slot_x0 + bl_board_slot_w() / 2;
    lock_origin_y = (bl_board_w() - bl_board_slot_depth()) - bl_lock_slot_depth();
    y0 = (bl_lock_h() - bl_lock_slot_h()) / 2;
    multmatrix([[0, 0, 1, lock_center_x - bl_lock_t() / 2],
                [1, 0, 0, lock_origin_y],
                [0, 1, 0, -y0],
                [0, 0, 0, 1]])
        ballast_lock_part(colored);
}

module bl_installed_fin(inspection_pullout = 0, colored = true) {
    fin_origin_y = bl_center_slot_depth() + bl_fin_slot_depth() + inspection_pullout;
    multmatrix([[0, 0, 1, bl_center_slot() - bl_fin_t() / 2],
                [-1, 0, 0, fin_origin_y],
                [0, 1, 0, -bl_fin_lower_protrusion()],
                [0, 0, 0, 1]])
        ballast_fin_part(colored);
}

module local_ballast_assembly(inspection_pullout = 0, colored = true) {
    bl_assert_valid();
    ballast_bottom_board_part(colored);
    bl_installed_lock(bl_left_end_slot_x0(), colored);
    bl_installed_lock(bl_right_end_slot_x0(), colored);
    bl_installed_green_slat(bl_left_slot(), colored);
    bl_installed_green_slat(bl_right_slot(), colored);
    bl_installed_fin(inspection_pullout, colored);

    echo("BALLAST: slat w/len/t = ", bl_core_w(), bl_core_h(), bl_t(),
         " | inner-face gap = ", bl_slat_spacing() - bl_t(),
         " | M5 pair from slat top = ", bl_mount_hole_from_top());
}
// [bundle] end   <../lib/ballast_fin.scad>
// [bundle] begin use <../lib/sand_ballast.scad>
// ==========================================================================
//  Turtle Body -- sand ballast container  (lib module)  EXPERIMENTAL
// --------------------------------------------------------------------------
//  A 3D-printed U-shaped box (bottom tray + snap-on lid) that the builder
//  fills with sand, clicks shut and slides into the gap between the bottom
//  (+Y port) bottle's base and the ballast's orange bottom board. The two
//  arms of the U pass either side of the yellow ballast fin; the U's closed
//  end (the bridge) lies past the board's back edge. Tight under the bottle,
//  it holds the bottle in place.
//
//  Ballast-local frame (lib/ballast_fin.scad): board on Z 0..t, board long
//  axis X, board width Y 0..bl_board_w(); bottle axis at
//  [bl_center_slot(), bl_core_w()/2]; yellow fin centred on X =
//  bl_center_slot(), running from Y = bl_center_slot_depth() +
//  bl_fin_slot_depth() toward -Y.
//
//  Box frame (this file): X across the box, centred on the fin slot; Y = 0
//  at the open (fin-side) end, +Y toward the bridge; Z = 0 the floor
//  underside. sb_installed() maps it into the ballast-local frame.
//
//  Not built, filled or tested. Walls, floor and lid plate 3 mm (v6.7.6 /
//  v6.7.7; 0.4 mm single extrusion lines before).
//
//  Definitions only. Geometry is emitted by the modules below.
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>
// [bundle] begin use <ballast_fin.scad>
// [bundle] already inlined: ballast_fin.scad
// [bundle] end   <ballast_fin.scad>

// ---- physical inputs ----------------------------------------------------
function sb_wall_t()          = 2.0;   // side walls; v6.7.6: 0.4 (one extrusion line) -> 3; v7.7.2: 3 -> 2
function sb_floor_t()         = 2.0;   // tray floor (perpendicular, also on both end chamfers); v6.7.7: 0.4 -> 3; v7.7.2: 3 -> 2
function sb_lid_t()           = 2.0;   // lid plate (flat since v6.7.3); v6.7.7: 0.4 -> 3; v7.7.2: 3 -> 2
function sb_front_overhang()  = 47.5;  // past the bottle's fin-side edge; v6.7.5: 60 -> 47.5 (print-bed fit), = back
function sb_back_overhang()   = 47.5;  // past the board's back edge (Y = board width); v6.7.5: 60 -> 47.5 (print-bed fit)
function sb_side_clear()      = 1.0;   // per side, to each green core slat face; v7.7.2: 0.5 -> 1.5; v7.7.3: 1.5 -> 1
function sb_fin_clear()       = 0.5;   // per side, slot wall to the yellow fin
function sb_fin_end_clear()   = 1.0;   // slot root past the fin's inner end
function sb_vert_clear()      = 0.5;   // total, box height below the bottle base

// 45 deg end cuts, in the turtle's cutting style. Since v6.7.3 both ends lose
// their BOTTOM edge (cut upward from the floor, like a sled), so the top and
// the lid are flat. (v6.7.1 cut the front TOP edge, which put a sloped panel
// on the lid.) Each leaves a vertical end face sb_end_face_h() tall.
// v6.7.7: 8 -> 13 so the 3 mm lid + rim + 3 mm floor still fit the end face
// (assert below); the cuts shrink 17.5 -> 12.5.
function sb_end_face_h()      = 13;

// snap ("click") seal: a thickened rim band at the tray top with a V groove,
// and a lid skirt that drops inside the band with a V bead. Depths are
// measured down from the flat top surface.
function sb_rim_t()           = sb_wall_t() + 0.8;  // rim band thickness (inward from the outer face); 0.8 proud of the wall (1.2 at 0.4 walls)
function sb_rim_h()           = 5.0;   // rim band depth, below the tray top
function sb_skirt_t()         = 0.8;   // lid skirt thickness
function sb_skirt_fit()       = 0.15;  // per side, skirt outer face to rim inner face
function sb_groove_depth()    = 0.4;   // into the rim band
function sb_bead_depth()      = 0.4;   // out from the skirt (interference = depth - fit)
function sb_snap_h()          = 1.6;   // groove / bead height (V, 45 deg flanks)
function sb_snap_z()          = 2.5;   // groove / bead centre, below the tray top

// ---- derived ------------------------------------------------------------
// Bottle-base gap in the installed turtle. In src/Full_Turtle.scad the green
// slat top starts at the port entrance (outer John face - t), is then pushed
// one port_length into the port (ballast_vertical_lift), and the bottle cap
// is inserted cap_h + port_height past the outer John face. Net:
//   gap = port_height + 2t - port_length   (26 mm at the 84 mm reference).
// The full turtle asserts its placed geometry equals this.
function sb_bottle_gap()      = p_port_height() + 2 * p_wood_t() - p_port_length();

function sb_height()          = sb_bottle_gap() - sb_vert_clear();          // closed box
function sb_tray_h()          = sb_height() - sb_lid_t();                   // tray, flat part
function sb_width()           = p_bottle_d() - 2 * sb_side_clear();         // between slats
function sb_slot_w()          = p_wood_t() + 2 * sb_fin_clear();
function sb_front_chamfer()   = sb_height() - sb_end_face_h();              // 12.5
function sb_back_chamfer()    = sb_height() - sb_end_face_h();              // 12.5

// ballast-local Y of the features the box is sized from
function sb_bottle_axis_y()   = bl_core_w() / 2;
function sb_fin_inner_y()     = bl_center_slot_depth() + bl_fin_slot_depth();
function sb_y0_local()        = sb_bottle_axis_y() - p_bottle_d() / 2 - sb_front_overhang();
function sb_y1_local()        = bl_board_w() + sb_back_overhang();
function sb_length()          = sb_y1_local() - sb_y0_local();
function sb_slot_len()        = sb_fin_inner_y() + sb_fin_end_clear() - sb_y0_local();
function sb_arm_w()           = (sb_width() - sb_slot_w()) / 2;

module sb_assert_valid() {
    assert(sb_bottle_gap() > 0, "sand ballast: no gap between bottle base and board.");
    assert(sb_end_face_h() >= sb_lid_t() + sb_rim_h() + (sb_rim_t() - sb_wall_t())
                              + sb_floor_t() + 1,
           "sand ballast: end faces too short for lid, snap rim and floor.");
    assert(sb_front_chamfer() > 0 && sb_front_chamfer() <= sb_front_overhang(),
           "sand ballast: front cut would reach under the bottle.");
    assert(sb_length() > sb_front_chamfer() + sb_back_chamfer(),
           "sand ballast: end cuts meet -- no flat floor.");
    assert(sb_back_chamfer() > 0 && sb_back_chamfer() <= sb_back_overhang(),
           "sand ballast: back cut would lift the box off the board.");
    assert(sb_arm_w() > 2 * sb_rim_t() + 2 * (sb_skirt_fit() + sb_skirt_t()) + 2,
           "sand ballast: arms too narrow for the rim band and lid skirt.");
    assert(sb_slot_len() < sb_length() - sb_back_chamfer() - 2 * sb_rim_t() - 2,
           "sand ballast: fin slot leaves no bridge at the closed end.");
    assert(sb_y1_local() > sb_fin_inner_y() + sb_fin_end_clear(),
           "sand ballast: bridge would hit the yellow fin.");
    assert(sb_rim_t() - sb_groove_depth() >= sb_wall_t(),
           "sand ballast: groove would cut through the rim band.");
    assert(sb_bead_depth() > sb_skirt_fit(),
           "sand ballast: bead does not interfere with the rim -- no click.");
    assert(sb_snap_h() >= 2 * max(sb_groove_depth(), sb_bead_depth()),
           "sand ballast: snap V flanks flatter than 45 deg -- needs support.");
    assert(sb_snap_z() + sb_snap_h() / 2 < sb_rim_h() - 0.5
           && sb_snap_z() - sb_snap_h() / 2 > 0.5,
           "sand ballast: snap groove/bead runs off the rim band.");
}

// ---- 2D plan outline (box frame, XY) ------------------------------------
// U outline: full rectangle minus the fin slot open at Y = 0.
module sb_outline_2d() {
    e = 0.01;
    difference() {
        translate([-sb_width() / 2, 0]) square([sb_width(), sb_length()]);
        translate([-sb_slot_w() / 2, -e]) square([sb_slot_w(), sb_slot_len() + e]);
    }
}

// band between two inward offsets of the outline (a outer, b > a inner)
module sb_band_2d(a, b)
    difference() {
        offset(delta = -a) sb_outline_2d();
        offset(delta = -b) sb_outline_2d();
    }

// ---- 2D side profiles (box frame, YZ: u = Y, v = Z) ----------------------
// Region below the box's flat top surface (Z = sb_height()), d mm below it.
// Open below / beyond.
function sb_big() = 1000;
module sb_below_top_2d(d) {
    B = sb_big(); H = sb_height();
    translate([-B, -B]) square([2 * B, B + H - d]);
}
// Region above the floor (flat at Z = 0, cut 45 deg upward at both ends),
// shrunk d mm perpendicular to the floor and the cuts.
module sb_above_floor_2d(d) {
    B = sb_big(); L = sb_length(); cf = sb_front_chamfer(); cb = sb_back_chamfer();
    offset(delta = -d)
        polygon([[cf, 0], [L - cb, 0], [L - cb + B, B], [cf - B, B]]);
}
// Slab between perpendicular depths d1 < d2 below the top surface.
module sb_top_slab_2d(d1, d2)
    difference() { sb_below_top_2d(d1); sb_below_top_2d(d2); }

// extrude a YZ profile across the full box width (X)
module sb_yz(w = 400)
    rotate([90, 0, 90]) linear_extrude(height = w, center = true) children();

// plan outline (XY) extruded through everything
module sb_xy(h = 400)
    translate([0, 0, -h / 2]) linear_extrude(height = h) children();

// V ring reaching OUTWARD from the plan face at inward offset a_face, centred
// d_c below the top surface: depth d at its centre, 0 at +-h/2. Groove
// cutter (subtracted from the rim band) and lid bead (added) alike.
module sb_v_ring(d_c, h, a_face, d, n = 8) {
    dz = h / n;
    for (k = [0 : n - 1]) {
        zm = -h / 2 + (k + 0.5) * dz;
        dk = d * (1 - abs(zm) / (h / 2));
        intersection() {
            sb_xy() sb_band_2d(a_face - dk, a_face + 0.001);
            sb_yz() sb_top_slab_2d(d_c - h / 2 + k * dz - 0.0005,
                                   d_c - h / 2 + (k + 1) * dz + 0.0005);
        }
    }
}

// ---- parts (box frame, installed orientation) ---------------------------
module sand_ballast_bottom() {
    sb_assert_valid();
    lt = sb_lid_t();
    difference() {
        intersection() {
            union() {
                // thin shell: walls + floor (follows both end cuts), open on top
                difference() {
                    sb_xy() sb_outline_2d();
                    intersection() {
                        sb_xy() offset(delta = -sb_wall_t()) sb_outline_2d();
                        sb_yz() sb_above_floor_2d(sb_floor_t());
                    }
                }
                // rim band under the lid
                intersection() {
                    sb_xy() sb_band_2d(0, sb_rim_t());
                    sb_yz() sb_top_slab_2d(lt - 0.01, lt + sb_rim_h());
                }
                // 45 deg shoulder under the rim band (prints without support)
                sb_v_shoulder(lt + sb_rim_h());
            }
            // outer envelope: below the lid, above the board, both cuts
            sb_yz() intersection() {
                sb_below_top_2d(lt);
                sb_above_floor_2d(0);
            }
        }
        // click groove in the rim band's inner face
        sb_v_ring(lt + sb_snap_z(), sb_snap_h(), sb_rim_t() + 0.01, sb_groove_depth() + 0.01);
    }
}

module sb_v_shoulder(d_top, n = 8) {
    w = sb_rim_t() - sb_wall_t();
    dz = w / n;
    for (k = [0 : n - 1])
        intersection() {
            sb_xy() sb_band_2d(0, sb_rim_t() - (k + 0.5) * dz);
            sb_yz() sb_top_slab_2d(d_top + k * dz - 0.0005, d_top + (k + 1) * dz + 0.0005);
        }
}

// lid in its closed position: flat plate on top, skirt hanging inside the
// rim band.
module sand_ballast_lid() {
    sb_assert_valid();
    lt = sb_lid_t();
    a = sb_rim_t() + sb_skirt_fit();             // skirt outer face inset
    skirt_h = sb_rim_h() - 0.5;
    intersection() {
        union() {
            intersection() {
                sb_xy() sb_outline_2d();
                sb_yz() sb_top_slab_2d(0, lt);
            }
            intersection() {
                sb_xy() sb_band_2d(a, a + sb_skirt_t());
                sb_yz() sb_top_slab_2d(lt - 0.01, lt + skirt_h);
            }
            sb_v_ring(lt + sb_snap_z(), sb_snap_h(), a, sb_bead_depth());
        }
        sb_yz() sb_above_floor_2d(0);
    }
}

// ---- print poses ---------------------------------------------------------
// tray: floor on the bed (already); the end cuts rise off the bed at 45 deg.
// lid: flat plate on the bed, skirt up.
module sand_ballast_bottom_print() sand_ballast_bottom();
module sand_ballast_lid_print()
    translate([0, 0, sb_height()]) mirror([0, 0, 1]) sand_ballast_lid();

// Outer envelope of the closed box, as one solid (sim displacement).
module sand_ballast_envelope()
    intersection() {
        sb_xy() sb_outline_2d();
        sb_yz() intersection() { sb_below_top_2d(0); sb_above_floor_2d(0); }
    }

// The sand space of the closed box (sim fill level / volume estimates).
module sand_ballast_fill()
    difference() {
        sand_ballast_envelope();
        sand_ballast_bottom();
        sand_ballast_lid();
    }

// ---- closed box + installation into the ballast-local frame --------------
module sand_ballast_closed(colored = true) {
    color(colored ? [0.86, 0.74, 0.48] : [0.80, 0.80, 0.78]) sand_ballast_bottom();
    color(colored ? [0.95, 0.86, 0.60] : [0.88, 0.88, 0.86]) sand_ballast_lid();
}

// Floor on the board's inner face (ballast-local Z = t).
// what = "closed" (tray + lid), "envelope" (one outer solid) or "fill".
module sb_installed(colored = true, what = "closed")
    translate([bl_center_slot(), sb_y0_local(), p_wood_t()])
        if (what == "envelope") sand_ballast_envelope();
        else if (what == "fill") sand_ballast_fill();
        else sand_ballast_closed(colored);

module sand_ballast_echo()
    echo("SAND BALLAST: L x W x H = ", sb_length(), sb_width(), sb_height(),
         " | bottle gap = ", sb_bottle_gap(),
         " | fin slot w x len = ", sb_slot_w(), sb_slot_len(),
         " | arm w = ", sb_arm_w(),
         " | front / back bottom 45 deg cuts = ", sb_front_chamfer(), sb_back_chamfer(),
         " | end faces = ", sb_end_face_h());
// [bundle] end   <../lib/sand_ballast.scad>
// [bundle] begin use <../lib/rear_fin.scad>
// ==========================================================================
//  Turtle Body -- rear fin + solar-panel support  (lib module)
// --------------------------------------------------------------------------
//  One yellow vertical fin, two green bottle-holder shafts and one red solar
//  crossbar. v7.9.0: the panel is centred on the crossbar and screwed down
//  through its two long-side centre holes (the v7.3.0-v7.8.0 front solar
//  holder is gone). In the standalone the panel + bottle are %-reference only
//  and excluded from F6/STL. See CLAUDE.md s11.
//
//  Shaft length = 305 + (2/3)(95-24) - 17 + 71 = 406.3 at Ø84/95 board (was 403 at 93) (v5.3.0: + the fin
//  overlap, so the bottle base abuts the fin's front edge at X = 0; v5.7.0:
//  the fin is one board wide, so that overlap is 93 - 24 = 69, was 84).
//  Half-lap and solar-joint clearances are 0.2 mm TOTAL, centred on the
//  12 mm board (slot opening 12.2 mm, not 12.4). TB-07: the green-slat
//  M5 mounting-hole pair is p_rear_shaft_hole_from_front() (113 mm at defaults),
//  matching the assembled Turtle -- not the old fixed 50 mm.
//
//  Definitions only. Geometry is emitted by rear_fin_assembly() or the
//  individual part modules.
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>
// [bundle] begin use <util.scad>
// [bundle] already inlined: util.scad
// [bundle] end   <util.scad>
// [bundle] begin use <fin_ruler.scad>
// Shared vector engraving: dimensions in mm, digits need no installed font.
// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>
function fr_depth() = 0.3;
function fr_stroke() = 0.25;
function fr_label_w(s) = len(s) * 2.2;
function fr_segments(c) =
    c == "0" ? [0,1,2,3,4,5] : c == "1" ? [1,2] :
    c == "2" ? [0,1,6,4,3] : c == "3" ? [0,1,6,2,3] :
    c == "4" ? [5,6,1,2] : c == "5" ? [0,5,6,2,3] :
    c == "6" ? [0,5,6,4,2,3] : c == "7" ? [0,1,2] :
    c == "8" ? [0,1,2,3,4,5,6] : c == "9" ? [0,1,2,3,5,6] : [];
module fr_char(c) {
    pts = [[[0,3],[1.5,3]], [[1.5,3],[1.5,1.5]],
           [[1.5,1.5],[1.5,0]], [[0,0],[1.5,0]],
           [[0,0],[0,1.5]], [[0,1.5],[0,3]], [[0,1.5],[1.5,1.5]]];
    for (i = fr_segments(c)) hull() for (p = pts[i])
        translate(p) square(fr_stroke(), center=true);
    if (c == "+" || c == "-") {
        translate([0,1.375]) square([1.5,0.25]);
        if (c == "+") translate([0.625,0.75]) square([0.25,1.5]);
    }
    // v6.6.7: one top bar over three legs (was a separate flag per leg, which read "rrr")
    if (c == "m") {
        translate([0,1.25]) square([1.75,0.25]);
        for (x=[0,0.75,1.5]) translate([x,0]) square([0.25,1.5]);
    }
}
module fr_label(s, mirrored=false) {
    translate([mirrored ? fr_label_w(s)-0.7 : 0,0])
        mirror([mirrored ? 1 : 0,0,0])
            for (i=[0:len(s)-1]) translate([i*2.2,0]) fr_char(s[i]);
}
// kind-specific fit predicates keep WHOLE marks and labels clear of edges/joints.
function fr_fits(kind, x0, x1, z0, z1) = kind == "head" ?
    z0 >= -p_head_fin_h()/2-p_head_fin_drop()+5 && z1 <= p_head_fin_h()/2-5 &&
    x0 >= p_head_slat_overlap()/2+p_fit_clearance()/2+5 &&
    x1+5 <= p_head_fin_heel_x() + (p_head_fin_w()-p_head_fin_heel_x()) *
        (p_head_fin_h()/2-z1)/(p_head_fin_h()-p_head_fin_toe_h()) &&
    x1+5 <= p_head_fin_w()-p_head_fin_forefoot_setback() :
    z0 >= max(0,(2/3)*p_bottle_d()-x0)+5 && z1 <= 3*p_bottle_d()-5 &&
    x0 >= (p_fin_board_w()-2*p_wood_t())/2+p_fit_clearance()/2+5 &&
    x1 <= p_fin_board_w()-2*p_wood_t()-5;
// Keep rulers beyond the half-lap ends when builders change stock dimensions.
// These margins preserve the reference build's X=30 / X=42 positions.
function fr_joint_margin(kind) = kind == "head" ? 5.9 : 7.4;
function fr_x(kind) = (kind == "head" ? p_head_slat_overlap()/2
                     : (p_fin_board_w()-2*p_wood_t())/2)
                     + p_fit_clearance()/2 + fr_joint_margin(kind);
// v6.6.9: the scale runs PAST +-bottle radius, by 10 mm plus a 5 mm margin
// shown above that (fr_range_beyond() = 15), rounded up to the next 5 mm mark
// so it ends on a half-centimetre tick: +-60 at Ø84 / Ø90. The buoyancy
// workbench predicted a waterline above the bottle top (stern awash), which the
// old scale could not show. History: v6.6.5 stopped 10 mm SHORT of the radius
// ("the waterline cannot pass one radius" -- wrong for a heavy turtle), v6.6.8
// rounded that up to +-35. Marks that do not fit the fin are still dropped.
function fr_range_beyond() = 15;
function fr_half_range() = ceil((p_bottle_d()/2 + fr_range_beyond()) / 5) * 5;
// value label; the zero carries the unit as one string so it reads "0 mm"
// on both faces (face B is engraved mirrored) -- v6.6.8, was "mm" above the 0
function fr_value_text(v) = v == 0 ? "0 mm" : str(v > 0 ? "+" : "", v);
function fr_tick_length(v) = v%10 == 0 ? 8 : v%5 == 0 ? 6 : 3;
function fr_tick_width(v) = v == 0 ? 0.6 : 0.25;
function fr_tick_values(kind, zero) = [for (v=[-fr_half_range():fr_half_range()])
    if (fr_fits(kind,fr_x(kind),fr_x(kind)+fr_tick_length(v),
                zero+v-fr_tick_width(v)/2,zero+v+fr_tick_width(v)/2)) v];
function fr_range(kind, zero) = let(values=fr_tick_values(kind,zero))
    assert(len(values)>0,"Fin has no room for a ruler") [min(values),max(values)];
module fin_ruler_2d(kind, zero, mirrored=false) {
    x = fr_x(kind);
    for (v=[-fr_half_range():fr_half_range()]) {
        z = zero+v;
        l = fr_tick_length(v);
        w = fr_tick_width(v);
        if (fr_fits(kind,x,x+l,z-w/2,z+w/2))
            translate([x,z-w/2]) square([l,w]);
        s = fr_value_text(v);
        if (v%10 == 0 && fr_fits(kind,x+10,x+10+fr_label_w(s),z-1.7,z+1.7))
            translate([x+10,z-1.5]) fr_label(s,mirrored);
    }
}
module fin_ruler_recess(kind, zero, thickness) {
    assert(thickness > 2*fr_depth(), "Fin must be thicker than both engravings.");
    for (side=[-1,1])
        translate([0,side*(thickness/2-fr_depth()/2+p_eps()/2),0])
            rotate([90,0,0]) linear_extrude(height=fr_depth()+p_eps(),center=true)
                fin_ruler_2d(kind,zero,side==1);
}
// v6.6.6: the bare scale for a printed (paper / sticker) ruler. Same ticks,
// labels and +-fr_half_range() span as the engraving, but no fin-fit
// predicates, so one print serves both the head and the rear fin. Ticks start
// at X = 0; the zero mark is on Y = 0. build/export_ruler_svg.py exports it.
// font = "" draws the font-free stroke digits used for the engraving. v6.6.8:
// the paper export passes a real font ("Mulish:style=Regular", registered by
// the caller with use <...ttf>); size = text size, 3 -> ~3 mm tall digits,
// matching the stroke digits. The engraved fins always keep the strokes.
module fin_ruler_scale_2d(font = "", size = 3) {
    h = fr_half_range();
    for (v = [-h:h]) {
        translate([0, v - fr_tick_width(v)/2]) square([fr_tick_length(v), fr_tick_width(v)]);
        if (v % 10 == 0) {
            if (font == "") translate([10, v - 1.5]) fr_label(fr_value_text(v));
            else translate([10, v]) text(fr_value_text(v), font = font, size = size,
                                         halign = "left", valign = "center", $fn = 48);
        }
    }
}
// [bundle] end   <fin_ruler.scad>

function rf_t()             = p_wood_t();
function rf_fin_width()     = p_fin_board_w();   // 95 -- one board wide (v5.7.0; was +15 mm tab = 108)
// v7.8.0: the fin top follows the (now full-board) solar holder so the panel
// rests on fin + holder in one plane. The shafts keep their old datum,
// 3d - 3t (the pre-v7.8.0 fin top less the old 3t holder).
// v7.10.0: the panel plane is tilted (rf_panel_z_at()); rf_fin_height() is
// now its height over the red crossbar's centre line (the pivot). The fin
// top is cut to that plane: since v7.13.0 higher at its front edge (toward
// the body), lower at its rear -- the panel's rear edge is lowest.
function rf_fin_height()    = rf_upper_shaft_z0() + rf_solar_holder_h();          // 311 (252 before v7.8.0)
function rf_diag()          = (2/3) * p_bottle_d();                              // 54.667
function rf_shaft_length()  = p_rear_shaft_len();                               // 403 (418 v5.3.0-v5.6.0)
function rf_shaft_width()   = p_rear_shaft_width();                             // 60 (== John height)
function rf_solar_holder_len() = p_solar_panel_w();                            // 148
function rf_solar_holder_h()   = p_solar_holder_h();                            // 85 (95 v7.8.0-v7.10.2, 3t = 36 before)
// v7.10.2: T profile -- band under the panel + stem around the fin slot.
// Height of the band's underside, and the stem's half-width.
function rf_solar_band_z()     = rf_solar_holder_h() - p_solar_holder_band_h();    // 71
function rf_solar_stem_half(clear) = (rf_t() + clear) / 2 + p_solar_holder_stem_margin(); // 30.1
function rf_solar_slot_depth() = rf_solar_holder_h() / 2;                       // 47.5
function rf_solar_notch_x0()   = rf_fin_width() - 2 * rf_t();                    // 71 == p_rear_shaft_rear_x()
function rf_shaft_rear_x()     = rf_solar_notch_x0();                            // 71
function rf_shaft_front_x()    = rf_shaft_rear_x() - rf_shaft_length();
function rf_joint_meet_x()     = rf_shaft_rear_x() / 2;
function rf_upper_shaft_z0()   = 3 * p_bottle_d() - 3 * rf_t();                  // 216, unchanged by v7.8.0
// v7.11.1: the shafts clamp the bottle at the PORT height (bottle + the
// builder's connection fit), flush with the Little Johns they bolt to -- the
// website generator's rule, lifted here. Equal to p_bottle_d() at defaults.
function rf_lower_shaft_z0()   = rf_upper_shaft_z0() - p_port_height() - rf_t();
function rf_solar_meet_z()     = rf_upper_shaft_z0() + rf_solar_slot_depth();

// ---- solar panel (v7.9.0: centred on the red crossbar) ----
// The panel's centre line (its two long-side mounting holes) sits over the
// red crossbar's centre; it overhangs equally fore and aft.
function rf_panel_cx()         = rf_solar_notch_x0() + rf_t() / 2;                   // 77 (crossbar centre = tilt pivot)
function rf_panel_hole_y()     = p_solar_panel_w() / 2 - p_solar_panel_hole_inset(); // 69
function rf_panel_pilot_depth() = p_solar_panel_screw_len() - p_solar_panel_t() + 2; // 15.5
// v7.10.0 tilt: panel underside plane. rf_panel_tilt() is the SIGNED slope
// angle, positive rising toward +X (aft). v7.13.0: p_solar_panel_tilt_dir()
// = -1, so it falls toward the rear (-15) and the panel faces away from the
// sails; +1 restores the v7.10.0 front-down tilt.
function rf_panel_tilt()       = p_solar_panel_tilt_dir() * p_solar_panel_tilt();   // -15
function rf_panel_z_at(x)      = rf_fin_height() + (x - rf_panel_cx()) * tan(rf_panel_tilt());
// The screws are square to the panel, so they lean 15 deg inside the 12 mm
// crossbar. The hole line is set off the crossbar centre by half the pilot's
// horizontal drift (aft of it when the rear is low), so each pilot crosses
// the centre at mid-depth.
function rf_panel_pilot_drift() = rf_panel_pilot_depth() * sin(rf_panel_tilt());    // -3.1 (signed; M3 x 12 pilot)
function rf_panel_hole_x()     = rf_panel_cx() - rf_panel_pilot_drift() / 2;        // 78.6 (75.4 front-down)
function rf_panel_x0()         = rf_panel_hole_x() - p_solar_panel_h() / 2 * cos(rf_panel_tilt()); // front edge (plan)
function rf_fin_top_front()    = rf_panel_z_at(0);                                   // 321.6 (280.4 front-down)
function rf_fin_top_rear()     = rf_panel_z_at(rf_fin_width());                      // 296.2 (305.8 front-down)
// the fin's top over the solar slot (the slot must open through it)
function rf_fin_top_at_slot(clear = 0) =
    max(rf_panel_z_at(rf_solar_notch_x0() - clear / 2),
        rf_panel_z_at(rf_solar_notch_x0() + rf_t() + clear / 2));
// the panel's lowest edge, whichever end it is (plan X, and height)
function rf_panel_x1()         = rf_panel_x0() + p_solar_panel_h() * cos(rf_panel_tilt()); // rear edge (plan)
function rf_panel_low_z()      = min(rf_panel_z_at(rf_panel_x0()), rf_panel_z_at(rf_panel_x1()));

// Place children in the panel's own frame: origin on its underside at the
// middle of its hole line, X along the panel (aft), Z normal to it (up).
module rf_panel_frame() {
    translate([rf_panel_hole_x(), 0, rf_panel_z_at(rf_panel_hole_x())])
        rotate([0, -rf_panel_tilt(), 0]) children();
}

function rf_ruler_zero() = rf_lower_shaft_z0() + rf_t() + p_port_height()/2;

module rf_assert_valid(half_lap, solar_clear, hole_from_front, hole_d) {
    t = rf_t();
    assert(t > 0 && p_bottle_h() > p_bottle_cap_h() && p_bottle_cap_d() > 0);
    assert(p_bottle_d() > 0 && p_fin_board_w() > 2 * t);
    assert(p_solar_panel_w() > 0 && p_solar_panel_h() > 0 && p_solar_panel_t() > 0);
    assert(half_lap >= 0 && solar_clear >= 0);
    assert(rf_shaft_front_x() < 0 && rf_joint_meet_x() > half_lap / 2);
    assert(rf_shaft_width() > t + half_lap);
    assert(half_lap < t && half_lap < p_bottle_d());
    assert(rf_lower_shaft_z0() - half_lap / 2 >= rf_diag(),
           "rear_fin: lower joint intersects the diagonal fin edge.");
    assert(rf_fin_width() > rf_diag());
    assert(solar_clear < t && rf_solar_notch_x0() > solar_clear / 2);
    assert(rf_solar_band_z() > rf_solar_slot_depth()
           && 2 * rf_solar_stem_half(solar_clear) < rf_solar_holder_len(),
           "rear_fin: solar crossbar T: slot must end below the band, stem narrower than the bar.");
    assert(hole_d > 0 && hole_d < rf_shaft_width(),
           "rear_fin: M5 hole wider than the shaft.");
    assert(hole_from_front - p_eco_lock_from_clamp() > hole_d / 2
           && rf_shaft_front_x() + hole_from_front + hole_d / 2 < 0,
           "rear_fin: shaft clamp + collar-lock holes must stay in the forward, unjointed portion.");
    // panel centre-hole M3s (v7.9.0): land on the crossbar's top edge, clear
    // of its ends, and the pilot stays above the bottom chamfers
    assert(rf_panel_hole_y() + p_solar_m3_pilot_d() / 2 < rf_solar_holder_len() / 2 - 1,
           "rear_fin: panel centre holes fall off the end of the solar crossbar.");
    assert(rf_panel_pilot_depth() < p_solar_holder_band_h(),
           "rear_fin: panel M3 pilot runs out of the crossbar's band.");
    // v7.10.3 band-end cuts + inside radii
    let(c = p_solar_holder_end_cut(), r = p_solar_holder_corner_r(),
        arm = rf_solar_holder_len() / 2 - rf_solar_stem_half(solar_clear),
        d = rf_solar_holder_len() / 2 - rf_panel_hole_y() - p_solar_m3_pilot_d() / 2)
    assert(c < p_solar_holder_band_h() && c + r < arm,
           "rear_fin: band-end cut + inside radius do not fit the band arm.")
    assert(rf_panel_pilot_depth() * cos(rf_panel_tilt()) <= p_solar_holder_band_h() - c + d - 2,
           str("rear_fin: panel M3 pilot comes within 2 mm of the band-end cut (pilot ",
               rf_panel_pilot_depth(), " deep, ", d, " mm from the end)."));
    assert(p_solar_m3_pilot_d() < t / 2,
           "rear_fin: panel M3 pilot too wide for the crossbar edge.");
    // tilt: the leaning pilot keeps >= 2 mm of wood each side in the crossbar
    assert(p_solar_panel_tilt() >= 0 && p_solar_panel_tilt() < 45, "rear_fin: panel tilt out of range.");
    assert(abs(p_solar_panel_tilt_dir()) == 1, "rear_fin: p_solar_panel_tilt_dir() must be +1 or -1.");
    assert(abs(rf_panel_pilot_drift()) / 2 + p_solar_m3_pilot_d() / 2 <= t / 2 - 2,
           "rear_fin: tilted panel M3 pilot breaks out of the crossbar faces.");
    // the panel's low edge stays clear above the upper green shaft
    assert(rf_panel_low_z() > rf_upper_shaft_z0() + t + 10,
           "rear_fin: tilted panel's low edge comes down onto the upper shaft.");
}

module rear_fin_blank(half_lap = p_fit_clearance(), solar_clear = p_fit_clearance(),
                fn = undef, colored = true) {
    t = rf_t(); eps = p_eps();
    nn = fn == undef ? p_fn_wood() : fn;
    // colour code: yellow fin. Neutral: p_wood_shade_fin(), shared with the
    // ballast fin so the two large fins read as a pair.
    wood_color([1, 0.72, 0.05], colored, p_wood_shade_fin()) rotate([90, 0, 0])
        linear_extrude(height = t, center = true, $fn = nn) difference() {
            // v7.10.0: top edge cut to the tilted panel plane
            polygon([[0, rf_diag()], [rf_diag(), 0],
                     [rf_fin_width(), 0], [rf_fin_width(), rf_fin_top_rear()],
                     [0, rf_fin_top_front()]]);
            for (z = [rf_upper_shaft_z0(), rf_lower_shaft_z0()])
                translate([-eps, z - half_lap / 2])
                    square([rf_joint_meet_x() + half_lap / 2 + eps, t + half_lap]);
            translate([rf_solar_notch_x0() - solar_clear / 2,
                       rf_solar_meet_z() - solar_clear / 2])
                square([t + solar_clear,
                        rf_fin_top_at_slot(solar_clear) - rf_solar_meet_z() + solar_clear / 2 + eps]);
        }
}

module rear_fin(half_lap = p_fit_clearance(), solar_clear = p_fit_clearance(),
                fn = undef, colored = true) {
    difference() {
        rear_fin_blank(half_lap, solar_clear, fn, colored);
        fin_ruler_recess("rear", rf_ruler_zero(), rf_t());
    }
}

module bottle_holder_shaft(z0 = 0, half_lap = p_fit_clearance(),
                           hole_from_front = undef, hole_d = undef, fn = undef,
                           colored = true) {
    t = rf_t(); eps = p_eps();
    nn  = fn == undef ? p_fn_wood() : fn;
    hff = hole_from_front == undef ? p_rear_shaft_hole_from_front() : hole_from_front;
    hd  = hole_d == undef ? p_m5_hole_d() : hole_d;
    wood_color([0.2, 0.38, 0.05], colored, p_wood_shade_rear_fin()) difference() {
        translate([rf_shaft_front_x(), -rf_shaft_width() / 2, z0])
            cube([rf_shaft_length(), rf_shaft_width(), t]);
        // v7.0.0: centred M5 clamp hole + centred collar-lock hole, matching
        // the Little John (the lock sits p_eco_lock_from_clamp() nearer the core)
        for (x = [hff, hff - p_eco_lock_from_clamp()])
            translate([rf_shaft_front_x() + x, 0, z0 - eps])
                cylinder(d = hd, h = t + 2 * eps, $fn = 16);
        translate([rf_joint_meet_x() - half_lap / 2, -(t + half_lap) / 2, z0 - eps])
            cube([rf_shaft_rear_x() - rf_joint_meet_x() + half_lap / 2 + eps,
                  t + half_lap, t + 2 * eps]);
    }
}

module solar_panel_holder(solar_clear = p_fit_clearance(), fn = undef,
                          colored = true) {
    t = rf_t(); eps = p_eps();
    nn = fn == undef ? p_fn_wood() : fn;
    L = rf_solar_holder_len(); H = rf_solar_holder_h();
    Ht = H + t * abs(tan(rf_panel_tilt()));       // before the top bevel
    zt = rf_solar_band_z(); f = rf_solar_stem_half(solar_clear);
    c = p_solar_holder_end_cut(); r = p_solar_holder_corner_r();
    wood_color("red", colored, p_wood_shade_rear_fin()) difference() {
        translate([rf_solar_notch_x0(), 0, rf_upper_shaft_z0()]) difference() {
            rotate([90, 0, 90]) translate([-L / 2, 0, 0])
                linear_extrude(height = t, $fn = nn) difference() {
                    // v7.10.2: T -- stem around the fin slot, band on top.
                    // v7.10.3: 45 deg cuts off the band ends' bottom corners
                    // and a radius r in the two inside corners.
                    union() {
                        polygon([[L / 2 - f, 0], [L / 2 + f, 0], [L / 2 + f, zt],
                                 [L - c, zt], [L, zt + c], [L, Ht], [0, Ht],
                                 [0, zt + c], [c, zt], [L / 2 - f, zt]]);
                        for (s = [-1, 1])
                            translate([L / 2 + s * f, zt - r]) difference() {
                                translate([s > 0 ? 0 : -r, 0]) square([r, r + eps]);
                                translate([s * r, 0]) circle(r = r, $fn = 48);
                            }
                    }
                    translate([(L - t - solar_clear) / 2, -eps])
                        square([t + solar_clear, rf_solar_slot_depth() + solar_clear / 2 + eps]);
                }
            // v7.10.0: top edge bevelled to the tilted panel plane (pivot at
            // the crossbar centre line, rf_fin_height())
            translate([t / 2, 0, H]) rotate([0, -rf_panel_tilt(), 0])
                translate([-2 * t, -L, 0]) cube([4 * t, 2 * L, 2 * t]);
        }
        rf_panel_pilots();
    }
}

// v7.9.0 pilots for the panel's two centre-hole M3s, in the crossbar's top
// edge; v7.10.0: square to the tilted panel. World (rear-fin local) frame.
module rf_panel_pilots() {
    for (y = [-1, 1])
        rf_panel_frame() translate([0, y * rf_panel_hole_y(), -rf_panel_pilot_depth()])
            cylinder(d = p_solar_m3_pilot_d(), h = rf_panel_pilot_depth() + p_eps(), $fn = 16);
}

module rear_fin_assembly(half_lap = p_fit_clearance(), solar_clear = p_fit_clearance(),
                         exploded = 0, fn = undef, colored = true) {
    rf_assert_valid(half_lap, solar_clear,
                    p_rear_shaft_hole_from_front(), p_m5_hole_d());
    rear_fin(half_lap, solar_clear, fn, colored);
    translate([-exploded, 0,  exploded]) bottle_holder_shaft(rf_upper_shaft_z0(), half_lap, fn = fn, colored = colored);
    translate([-exploded, 0, -exploded]) bottle_holder_shaft(rf_lower_shaft_z0(), half_lap, fn = fn, colored = colored);
    translate([ exploded, 0,  exploded]) solar_panel_holder(solar_clear, fn, colored);

    echo("REAR FIN: shaft length = ", rf_shaft_length(),
         " | hole from front (TB-07) = ", p_rear_shaft_hole_from_front(),
         " | slot opening = ", rf_t() + half_lap);
    echo("REAR FIN: solar crossbar h = ", rf_solar_holder_h(), " | fin h = ", rf_fin_height(),
         " | panel centred at X = ", rf_panel_cx(), " (", rf_panel_x0(), " .. ",
         rf_panel_x0() + p_solar_panel_h(), ") | panel M3 x ", p_solar_panel_screw_len(),
         " at Y = +-", rf_panel_hole_y(), ", pilot ", rf_panel_pilot_depth(), " deep");
}
// [bundle] end   <../lib/rear_fin.scad>
// [bundle] begin use <../lib/fin_ruler.scad>
// [bundle] already inlined: fin_ruler.scad
// [bundle] end   <../lib/fin_ruler.scad>
// [bundle] begin use <../lib/head_fin.scad>
// ==========================================================================
//  Turtle Body -- head fin: front fin  (lib module)
// --------------------------------------------------------------------------
//  The rear fin's counterpart on the front (-X) port. Three wooden pieces:
//  one vertical triangular fin and two flat bottle-holder slats, one above
//  and one below the front bottle. The slats bolt to the front port's Little
//  John M5 pairs exactly like the rear-fin shafts, run the length of the
//  bottle, and half-lap into the fin, whose rear edge abuts the bottle base.
//
//  Local frame (installed by the full turtle):
//    X = along the bottle axis, outward. X = 0 is the fin's rear edge = the
//        bottle base. Slats run X = -reach .. overlap; fin X = 0 .. width.
//    Y = across (slat width, fin thickness), centred on the bottle axis.
//    Z = vertical, centred on the bottle axis, +Z = physically UP (v6.3.0).
//        Slats at Z = +-(d/2 .. d/2+t).
//
//  Fin width (X) = the widest board, p_fin_board_w(): the fin is cut across
//  one board. v6.3.1 profile: the top edge runs out to p_head_fin_heel_x()
//  (where the slats end); the leading edge slopes down and FORWARD to a
//  vertical flat toe, p_head_fin_toe_h() tall, at the full width; the bottom
//  edge is full width. v6.3.2: the fin also drops p_head_fin_drop() below
//  that, with a raked forefoot (bottom-front corner set back by
//  p_head_fin_forefoot_setback()); the rear edge runs straight down. Earlier: v5.8.0 symmetric spear head (both corners cut
//  to a flat nose); v6.3.0 the mirror slope (full width along the top).
//
//  Half-laps split the X = 0..overlap common zone at overlap/2: fin slots
//  open from its rear edge, slat slots open from their outer ends. Clearance
//  is 0.2 mm TOTAL, centred on the 12 mm board (opening 12.2), as the rear
//  fin. Built and tested by the maintainer; kept (v7.3.0).
//
//  Definitions only. Geometry is emitted by head_fin_assembly() or the
//  individual part modules.
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>
// [bundle] begin use <util.scad>
// [bundle] already inlined: util.scad
// [bundle] end   <util.scad>
// [bundle] begin use <fin_ruler.scad>
// [bundle] already inlined: fin_ruler.scad
// [bundle] end   <fin_ruler.scad>

function hf_t()            = p_wood_t();
function hf_fin_width()    = p_head_fin_w();          // 93
function hf_fin_height()   = p_head_fin_h();          // 156
function hf_heel_x()       = p_head_fin_heel_x();     // 48: top-edge length
function hf_toe_h()        = p_head_fin_toe_h();      // 24: bottom-front flat
function hf_drop()         = p_head_fin_drop();       // 36: extension below the toe
function hf_setback()      = p_head_fin_forefoot_setback();   // 18
function hf_bottom_z()     = -hf_fin_height() / 2 - hf_drop();  // -114
// leading-edge X at height z (top heel -> top of the toe flat)
function hf_leading_x(z)   = hf_heel_x()
    + (hf_fin_width() - hf_heel_x())
      * (hf_fin_height() / 2 - z) / (hf_fin_height() - hf_toe_h());
function hf_overlap()      = p_head_slat_overlap();   // 48
function hf_joint_meet_x() = hf_overlap() / 2;        // 24
function hf_slat_length()  = p_head_slat_len();       // 382
function hf_slat_width()   = p_head_slat_width();     // 60
function hf_slat_rear_x()  = hf_overlap();
function hf_slat_front_x() = hf_slat_rear_x() - hf_slat_length();   // -334
// The slats sit flush against the port's Little Johns, so they follow the
// PORT height (== bottle diameter here; the HopeTurtles.org generator adds
// the builder's fit offset to it, v6.3.5).
function hf_upper_slat_z0() = p_port_height() / 2;                  // 42
function hf_lower_slat_z0() = -p_port_height() / 2 - hf_t();        // -54

module hf_assert_valid(half_lap, hole_from_front, hole_d) {
    t = hf_t();
    assert(t > 0 && p_bottle_d() > 0 && p_fin_board_w() > 2 * t);
    assert(half_lap >= 0 && half_lap < t);
    assert(hf_overlap() > half_lap && hf_overlap() < hf_fin_width(),
           "head_fin: slat overlap must sit inside the fin width.");
    assert(hf_heel_x() >= hf_overlap() && hf_heel_x() < hf_fin_width(),
           "head_fin: the top edge must reach at or beyond the slat ends.");
    assert(hf_toe_h() >= 0 && hf_toe_h() < hf_fin_height(),
           "head_fin: the bottom-front flat must be shorter than the fin.");
    assert(hf_drop() >= 0 && hf_setback() >= 0
           && hf_setback() < hf_fin_width() - hf_heel_x(),
           "head_fin: forefoot setback leaves no bottom edge.");
    // every slat end (both faces) must stay behind the sloping leading edge
    for (z = [hf_lower_slat_z0(), hf_lower_slat_z0() + t,
              hf_upper_slat_z0(), hf_upper_slat_z0() + t])
        assert(hf_leading_x(z) > hf_overlap(),
               "head_fin: a slat end pokes through the fin's leading edge.");
    assert(hf_upper_slat_z0() + t + half_lap / 2 < hf_fin_height() / 2,
           "head_fin: upper slat slot breaks out of the fin's top edge.");
    assert(hf_slat_width() > t + half_lap);
    assert(hole_d > 0 && hole_d < hf_slat_width(),
           "head_fin: M5 hole wider than the slat.");
    assert(hole_from_front - p_eco_lock_from_clamp() > hole_d / 2
           && hf_slat_front_x() + hole_from_front + hole_d / 2 < 0,
           "head_fin: slat hole must stay in the unjointed portion, behind the bottle base.");
}

module head_fin_blank(half_lap = p_fit_clearance(), fn = undef, colored = true) {
    t = hf_t(); eps = p_eps();
    nn = fn == undef ? p_fn_wood() : fn;
    W = hf_fin_width(); H2 = hf_fin_height() / 2;
    // colour code: blue fin. Neutral: p_wood_shade_fin(), shared with the
    // rear and ballast fins.
    wood_color([0.15, 0.45, 0.85], colored, p_wood_shade_fin()) rotate([90, 0, 0])
        linear_extrude(height = t, center = true, $fn = nn) difference() {
            polygon([[0, hf_bottom_z()], [W - hf_setback(), hf_bottom_z()],
                     [W, -H2], [W, -H2 + hf_toe_h()],
                     [hf_heel_x(), H2], [0, H2]]);
            for (z = [hf_upper_slat_z0(), hf_lower_slat_z0()])
                translate([-eps, z - half_lap / 2])
                    square([hf_joint_meet_x() + half_lap / 2 + eps, t + half_lap]);
        }
}

module head_fin(half_lap = p_fit_clearance(), fn = undef, colored = true) {
    difference() {
        head_fin_blank(half_lap, fn, colored);
        fin_ruler_recess("head", 0, hf_t());
    }
}

module head_slat(z0 = 0, half_lap = p_fit_clearance(),
                 hole_from_front = undef, hole_d = undef, colored = true) {
    t = hf_t(); eps = p_eps();
    hff = hole_from_front == undef ? p_head_slat_hole_from_front() : hole_from_front;
    hd  = hole_d == undef ? p_m5_hole_d() : hole_d;
    wood_color([0.55, 0.2, 0.7], colored, p_wood_shade_rear_fin()) difference() {
        translate([hf_slat_front_x(), -hf_slat_width() / 2, z0])
            cube([hf_slat_length(), hf_slat_width(), t]);
        // v7.0.0: centred M5 clamp hole + centred collar-lock hole, matching
        // the Little John (the lock sits p_eco_lock_from_clamp() nearer the core)
        for (x = [hff, hff - p_eco_lock_from_clamp()])
            translate([hf_slat_front_x() + x, 0, z0 - eps])
                cylinder(d = hd, h = t + 2 * eps, $fn = 16);
        translate([hf_joint_meet_x() - half_lap / 2, -(t + half_lap) / 2, z0 - eps])
            cube([hf_slat_rear_x() - hf_joint_meet_x() + half_lap / 2 + eps,
                  t + half_lap, t + 2 * eps]);
    }
}

module head_fin_assembly(half_lap = p_fit_clearance(), exploded = 0,
                         fn = undef, colored = true) {
    hf_assert_valid(half_lap, p_head_slat_hole_from_front(), p_m5_hole_d());
    translate([exploded, 0, 0]) head_fin(half_lap, fn, colored);
    translate([0, 0,  exploded]) head_slat(hf_upper_slat_z0(), half_lap, colored = colored);
    translate([0, 0, -exploded]) head_slat(hf_lower_slat_z0(), half_lap, colored = colored);

    echo("HEAD FIN: fin = ", hf_fin_width(), " x ", hf_fin_height() + hf_drop(),
         " | slat length = ", hf_slat_length(),
         " | hole from front = ", p_head_slat_hole_from_front(),
         " | half-lap engagement = ", p_head_half_lap_engagement(),
         " | slot opening = ", hf_t() + half_lap);
}
// [bundle] end   <../lib/head_fin.scad>
// [bundle] begin use <../lib/control_cap.scad>
// ==========================================================================
//  Turtle Body -- control cap  (lib module)
// --------------------------------------------------------------------------
//  The large stationary disk. Its insert enters the cut bottle body; the
//  rotating cage sits above its flat outer face. NOT the bottle's Ø31 screw
//  cap. See CLAUDE.md s7 / s8.
//
//  TB-03: 5 mm roof + 2 mm internal boss (7 mm axle bearing length).
//  v6.5.1: boss removed by default (p_cap_boss_depth() = 0) -- the inside
//  of the cap is flat; the axle bears over the 5 mm roof only.
//  The boss is joined to the roof with a Boolean overlap and survives the
//  cavity subtraction; the central bore passes through both.
//
//  The bore carries an O-RING GLAND (`oring_gland`, on by default): an
//  annular groove in the bore wall that seats a round-section rotary-seal
//  O-ring against the spinning axle round section, waterproofing the bore.
//  The O-ring is cast in lib/silicone_ring_mold.scad; its ID is tied to the
//  axle shaft (p_axle_oring_id() = p_axle_round_d()).
//
//  Optional SIDE TABS (`side_tabs`, off by default in this module but ON in
//  the wrapper): two internal ribs on the hollow insert cavity's inner wall,
//  rooted at the cavity floor, that continue past the top lip as a free
//  full-wall-thickness post with a gradual inward taper near the free tip.
//  Both tabs slide sideways together by `tab_side_offset_p` (the same
//  real-world direction, not mirrored) instead of rotating about the cap
//  axis; the flat inner face sits at `r_inner`, measured INWARD from the
//  insert's TRUE outer wall by `tab_wall_inset_p` (not from the cavity
//  wall the rib's outer face clips to). See cap_side_tabs() below. Not
//  validated -- a fit/registration experiment.
//
//  Optional TAB WIRE HOLE (`tab_wire_hole`, off by default, ON in the
//  wrapper alongside side_tabs): a round channel drilled down each side
//  tab from its exposed free tip to a point inside the cap body, breaking
//  through the tab's inner face into the hollow cavity -- for routing
//  button wires from outside, down through the tab, into the cap interior.
//
//  Optional REFERENCE ETCH LINE (`etch_line`, off by default): a shallow,
//  narrow groove recessed into the cavity ceiling marking the diameter
//  axis that runs through the centre bore and both button centres --
//  a visual alignment mark only, no structural role. See
//  cap_axis_etch_line() below.
//
//  Button holes can carry an off-axis slide (`button_offset`, 0 by
//  default) -- both holes move the same real-world direction, mirroring
//  the tab slide convention -- so they can sit off the etched axle line.
//  See cap_button_holes_cut() below.
//
//  Optional USB-C PORT HOLE (`usbc_hole`, off by default): a single round
//  through-hole on the same circle as the two button holes, centred on
//  the short arc between them (off button_axis entirely). See
//  cap_usbc_hole_cut() below.
//
//  Three opt-out flags (all default to the production cap) let the same
//  module make the experimental CONTROL PLUG for the PVC-pipe control
//  tower (lib/control_tower.scad): `button_holes = false` drops the
//  two button holes, `axle_bore = false` drops the shaft bore (and with it
//  the O-ring gland), and `usbc_center = true` moves the USB-C hole onto the
//  cap axis, where the shaft bore was.
//
//  Definitions only. Geometry is emitted by control_cap().
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>
// [bundle] begin use <util.scad>
// [bundle] already inlined: util.scad
// [bundle] end   <util.scad>

function cap_taper_od_at(z_local, top_od, bot_od, insert_len) =
    top_od + (bot_od - top_od) * (z_local / insert_len);

// solid outer form: disk + straight insert + entry chamfer, less the seal grooves
module cap_plug_outer(disk_od, roof_t, insert_len, insert_od,
                      chamfer_h, chamfer_delta,
                      band_enable, band_count, band_z1, band_z2,
                      band_w, band_depth, band_chamfer = 0) {
    top_od = insert_od;
    bot_od = insert_od;
    straight_h = insert_len - chamfer_h;

    module base_body() {
        union() {
            cylinder(h = roof_t, d = disk_od);
            translate([0, 0, roof_t])
                cylinder(h = straight_h, d1 = top_od,
                         d2 = cap_taper_od_at(straight_h, top_od, bot_od, insert_len));
            if (chamfer_h > 0)
                translate([0, 0, roof_t + straight_h])
                    cylinder(h = chamfer_h,
                             d1 = cap_taper_od_at(straight_h, top_od, bot_od, insert_len),
                             d2 = max(0.1, bot_od - chamfer_delta));
        }
    }

    // One groove. band_chamfer > 0 (v7.7.1) breaks both OUTER edges of the
    // groove (where its walls meet the insert surface) with a 45-deg chamfer
    // of that size, so an O-ring rolled on / pushed past is not nicked. The
    // chamfer is skipped on an edge that sits flush with the shoulder or the
    // insert end. Built as one rotate_extrude profile.
    module one_groove(center_z) {
        z0 = clamp(center_z - band_w / 2, 0, insert_len);
        z1 = clamp(center_z + band_w / 2, 0, insert_len);
        r0 = cap_taper_od_at(z0, top_od, bot_od, insert_len) / 2;   // insert surface radius
        r1 = cap_taper_od_at(z1, top_od, bot_od, insert_len) / 2;
        c0 = z0 >= band_chamfer ? band_chamfer : 0;
        c1 = insert_len - z1 >= band_chamfer ? band_chamfer : 0;
        e  = p_eps();
        if (z1 > z0)
            translate([0, 0, roof_t])
                rotate_extrude()
                    polygon([[max(0.05, r0 - band_depth), z0], [r0 - c0, z0],
                             [r0 + e, z0 - c0 - e],
                             [r1 + e, z1 + c1 + e],
                             [r1 - c1, z1], [max(0.05, r1 - band_depth), z1]]);
    }

    difference() {
        base_body();
        if (band_enable) {
            if (band_count >= 1) one_groove(band_z1);
            if (band_count >= 2) one_groove(band_z2);
        }
    }
}

module cap_cavity_cut(roof_t, insert_len, insert_od, insert_wall_t,
                      chamfer_h, chamfer_delta) {
    inner_top_od = max(1, insert_od - 2 * insert_wall_t);
    inner_bot_od = inner_top_od;
    inner_tip_od = max(0.5, inner_bot_od - max(0, chamfer_delta));
    straight_h = insert_len - chamfer_h;
    union() {
        translate([0, 0, roof_t - p_eps()])
            cylinder(h = straight_h + 2 * p_eps(), d1 = inner_top_od, d2 = inner_bot_od);
        if (chamfer_h > 0)
            translate([0, 0, roof_t + straight_h])
                cylinder(h = chamfer_h + p_eps(), d1 = inner_bot_od, d2 = inner_tip_od);
    }
}

// Button holes can carry an off-axis slide (`offset`, 0 by default): both
// holes move the same real-world direction and magnitude, off the nominal
// button axis -- mirrors the tab-pair slide convention in cap_side_tabs(),
// so holes and tabs can be slid off the same etched reference line
// together.
module cap_button_holes_cut(roof_t, button_d, axis, radius, offset = 0) {
    module hole(x, y)
        translate([x, y, -p_eps()]) cylinder(h = roof_t + 2 * p_eps(), d = button_d);
    if (axis == "x") { hole(radius, offset); hole(-radius, offset); }
    else             { hole(offset, radius); hole(offset, -radius); }
}

// Two internal ribs ("side tabs") on the hollow insert cavity's inner
// wall, one on each side along the button axis. Each tab has two stacked
// segments. Only the OUTER face (the one that would otherwise poke past
// the cap's own round wall) is curved to match that wall; the INNER face
// and the two tangential SIDE faces stay flat/straight, parallel-sided,
// exactly as in the original flat-cube tab:
//   - RIB (Z = roof_t .. roof_t + lip_h): rooted at the cavity floor (the
//     "inside bottom" where the hollow meets the solid roof/boss), thin --
//     spans from the flat inner face (r_inner) out to the cavity wall
//     radius (r_outer), i.e. filling in the sides of the circular interior
//     locally. r_inner is measured INWARD from the insert's TRUE outer
//     wall (r_wall) by tab_wall_inset -- not from the cavity wall r_outer
//     the rib's own outer face clips to. Built as a flat
//     tab_width x (r_outer - r_inner) block, then INTERSECTED with a
//     cylinder at the cavity-wall radius -- this only clips the block's
//     far outer corners back onto the wall's arc; the flat inner face and
//     flat parallel sides are untouched (the intersection doesn't reach
//     them).
//   - LIP EXTENSION (Z = roof_t + lip_h .. + tab_overhang): above the top
//     lip (chamfer tip) there is no cap material at all, so this segment
//     is widened to run out to the insert's own TRUE outer wall (r_wall)
//     -- same flat parallel sides as the rib -- then intersected with a
//     cylinder at that radius, so only ITS outer corners get clipped onto
//     that (larger) arc.
// Above tab_taper_start_offset mm BELOW the lip, the INNER face stops being
// flat: from that Z up to the free tip it leans inward (radially), gaining
// tab_taper_gain (total, radially) by the tip, as ONE continuous linear
// slope -- the widening step at the lip only changes which cylinder the
// OUTER face is clipped to (r_outer inside the cavity, r_wall above it), it
// does not break the taper. Below the taper-start Z the inner face is still
// the plain flat rib. Each tapered stretch is a hull() of two thin end
// slices, so it stays a single flat sloped face -- a shallow, gradual,
// self-supporting overhang, not a step -- while the outer face and the two
// tangential side faces stay flat/vertical exactly as before.
// The two bottom edges of the rib (where its flat SIDE faces meet the
// cavity floor) are rounded with a tab_fillet_r quarter-round, cut with a
// corner-sliver subtraction (only the floor-facing edges; the lip
// extension doesn't touch the floor, so it stays unrounded).
// The finished pair is placed along the button axis (axis "x"/"y") and
// then BOTH slid sideways together by tab_side_offset (the same real-world
// direction and magnitude -- not mirrored, and NOT a rotation about the
// cap axis). Because the outer-face clip cylinders stay centred on the
// true cap axis while the tab's own flat footprint moves off that centre,
// the curved outer face naturally sits a little closer to the true wall
// on the side nearer the slide direction and a little farther on the
// other -- that asymmetry is "matching the curve of a wall you're not
// centred on," not a defect.
// Not a cut: this ADDS material into the cavity (and, above the lip, past
// the cap's normal outer profile).
//
// WIRE HOLE (`wire_hole`, off by default here): a round channel drilled
// down each tab for routing button wires. It runs from the exposed free
// tip (open air above the cap, where a wire is fed in) down to a point
// `wire_hole_exit_from_lip` mm below the lip, comfortably inside the cap
// body -- not straight, but angled so its lower end sits at least one hole
// diameter inboard of the tab's own inner face at that height, breaking
// through into the real hollow cavity rather than dead-ending in solid
// rib/lip material. Modelled as a hull of two spheres (a capsule) between
// the entry and exit points -- simplest way to get a smooth round tunnel
// between two off-axis points. Only ever removes tab material (the
// breakout point is already inside the cavity's own empty radius, so nothing
// else needs cutting).
module cap_side_tabs(wall_d, outer_wall_d, roof_t, lip_h, tab_width, tab_wall_inset, tab_overhang, axis, tab_fillet_r = 0, tab_taper_gain = 0, tab_taper_start_offset = 0, tab_side_offset = 0, wire_hole = false, wire_hole_d = 5, wire_hole_exit_from_lip = 15, fn = 48) {
    r_outer = wall_d / 2;         // cavity wall radius -- rib's outer clip radius
    r_wall  = outer_wall_d / 2;   // insert's TRUE outer wall radius -- lip-extension's outer clip radius
    r_inner = r_wall - tab_wall_inset; // rib's flat inner face, measured INWARD from the true outer wall
    x_off   = tab_side_offset;    // same real-world slide for both tabs -- not mirrored, not a rotation

    lip_z    = roof_t + lip_h;                                   // top of the rooted rib
    tip_z    = lip_z + tab_overhang;                              // free tip
    taper0_z = max(roof_t, lip_z - tab_taper_start_offset);       // where the inward lean begins
    taper_span = tip_z - taper0_z;                                // > 0 whenever tab_overhang > 0

    // linear inner-face radius at height z, valid for z in [taper0_z, tip_z]
    function r_at(z) = r_inner - tab_taper_gain * (z - taper0_z) / taper_span;
    r_lip = r_at(lip_z);          // inner-face radius exactly at the lip (the r1 hand-off point)
    r_tip = r_inner - tab_taper_gain;

    // wire-hole entry (top, at the tip) / exit (breaking into the cavity)
    wire_exit_z    = lip_z - wire_hole_exit_from_lip;
    wire_entry_r   = (r_tip + r_wall) / 2;                  // centred in the tip's radial thickness
    wire_inner_r_at_exit = (wire_exit_z >= taper0_z) ? r_at(wire_exit_z) : r_inner;
    wire_exit_r    = max(0, wire_inner_r_at_exit - wire_hole_d);  // a full diameter past the inner face

    // flat, parallel-sided block: X in [-tab_width/2 + x_off, tab_width/2 + x_off],
    // radial coordinate (named Y here) in [r0,r1], axial in [z0,z1].
    // Built along the local +Y axis; one_tab() places it at +/-Y (or, for
    // axis="x", the whole pair is rotated 90 deg afterwards).
    module raw_block(sign, r0, r1, z0, z1) {
        translate([-tab_width / 2 + x_off, sign > 0 ? r0 : -r1, z0])
            cube([tab_width, r1 - r0, z1 - z0]);
    }

    // Same footprint as raw_block, but the inner face (r0) moves linearly
    // from r0_bot at z0 to r0_top at z1 while the outer face (r1) stays
    // put -- a single flat sloped inner face, built as a hull of two thin
    // end slices so it stays a plain linear taper (no bulge).
    module raw_block_tapered(sign, r0_bot, r0_top, r1, z0, z1) {
        hull() {
            translate([-tab_width / 2 + x_off, sign > 0 ? r0_bot : -r1, z0])
                cube([tab_width, max(p_eps(), r1 - r0_bot), p_eps()]);
            translate([-tab_width / 2 + x_off, sign > 0 ? r0_top : -r1, z1 - p_eps()])
                cube([tab_width, max(p_eps(), r1 - r0_top), p_eps()]);
        }
    }

    // clips a solid to a circle of radius r_clip (only trims material that
    // sticks out past that radius -- flat faces already inside it are
    // untouched, so this only rounds the far/outer corners of raw_block).
    // Always centred on the true cap axis (never offset) -- this is what
    // makes the outer face follow the wall's own curvature even though the
    // tab's own footprint is slid off-centre by x_off.
    module curved_clip(r_clip, z0, z1) {
        translate([0, 0, z0])
            cylinder(r = r_clip, h = z1 - z0);
    }

    // corner-sliver cutter: rounds the edge where local X=0 meets local
    // Z=0 (material assumed at X>0, Z>0) over length `len` along Y, to a
    // quarter-round of radius r.
    module side_sliver(len, r, fn = 48) {
        difference() {
            cube([r, len, r]);
            translate([r, -0.5, r])
                rotate([-90, 0, 0])
                    cylinder(r = r, h = len + 1, $fn = fn);
        }
    }

    // capsule-shaped wire channel: a hull of two spheres between the tip
    // entry point and the cavity-breakout exit point, both at local
    // X = x_off, Y = sign * radius (matching the raw_block sign convention
    // above, slid the same x_off as the rest of the tab).
    // v7.13.1: the Ø5 channel's spheres use their own 24 segments, not the
    // tab's fn (120 on the master cap): it is a wire passage, not a fit, and
    // at 120 the two capsules were about half of the cap's render time.
    module wire_channel(sign) {
        hull() {
            translate([x_off, sign * wire_entry_r, tip_z])
                sphere(d = wire_hole_d, $fn = 24);
            translate([x_off, sign * wire_exit_r, wire_exit_z])
                sphere(d = wire_hole_d, $fn = 24);
        }
    }

    module one_tab(sign) {
        rib_y0 = sign > 0 ? r_inner : -r_outer; // start of the rib's radial span
        difference() {
            union() {
                // A: plain flat rib, floor up to the taper start (skipped
                // when the taper starts at/below the floor).
                if (taper0_z - roof_t > p_eps())
                    intersection() {
                        raw_block(sign, r_inner, r_outer, roof_t, taper0_z + p_eps());
                        curved_clip(r_outer, roof_t - p_eps(), taper0_z + 2 * p_eps());
                    }
                // B: taper begins, still inside the cavity (outer face still
                // clipped to the cavity wall, r_outer) -- skipped when the
                // taper starts exactly at the lip (tab_taper_start_offset = 0).
                if (lip_z - taper0_z > p_eps())
                    intersection() {
                        raw_block_tapered(sign, r_inner, r_lip, r_outer, taper0_z, lip_z + p_eps());
                        curved_clip(r_outer, taper0_z - p_eps(), lip_z + 2 * p_eps());
                    }
                // C: lip extension proper -- outer face widens to the
                // insert's own true outer wall (r_wall); taper continues
                // from r_lip (whatever it reached at the lip) to r_tip.
                intersection() {
                    raw_block_tapered(sign, r_lip, r_tip, r_wall, lip_z, tip_z);
                    curved_clip(r_wall, lip_z - p_eps(), tip_z + p_eps());
                }
            }
            if (tab_fillet_r > 0) {
                // left side (X = -tab_width/2 + x_off): material at X > that
                translate([-tab_width / 2 + x_off, rib_y0, roof_t])
                    side_sliver(r_outer - r_inner, tab_fillet_r);
                // right side (X = +tab_width/2 + x_off): material at X < that -> mirror
                translate([tab_width / 2 + x_off, rib_y0, roof_t])
                    mirror([1, 0, 0])
                        side_sliver(r_outer - r_inner, tab_fillet_r);
            }
            if (wire_hole)
                wire_channel(sign);
        }
    }

    base_rot = (axis == "x") ? 90 : 0;
    rotate([0, 0, base_rot]) { one_tab(1); one_tab(-1); }
}

// CHANNEL LEGS (v7.14.0, the master cap's default): the leg shape of the
// earlier printed cap "stls_v1.2/gear_housing/6. ctrl-cap.stl", rebuilt
// from measurements of that mesh. Each leg (same footprint and slide as
// cap_side_tabs: tab_width wide, slid `side_offset` along X, on +/-Y) is
//   * a U in plan: an open wire GROOVE (Ø groove_d, axis on the flat inner
//     face plane at r = inner_r, centred on the leg) runs the full height,
//     from the cavity ceiling to the tip, between two side walls whose
//     inner face is that flat plane. The groove floor is the cavity wall
//     (r = cavity_d / 2), so past the lip a plate of insert wall stays
//     behind it, out to the insert's outer wall;
//   * cut back by one surface of revolution about the cap axis, r_in(h)
//     (h = height past the lip): r = land_r inside the cavity, an R relief_r
//     arc peaking at relief_crest_r relief_crest_h past the lip, then
//     straight tapers through `relief_taper` ([h, r] points) and on, until
//     the flat inner face takes over. The arc clears the circuit boards'
//     top M3 screws (7 mm past the lip, r 30 +- 1.6).
// The walls only look uneven because the +X wall is further from the axis.
// No wire hole, no fillets (the old cap had neither). Not fitted or tested.
module cap_channel_legs(cavity_d, insert_od, roof_t, insert_len, tab_width, tab_overhang,
                        axis, side_offset, inner_r, groove_d, land_r,
                        relief_r, relief_crest_r, relief_crest_h, relief_arc_end_h,
                        relief_taper, fn = 48) {
    e      = p_eps();
    r_cav  = cavity_d / 2;
    r_wall = insert_od / 2;
    lip_z  = roof_t + insert_len;
    tip_z  = lip_z + tab_overhang;
    x0     = side_offset - tab_width / 2;

    // revolved relief profile, h measured past the lip
    rc     = relief_crest_r - relief_r;                      // arc centre radius
    h_a0   = relief_crest_h - sqrt(relief_r * relief_r - (land_r - rc) * (land_r - rc));
    arc_n  = 24;
    arc    = [for (i = [0 : arc_n])
                 let(h = h_a0 + (relief_arc_end_h - h_a0) * i / arc_n)
                 [rc + sqrt(max(0, relief_r * relief_r - (h - relief_crest_h) * (h - relief_crest_h))), h]];
    tn     = len(relief_taper);
    pa     = relief_taper[tn - 2];
    pb     = relief_taper[tn - 1];
    h_end  = tip_z - lip_z + 1;                               // carry the last taper past the tip
    r_end  = max(0, pb[1] + (pb[1] - pa[1]) / (pb[0] - pa[0]) * (h_end - pb[0]));
    z_lo   = roof_t - 1 - lip_z;
    profile = concat([[0, z_lo], [land_r, z_lo]],
                     arc,
                     [for (p = relief_taper) [p[1], p[0]]],
                     [[r_end, h_end], [0, h_end]]);

    assert(land_r - rc >= 0 && land_r < relief_crest_r,
           "cap_channel_legs: the relief arc must rise from the land radius to its crest.");
    assert(relief_crest_r < r_cav,
           "cap_channel_legs: the relief crest must stay inside the cavity wall, or it cuts the plate behind the groove.");
    assert(land_r < r_cav, "cap_channel_legs: the land radius must be inside the cavity wall.");
    assert(groove_d / 2 + 1 <= tab_width / 2,
           "cap_channel_legs: the groove leaves less than 1 mm of side wall.");
    assert(inner_r < land_r && inner_r + groove_d / 2 > r_cav,
           "cap_channel_legs: the groove must reach from the inner face to the cavity wall.");
    assert(sqrt(pow(max(abs(x0), abs(x0 + tab_width)), 2) + inner_r * inner_r) < r_cav,
           "cap_channel_legs: the legs' inner corners must be inside the cavity.");

    module leg(sign) {
        difference() {
            intersection() {
                translate([x0, sign > 0 ? inner_r : -(r_wall + 1), roof_t - e])
                    cube([tab_width, r_wall + 1 - inner_r, tip_z - roof_t + e]);
                union() {
                    // rib: out to the cavity wall (overlapping it), floor to lip
                    translate([0, 0, roof_t - e])
                        cylinder(r = r_cav + e, h = insert_len + 2 * e);
                    // past the lip: out to the insert's own outer wall
                    translate([0, 0, lip_z])
                        cylinder(r = r_wall, h = tab_overhang);
                }
            }
            // the walls' cut-back, revolved about the cap axis
            translate([0, 0, lip_z])
                rotate_extrude($fn = fn) polygon(profile);
            // the open groove, stopping at the cavity wall
            intersection() {
                translate([side_offset, sign * inner_r, roof_t - 1])
                    cylinder(d = groove_d, h = tip_z - roof_t + 2);
                translate([0, 0, roof_t - 1])
                    cylinder(r = r_cav, h = tip_z - roof_t + 2);
            }
        }
    }

    rotate([0, 0, axis == "x" ? 90 : 0]) { leg(1); leg(-1); }
}

// USB-C port hole: a single round through-hole in the roof, automatically
// positioned on the SAME circle as the two button holes (radius =
// hypot(radius, offset), i.e. the button holes' own true centre distance)
// and centred on the SHORT arc between them -- i.e. on the axis
// PERPENDICULAR to button_axis, on the same side as the sign of `offset`
// (offset == 0 defaults to the positive side, where both arcs are equal).
// This keeps it off the button_axis entirely, clear of the side tabs
// which run along that axis.
// center = true: the hole goes on the cap axis instead (control plug --
// replaces the shaft bore).
module cap_usbc_hole_cut(roof_t, hole_d, axis, radius, offset, center = false) {
    r = center ? 0 : sqrt(radius * radius + offset * offset);
    s = offset < 0 ? -1 : 1;
    pos = (axis == "x") ? [0, s * r] : [s * r, 0];
    translate([pos[0], pos[1], -p_eps()])
        cylinder(h = roof_t + 2 * p_eps(), d = hole_d);
}

// Reference etch line: a shallow groove recessed into the cavity ceiling
// (roof underside, z = roof_t), running the full cavity diameter along the
// given axis and centred on the cap axis -- i.e. it passes through the
// centre bore and (for axis == button_axis) both button centres. Purely a
// faint alignment mark for assembly, not a functional/structural feature.
module cap_axis_etch_line(span_r, roof_t, width, depth, axis) {
    len = 2 * span_r;
    translate([0, 0, roof_t - depth])
        if (axis == "x")
            translate([-len / 2, -width / 2, 0])
                cube([len, width, depth + p_eps()]);
        else
            translate([-width / 2, -len / 2, 0])
                cube([width, len, depth + p_eps()]);
}

module control_cap(disk_od       = p_cap_disk_d(),
                   roof_t        = p_cap_roof_t(),
                   boss_d        = p_cap_boss_d(),
                   boss_depth    = p_cap_boss_depth(),
                   insert_len    = p_cap_insert_len(),
                   insert_od     = p_insert_shaft_d(),
                   insert_wall_t = p_cap_insert_wall_t(),
                   chamfer_h     = p_cap_entry_chamfer_h(),
                   chamfer_delta = p_cap_entry_chamfer_delta(),
                   axle_bore_d   = p_cap_axle_bore_d(),
                   button_d      = p_button_upper_d(),
                   button_axis   = p_button_axis(),
                   button_radius = p_button_radius(),
                   button_offset = 0,      // off-axis slide, both holes, same direction (0 = on-axis)
                   band_enable   = true,
                   band_count    = undef,
                   band_z1       = p_seal_groove1_from_shoulder(),
                   band_z2       = p_seal_groove2_from_shoulder(),
                   band_w        = p_seal_groove_axial_h(),
                   band_depth    = p_seal_groove_radial_depth(),
                   band_chamfer  = 0,      // 45-deg break on the groove's outer edges (v7.7.1)
                   oring_gland   = true,   // rotary seal on the axle round section
                   oring_gland_od = p_cap_oring_gland_od(),
                   oring_gland_w  = p_cap_oring_gland_w(),
                   oring_gland_z  = p_cap_oring_gland_from_face(),
                   side_tabs      = false,  // two internal cavity ribs + lip extension
                   tab_width_p    = 22,
                   tab_wall_inset_p = 6,   // tab's inner face, measured INWARD from the insert's
                                           // TRUE outer wall (r_wall) -- not from the cavity wall
                   tab_overhang_p = 14,    // how far the lip extension runs past the top lip
                   tab_fillet_p   = 0,     // rounds the rib's two bottom (floor) edges
                   tab_taper_gain_p = 0,   // total inward (radial) lean of the inner face by
                                           // the free tip, vs. the plain rib thickness
                   tab_taper_start_p = 0,  // taper begins this far BELOW the lip (0 = at the lip)
                   tab_side_offset_p = 0,  // both tabs slide this far sideways, same real-world
                                           // direction (not mirrored, not a rotation about the axis)
                   tab_wire_hole    = false, // drill a wire-routing channel down each tab
                   tab_wire_hole_d  = 5,
                   tab_wire_hole_exit_from_lip = 15, // how far below the lip the channel breaks
                                                      // through into the hollow cavity
                   tab_style       = "solid", // "solid" (cap_side_tabs) | "channel" (cap_channel_legs)
                   leg_inner_r     = p_cap_leg_inner_r(),   // channel legs only (v7.14.0)
                   leg_groove_d    = p_cap_leg_groove_d(),
                   leg_land_r      = p_cap_leg_land_r(),
                   leg_relief_r    = p_cap_leg_relief_r(),
                   leg_relief_crest_r = p_cap_leg_relief_crest_r(),
                   leg_relief_crest_h = p_cap_leg_relief_crest_h(),
                   leg_relief_arc_end_h = p_cap_leg_relief_arc_end_h(),
                   leg_relief_taper = p_cap_leg_relief_taper(),
                   etch_line       = false, // faint reference groove on the cavity ceiling
                   etch_line_w     = 0.6,
                   etch_line_d     = 0.2,
                   usbc_hole       = false, // USB-C port hole, on the button circle, between the buttons
                   usbc_hole_d     = 12,
                   usbc_center     = false, // true: USB-C hole on the cap axis (control plug)
                   button_holes    = true,  // false: no button holes (control plug)
                   axle_bore       = true,  // false: no shaft bore and no O-ring gland (control plug)
                   fn            = undef) {
    bc = band_count == undef ? p_seal_groove_count() : band_count;
    nn = fn == undef ? p_fn_plastic() : fn;
    inner_top_od = max(1, insert_od - 2 * insert_wall_t);

    // ---- tab / reference-line geometry (shared by the asserts and cuts below) ----
    r_outer_true = inner_top_od / 2;           // cavity wall radius
    r_wall_true  = insert_od / 2;               // insert's TRUE outer wall radius
    r_inner      = r_wall_true - tab_wall_inset_p; // tab's flat inner face
    button_center_dist = sqrt(button_radius * button_radius + button_offset * button_offset);

    // ---- fit / sanity asserts (kept from the standalone) ----
    assert(disk_od > insert_od && insert_od > 2 * insert_wall_t);
    assert(roof_t > 0 && insert_len > chamfer_h && chamfer_h >= 0);
    assert(insert_wall_t > band_depth && band_depth >= 0);
    assert(band_chamfer >= 0 && band_chamfer < band_depth,
           "control_cap: the groove edge chamfer must be smaller than the groove depth.");
    assert(band_w > 0 && bc >= 0 && bc <= 2);
    if (band_enable)
        for (z = bc == 2 ? [band_z1, band_z2] : bc == 1 ? [band_z1] : [])
            assert(z - band_w / 2 >= 0 && z + band_w / 2 < insert_len - chamfer_h,
                   "control_cap: seal groove must stay inside the straight insert body (it may start flush at the shoulder, z - band_w/2 == 0).");
    if (band_enable && bc == 2)
        assert(abs(band_z2 - band_z1) > band_w, "control_cap: seal grooves overlap.");
    // Button holes can carry an off-axis slide (button_offset); clearance
    // checks use the true centre distance, not just the nominal radius.
    if (axle_bore && button_holes)
    assert(axle_bore_d > 0 && button_center_dist - button_d / 2 > axle_bore_d / 2,
           "control_cap: button hole overlaps the centre axle bore -- increase button_radius/reduce button_d, or reduce button_offset.");
    if (button_holes)
        assert(button_center_dist + button_d / 2 < disk_od / 2);
    assert(button_axis == "x" || button_axis == "y");
    // boss_depth = 0 -> no boss: the cavity ceiling (inner surface of the
    // roof) is flat right up to the axle bore (default since v6.5.1).
    assert(boss_depth >= 0 && boss_depth < insert_len);
    if (boss_depth > 0) {
        assert(boss_d > axle_bore_d && boss_d < inner_top_od);
        assert(boss_d / 2 < button_center_dist - button_d / 2,
               "control_cap: centre boss must clear the button openings.");
    }
    gland = oring_gland && axle_bore;
    if (gland) {
        assert(oring_gland_od > axle_bore_d
               && (boss_depth == 0 || oring_gland_od < boss_d - 1),
               "control_cap: O-ring gland OD must sit between the bore and the boss wall.");
        assert(oring_gland_z - oring_gland_w / 2 > 0.5
               && oring_gland_z + oring_gland_w / 2 < roof_t + boss_depth - 0.5,
               "control_cap: O-ring gland + lands do not fit the axle bore column (deepen the boss or move the gland).");
    }
    if (side_tabs) {
        assert(tab_wall_inset_p > 0 && tab_wall_inset_p < r_wall_true,
               "control_cap: side tab wall inset must be positive and less than the insert's true outer wall radius.");
        assert(r_inner > boss_d / 2,
               "control_cap: side tab inner face must stay clear of the centre boss -- reduce tab_wall_inset or the boss diameter.");
        assert(tab_width_p > 0 && tab_width_p < inner_top_od,
               "control_cap: side tab width does not fit the cavity wall.");
        assert(tab_overhang_p > 0,
               "control_cap: side tab overhang must be positive.");
        assert(tab_fillet_p >= 0,
               "control_cap: side tab fillet radius cannot be negative.");
        assert(tab_taper_gain_p >= 0 && tab_taper_gain_p < r_inner - boss_d / 2,
               "control_cap: side tab taper gain must stay clear of the centre boss.");
        assert(tab_taper_start_p >= 0,
               "control_cap: side tab taper start offset cannot be negative.");
        // The rib runs the full insert_len (floor to top lip); the lip
        // extension then continues tab_overhang_p further, widened to the
        // insert's own true outer wall (see cap_side_tabs). Both tabs slide
        // tab_side_offset_p mm sideways together -- no rotation about the
        // cap axis. The inner face tapers inward by tab_taper_gain_p (total,
        // by the free tip) starting tab_taper_start_p mm below the lip.
        if (tab_wire_hole) {
            assert(tab_wire_hole_d > 0, "control_cap: wire hole diameter must be positive.");
            assert(tab_wire_hole_exit_from_lip > 0
                   && roof_t + insert_len - tab_wire_hole_exit_from_lip > roof_t,
                   "control_cap: wire hole exit point must land inside the cap body, above the floor.");
        }
    }
    if (etch_line)
        assert(etch_line_d > 0 && etch_line_d < roof_t,
               "control_cap: etch line depth must be positive and less than the roof thickness.");
    if (usbc_hole && usbc_center) {
        assert(usbc_hole_d > 0 && usbc_hole_d < inner_top_od,
               "control_cap: centred USB-C hole must be positive and fit inside the cavity.");
        assert(!axle_bore,
               "control_cap: centred USB-C hole would land on the shaft bore -- set axle_bore = false.");
        assert(!button_holes || button_center_dist - button_d / 2 > usbc_hole_d / 2,
               "control_cap: centred USB-C hole overlaps the button holes.");
    }
    if (usbc_hole && !usbc_center) {
        assert(usbc_hole_d > 0, "control_cap: USB-C hole diameter must be positive.");
        assert(button_center_dist - usbc_hole_d / 2 > boss_d / 2,
               "control_cap: USB-C hole overlaps the centre boss -- increase button_radius/button_offset or reduce the hole diameter.");
        assert(button_center_dist + usbc_hole_d / 2 < disk_od / 2,
               "control_cap: USB-C hole runs past the disk edge.");
    }

    $fn = nn;
    difference() {
        union() {
            difference() {
                cap_plug_outer(disk_od, roof_t, insert_len, insert_od,
                               chamfer_h, chamfer_delta,
                               band_enable, bc, band_z1, band_z2, band_w, band_depth,
                               band_chamfer);
                cap_cavity_cut(roof_t, insert_len, insert_od, insert_wall_t,
                               chamfer_h, chamfer_delta);
            }
            // boss, overlapped into the roof so it is one solid body
            // (omitted when boss_depth = 0: flat cavity ceiling)
            if (boss_depth > 0)
            translate([0, 0, roof_t - 2 * p_eps()])
                cylinder(d = boss_d, h = boss_depth + 2 * p_eps());
            // internal cavity side tabs, rooted at the cavity floor,
            // widening into a full-thickness lip extension past the top lip
            if (side_tabs && tab_style == "channel")
                cap_channel_legs(inner_top_od, insert_od, roof_t, insert_len,
                                 tab_width_p, tab_overhang_p, button_axis, tab_side_offset_p,
                                 leg_inner_r, leg_groove_d, leg_land_r,
                                 leg_relief_r, leg_relief_crest_r, leg_relief_crest_h,
                                 leg_relief_arc_end_h, leg_relief_taper, nn);
            if (side_tabs && tab_style != "channel")
                cap_side_tabs(inner_top_od, insert_od, roof_t, insert_len,
                              tab_width_p, tab_wall_inset_p, tab_overhang_p, button_axis,
                              tab_fillet_p, tab_taper_gain_p, tab_taper_start_p, tab_side_offset_p,
                              tab_wire_hole, tab_wire_hole_d, tab_wire_hole_exit_from_lip, nn);
        }
        // central bore through roof + boss
        if (axle_bore)
        translate([0, 0, -p_eps()])
            cylinder(h = roof_t + boss_depth + 2 * p_eps(), d = axle_bore_d);
        // O-ring gland: an annular groove in the bore wall, centred oring_gland_z
        // below the cap outer face, that seats the axle rotary-seal O-ring.
        if (gland)
            translate([0, 0, oring_gland_z - oring_gland_w / 2])
                rotate_extrude($fn = nn)
                    translate([axle_bore_d / 2 - p_eps(), 0])
                        square([oring_gland_od / 2 - axle_bore_d / 2 + p_eps(),
                                oring_gland_w]);
        if (button_holes)
            cap_button_holes_cut(roof_t, button_d, button_axis, button_radius, button_offset);
        if (etch_line)
            cap_axis_etch_line(r_outer_true, roof_t, etch_line_w, etch_line_d, button_axis);
        if (usbc_hole)
            cap_usbc_hole_cut(roof_t, usbc_hole_d, button_axis, button_radius, button_offset,
                              usbc_center);
    }

    echo("CAP: disk / insert dia / total height = ",
         disk_od, insert_od, roof_t + insert_len);
    echo("CAP: roof / boss depth / axle bearing length = ",
         roof_t, boss_depth, roof_t + boss_depth);
    echo("CAP: buttons -- dia ", button_d, ", nominal radius ", button_radius,
         ", off-axis offset ", button_offset, " (same direction, not mirrored) -> true centre dist ",
         button_center_dist, " mm, ", 2 * button_radius,
         " mm centre-to-centre along the axis, ", 2 * button_center_dist, " mm true straight-line.");
    if (gland)
        echo("CAP: axle O-ring gland -- bore ", axle_bore_d, " -> groove OD ",
             oring_gland_od, " x ", oring_gland_w, " wide, centred ", oring_gland_z,
             " mm below the outer face. Seals a ", p_axle_oring_cs(),
             " mm-CS O-ring (ID ", p_axle_oring_id(), ") on the axle round section.");
    if (side_tabs)
        assert(tab_style == "solid" || tab_style == "channel",
               "control_cap: tab_style must be \"solid\" or \"channel\".");
    if (side_tabs && tab_style == "channel")
        echo(str("CAP: channel legs (v7.14.0, copied from 6. ctrl-cap) -- ", tab_width_p,
                 " wide, slid ", tab_side_offset_p, ", inner face r ", leg_inner_r,
                 ", open Ø", leg_groove_d, " wire groove, walls r ", leg_land_r,
                 " in the cavity, cut back to r ", leg_relief_crest_r, " ", leg_relief_crest_h,
                 " mm past the lip, tip ", tab_overhang_p, " mm past the lip, cavity Ø",
                 inner_top_od, "."));
    if (side_tabs && tab_style != "channel")
        echo("CAP: side tabs -- width ", tab_width_p, ", inner face r_inner=", r_inner,
             " (= true outer wall ", r_wall_true, " - tab_wall_inset_p ", tab_wall_inset_p, ")",
             ", rib height ", insert_len, " (floor to lip) + ", tab_overhang_p,
             " mm full-thickness lip extension, inner face tapers +", tab_taper_gain_p,
             " mm radially starting ", tab_taper_start_p, " mm below the lip, ",
             tab_fillet_p, " mm bottom-edge fillet, on the ", button_axis,
             " axis, both tabs slid ", tab_side_offset_p, " mm the same direction (no rotation).");
    if (side_tabs && tab_style != "channel" && tab_wire_hole)
        echo("CAP: tab wire hole -- ", tab_wire_hole_d,
             " mm dia, from the tip down to ", tab_wire_hole_exit_from_lip,
             " mm below the lip, where it breaks into the cavity.");
    if (etch_line)
        echo("CAP: reference etch line -- ", etch_line_w, " x ", etch_line_d,
             " mm groove on the cavity ceiling, spanning the full ", 2 * r_outer_true,
             " mm cavity diameter along the ", button_axis,
             " axis -- passes through the centre bore and both button centres.");
    if (usbc_hole && usbc_center)
        echo("CAP: USB-C hole -- ", usbc_hole_d, " mm dia, centred on the cap axis (no shaft bore).");
    if (usbc_hole && !usbc_center)
        echo("CAP: USB-C hole -- ", usbc_hole_d,
             " mm dia, on the button circle (r=", button_center_dist,
             " mm), centred on the SHORT arc between the two button holes.");
}

// The MASTER control cap: the production cap with its side tabs ("legs"),
// wire channels, offset buttons, USB-C hole, etch line and two O-ring
// pipe-seal grooves (v7.4.0; a single wide silicone band groove before), all from the p_cap_*() contract in params.scad. Used by the
// standalone cap wrapper (which overrides from its customizer), the full
// turtle (control tower top end) and anything else that needs "the"
// cap. Same local frame as control_cap(): outer face on Z = 0, insert +Z.
module control_cap_master(disk_od          = p_cap_disk_d(),
                          roof_t           = p_cap_roof_t(),
                          boss_d           = p_cap_boss_d(),
                          boss_depth       = p_cap_boss_depth(),
                          insert_len       = p_cap_insert_len(),
                          insert_od        = p_cap_master_insert_d(),  // 79.5 = p_insert_shaft_d() (v7.14.2)
                          insert_wall_t    = p_cap_master_wall_t(),    // 3.5: Ø72.5 cavity (v7.14.1)
                          // no entry chamfer on the master cap (v7.5.1): the legs'
                          // lip extension is clipped at the full insert wall, so a
                          // narrowed lip left a step / gash all round where the
                          // legs meet the body. The control plug keeps its chamfer.
                          chamfer_h        = 0,
                          chamfer_delta    = 0,
                          axle_bore_d      = p_cap_axle_bore_d(),
                          button_d         = p_cap_button_d(),
                          button_axis      = p_button_axis(),
                          button_center_r  = p_cap_button_center_r(),
                          button_offset    = p_cap_button_offset(),
                          band_enable      = true,  // the two O-ring grooves (v7.4.0)
                          band_count       = p_cap_seal_groove_count(),
                          band_z1          = p_cap_seal_groove1_z(),
                          band_z2          = p_cap_seal_groove2_z(),
                          band_w           = p_cap_seal_groove_w(),
                          band_depth       = p_cap_master_seal_groove_depth(),  // 1.5 -> root Ø76.5
                          band_chamfer     = p_cap_seal_groove_chamfer(),
                          oring_gland      = true,
                          oring_gland_od   = p_cap_oring_gland_od(),
                          oring_gland_w    = p_cap_oring_gland_w(),
                          oring_gland_z    = p_cap_oring_gland_from_face(),
                          side_tabs        = true,
                          tab_width        = p_cap_tab_width(),
                          tab_wall_inset   = p_cap_tab_wall_inset(),
                          tab_overhang     = p_cap_tab_overhang(),
                          tab_fillet       = p_cap_tab_fillet(),
                          tab_taper_gain   = p_cap_tab_taper_gain(),
                          tab_taper_start  = p_cap_tab_taper_start(),
                          tab_side_offset  = p_cap_tab_side_offset(),
                          tab_wire_hole    = false,  // solid legs only; the channel legs have an open groove
                          tab_wire_hole_d  = p_cap_tab_wire_hole_d(),
                          tab_wire_exit    = p_cap_tab_wire_exit(),
                          tab_style        = p_cap_leg_style(),
                          leg_inner_r      = p_cap_leg_inner_r(),
                          leg_groove_d     = p_cap_leg_groove_d(),
                          leg_land_r       = p_cap_leg_land_r(),
                          etch_line        = true,
                          etch_line_w      = 0.6,
                          etch_line_d      = 0.2,
                          usbc_hole        = true,
                          usbc_hole_d      = p_cap_usbc_d(),
                          fn               = undef) {
    // on-axis component of the button position, so the TRUE radius stays
    // button_center_r whatever the offset (23.2 / 6 -> 22.41)
    axis_r = sqrt(button_center_r * button_center_r - button_offset * button_offset);

    // ---- pipe seal: two bought-in O-rings in the insert grooves (v7.4.0) ----
    // Checks the DEFAULT O-ring (p_cap_seal_*()) against the grooves actually
    // being cut, so a customizer override that breaks the fit is flagged.
    seal_root_d  = insert_od - 2 * band_depth;
    seal_cs      = p_cap_seal_oring_cs();
    seal_squeeze = 1 - (p_ctrl_pipe_id() - seal_root_d) / (2 * seal_cs);
    seal_stretch = seal_root_d / p_cap_seal_oring_id() - 1;
    if (band_enable && band_count > 0) {
        assert(band_depth > 0 && band_depth < seal_cs,
               "control_cap_master: O-ring groove must be shallower than the O-ring cross-section, or the ring sits below the insert surface.");
        assert(seal_squeeze >= 0.10 && seal_squeeze <= 0.30,
               str("control_cap_master: O-ring squeeze in the pipe bore is ", seal_squeeze * 100,
                   " % -- keep 10-30 % (static seal target 15-25 %)."));
        assert(seal_stretch >= 0 && seal_stretch <= 0.06,
               str("control_cap_master: O-ring ID stretch onto the groove root is ", seal_stretch * 100,
                   " % -- keep 0-6 % (target 1-5 %)."));
        assert(band_w >= 1.2 * seal_cs,
               "control_cap_master: O-ring groove is too narrow for the squeezed ring to spread (keep >= 1.2 x CS).");
        echo(str("CAP: pipe seal -- ", band_count, " x O-ring ", p_cap_seal_oring_id(), " ID x ", seal_cs,
                 " CS in ", band_w, " mm-wide grooves, root Ø", seal_root_d, " (", band_depth,
                 " mm deep in the Ø", insert_od, " insert), centred ", band_z1,
                 band_count >= 2 ? str(" and ", band_z2) : "", " mm below the shoulder; squeeze ",
                 seal_squeeze * 100, " % in the Ø", p_ctrl_pipe_id(), " bore, ID stretch ",
                 seal_stretch * 100, " %."));
    }

    // v7.14.0: the cavity leaves (root Ø - cavity Ø) / 2 of wall under each O-ring groove
    groove_wall = (seal_root_d - (insert_od - 2 * insert_wall_t)) / 2;
    if (band_enable && band_count > 0) {
        assert(groove_wall >= p_cap_master_groove_min_wall() - 1e-6,
               str("control_cap_master: only ", groove_wall, " mm of wall under the O-ring grooves -- keep >= ",
                   p_cap_master_groove_min_wall(), "."));
        echo(str("CAP: NOTE -- ", groove_wall, " mm of insert wall under each O-ring groove (Ø",
                 insert_od - 2 * insert_wall_t, " cavity, groove root Ø", seal_root_d, ")."));
    }

    control_cap(disk_od = disk_od, roof_t = roof_t,
                boss_d = boss_d, boss_depth = boss_depth,
                insert_len = insert_len, insert_od = insert_od,
                insert_wall_t = insert_wall_t,
                chamfer_h = chamfer_h, chamfer_delta = chamfer_delta,
                axle_bore_d = axle_bore_d,
                button_d = button_d, button_axis = button_axis,
                button_radius = axis_r, button_offset = button_offset,
                band_enable = band_enable, band_count = band_count,
                band_z1 = band_z1, band_z2 = band_z2,
                band_w = band_w, band_depth = band_depth, band_chamfer = band_chamfer,
                oring_gland = oring_gland, oring_gland_od = oring_gland_od,
                oring_gland_w = oring_gland_w, oring_gland_z = oring_gland_z,
                side_tabs = side_tabs, tab_width_p = tab_width,
                tab_wall_inset_p = tab_wall_inset, tab_overhang_p = tab_overhang,
                tab_fillet_p = tab_fillet, tab_taper_gain_p = tab_taper_gain,
                tab_taper_start_p = tab_taper_start, tab_side_offset_p = tab_side_offset,
                tab_wire_hole = tab_wire_hole, tab_wire_hole_d = tab_wire_hole_d,
                tab_wire_hole_exit_from_lip = tab_wire_exit,
                tab_style = tab_style, leg_inner_r = leg_inner_r,
                leg_groove_d = leg_groove_d, leg_land_r = leg_land_r,
                etch_line = etch_line, etch_line_w = etch_line_w, etch_line_d = etch_line_d,
                usbc_hole = usbc_hole, usbc_hole_d = usbc_hole_d,
                fn = fn);
}
// [bundle] end   <../lib/control_cap.scad>
// [bundle] begin use <../lib/control_tower.scad>
// ==========================================================================
//  Turtle Body -- control tower  (lib module)
// --------------------------------------------------------------------------
//  The control unit (v7.1.0; was the cut 1.5 L control bottle): a length of
//  transparent PVC pipe (p_ctrl_pipe_*(), Ø85 / Ø81 nominal) holding the
//  circuit boards, closed at the BOTTOM by the CONTROL PLUG and at the TOP by
//  the master control cap (lib/control_cap.scad, control_cap_master() --
//  NOT emitted here; the full turtle and anything else place it with
//  ct_top_pose()).
//
//  Tower frame: Z = 0 is the pipe's bottom end, the pipe runs to
//  Z = pipe_len, axis on X = Y = 0. The plug's disk sits under the bottom
//  end (outer face at -roof_t) with its bottle mouth below that; the cap's
//  disk sits on the top end (outer face at pipe_len + roof_t). The boards
//  run along Y, either side of the cap's legs: centred on the legs, i.e.
//  slid p_cap_tab_side_offset() along X (ct_board_x()), and the plug's
//  board cheeks and the wooden board spacer (ct_wood_spacer()) slide with them.
//  The board (lib/control_board.scad) and the spacer
//  (lib/control_board_spacer.scad) are their own files since v7.12.1.
//
//  Layout chain: the cap insert's lip (pipe_len - cap insert_len) -> 1 mm
//  -> board tops -> board_h -> board bottoms -> 1 mm -> plug insert top.
//  The plug insert height is whatever is left (ct_plug_insert_h()).
//
//  Not built, fitted or tested: the pipe dimensions are nominal, the seal
//  of the insert groove against a smooth PVC bore is unverified, and the
//  Ecojoiner port must be filed open by hand to take the Ø85 pipe.
//  Definitions only -- no top-level geometry.
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>
// [bundle] begin use <control_cap.scad>
// [bundle] already inlined: control_cap.scad
// [bundle] end   <control_cap.scad>
// [bundle] begin use <control_cage.scad>
// ==========================================================================
//  Turtle Body -- rotating control cage  (lib module)
// --------------------------------------------------------------------------
//  An inverted open-bottom cup. One continuous sinusoidal annular wall
//  forms four rounded crests; each batten groove and its two M3 holes are
//  centred on a crest. Eight solid hemispherical bearing bumps ride on the
//  cap's flat face. No bottom plate, no separate tabs. See CLAUDE.md s6.
//
//  Native "installed" reference: bearing tips touch cap Z = 0.
//    roof underside  Z = bump_d/2         (= 4.5 default)
//    roof top        Z = bump_d/2 + roof  (= 10.5)
//    longest tip     Z = -(skirt + extension) + bump_d/2   (= -59.5)
//
//  FABRICATION -- READ BEFORE CHANGING THE ROOF: this part is 3D-PRINTED
//  ROOF-FACE-DOWN. The flat top surface goes on the printer bed (the
//  wrapper's part="print" pose flips it; see CLAUDE.md s6 / s16). Every
//  roof-top feature must be self-supporting in that orientation:
//    * a bevel/chamfer on the roof-top edge must flare OUTWARD as it rises
//      from the bed (<= 45 deg from vertical) -- p_cage_roof_bevel() is a
//      true 45-deg outward chamfer and is printable as-is;
//    * do NOT add a downward-facing pocket, lip or overhang to the roof top,
//      and do NOT make the bevel an undercut (radius growing then shrinking).
//  A change that would need support material in the roof-down pose must be
//  flagged to the user, not silently made. The horizontal M3 bores (batten
//  mounts + the TB-08 shaft set screw) bridge in the slicer; keep them
//  inspectable. The recessed clip pocket around the axle is behind
//  `top_pocket` (OFF by default -- no shaft clip while prototyping).
//
//  TB-08: the central bore is now a plain round hole (shaft_hole_d, shared
//  with the sail bar's own hole) that the uniform round shaft passes
//  through with a light running clearance -- not a shaped (hex)
//  interference fit. A single radial M3 set screw through the hub wall
//  (setscrew_pilot_d/setscrew_angle) presses on the shaft to lock it to the
//  rotating cage. The pilot is a self-tapping hole into the printed PLA hub,
//  not a clearance hole for a separate nut -- untested thread engagement.
//  v6.0.0: OFF by default (`setscrew = false`, which also drops its access
//  recess) -- the shaft is now clamped by the M3 in the sail crossbar
//  connector instead (lib/sail_frame.scad). Set true to bring it back.
//
//  Definitions only. Geometry is emitted by control_cage(); the wrapper /
//  full assembly applies the print-pose or installed transform.
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>

// ---- native-frame Z references (for the full-assembly transform) --------
function cage_under_z(bearing_d = p_cage_bearing_d()) = bearing_d / 2;
function cage_roof_top_z(bearing_d = p_cage_bearing_d(), roof_t = p_cage_roof_t()) =
    bearing_d / 2 + roof_t;
function cage_wall_tip_z(bearing_d = p_cage_bearing_d(),
                         skirt = p_cage_skirt_depth(),
                         extension = p_cage_peak_extension()) =
    bearing_d / 2 - skirt - extension;

// v7.13.1: resolution for the cage's small features (the Ø9 bearing bumps and
// the Ø3.2 M3 holes), independent of the body's `fn`. At the body's 120 the
// eight bumps alone were ~88 % of an 84 s CGAL render; at 32 the export takes
// ~8 s. 32 is a multiple of 4, so the bump profile keeps a vertex at its pole
// and the bearing height stays exact.
function cage_detail_fn() = 32;

module control_cage(inner_d       = p_cage_inner_d(),
                    outer_d       = p_cage_outer_d(),
                    roof_t        = p_cage_roof_t(),
                    skirt         = p_cage_skirt_depth(),
                    extension     = p_cage_peak_extension(),
                    valley_wall_h = p_cage_valley_wall_h(),
                    notch_w       = p_cage_notch_w(),
                    notch_depth   = p_cage_notch_depth(),
                    notch_count   = p_cage_notch_count(),
                    m3_d          = p_cage_mount_hole_d(),
                    lower_hole_from_tip = p_cage_lower_hole_from_tip(),
                    bump_d        = p_cage_bearing_d(),
                    bump_count    = p_cage_bearing_count(),
                    bump_pcd      = p_cage_bearing_pcd(),
                    hub_d         = p_cage_hub_d(),
                    shaft_hole_d  = p_axle_shaft_hole_d(),
                    pocket_d      = p_cage_pocket_d(),
                    pocket_depth  = p_cage_pocket_depth(),
                    top_pocket    = false,  // recessed clip pocket around the axle; off for prototyping
                    button_d      = p_cage_top_hole_d(),
                    button_r      = p_button_radius(),
                    button_angle  = 90,
                    scallops      = true,
                    roof_bevel    = p_cage_roof_bevel(),
                    wave_segments = p_cage_wave_segments(),
                    setscrew         = p_cage_setscrew_enabled(),  // v6.0.0: off; the sail connector clamps the shaft
                    setscrew_pilot_d = p_cage_setscrew_pilot_d(),  // TB-08: locks the shaft to the cage
                    setscrew_angle   = undef,  // undef = aim at the button opening (button_angle)
                    setscrew_recess_w     = p_cage_setscrew_recess_w(),
                    setscrew_recess_depth = p_cage_setscrew_recess_depth(),
                    fn            = undef) {
    nn  = fn == undef ? p_fn_plastic() : fn;
    eps = p_eps();
    ri  = inner_d / 2;
    ro  = outer_d / 2;
    groove_r = ro - notch_depth;

    cage_under      = bump_d / 2;
    cage_top        = cage_under + roof_t;
    cage_bottom     = cage_under - skirt;
    cage_hub_bottom = 1;
    pocket_floor    = cage_top - pocket_depth;
    wall_tip_z      = cage_bottom - extension;
    max_wall_h      = skirt + extension;
    wave_n          = max(48, 4 * ceil(wave_segments / 4));
    mount_hole_z    = cage_bottom + skirt / 2;
    lower_hole_z    = wall_tip_z + lower_hole_from_tip;
    cut_start       = ri - m3_d;
    cut_length      = ro - cut_start + 2 * eps;
    // Set-screw hole: aimed radially at the centre of the roof button
    // opening, and centred in the height of the access recess (which runs
    // the hub's full height, hub bottom -> roof top), so it can be reached
    // with a hex key through the opening.
    ss_angle        = is_undef(setscrew_angle) ? button_angle : setscrew_angle;
    setscrew_z      = (cage_hub_bottom + cage_top) / 2;
    // access recess: starts at the opening's inner edge, cut inward
    button_inner_r  = button_r - button_d / 2;
    recess_floor_r  = button_inner_r - setscrew_recess_depth;

    // four identical rounded crests: max wall height at 0/90/180/270
    function edge_z(a) = wall_tip_z + (scallops ?
        (max_wall_h - valley_wall_h) * (1 - cos(4 * a)) / 2 : 0);
    hole_edge_angle = asin((m3_d / 2) / ri);

    assert(inner_d > 0 && p_cap_cage_radial_clearance() > 0);
    assert(p_cage_wall_t() > notch_depth && notch_depth > 0 && notch_w > 0);
    assert(m3_d > 0 && m3_d < notch_w);
    assert(valley_wall_h > 0 && valley_wall_h < skirt);
    assert(extension >= 0);
    assert(lower_hole_from_tip > m3_d / 2 + 2
           && lower_hole_from_tip < max_wall_h - m3_d / 2);
    assert(bump_d > 0 && bump_pcd / 2 + bump_d / 2 < ri);
    assert(shaft_hole_d > 0 && shaft_hole_d < hub_d,
           "control_cage: shaft hole must fit inside the hub.");
    assert(roof_t >= 2 && cage_top > cage_hub_bottom + 2,
           "control_cage: roof too thin over the shaft hub.");
    if (top_pocket) {
        // recessed clip pocket around the axle -- kept behind a flag while
        // prototyping without a shaft clip. See CLAUDE.md s6.
        assert(roof_t > pocket_depth && pocket_depth > 0);
        assert(shaft_hole_d < pocket_d);
        assert(hub_d > pocket_d && pocket_d > 25 && pocket_floor > cage_hub_bottom);
        assert(pocket_floor <= 6.5 && cage_top > 10.2,
               "control_cage: keep the shaft / clip axial clearances.");
    }
    // With the set screw on, the button opening must bite into the hub,
    // uncovering the face the screw enters through; either way it must stop
    // short of the bore.
    assert(!setscrew || button_r - button_d / 2 < hub_d / 2,
           "control_cage: with the set screw on, the button opening must uncover the hub face.");
    assert(button_r - button_d / 2 > shaft_hole_d / 2 + 2
           && button_r + button_d / 2 < ri,
           "control_cage: button opening must keep 2 mm to the shaft bore and stay inside the wall.");
    assert(button_r + button_d / 2 < bump_pcd / 2 - bump_d / 2,
           "control_cage: button must clear the bearings at every angle.");
    assert(lower_hole_z - m3_d / 2 > edge_z(hole_edge_angle) + 2,
           "control_cage: lower M3 hole needs 2 mm material to the sine edge.");
    // TB-08: single radial set screw through the hub wall, pressing on the
    // shaft to lock it to the (rotating) cage.
    assert(setscrew_pilot_d > 0 && setscrew_pilot_d < hub_d,
           "control_cage: set screw pilot must fit within the hub.");
    assert(setscrew_z - setscrew_pilot_d / 2 > cage_hub_bottom
           && setscrew_z + setscrew_pilot_d / 2 < cage_top,
           "control_cage: set screw hole must stay inside the hub's own height.");
    assert(setscrew_recess_depth >= 0 && setscrew_recess_w > setscrew_pilot_d
           && recess_floor_r > shaft_hole_d / 2 + 2,
           "control_cage: set-screw recess must be wider than the pilot and keep 2 mm to the shaft bore.");
    // FABRICATION: roof prints face-down. Bevel is chamfered off that face,
    // must leave a flat central landing, and must not undercut.
    assert(roof_bevel >= 0 && roof_bevel < roof_t,
           "control_cage: roof_bevel must be 0..roof_t.");
    assert(roof_bevel < ro - hub_d / 2 - 2,
           "control_cage: roof_bevel leaves no flat roof-top landing.");

    module groove_cuts_2d()
        for (a = [0 : 360 / notch_count : 359]) rotate(a)
            translate([groove_r, -notch_w / 2])
                square([notch_depth + eps, notch_w]);

    module outer_profile()
        difference() { circle(r = ro, $fn = nn); groove_cuts_2d(); }

    // 45-deg OUTWARD chamfer on the roof-top outer edge, run around the full
    // perimeter -- the batten grooves are chamfered along with everything
    // else, not masked out, so no groove wall stands proud of the bevel.
    // Printable roof-down: radius only grows from the bed upward.
    module roof_bevel_cutter()
        rotate_extrude($fn = nn)
            polygon([[ro - roof_bevel, cage_top + eps],
                     [ro + 1,          cage_top + eps],
                     [ro + 1,          cage_top - roof_bevel]]);

    module wave_ring() {
        pts = [for (i = [0 : wave_n - 1]) each let(a = i * 360 / wave_n,
                lo = edge_z(a), hi = cage_under + eps) [
            [ro * cos(a), ro * sin(a), lo], [ri * cos(a), ri * sin(a), lo],
            [ro * cos(a), ro * sin(a), hi], [ri * cos(a), ri * sin(a), hi]
        ]];
        faces = [for (i = [0 : wave_n - 1]) each let(b = 4 * i, c = 4 * ((i + 1) % wave_n)) [
            [b, c, c + 2], [b, c + 2, b + 2],
            [b + 1, b + 3, c + 3], [b + 1, c + 3, c + 1],
            [b + 2, c + 2, c + 3], [b + 2, c + 3, b + 3],
            [b, b + 1, c + 1], [b, c + 1, c]
        ]];
        polyhedron(points = pts,
                   faces = [for (f = faces) [f[2], f[1], f[0]]], convexity = 12);
    }

    module scalloped_wall() {
        difference() {
            wave_ring();
            translate([0, 0, wall_tip_z - eps])
                linear_extrude(height = max_wall_h + 3 * eps) groove_cuts_2d();
        }
    }

    // Lower hemisphere (pole down, flat face eps above z = 0): a revolved
    // quarter-disc rather than sphere() minus a cube, which is both cheaper
    // for CGAL and, unlike sphere(), has a vertex exactly at the pole.
    module hemisphere()
        rotate_extrude($fn = cage_detail_fn())
            intersection() {
                circle(d = bump_d, $fn = cage_detail_fn());
                translate([0, -bump_d / 2 - eps]) square([bump_d / 2 + eps, bump_d / 2 + 2 * eps]);
            }

    $fn = nn;
    difference() {
        union() {
            scalloped_wall();
            translate([0, 0, cage_under])
                linear_extrude(height = roof_t) outer_profile();
            translate([0, 0, cage_hub_bottom])
                cylinder(d = hub_d, h = cage_top - cage_hub_bottom);
            for (a = [0 : 360 / bump_count : 359]) rotate([0, 0, a])
                translate([bump_pcd / 2, 0, cage_under]) hemisphere();
        }
        translate([0, 0, cage_hub_bottom - eps])
            cylinder(d = shaft_hole_d,
                     h = cage_top - cage_hub_bottom + 2 * eps);
        // TB-08: single radial set screw, drilled from the hub's outer
        // surface in past the centre so it always reaches the shaft hole
        // regardless of shaft_hole_d.
        if (setscrew)
            rotate([0, 0, ss_angle])
                translate([-eps, 0, setscrew_z])
                    rotate([0, 90, 0])
                        cylinder(d = setscrew_pilot_d, h = hub_d / 2 + 2 * eps, $fn = 32);
        // Flat-floored key-access recess around the screw, running the full
        // hub height (roof top through the hub bottom). Open end to end, so
        // the roof-down print has no overhang here.
        if (setscrew && setscrew_recess_depth > 0)
            rotate([0, 0, ss_angle])
                translate([recess_floor_r, -setscrew_recess_w / 2, cage_hub_bottom - eps])
                    cube([setscrew_recess_depth + 2, setscrew_recess_w,
                          cage_top - cage_hub_bottom + 2 * eps]);
        if (top_pocket)
            translate([0, 0, pocket_floor])
                cylinder(d = pocket_d, h = pocket_depth + eps);
        rotate([0, 0, button_angle]) translate([button_r, 0, cage_under - eps])
            cylinder(d = button_d, h = roof_t + 2 * eps);
        for (a = [0 : 90 : 270]) rotate([0, 0, a])
            for (z = [mount_hole_z, lower_hole_z])
                translate([cut_start, 0, z]) rotate([0, 90, 0])
                    cylinder(d = m3_d, h = cut_length, $fn = cage_detail_fn());
        if (roof_bevel > 0) roof_bevel_cutter();
    }

    echo("CAGE: OD / ID / roof-to-tip = ", outer_d, inner_d, cage_top - wall_tip_z);
    echo("CAGE: groove w / d = ", notch_w, notch_depth,
         " | M3 dia / pitch = ", m3_d, mount_hole_z - lower_hole_z);
    echo("CAGE: shaft hole = ", shaft_hole_d, " | set screw on = ", setscrew,
         " | set-screw pilot dia / angle = ", setscrew_pilot_d, ss_angle,
         " | recess w / depth / floor r = ", setscrew_recess_w, setscrew_recess_depth, recess_floor_r);
    echo("CAGE: prints ROOF-FACE-DOWN (flat top on the bed). roof_bevel = ",
         roof_bevel, " mm, a 45-deg OUTWARD chamfer (printable). Any new ",
         "roof-top feature must be self-supporting in that pose -- no undercut, ",
         "no downward pocket, no >45-deg overhang.");
}
// [bundle] end   <control_cage.scad>
// [bundle] begin use <control_board.scad>
// ==========================================================================
//  Turtle Body -- control tower circuit board  (lib module, v7.12.1)
// --------------------------------------------------------------------------
//  One of the two circuit boards ("Turtle Board Design" v2.3) that stand in
//  the control tower's PVC pipe, either side of the master cap's two legs.
//  Moved here from lib/control_tower.scad so the board is its own
//  foundation file: lib/control_tower.scad (and through it the full turtle)
//  places two of these, src/components/Control_Board.scad exports one, and
//  the HopeTurtles.org control tower generator renders that bundle.
//
//  Each board is modelled as its full `t` envelope (PCB + components), not
//  the bare PCB.
//
//  CURVED EDGES. The boards follow the cap legs' sideways slide
//  (ct_board_x() = p_cap_tab_side_offset(), 6 mm), so they sit off the pipe
//  axis and the +X board's outer corners would run into the pipe wall
//  (reach r 42.7 against the Ø81 bore). ct_board_fitted() trims both long
//  edges to an arc of the pipe bore less ct_board_bore_clearance(), centred
//  on the pipe axis -- what was knife-trimmed on the prototype (v7.7.0
//  "shave"). The arc depends on where the board sits, so it takes
//  `axis_d`: the distance from the pipe axis to the board's INNER face,
//  measured outward (ct_board_axis_d(side)). A board that already fits
//  (the -X one at the defaults) comes out unchanged.
//
//  Board frame (ct_board, ct_board_fitted): X = thickness, 0 at the inner
//  face (toward the other board) .. t outward; Y = width, centred on the
//  pipe axis; Z = 0 at the board bottom .. h at its top.
//
//  Nominal: board sizes from the drawing (its hole pitch sums to 210, not
//  the 200 overall), the 5 mm thickness is the user's, the pipe bore is not
//  calipered. Not built, fitted or tested.
//  Definitions only -- no top-level geometry.
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>

// ---- board ("Turtle Board Design" v2.3) -------------------------------
function ct_board_w()         = 72;
function ct_board_h()         = 200;   // drawing's overall dim (its hole pitch sums to 210)
function ct_board_t()         = 5;     // board thickness (user, v7.15.0; was a 6 mm PCB + components envelope)
function ct_board_gap()       = p_cap_tab_width();   // inner faces apart = the legs' width (22)
function ct_board_corner()    = 3;
function ct_board_m3_d()      = 3.2;
function ct_board_m3_inset()  = 6;     // M3 centres from each edge
function ct_board_big_d()     = 17;
function ct_board_big_n()     = 3;
function ct_board_big_pitch() = 50;    // centred on the board height
function ct_board_top_gap()   = 1;     // cap insert lip -> board tops
function ct_board_plug_gap()  = 1;     // board bottoms -> plug insert top
// radial clearance from the curved edges to the pipe bore (v7.7.0 shave)
function ct_board_bore_clearance() = 0.5;

// boards (and the wood spacer and plug cheeks) follow the cap legs' slide
function ct_board_x() = p_cap_tab_side_offset();

// Pipe axis -> a board's inner face, measured outward. side = +1 is the
// board on +X (pushed out by the slide), -1 the one on -X.
function ct_board_axis_d(side = 1, gap = ct_board_gap(), x_off = ct_board_x()) =
    side > 0 ? gap / 2 + x_off : gap / 2 - x_off;

// The boards must fit inside the pipe bore: the worst point is the outer
// face's square corner (conservative -- ignores the corner rounding).
function ct_board_reach_r(gap, w, t, x_off = 0) =
    sqrt(pow(abs(x_off) + gap / 2 + t, 2) + pow(w / 2, 2));
// one board's outer-corner reach, from its own axis distance
function ct_board_corner_r(axis_d, w = ct_board_w(), t = ct_board_t()) =
    sqrt(pow(axis_d + t, 2) + pow(w / 2, 2));
// usable width at a face `x` mm out from the pipe axis, inside the arc
function ct_board_face_w(x, bore_d = p_ctrl_pipe_id(), clearance = ct_board_bore_clearance(),
                         w = ct_board_w()) =
    let(r = bore_d / 2 - clearance)
        x >= r ? 0 : min(w, 2 * sqrt(r * r - x * x));

// The flat board envelope: rounded corners, four M3 corner holes, and the
// big holes along the centreline (Y = 0) at big_pitch, centred on the height.
module ct_board(w = ct_board_w(), h = ct_board_h(), t = ct_board_t(),
                corner_r = ct_board_corner(), m3_d = ct_board_m3_d(),
                m3_inset = ct_board_m3_inset(), big_d = ct_board_big_d(),
                big_n = ct_board_big_n(), big_pitch = ct_board_big_pitch(),
                fn = 48) {
    difference() {
        hull()
            for (y = [-w / 2 + corner_r, w / 2 - corner_r],
                 z = [corner_r, h - corner_r])
                translate([0, y, z]) rotate([0, 90, 0])
                    cylinder(r = corner_r, h = t, $fn = fn);
        for (y = [-w / 2 + m3_inset, w / 2 - m3_inset],
             z = [m3_inset, h - m3_inset])
            translate([-p_eps(), y, z]) rotate([0, 90, 0])
                cylinder(d = m3_d, h = t + 2 * p_eps(), $fn = fn);
        for (i = [0 : big_n - 1])
            translate([-p_eps(), 0, h / 2 + (i - (big_n - 1) / 2) * big_pitch])
                rotate([0, 90, 0])
                    cylinder(d = big_d, h = t + 2 * p_eps(), $fn = fn);
    }
}

// One board with its long edges curved to the pipe bore. axis_d = pipe
// axis -> inner face (ct_board_axis_d()); curved = false gives the flat
// ct_board(). Same board frame as ct_board().
module ct_board_fitted(axis_d    = ct_board_axis_d(1),
                       bore_d    = p_ctrl_pipe_id(),
                       clearance = ct_board_bore_clearance(),
                       curved    = true,
                       w = ct_board_w(), h = ct_board_h(), t = ct_board_t(),
                       corner_r = ct_board_corner(), m3_d = ct_board_m3_d(),
                       m3_inset = ct_board_m3_inset(), big_d = ct_board_big_d(),
                       big_n = ct_board_big_n(), big_pitch = ct_board_big_pitch(),
                       fn = 48, bore_fn = undef) {
    r = bore_d / 2 - clearance;
    reach = ct_board_corner_r(axis_d, w, t);
    w_in  = ct_board_face_w(axis_d, bore_d, clearance, w);
    w_out = ct_board_face_w(axis_d + t, bore_d, clearance, w);
    m3_y  = w / 2 - m3_inset;
    assert(axis_d >= 0, "ct_board_fitted: the board's inner face must not cross the pipe axis.");
    assert(!curved || axis_d + t < r, "ct_board_fitted: the board's outer face lies outside the pipe bore.");
    // the curve must not cut into the corner M3 holes; under 2 mm of envelope
    // outside them is reported (the PCB's own layer may sit nearer the inner face)
    m3_margin = w_out / 2 - (m3_y + m3_d / 2);
    assert(!curved || m3_margin > 0,
           str("ct_board_fitted: the curved edge cuts into the M3 holes (outer-face width ", w_out, ")."));
    if (curved && m3_margin < 2)
        echo(str("BOARD: NOTE -- only ", m3_margin, " mm of the ", t,
                 " mm envelope left outside the M3 holes at the outer face."));
    if (curved)
        intersection() {
            ct_board(w, h, t, corner_r, m3_d, m3_inset, big_d, big_n, big_pitch, fn);
            // clip runs well past both board ends: ending 1 mm out put its end
            // face on the plug's insert top in the tower, and the preview
            // z-fought there
            translate([-axis_d, 0, -h / 2])
                cylinder(h = 2 * h, r = r, $fn = bore_fn == undef ? p_fn_plastic() : bore_fn);
        }
    else
        ct_board(w, h, t, corner_r, m3_d, m3_inset, big_d, big_n, big_pitch, fn);
    echo(str("BOARD: ", w, " x ", h, " x ", t, " envelope, inner face ", axis_d,
             " mm off the pipe axis; ",
             !curved ? str("flat edges (corner reach r ", reach, " vs bore r ", bore_d / 2, ")")
             : reach <= r ? "fits the bore uncut"
             : str("edges curved to r ", r, " (Ø", bore_d, " bore less ", clearance,
                   "): full ", w, " wide at the inner face, ", w_in == w ? "" : str(w_in, " "),
                   w_out, " at the outer face, up to ", reach - r, " mm off the corners"), "."));
}

// Both boards in the pair frame: inner faces at X = +-gap/2, centred on the
// legs. x_off is the pair's own offset from the pipe axis (the tower slides
// the pair by ct_board_x()), so each board's curve is centred on the axis.
module ct_board_pair(gap = ct_board_gap(), w = ct_board_w(), h = ct_board_h(),
                     t = ct_board_t(), corner_r = ct_board_corner(),
                     m3_d = ct_board_m3_d(), m3_inset = ct_board_m3_inset(),
                     big_d = ct_board_big_d(), big_n = ct_board_big_n(),
                     big_pitch = ct_board_big_pitch(),
                     x_off = ct_board_x(), bore_d = p_ctrl_pipe_id(),
                     clearance = ct_board_bore_clearance(), curved = true,
                     fn = 48, bore_fn = undef) {
    translate([gap / 2, 0, 0])
        ct_board_fitted(ct_board_axis_d(1, gap, x_off), bore_d, clearance, curved,
                        w, h, t, corner_r, m3_d, m3_inset, big_d, big_n, big_pitch, fn, bore_fn);
    mirror([1, 0, 0]) translate([gap / 2, 0, 0])
        ct_board_fitted(ct_board_axis_d(-1, gap, x_off), bore_d, clearance, curved,
                        w, h, t, corner_r, m3_d, m3_inset, big_d, big_n, big_pitch, fn, bore_fn);
}
// [bundle] end   <control_board.scad>
// [bundle] begin use <control_board_spacer.scad>
// ==========================================================================
//  Turtle Body -- control board spacer  (lib module, v7.12.1)
// --------------------------------------------------------------------------
//  The wooden block between the two control tower circuit boards
//  (v7.6.0, "Turtle Board Design" v2.3 drawing). Moved here from
//  lib/control_tower.scad so it is its own foundation file:
//  lib/control_tower.scad places it, src/components/Control_Board_Spacer.scad
//  exports it, and the HopeTurtles.org control tower generator renders
//  that bundle.
//
//  It is sawn from the 12 mm stock and sits BETWEEN the two boards at their
//  bottom ends, flush with the board bottoms, so it is as thick as the
//  board gap (p_cap_tab_width(), 22). Each board's two bottom M3 holes take
//  a screw into the block (the heads stand ~1 mm proud of the board, hence
//  the plug cheeks' slots). Its two corners at the board-bottom end are
//  rounded. The drawing has no USB-C hole; this block carries one, under
//  the plug's USB-C hole, so the cable can reach the boards.
//
//  Frame = the board-pair frame: thickness along X centred on X = 0,
//  length along Y centred, Z = 0 at the board bottoms (rounded edge), up.
//  Not built, fitted or tested; not yet in the slat inventory.
//  Definitions only -- no top-level geometry.
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>
// [bundle] begin use <control_board.scad>
// [bundle] already inlined: control_board.scad
// [bundle] end   <control_board.scad>

function ct_wood_spacer_len()      = ct_board_w() - 1;   // 71 (drawing)
function ct_wood_spacer_h()        = p_wood_t();         // 12 (drawing; one stock thickness)
function ct_wood_spacer_corner_r() = 6;                  // rounded board-end corners (drawing)

module ct_wood_spacer(len = ct_wood_spacer_len(), h = ct_wood_spacer_h(),
                      t = ct_board_gap(), corner_r = ct_wood_spacer_corner_r(),
                      m3_d = ct_board_m3_d(), m3_y = ct_board_w() / 2 - ct_board_m3_inset(),
                      m3_z = ct_board_m3_inset(), usbc = true, usbc_d = p_cap_usbc_d(),
                      fn = 48) {
    r = min(corner_r, h, len / 2);
    assert(m3_y + m3_d / 2 < len / 2, "ct_wood_spacer: the M3 holes run off the block's ends.");
    assert(m3_z + m3_d / 2 < h, "ct_wood_spacer: the boards' bottom M3 holes miss the block.");
    assert(!usbc || (usbc_d < t - 4 && usbc_d / 2 < m3_y - m3_d / 2 - 2),
           "ct_wood_spacer: the USB-C hole leaves less than 2 mm of wood.");
    difference() {
        hull() {
            for (y = [-len / 2 + r, len / 2 - r])
                translate([-t / 2, y, r]) rotate([0, 90, 0]) cylinder(r = r, h = t, $fn = fn);
            translate([-t / 2, -len / 2, h - p_eps()]) cube([t, len, p_eps()]);
        }
        for (y = [-m3_y, m3_y])
            translate([-t / 2 - p_eps(), y, m3_z]) rotate([0, 90, 0])
                cylinder(d = m3_d, h = t + 2 * p_eps(), $fn = 24);
        if (usbc)
            translate([0, 0, -p_eps()]) cylinder(d = usbc_d, h = h + 2 * p_eps(), $fn = fn);
    }
    echo(str("WOOD SPACER: ", len, " x ", t, " x ", h, " mm (12 mm stock), corners r", r,
             ", M3 Ø", m3_d, " at Y ±", m3_y, ", ", m3_z, " up", usbc ? str(", USB-C Ø", usbc_d, " through") : "", "."));
}
// [bundle] end   <control_board_spacer.scad>

// ---- board sandwich -------------------------------------------------
// The boards (ct_board_*(), ct_board_fitted()) live in lib/control_board.scad
// and the wooden spacer between them (ct_wood_spacer*()) in
// lib/control_board_spacer.scad (v7.12.1). The boards' bottom ends are held
// as in the board drawing -- the WOODEN spacer block between them (board-gap
// thick, one stock thickness tall, flush with the board bottoms, the bottom
// M3 pair through all three) -- and the plug's two printed CHEEKS press the
// sandwich from outside, rising ct_cheek_rise() above the board bottoms.
function ct_cheek_rise()           = 11;    // cheek top above the board bottoms
function ct_cheek_clearance()      = 0.5;   // per side, cheek face -> board envelope: 1 mm total over the sandwich (v7.6.2; was 0.1)
function ct_cheek_slot_w()         = 6.5;   // vertical slot for the M3 screw heads (Ø5.5-6 heads)
function ct_cheek_slot_depth()     = 1;     // into the cheek face: the heads stand ~1 mm proud of the boards

// ---- colour code (v7.12.2): one colour per piece, so the tower reads at a
// glance. Display only -- the printed parts can be any filament colour.
function ct_color_cap()    = [0.93, 0.36, 0.66];          // pink    -- master control cap
function ct_color_cage()   = [0.52, 0.26, 0.82];          // purple  -- control cage
function ct_color_plug()   = [0.16, 0.62, 0.32];          // green   -- control plug
function ct_color_board()  = [0.56, 0.24, 0.02];          // brown   -- circuit boards (unchanged)
function ct_color_spacer() = [0.80, 0.63, 0.40];          // light oak -- wooden board spacer
function ct_color_pipe()   = [0.82, 0.93, 1.00, 0.22];    // clear PVC

// ---- layout (tower frame) -----------------------------------------
function ct_lip_z(pipe_len = p_ctrl_pipe_len(), cap_insert_len = p_cap_insert_len()) =
    pipe_len - cap_insert_len;
function ct_board_top_z(pipe_len = p_ctrl_pipe_len(), cap_insert_len = p_cap_insert_len(),
                        top_gap = ct_board_top_gap()) =
    ct_lip_z(pipe_len, cap_insert_len) - top_gap;
function ct_board_bottom_z(pipe_len = p_ctrl_pipe_len(), cap_insert_len = p_cap_insert_len(),
                           top_gap = ct_board_top_gap(), board_h = ct_board_h()) =
    ct_board_top_z(pipe_len, cap_insert_len, top_gap) - board_h;
function ct_plug_insert_h(pipe_len = p_ctrl_pipe_len(), cap_insert_len = p_cap_insert_len(),
                          top_gap = ct_board_top_gap(), board_h = ct_board_h(),
                          plug_gap = ct_board_plug_gap()) =
    ct_board_bottom_z(pipe_len, cap_insert_len, top_gap, board_h) - plug_gap;   // 17

// bottle-mouth length below the plug disk (neck + ring + cap)
function ct_mouth_len() = p_bottle_neck_h() + p_bottle_collar_h() + p_bottle_cap_h();   // 23
// mouth tip -> cap outer face: the whole closed tower, end to end
function ct_overall_len(pipe_len = p_ctrl_pipe_len(), roof_t = p_cap_roof_t()) =
    ct_mouth_len() + roof_t + pipe_len + roof_t;                                         // 287

// the transparent pipe, Z = 0 .. len
module ct_pvc_pipe(od = p_ctrl_pipe_od(), id = p_ctrl_pipe_id(), len = p_ctrl_pipe_len(),
                   fn = undef) {
    nn = fn == undef ? p_fn_plastic() : fn;
    assert(od > id && id > 0 && len > 0, "ct_pvc_pipe: need od > id > 0 and a positive length.");
    // v7.12.2: swept from its wall section, not cylinder() minus cylinder().
    // Same tube, but a single solid, so OpenSCAD's preview draws it
    // translucent cleanly instead of breaking it into stripes (a
    // difference() is evaluated at draw time in F5).
    rotate_extrude($fn = nn)
        translate([id / 2, 0]) square([(od - id) / 2, len]);
}

// The control plug: control_cap() with no side tabs, no button holes, no
// shaft bore / O-ring gland, no etch line, one pipe-seal O-ring groove, and
// the USB-C hole under the middle of the board gap (X = board_x).
// Same local frame as the cap: disk outer face on Z = 0, insert up.
//
// solid = true fills the insert cavity, so the plug is a solid puck.
// cheeks = true adds the two BOARD CHEEKS (v7.6.0; a printed spacer block
// BETWEEN the boards before -- that is now the wooden ct_wood_spacer()):
// raised blocks standing up from the insert top on the OUTER side of each
// board, cheek_h tall, their inner faces cheek_clear off the board
// envelopes, running out to the insert's own cylinder (clipped to it, so
// they never reach the pipe wall). Boards run along Y, the gap is centred
// at X = board_x. Each cheek face has a full-height vertical SLOT
// (v7.6.1) over each of the boards' bottom M3 screws (Y = +-board_m3_y),
// slot_depth deep, open at the top, so the screw heads -- which stand
// ~1 mm proud of the boards -- slide down into place with the boards.
//
// mouth = true adds a BOTTLE MOUTH below the outer face (Z < 0): the plug
// disk face stands in for the bottle's top dome, and below it come
//   Z 0 .. -neck_h            NECK, Ø neck_d -- the M5 collar-lock's seat
//   next collar_h             support RING, Ø collar_d -- catches on the screw
//   next cap_h                lidded CAP, Ø cap_d
// all from the bottle p_*(). With the plug disk flush with the pipe, the
// whole tower slides into an Ecojoiner port (filed open to take the
// Ø85 pipe) until the ring meets the crossing Little John, exactly like a
// bottle, and the port's M5 collar lock lands in the neck. The USB-C hole
// runs through it all.
module control_plug(disk_od       = p_ctrl_pipe_od(),
                    roof_t        = p_cap_roof_t(),
                    insert_len    = p_cap_insert_len(),
                    insert_od     = p_insert_shaft_d(),
                    insert_wall_t = p_cap_insert_wall_t(),
                    // no entry chamfer (v7.6.1): the cheeks stand on the insert top
                    // at the full insert wall, so a chamfer left a notch under them
                    chamfer_h     = 0,
                    chamfer_delta = 0,
                    band_enable   = true,   // ONE pipe-seal O-ring groove (v7.5.0)
                    band_count    = 1,
                    band_z1       = p_plug_seal_groove_z(),
                    band_z2       = p_plug_seal_groove_z(),   // unused with band_count 1
                    band_w        = p_cap_seal_groove_w(),
                    band_depth    = p_cap_seal_groove_depth(),
                    band_chamfer  = p_cap_seal_groove_chamfer(),
                    usbc_hole_d   = p_cap_usbc_d(),
                    usbc_at_x     = undef,  // undef: under the board gap (board_x)
                    solid         = true,
                    cheeks        = true,
                    board_x       = 0,
                    board_gap     = ct_board_gap(),
                    board_t       = ct_board_t(),
                    board_m3_y    = ct_board_w() / 2 - ct_board_m3_inset(),
                    board_m3_z    = ct_board_plug_gap() + ct_board_m3_inset(),
                    cheek_h       = ct_board_plug_gap() + ct_cheek_rise(),
                    cheek_clear   = ct_cheek_clearance(),
                    slot_w        = ct_cheek_slot_w(),
                    slot_depth    = ct_cheek_slot_depth(),
                    mouth         = true,
                    neck_d        = p_bottle_neck_d(),
                    neck_h        = p_bottle_neck_h(),
                    collar_d      = p_collar_d(),
                    collar_h      = p_bottle_collar_h(),
                    mouth_cap_d   = p_bottle_cap_d(),
                    mouth_cap_h   = p_bottle_cap_h(),
                    fn            = undef) {
    nn = fn == undef ? p_fn_plastic() : fn;
    top_z = roof_t + insert_len;
    inner_d = insert_od - 2 * insert_wall_t;
    e = p_eps();
    // the USB-C hole sits under the middle of the board gap, so it follows
    // the boards' slide (v7.2.1) and lines up with the wood spacer's hole
    usbc_x = usbc_at_x == undef ? board_x : usbc_at_x;
    // cheek inner faces (X), each cheek_clear off a board's outer face
    cheek_xp = board_x + board_gap / 2 + board_t + cheek_clear;   // +X cheek, runs outward
    cheek_xn = board_x - board_gap / 2 - board_t - cheek_clear;   // -X cheek, runs outward
    if (cheeks) {
        assert(cheek_h > board_m3_z + slot_w / 2,
               "control_plug: the cheeks must rise past the boards' bottom M3 screw heads.");
        assert(cheek_xp < insert_od / 2 - 3 && -cheek_xn < insert_od / 2 - 3,
               "control_plug: a cheek has less than 3 mm of plug left outside the boards -- the boards sit too far off the axis.");
        assert(slot_depth < insert_od / 2 - max(cheek_xp, -cheek_xn),
               "control_plug: the screw-head slot is deeper than the thinnest cheek.");
    }
    mouth_h = neck_h + collar_h + mouth_cap_h;
    if (mouth) {
        assert(min(neck_d, mouth_cap_d) / 2 - (abs(usbc_x) + usbc_hole_d / 2) >= 1,
               "control_plug: the neck / cap must leave 1 mm of wall round the (slid) USB-C hole.");
        assert(neck_d < disk_od, "control_plug: the neck must be narrower than the disk.");
        assert(collar_d > neck_d && collar_d > mouth_cap_d,
               "control_plug: the ring must stand proud of the neck and cap.");
        // same collar-lock checks the Ecojoiner makes for a real bottle
        assert(neck_h >= p_m5_bolt_d() - 0.001,
               "control_plug: the neck is shorter than the M5 collar-lock screw is thick.");
        assert((collar_d - neck_d) / 2 > p_eco_lock_tip_gap(),
               "control_plug: the lock screw tip does not overlap the ring.");
    }
    difference() {
        union() {
            if (mouth) {
                z2 = -neck_h;
                z3 = z2 - collar_h;
                z4 = z3 - mouth_cap_h;
                rotate_extrude($fn = nn)
                    polygon([[0, e], [neck_d / 2, e],
                             [neck_d / 2, z2], [collar_d / 2, z2],
                             [collar_d / 2, z3], [mouth_cap_d / 2, z3],
                             [mouth_cap_d / 2, z4], [0, z4]]);
            }
            control_cap(disk_od = disk_od, roof_t = roof_t, boss_depth = 0,
                        insert_len = insert_len, insert_od = insert_od,
                        insert_wall_t = insert_wall_t,
                        chamfer_h = chamfer_h, chamfer_delta = chamfer_delta,
                        band_enable = band_enable, band_count = band_count,
                        band_z1 = band_z1, band_z2 = band_z2,
                        band_w = band_w, band_depth = band_depth,
                        band_chamfer = band_chamfer,
                        oring_gland = false, side_tabs = false, etch_line = false,
                        button_holes = false, axle_bore = false,
                        usbc_hole = false,   // cut below, full length, at usbc_x
                        fn = nn);
            if (solid)   // fill the cavity, overlapping its wall
                translate([0, 0, roof_t - e])
                    cylinder(h = insert_len + e, d = inner_d + 2 * e, $fn = nn);
            if (cheeks)
                intersection() {
                    union() {
                        translate([cheek_xp, -insert_od / 2, top_z - e])
                            cube([insert_od / 2 - cheek_xp + 1, insert_od, cheek_h + e]);
                        translate([-insert_od / 2 - 1, -insert_od / 2, top_z - e])
                            cube([cheek_xn + insert_od / 2 + 1, insert_od, cheek_h + e]);
                    }
                    translate([0, 0, top_z - 2 * e])
                        cylinder(h = cheek_h + 4 * e, d = insert_od, $fn = nn);
                }
        }
        // USB-C hole straight through mouth, disk and filled insert
        translate([usbc_x, 0, -(mouth ? mouth_h : 0) - e])
            cylinder(h = (mouth ? mouth_h : 0) + top_z + 2 * e,
                     d = usbc_hole_d, $fn = nn);
        // full-height screw-head slots in each cheek's board-facing side,
        // open at the top so the heads slide down with the boards
        if (cheeks && slot_depth > 0)
            for (y = [-board_m3_y, board_m3_y]) {
                translate([cheek_xp - e, y - slot_w / 2, top_z])
                    cube([slot_depth + e, slot_w, cheek_h + e]);
                translate([cheek_xn - slot_depth, y - slot_w / 2, top_z])
                    cube([slot_depth + e, slot_w, cheek_h + e]);
            }
    }
    if (cheeks)
        echo(str("PLUG: board cheeks ", cheek_h, " mm above the insert top (", cheek_h - ct_board_plug_gap(),
                 " above the board bottoms), inner faces at X ", cheek_xn, " / ", cheek_xp,
                 " (", cheek_clear, " mm per side off the boards), ", slot_w, " wide x ", slot_depth,
                 " deep full-height screw-head slots at Y ±", board_m3_y, "."));
    if (mouth)
        echo(str("PLUG: bottle mouth ", mouth_h, " mm below the disk -- neck Ø", neck_d, " x ", neck_h,
                 " (M5 collar-lock seat), ring Ø", collar_d,
                 " x ", collar_h, ", cap Ø", mouth_cap_d, " x ", mouth_cap_h, "."));
    echo(str("PLUG: USB-C Ø", usbc_hole_d, " at X ", usbc_x, " through ",
             (mouth ? mouth_h : 0) + top_z, " mm of plug; thinnest wall ",
             mouth ? min(neck_d, mouth_cap_d) / 2 - (abs(usbc_x) + usbc_hole_d / 2) : "n/a",
             " mm (neck)."));
}

// Pose the cap (local frame: outer face Z = 0, insert +Z) in the TOP end of
// the pipe: flipped so the insert points down, disk resting on the pipe end.
module ct_top_pose(pipe_len = p_ctrl_pipe_len(), roof_t = p_cap_roof_t())
    translate([0, 0, pipe_len + roof_t]) mirror([0, 0, 1]) children();

// Pose the plug in the BOTTOM end: insert up, disk under the pipe end.
module ct_bottom_pose(roof_t = p_cap_roof_t())
    translate([0, 0, -roof_t]) children();

// The control tower: pipe + plug + circuit boards + wood spacer, and
// (v7.7.0) the master cap and the control cage on the top end, in the
// tower frame, with every fit check. The full turtle draws its own cap
// and cage, so it passes show_cap = show_cage = false.
// The plug insert height is derived from the board stack.
module control_tower(pipe_od      = p_ctrl_pipe_od(),
                         pipe_id      = p_ctrl_pipe_id(),
                         pipe_len     = p_ctrl_pipe_len(),
                         board_h      = ct_board_h(),
                         board_w      = ct_board_w(),
                         board_t      = ct_board_t(),
                         cheek_rise   = ct_cheek_rise(),
                         cheek_clear  = ct_cheek_clearance(),
                         show_pipe    = true,
                         show_plug    = true,
                         show_boards  = true,
                         show_spacer  = true,
                         board_shave  = true,   // curve the boards' long edges to the bore (ct_board_fitted(), v7.7.0 shave)
                         show_cap     = true,   // the master control cap on the top end (v7.7.0)
                         show_cage    = true,   // the rotating control cage on the cap (v7.7.0)
                         cage_button_angle = 0, // local; the install turn below adds 90, as in the full turtle
                         cage_mount_angle  = 90,
                         fn           = undef) {
    roof_t     = p_cap_roof_t();
    insert_od  = pipe_id - 2 * p_insert_shaft_radial_clearance();
    plug_h     = ct_plug_insert_h(pipe_len, p_cap_insert_len(), ct_board_top_gap(),
                                  board_h, ct_board_plug_gap());
    board_z0   = ct_board_bottom_z(pipe_len, p_cap_insert_len(), ct_board_top_gap(), board_h);
    gap        = ct_board_gap();
    bx         = ct_board_x();
    reach      = ct_board_reach_r(gap, board_w, board_t, bx);
    cap_reach  = p_cap_insert_len() + p_cap_tab_overhang();
    wall_cut   = reach - pipe_id / 2;     // > 0: the boards' outer corners run into the pipe wall

    assert(pipe_od > pipe_id, "control tower: pipe OD must exceed its ID.");
    assert(insert_od < pipe_id, "control tower: plug insert does not fit the pipe bore.");
    assert(p_insert_shaft_d() < pipe_id,
           "control tower: the cap insert (p_insert_shaft_d()) does not fit the pipe bore.");
    assert(p_cap_disk_d() >= pipe_od,
           "control tower: the cap disk must cover the pipe's top end.");
    assert(plug_h >= p_plug_seal_groove_z() + p_cap_seal_groove_w() / 2 + 1,
           str("control tower: only ", plug_h, " mm left below the boards for the plug insert -- ",
               "it needs to reach 1 mm past the O-ring groove. Lengthen the pipe or shorten the boards."));
    assert(gap >= p_cap_tab_width(), "control tower: the board gap is narrower than the cap legs.");
    assert(p_button_axis() == "y",
           "control tower: boards and spacer assume button_axis = \"y\" (legs on +-Y).");
    assert(board_z0 + max(cheek_rise, ct_wood_spacer_h()) < ct_lip_z(pipe_len) - p_cap_tab_overhang(),
           "control tower: the wood spacer / plug cheeks run into the cap legs.");
    assert(ct_wood_spacer_len() <= board_w,
           "control tower: the wood spacer is longer than the boards are wide.");
    assert(ct_board_m3_inset() + ct_board_m3_d() / 2 < ct_wood_spacer_h(),
           "control tower: the boards' bottom M3 holes miss the wood spacer.");

    echo(str("TOWER: pipe Ø", pipe_od, " / Ø", pipe_id, " x ", pipe_len,
             " mm; closed length ", ct_overall_len(pipe_len), " mm (mouth tip -> cap face)."));
    echo(str("TOWER: boards Z ", board_z0, " .. ", board_z0 + board_h,
             ", reach r ", reach, " (", pipe_id / 2 - reach, " mm to the bore); plug insert ",
             plug_h, " mm, free length between cap legs and plug ", pipe_len - cap_reach - plug_h, " mm."));
    shave_r = pipe_id / 2 - ct_board_bore_clearance();
    if (wall_cut > 0 && !board_shave)
        echo(str("TOWER: WARNING -- the boards follow the cap legs' ", bx,
                 " mm sideways slide (p_cap_tab_side_offset()), so their outer corners reach r ",
                 reach, ", ", wall_cut, " mm into the Ø", pipe_id,
                 " pipe wall. They fit with the legs slid at most ",
                 sqrt(pow(pipe_id / 2, 2) - pow(board_w / 2, 2)) - gap / 2 - board_t, " mm."));
    if (board_shave && reach > shave_r)
        echo(str("TOWER: boards' long edges curved to r ", shave_r,
                 " (bore less ", ct_board_bore_clearance(), "), up to ", reach - shave_r,
                 " mm off their outer corners (lib/control_board.scad; knife-trimmed on the prototype)."));

    if (show_plug)
        ct_bottom_pose(roof_t)
            control_tower_plug(pipe_od, pipe_id, pipe_len, board_h, board_w,
                                   board_t, cheek_rise, cheek_clear, fn);
    if (show_boards)
        color(ct_color_board())
            translate([bx, 0, board_z0])
                ct_board_pair(gap = gap, w = board_w, h = board_h, t = board_t,
                              x_off = bx, bore_d = pipe_id, curved = board_shave,
                              bore_fn = fn);
    // master cap on the top end, and the rotating cage on it -- same
    // relative pose as the full turtle (cage turned over onto the cap face,
    // bearing tips on it, plus the 90 deg install turn)
    if (show_cap)
        color(ct_color_cap())
            ct_top_pose(pipe_len, roof_t) control_cap_master(fn = fn);
    if (show_cage)
        color(ct_color_cage())
            ct_top_pose(pipe_len, roof_t)
                rotate([0, 0, cage_mount_angle]) rotate([180, 0, 0])
                    control_cage(button_angle = cage_button_angle, fn = fn);
    if (show_spacer)
        color(ct_color_spacer())
            translate([bx, 0, board_z0])
                ct_wood_spacer(t = gap);
    // translucent pipe LAST: OpenSCAD's preview hides anything drawn after a
    // transparent part behind it (the v7.1.0 boards vanished that way)
    if (show_pipe)
        color(ct_color_pipe())
            ct_pvc_pipe(od = pipe_od, id = pipe_id, len = pipe_len, fn = fn);
}

// The plug as it belongs in a given tower (insert height derived from
// the board stack), in its own local frame (disk outer face on Z = 0).
module control_tower_plug(pipe_od     = p_ctrl_pipe_od(),
                              pipe_id     = p_ctrl_pipe_id(),
                              pipe_len    = p_ctrl_pipe_len(),
                              board_h     = ct_board_h(),
                              board_w     = ct_board_w(),
                              board_t     = ct_board_t(),
                              cheek_rise  = ct_cheek_rise(),
                              cheek_clear = ct_cheek_clearance(),
                              fn          = undef) {
    color(ct_color_plug())
        control_plug(disk_od    = pipe_od,
                     insert_len = ct_plug_insert_h(pipe_len, p_cap_insert_len(),
                                                   ct_board_top_gap(), board_h,
                                                   ct_board_plug_gap()),
                     insert_od  = pipe_id - 2 * p_insert_shaft_radial_clearance(),
                     board_x     = ct_board_x(),
                     board_gap   = ct_board_gap(),
                     board_t     = board_t,
                     board_m3_y  = board_w / 2 - ct_board_m3_inset(),
                     cheek_h     = ct_board_plug_gap() + cheek_rise,
                     cheek_clear = cheek_clear,
                     fn          = fn);
}
// [bundle] end   <../lib/control_tower.scad>
// [bundle] begin use <../lib/sail_shaft.scad>
// ==========================================================================
//  Turtle Body -- sail shaft: uniform round centre axle  (lib module)
// --------------------------------------------------------------------------
//  TB-08: one uniform round bar top to bottom -- no hex section. The lower
//  (round_inside_cap) portion bears/free-spins in the cap's bore; the upper
//  portion continues on up through the cage hub and the top sail bar's own
//  hole with a light running clearance (p_axle_shaft_hole_d()) and is
//  locked to the ROTATING cage by a single radial M3 set screw through the
//  cage hub (see lib/control_cage.scad) instead of a shaped interference
//  fit. Magnet recess opens at the round/lower end for an AS5600 sensing
//  magnet. See CLAUDE.md s9.
//
//  TB-04: derived to the resolved 5 mm cap roof (TB-03). round_inside_cap
//  spans roof underside -> round end, 30 mm, INCLUDING the boss -- do not
//  add the boss again -- + the 5 mm roof + 1 mm proud, so the shaft's
//  lower end still sits 1 mm above the cap's outer face and the overall
//  shaft is 59 mm.
//
//  Definitions only. Geometry is emitted by sail_shaft().
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>

module sail_shaft(round_d          = p_axle_round_d(),
                  round_inside_cap = p_axle_round_inside_cap(),  // 30, roof underside -> round end
                  round_ext        = p_axle_round_ext(),         // 1, proud of the cap face
                  cap_roof_t       = p_cap_roof_t(),              // 5 (TB-03)
                  upper_len        = p_axle_upper_len(),          // 23, continues up through cage + sail bar
                  magnet           = true,
                  magnet_d         = p_magnet_d(),
                  magnet_t         = p_magnet_t(),
                  fn               = undef) {
    nn        = fn == undef ? p_fn_plastic() : fn;
    round_len = round_inside_cap + cap_roof_t + round_ext;
    total_len = upper_len + round_len;

    // ---- interface asserts (inputs from the shared contract) ----
    assert(round_d > 0 && round_d < p_cap_axle_bore_d(),
           "sail_shaft: shaft must clear the cap bore.");
    assert(round_d < p_axle_shaft_hole_d(),
           "sail_shaft: shaft must clear the cage hub / sail bar running hole.");
    assert(round_inside_cap > 0 && cap_roof_t > 0 && round_ext >= 0 && upper_len > 0);
    assert(round_inside_cap > p_cap_boss_depth(),
           "sail_shaft: shaft must pass the boss.");
    assert(round_inside_cap < p_cap_insert_len(),
           "sail_shaft: keep the lower end inside the cap's open insert rim.");
    assert(upper_len + round_ext >
           p_cage_bearing_d() / 2 + p_cage_roof_t() + p_top_crossbar_t(),
           "sail_shaft: shaft must reach through the cage roof and sail bar.");
    assert(!magnet || (magnet_d > 0 && magnet_d < round_d
           && magnet_t > 0 && magnet_t < round_inside_cap));

    $fn = nn;
    difference() {
        cylinder(d = round_d, h = total_len);
        if (magnet)
            translate([0, 0, total_len - magnet_t])
                cylinder(d = magnet_d, h = magnet_t + p_eps());
    }

    echo("SAIL SHAFT: total / round-in-cap / upper length = ", total_len, round_len, upper_len);
    echo("SAIL SHAFT: diameter (uniform, no hex) = ", round_d);
}

// Print pose: either end can sit flat on the bed (a bare cylinder); modelled
// with the upper (cage-lock) end at Z=0 and the magnet opening up, matching
// the as-modelled orientation used before TB-08 -- no reseat module needed.
// [bundle] end   <../lib/sail_shaft.scad>
// [bundle] begin use <../lib/control_cage.scad>
// [bundle] already inlined: control_cage.scad
// [bundle] end   <../lib/control_cage.scad>
// [bundle] begin use <../lib/sail_frame.scad>
// ==========================================================================
//  Turtle Body -- sail apparatus frame  (lib module)
// --------------------------------------------------------------------------
//  Wooden frame only: top crossbar (v6.0.0: two halves + a centre
//  connector that clamps the shaft with an M3), four battens (two sail, two non-sail),
//  bottom sail bars, joint strengtheners, orange C ends and the sail
//  membranes. Emits no axle. Emits no bottle/cap/cage either unless
//  show_control_tower=true, which adds reference-only cut_bottle +
//  control_cap + control_cage geometry (from lib/bottle_mockup.scad,
//  lib/control_cap.scad, lib/control_cage.scad), positioned the same way
//  the full turtle places them relative to the frame. See CLAUDE.md s10.
//
//  Final screw-hole rules (TB-01): both Ø3.2 cage-mount holes kept in ALL
//  four battens; no tangential M6 bore in the C pieces; no lower joint bore
//  in the non-sail battens. Bottom rails are brown (TB-02).
//
//  Lifted verbatim from the standalone Turtle_Sail_Apparatus.scad, which
//  already carries those decisions. The inert cap/cage/axle parameter block
//  is retained only because several live frame asserts read from it.
//
//  Definitions only. Geometry is emitted by sail_frame().
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>
// [bundle] begin use <util.scad>
// [bundle] already inlined: util.scad
// [bundle] end   <util.scad>
// [bundle] begin use <bottle_mockup.scad>
// [bundle] already inlined: bottle_mockup.scad
// [bundle] end   <bottle_mockup.scad>
// [bundle] begin use <control_cap.scad>
// [bundle] already inlined: control_cap.scad
// [bundle] end   <control_cap.scad>
// [bundle] begin use <control_cage.scad>
// [bundle] already inlined: control_cage.scad
// [bundle] end   <control_cage.scad>

module sf_wood(coded_color, colored = true)
    color(colored ? coded_color : p_wood_shade_sail()) children();

module sail_frame(
    bottle_diameter = p_bottle_d(),
    bottle_height = p_bottle_h(),
    cap_diameter = p_bottle_cap_d(),
    cap_height = p_bottle_cap_h(),
    collar_diameter = p_collar_d(),
    top_dome_height = p_top_dome_h(),
    bottom_dome_height = p_bottom_dome_h(),
    board_width = p_wood_t(),
    batten_cage_m6_hole_diameter = p_m6_clearance_d(),
    cage_mount_hole_diameter = p_cage_mount_hole_d(),
    cage_wave_segments = p_cage_wave_segments(),
    cage_valley_wall_height = p_cage_valley_wall_h(),
    cage_peak_extension = p_cage_peak_extension(),
    cage_lower_hole_from_tip = p_cage_lower_hole_from_tip(),
    cage_button_angle = 0,
    side_batten_height = p_side_batten_h(),
    cage_vertical_position = 0,
    cage_rotation_angle = 0,
    sail_frame_rotation_angle = 90,
    cage_exploded_view = 0,
    bottle_dome_power = p_dome_power(),
    bottle_neck_height = p_bottle_neck_h(),
    bottle_collar_height = p_bottle_collar_h(),
    bottle_bottom_base_ratio = 0.88,
    bottle_profile_steps = 16,
    curve_segments = p_fn_curve(),
    part = "assembly",
    colored = true,
    show_hardware = true,
    show_control_tower = false,
    show_sails = true   // false = wooden frame only (e.g. preview drawings)
) {
    $fn = curve_segments;
    cage_epsilon = 0.02;
    m6_bolt_shaft_diameter = 6;
    m6_bolt_head_diameter = 12;
    m6_bolt_head_thickness = 4;
    // Assembly alignment, independent of the user-controlled rotor angle.
    cage_mount_alignment_angle = 90;

    assert(curve_segments >= 12, "Use at least 12 curve segments.");
    assert(board_width > 0, "Board thickness must be positive.");
    if (part == "full_assembly") {
        echo("SAIL: fixed control tower and independently rotating cage/sails");
        echo("SAIL shared bottle / wood dimensions = ", bottle_diameter, board_width);
    }

    // Integration controls
    bottle_cut_extra_height = 5;
    bottle_wall_thickness = 0.5;
    insert_shaft_radial_clearance = 1.0;

    bottle_cut_height =
        bottom_dome_height + bottle_cut_extra_height;

    bottle_socket_diameter =
        bottle_diameter - 2 * bottle_wall_thickness;

    // ============================================================
    // TOP SAIL BAR
    // ============================================================
    // Same rules as p_top_crossbar_len() / p_bottom_rail_len(), but on this
    // module's own bottle_diameter / board_width arguments so a caller's
    // values are honoured (v6.3.5; v6.0-6.3.4 read the p_*() globals here).
    top_sail_bar_length = 6 * bottle_diameter;   // 504 tip to tip
    top_sail_bar_width = 22;
    top_sail_bar_thickness = board_width;

    top_sail_bar_slot_depth = 11;
    // v6.5.0: battens are the same board as every other slat, so the slot
    // that takes one is the board thickness (p_side_batten_radial_t(); was
    // a fixed 10 for separate 20 x 10 batten stock).
    top_sail_bar_slot_width = board_width;
    // v6.0.0: the one-piece bar is split. A centre CONNECTOR on the cage
    // roof spans the two sail battens and carries the shaft hole (generous
    // clearance) + a side M3 clamp screw; a LEFT and RIGHT HALF sit on top of
    // it and run out to the tips. Both layers share the batten notch.
    top_bar_connector_axle_hole_d = p_sail_connector_axle_hole_d();   // 6
    top_bar_m3_pilot_d = p_sail_m3_pilot_d();                          // 2.8 self-tap
    top_bar_m3_clear_d = p_sail_m3_clear_d();                          // 3.2
    top_bar_m3_screw_len = 20;   // visual: half-to-connector screws
    top_bar_clamp_screw_len = 10; // visual: side clamp screw (6.5 mm of wood to the bore)

    // ============================================================
    // SIDE BATTENS
    // ============================================================
    side_batten_width = 20;
    side_batten_thickness = top_sail_bar_slot_width;

    // Both end slots match the board width exactly.
    side_batten_notch_height = board_width;
    side_batten_notch_depth = side_batten_width / 2;
    side_batten_end_margin = 15;
    // v6.0.0: the sail battens' UPPER notch holds two stacked layers
    // (connector + crossbar half), and the batten grew by 2t with the spare
    // stock thickness going above the notch.
    side_batten_upper_notch_height = 2 * top_sail_bar_thickness;     // 24
    side_batten_top_margin = side_batten_end_margin;                 // 15 (v6.1.0; was 27)

    // ============================================================
    // BOTTOM SAIL BARS
    // ============================================================
    bottom_sail_bar_length = 3 * bottle_diameter + board_width;   // 264 (v6.3.0: 3 x bottle_d + t)
    bottom_sail_bar_width = top_sail_bar_width;
    bottom_sail_bar_thickness = board_width;

    bottom_sail_bar_slot_width = side_batten_thickness;
    bottom_sail_bar_slot_depth = bottom_sail_bar_width / 2;
    bottom_sail_bar_bottle_clearance = 1;

    // Compact C-shaped retainers for the perpendicular battens.
    c_end_piece_width = bottom_sail_bar_width;
    c_end_piece_thickness = board_width;
    c_end_piece_outer_extension = 15;

    // Lower sail-bar / batten joint strengthener: a solid block that sits
    // directly on top of the bottom rail, its bottom face resting on the
    // rail's own top (horizontal) surface. No notch, no fastener into the
    // rail -- the rail keeps only its own batten slot (see
    // bottom_sail_bar_part()), and the strengthener is held by the
    // horizontal M6 bolt through the side batten alone.
    joint_strengthener_width = 24;
    joint_strengthener_above_bar = 24;
    joint_strengthener_thickness = board_width;
    joint_strengthener_height = joint_strengthener_above_bar;

    // Front-facing M6 bolt through the centre of the block.
    joint_strengthener_m6_z_local = joint_strengthener_above_bar / 2;
    side_batten_strengthener_m6_z_local =
        side_batten_end_margin + bottom_sail_bar_thickness
        + joint_strengthener_above_bar / 2;

    // ============================================================
    // SAILS
    // ============================================================
    sail_thickness = 0.1;
    // Straight fold-over tab at each rail edge (top and bottom), for
    // stapling the sail membrane to the rail. Height = board_width, so the
    // tab folds flat onto the rail's stock thickness without protruding
    // beyond the far face of the rail.
    sail_tab_height = board_width;

    // ============================================================
    // MASTER REFERENCE
    // ============================================================
    cx = 0;
    cy = 0;

    // ============================================================
    // CAP TOP / CUP SHELL CONTROL
    // ============================================================
    insert_shaft_diameter =
        bottle_socket_diameter
        - 2 * insert_shaft_radial_clearance;

    // Increased by 9 mm to strengthen the inner closures of the
    // lower sail bars and C end pieces.
    insert_shaft_to_top_disk_diameter_step = 21;

    control_cap_diameter =
        insert_shaft_diameter
        + insert_shaft_to_top_disk_diameter_step;

    top_disk_od = control_cap_diameter;

    top_disk_thickness = 4.0;   // strengthened roof and shaft bearing
    cup_wall_thickness = 4;   // adjustable

    // The underside of the top disk sits on the bottle cut plane.
    // Only the insert shaft crosses into the bottle.
    control_assembly_z =
        bottle_cut_height - top_disk_thickness;

    // ============================================================
    // INSERT SHAFT (OUTER SHAPE)
    // ============================================================
    insert_total_h      = 35.0;

    plug_top_od = insert_shaft_diameter;
    plug_bottom_od = plug_top_od;

    entry_chamfer_h     = 1.0;
    entry_chamfer_delta = 1.0;

    // ============================================================
    // SILICONE BAND CHANNEL SYSTEM
    // ============================================================
    //
    // Two indented circumferential channels on the OUTSIDE of the shaft.
    //
    band_channels_enable = true;
    band_count           = 1;

    band1_center_z_local = 16.0;
    band2_center_z_local = 36.0;

    band_channel_w       = 13.0;  // axial height
    band_channel_depth   = 1.1;   // radial depth inward from outer surface

    // ============================================================
    // BUTTONS
    // ============================================================
    button_upper_d      = 17.0;
    button_axis         = "y";
    hole_spacing_cc     = 24;

    button_preview_height_above_cap = 2;

    // ============================================================
    // CENTER SHAFT / SERVO TOP HOLE
    // ============================================================
    shaft_hole_d        = 8.6;

    // ============================================================
    // SAIL SHAFT (TB-08: uniform round, no hex)
    // ============================================================
    round_shaft_diameter   = p_axle_round_d();   // 5, steel rod (v6.4.0; was a literal 8.0)
    round_shaft_length     = 30.0;  // length inside the cap cavity
    round_shaft_extension_above_cap = 1.0;
    shaft_upper_length     = 23.0; // continues up through the cage hub + sail bar (was hex_shaft_length)

    // ============================================================
    // DERIVED
    // ============================================================
    plug_total_h = top_disk_thickness + insert_total_h;
    disk_r       = top_disk_od / 2;

    // Inner cavity diameters for cup shell
    inner_top_od_raw    = plug_top_od    - 2 * cup_wall_thickness;
    inner_bottom_od_raw = plug_bottom_od - 2 * cup_wall_thickness;

    inner_top_od        = max(1.0, inner_top_od_raw);
    inner_bottom_od     = max(1.0, inner_bottom_od_raw);

    inner_chamfer_delta = max(0, entry_chamfer_delta);
    inner_tip_od        = max(0.5, inner_bottom_od - inner_chamfer_delta);

    // ============================================================
    // HELPERS
    // ============================================================
    function clamp(v, lo, hi) = min(max(v, lo), hi);

    function taper_od_at(z_local) =
        plug_top_od + (plug_bottom_od - plug_top_od) * (z_local / insert_total_h);

    // ============================================================
    // WARNINGS
    // ============================================================
    if (hole_spacing_cc + button_upper_d/2 > disk_r)
        echo("WARNING: button holes may exceed top disk.");

    if (plug_top_od < plug_bottom_od)
        echo("WARNING: plug_top_od should not be smaller than plug_bottom_od.");

    if (entry_chamfer_h > insert_total_h)
        echo("WARNING: entry_chamfer_h exceeds insert_total_h.");

    if (inner_top_od_raw <= 0)
        echo("WARNING: cup_wall_thickness too large for plug_top_od.");

    if (inner_bottom_od_raw <= 0)
        echo("WARNING: cup_wall_thickness too large for plug_bottom_od.");

    // ============================================================
    // BASE BODY
    // ============================================================


    // ============================================================
    // OUTER SILICONE BAND CHANNEL CUTS
    // ============================================================
    //
    // These remove material only in the OUTER annular shell region.
    // They do not cut the whole shaft away.
    //




    // ============================================================
    // OUTER BODY
    // ============================================================


    // ============================================================
    // CUP INTERIOR CAVITY
    // ============================================================


    // ============================================================
    // SERVO AXLE / CENTER HOLE CUT
    // ============================================================


    // ============================================================
    // BUTTON HOLES
    // ============================================================








    // ============================================================
    // CONTROL AXLE
    // ============================================================
    //
    // Installed orientation:
    // - Ø8 mm round section extends 30 mm into the cup cavity
    // - round section passes through the 8 mm cap roof
    // - round section projects 1 mm beyond the cap's outer face
    // - 10 mm AF hex section begins after the round extension
    //




    // ============================================================
    // CONTROL CAP
    // ============================================================


    // ============================================================
    // TURTLE CONTROL CAGE
    // ============================================================

    cage_surface_thickness = p_cage_roof_t();
    cage_side_wall_thickness = 6.5;

    // Preserve 1 mm radial running clearance around the top disk.
    control_cap_to_cage_diametral_clearance = 2;
    cage_inner_cavity_diameter =
        control_cap_diameter
        + control_cap_to_cage_diametral_clearance;

    cage_outer_diameter =
        cage_inner_cavity_diameter
        + 2 * cage_side_wall_thickness;

    // TB-08: plain round shaft bore through the hub (was a hex bore).
    cage_shaft_hole_diameter = p_axle_shaft_hole_d();

    cage_top_hole_diameter = p_cage_top_hole_d();
    cage_top_hole_angle = cage_button_angle;

    cage_bearing_diameter = 9;
    cage_bearing_count = 8;
    cage_bearing_contact_edge_overhang = 0.25;
    cage_bearing_pcd =
        control_cap_diameter
        - cage_bearing_diameter
        + 2 * cage_bearing_contact_edge_overhang;

    cage_total_height = p_cage_total_h(); // skirt depth + roof thickness (48 at defaults)
    cage_hub_diameter = 29;
    // Clip pocket around the axle: removed for prototyping
    // (lib/control_cage.scad top_pocket = false). Kept for the day it returns.
    cage_clip_pocket_diameter = 26;
    cage_clip_pocket_depth = 4;

    cage_notch_count = 4;
    cage_notch_width = 22.5;
    cage_notch_depth = 3.7;

    cage_outer_radius = cage_outer_diameter / 2;
    cage_inner_cavity_radius = cage_inner_cavity_diameter / 2;
    cage_notch_root_radius = cage_outer_radius - cage_notch_depth;

    // Clean radial relationship between bottle, battens, and lower bars.
    bottle_outer_radius = bottle_diameter / 2;
    side_batten_to_bottle_clearance =
        cage_notch_root_radius - bottle_outer_radius;
    bottom_sail_bar_inner_radius =
        bottle_outer_radius + bottom_sail_bar_bottle_clearance;
    bottom_sail_bar_inner_overhang =
        cage_notch_root_radius - bottom_sail_bar_inner_radius;

    c_end_piece_length =
        bottom_sail_bar_inner_overhang
        + side_batten_thickness
        + c_end_piece_outer_extension;

    // Place each sail-bar slot so its inward-facing edge is flush
    // with the inner/root surface of the corresponding cage notch.
    top_sail_bar_slot_centre_radius =
        cage_notch_root_radius + top_sail_bar_slot_width / 2;

    // Split-crossbar layout (v6.0.0), all measured from the shaft axis.
    top_bar_connector_length = 2 * (top_sail_bar_slot_centre_radius
        + top_sail_bar_slot_width / 2 + p_sail_connector_overhang());
    top_bar_half_inner_x = top_sail_bar_slot_centre_radius
        - top_sail_bar_slot_width / 2 - p_sail_bar_half_inboard();
    top_bar_half_length = top_sail_bar_length / 2 - top_bar_half_inner_x;   // 212.2
    // One M3 per side through the half into the connector, centred in the
    // connector's overhang outboard of the batten.
    top_bar_joint_screw_x = top_sail_bar_slot_centre_radius
        + top_sail_bar_slot_width / 2 + p_sail_connector_overhang() / 2;
    cage_surface_under_z =
        cage_total_height - cage_surface_thickness;
    cage_side_wall_height =
        cage_surface_under_z + cage_epsilon;

    // One shared native-Z datum keeps all four cage and batten holes aligned.
    cage_slot_vertical_centre_z = cage_surface_under_z / 2;
    cage_wall_tip_z = -cage_peak_extension;
    cage_lower_mount_z = cage_wall_tip_z + cage_lower_hole_from_tip;
    cage_mount_z_positions = [cage_slot_vertical_centre_z, cage_lower_mount_z];
    cage_wave_n = max(48, 4 * ceil(cage_wave_segments / 4));
    function cage_edge_z(a) = cage_wall_tip_z
        + (cage_surface_under_z + cage_peak_extension - cage_valley_wall_height)
            * (1 - cos(4*a)) / 2;
    side_batten_top_native_z =
        cage_total_height
        + side_batten_upper_notch_height
        + side_batten_top_margin;
    side_batten_bottom_native_z =
        side_batten_top_native_z - side_batten_height;
    // v6.1.0: non-sail battens stop flush with the cage roof top.
    non_sail_batten_height =
        cage_total_height - side_batten_bottom_native_z;   // 178
    side_batten_cage_hole_z_local =
        cage_slot_vertical_centre_z - side_batten_bottom_native_z;

    // Lower M6 joint shared by each non-sail batten and orange C piece.
    non_sail_joint_m6_z_local =
        side_batten_end_margin + c_end_piece_thickness / 2;
    c_end_piece_m6_x_local =
        bottom_sail_bar_inner_overhang + side_batten_thickness / 2;
    // Button positions remain fixed at the cap's 24 mm radius.
    cage_top_hole_radial_position = hole_spacing_cc;
    cage_top_hole_edge_to_centre =
        cage_outer_radius - cage_top_hole_radial_position;

    // In the cage's native coordinates, this is the bearing-tip plane.
    cage_bearing_tip_native_z =
        cage_surface_under_z - cage_bearing_diameter / 2;

    assert(cage_valley_wall_height > 0
           && cage_valley_wall_height < cage_surface_under_z
           && cage_peak_extension >= 0);
    assert(cage_mount_hole_diameter > 0
           && cage_mount_hole_diameter < cage_notch_width);
    assert(cage_lower_mount_z - cage_mount_hole_diameter / 2 >
           cage_edge_z(asin(cage_mount_hole_diameter / 2 / cage_inner_cavity_radius)) + 2,
           "Lower M3 hole needs 2 mm material to the sine edge.");
    assert(min(cage_mount_z_positions) - side_batten_bottom_native_z
           > cage_mount_hole_diameter / 2
           && max(cage_mount_z_positions) - side_batten_bottom_native_z
           < side_batten_height - cage_mount_hole_diameter / 2);
    // (clip-pocket dimension assert removed with the pocket -- top_pocket = false)
    assert(cage_hub_diameter > cage_shaft_hole_diameter,
           "Shaft hub must clear the shaft bore.");
    // opening uncovers the hub's set-screw face -- only needed with the set screw on (v6.5.2)
    assert(!p_cage_setscrew_enabled()
           || cage_top_hole_radial_position - cage_top_hole_diameter/2
              < cage_hub_diameter/2);
    assert(cage_top_hole_radial_position - cage_top_hole_diameter/2
           > cage_shaft_hole_diameter/2 + 2);
    assert(cage_top_hole_radial_position + cage_top_hole_diameter/2
           < cage_bearing_pcd/2 - cage_bearing_diameter/2);
    assert(round_shaft_extension_above_cap + shaft_upper_length
           > cage_bearing_diameter/2 + cage_surface_thickness + top_sail_bar_thickness,
           "Sail shaft must reach through the cage roof and sail bar.");

    assert(cage_outer_diameter > 0,
        "Cage outer diameter must be greater than zero.");
    assert(cage_surface_thickness > 0,
        "Cage surface thickness must be greater than zero.");
    assert(cage_total_height > cage_surface_thickness,
        "Cage height must exceed its surface thickness.");
    assert(cage_side_wall_thickness > 0
           && cage_inner_cavity_diameter > 0,
        "Cage side-wall thickness leaves no inner cavity.");
    assert(cage_notch_count > 0
           && cage_notch_width > 0
           && cage_notch_depth > 0
           && cage_notch_depth < cage_side_wall_thickness,
        "Cage notches must be shallower than the side wall.");
    assert(cage_bearing_count > 0
           && cage_bearing_diameter > 0,
        "Cage bearing dimensions must be positive.");
    assert(cage_bearing_pcd / 2
           + cage_bearing_diameter / 2
           < cage_inner_cavity_radius,
        "The cage bearings do not fit inside the cavity.");
    assert(cage_top_hole_radial_position
           + cage_top_hole_diameter / 2
           < cage_outer_radius,
        "The cage top hole breaks through the circular edge.");
    assert(top_sail_bar_width <= cage_notch_width,
        "The top sail bar is wider than the cage side slots.");
    assert(
        abs(top_sail_bar_slot_depth
            - top_sail_bar_width / 2) < 0.001,
        "Top sail bar slots must reach the bar centreline."
    );
    assert(cage_shaft_hole_diameter < top_sail_bar_width,
        "The shaft opening does not fit within the top sail bar.");
    assert(round_shaft_diameter < top_bar_connector_axle_hole_d,
        "The sail shaft does not fit through the connector axle hole.");
    assert(top_bar_connector_axle_hole_d < top_sail_bar_width - 2 * top_bar_m3_pilot_d,
        "Connector: too little wood around the shaft hole for the M3 clamp.");
    assert(top_bar_half_inner_x > top_bar_connector_axle_hole_d / 2
           && top_bar_half_inner_x > 0,
        "Crossbar halves must stop short of the shaft.");
    assert(p_sail_connector_overhang() > top_bar_m3_clear_d + 4
           && p_sail_bar_half_inboard() > 0,
        "Connector overhang too short for the half-to-connector M3.");
    assert(top_bar_connector_length / 2 < top_sail_bar_length / 2,
        "Connector longer than the crossbar span.");
    assert(non_sail_batten_height
           > max(cage_mount_z_positions) - side_batten_bottom_native_z
             + cage_mount_hole_diameter / 2 + 2,
        "Non-sail batten too short for its upper cage M3 hole.");
    assert(
        top_sail_bar_slot_centre_radius + top_sail_bar_slot_width / 2
            < top_sail_bar_length / 2,
        "Top sail bar slots fall outside the bar."
    );
    assert(side_batten_width <= cage_notch_width,
        "The side battens are too wide for the cage slots.");
    assert(side_batten_thickness <= top_sail_bar_slot_width,
        "The side battens are too thick for the sail-bar slots.");
    assert(side_batten_notch_height == top_sail_bar_thickness,
        "The batten slots must exactly match the sail-bar board width.");
    assert(side_batten_upper_notch_height == 2 * top_sail_bar_thickness,
        "The upper sail-batten notch must hold the connector + crossbar half.");
    assert(bottom_sail_bar_thickness == side_batten_notch_height,
        "The bottom sail bars must match the lower batten slots.");
    assert(bottom_sail_bar_slot_width == side_batten_thickness,
        "The bottom sail-bar slots must match the batten thickness.");
    assert(side_batten_to_bottle_clearance > 0,
        "The side battens overlap the bottle.");
    assert(bottom_sail_bar_inner_overhang >= 0,
        "The requested bottom-bar clearance exceeds the batten clearance.");
    assert(c_end_piece_thickness == side_batten_notch_height,
        "The C end pieces must match the lower batten slots.");
    assert(bottom_sail_bar_inner_overhang >= 10,
        "The bottle-side closure must be at least 10 mm long.");
    assert(c_end_piece_outer_extension >= 10,
        "The outer C-piece closure must be at least 10 mm long.");
    assert(joint_strengthener_above_bar > m6_bolt_head_diameter
           && joint_strengthener_width > m6_bolt_head_diameter,
        "The supporter upper face must fit the M6 bolt head.");
    assert(side_batten_strengthener_m6_z_local
           + batten_cage_m6_hole_diameter / 2 < side_batten_height,
        "The supporter M6 hole must remain inside the batten.");
    assert(side_batten_cage_hole_z_local
           > batten_cage_m6_hole_diameter / 2
           && side_batten_cage_hole_z_local
           < side_batten_height - batten_cage_m6_hole_diameter / 2,
        "The M6 cage-fastening hole falls outside the batten.");
    assert(non_sail_joint_m6_z_local
           < side_batten_height - batten_cage_m6_hole_diameter / 2,
        "The lower M6 joint hole falls outside the batten.");

    echo("Side batten to bottle clearance = ",
         side_batten_to_bottle_clearance, " mm");
    echo("Bottom sail bar to bottle clearance = ",
         bottom_sail_bar_bottle_clearance, " mm");
    echo("Bottom sail bar inward protrusion = ",
         bottom_sail_bar_inner_overhang, " mm");
    echo("Bottom sail bar inner-edge radius = ",
         bottom_sail_bar_inner_radius, " mm");
    echo("Cage M3 mount heights / hole diameter = ",
         cage_mount_z_positions, cage_mount_hole_diameter);





















    // Turn the cage upside down over the cap. At position 0, the
    // hemispherical bearing tips lie exactly on the cap's Z=0 surface.


    // ============================================================
    // TOP SAIL BAR
    // ============================================================
    module top_sail_bar_profile_2d(hole_d = 0) {
        // Full tip-to-tip outline with both batten slots; the parts below
        // cut their own spans from it (v6.0.0).
        difference() {
            square([
                top_sail_bar_length,
                top_sail_bar_width
            ], center = true);

            // Left slot: cut upward from the lower edge to the centreline.
            translate([
                -top_sail_bar_slot_centre_radius - top_sail_bar_slot_width / 2,
                -top_sail_bar_width / 2 - cage_epsilon
            ])
                square([
                    top_sail_bar_slot_width,
                    top_sail_bar_slot_depth + cage_epsilon
                ]);

            // Right slot: cut downward from the upper edge to the centreline.
            translate([
                top_sail_bar_slot_centre_radius - top_sail_bar_slot_width / 2,
                0
            ])
                square([
                    top_sail_bar_slot_width,
                    top_sail_bar_slot_depth + cage_epsilon
                ]);

            if (hole_d > 0) circle(d = hole_d);
        }
    }

    // Centre connector, on the cage roof (local Z 0..t). Shaft passes with
    // clearance; the side M3 self-taps from the +Y face into the shaft hole.
    module top_bar_connector_part() {
        difference() {
            linear_extrude(height = top_sail_bar_thickness)
                intersection() {
                    top_sail_bar_profile_2d(top_bar_connector_axle_hole_d);
                    square([top_bar_connector_length, top_sail_bar_width + 2 * cage_epsilon],
                           center = true);
                }
            translate([0, 0, top_sail_bar_thickness / 2])
                rotate([-90, 0, 0])
                    cylinder(d = top_bar_m3_pilot_d,
                             h = top_sail_bar_width / 2 + cage_epsilon, $fn = 32);
            for (sx = [-1, 1])
                translate([sx * top_bar_joint_screw_x, 0, -cage_epsilon])
                    cylinder(d = top_bar_m3_pilot_d,
                             h = top_sail_bar_thickness + 2 * cage_epsilon, $fn = 32);
        }
    }

    // Right crossbar half (+X), local Z 0..t. The left half is the same
    // part turned 180 deg about Z (its slot then opens from the other edge).
    module top_bar_half_part() {
        difference() {
            linear_extrude(height = top_sail_bar_thickness)
                intersection() {
                    top_sail_bar_profile_2d();
                    translate([top_bar_half_inner_x,
                               -top_sail_bar_width / 2 - cage_epsilon])
                        square([top_bar_half_length,
                                top_sail_bar_width + 2 * cage_epsilon]);
                }
            translate([top_bar_joint_screw_x, 0, -cage_epsilon])
                cylinder(d = top_bar_m3_clear_d,
                         h = top_sail_bar_thickness + 2 * cage_epsilon, $fn = 32);
        }
    }

    module top_sail_bar_native_assembly() {
        sf_wood([0.42, 0.27, 0.27], colored)
            translate([0, 0, cage_total_height])
                top_bar_connector_part();
        sf_wood([0.56, 0.39, 0.39], colored)
            translate([0, 0, cage_total_height + top_sail_bar_thickness])
                for (a = [0, 180]) rotate([0, 0, a]) top_bar_half_part();
    }

    module top_bar_screws_native() {
        color([0.15, 0.15, 0.15]) {
            // half -> connector, heads on top of each half
            for (sx = [-1, 1])
                translate([sx * top_bar_joint_screw_x, 0,
                           cage_total_height + 2 * top_sail_bar_thickness]) {
                    cylinder(d = 5.5, h = 3, $fn = 24);
                    translate([0, 0, -top_bar_m3_screw_len])
                        cylinder(d = 3, h = top_bar_m3_screw_len, $fn = 16);
                }
            // side clamp screw, head on the connector's +Y face
            translate([0, top_sail_bar_width / 2,
                       cage_total_height + top_sail_bar_thickness / 2])
                rotate([-90, 0, 0]) {
                    cylinder(d = 5.5, h = 3, $fn = 24);
                    translate([0, 0, -top_bar_clamp_screw_len])
                        cylinder(d = 3, h = top_bar_clamp_screw_len, $fn = 16);
                }
        }
    }



    // ============================================================
    // SIDE BATTENS
    // ============================================================

    // Native batten coordinates:
    //   X = radial thickness
    //   Y = 20 mm visible width
    //   Z = height, bottom at Z=0
    module side_batten_part(
        notch_from_positive_y = true,
        include_upper_slot = true,
        include_lower_slot = true,
        include_non_sail_joint_hole = false,
        include_strengthener_joint_hole = false,
        batten_height = side_batten_height
    ) {
        difference() {
            cube([
                side_batten_thickness,
                side_batten_width,
                batten_height
            ]);

            notch_y = notch_from_positive_y
                ? side_batten_width - side_batten_notch_depth
                : 0;

            if (include_upper_slot) {
                // Upper notch: interlocks with the top sail crossbar.
                // v6.0.0: two layers tall (connector + crossbar half).
                translate([
                    -cage_epsilon,
                    notch_y,
                    batten_height
                        - side_batten_top_margin
                        - side_batten_upper_notch_height
                ])
                    cube([
                        side_batten_thickness + 2 * cage_epsilon,
                        side_batten_notch_depth + cage_epsilon,
                        side_batten_upper_notch_height
                    ]);

            }

            if (include_lower_slot) {
                // Lower notch is retained on all four battens.
                translate([
                    -cage_epsilon,
                    notch_y,
                    side_batten_end_margin
                ])
                    cube([
                        side_batten_thickness + 2 * cage_epsilon,
                        side_batten_notch_depth + cage_epsilon,
                        side_batten_notch_height
                    ]);
            }

            // Two M3 holes on the same native Z datums as each cage peak.
            for (mount_z = cage_mount_z_positions)
                translate([-cage_epsilon, side_batten_width/2,
                           mount_z-side_batten_bottom_native_z])
                    rotate([0,90,0])
                        cylinder(h=side_batten_thickness+2*cage_epsilon,
                                 d=cage_mount_hole_diameter,$fn=72);

            if (include_strengthener_joint_hole)
                translate([
                    -cage_epsilon,
                    side_batten_width / 2,
                    side_batten_strengthener_m6_z_local
                ])
                    rotate([0, 90, 0])
                        cylinder(
                            h = side_batten_thickness + 2 * cage_epsilon,
                            d = batten_cage_m6_hole_diameter,
                            $fn = 72
                        );

            if (include_non_sail_joint_hole)
                translate([
                    side_batten_thickness / 2,
                    -cage_epsilon,
                    non_sail_joint_m6_z_local
                ])
                    rotate([-90, 0, 0])
                        cylinder(
                            h = side_batten_width + 2 * cage_epsilon,
                            d = batten_cage_m6_hole_diameter,
                            $fn = 72
                        );
        }
    }

    module opposing_side_batten_pair_native(
        include_upper_slot = true,
        include_lower_slot = true,
        include_non_sail_joint_hole = false,
        include_strengthener_joint_hole = false,
        batten_height = side_batten_height
    ) {
        // The upper batten notch spans the connector + crossbar half.
        batten_top_z = side_batten_top_native_z;

        batten_bottom_z = batten_top_z - side_batten_height;

        sf_wood([0.18, 0.78, 0.24], colored) {
            // Left batten: fills the lower-half slot in the crossbar.
            translate([
                -top_sail_bar_slot_centre_radius
                    - side_batten_thickness / 2,
                -side_batten_width / 2,
                batten_bottom_z
            ])
                side_batten_part(
                    notch_from_positive_y = true,
                    include_upper_slot = include_upper_slot,
                    include_lower_slot = include_lower_slot,
                    include_non_sail_joint_hole =
                        include_non_sail_joint_hole,
                    include_strengthener_joint_hole =
                        include_strengthener_joint_hole,
                    batten_height = batten_height
                );

            // Right batten: mirrored to fill the upper-half slot.
            translate([
                top_sail_bar_slot_centre_radius
                    - side_batten_thickness / 2,
                -side_batten_width / 2,
                batten_bottom_z
            ])
                side_batten_part(
                    notch_from_positive_y = false,
                    include_upper_slot = include_upper_slot,
                    include_lower_slot = include_lower_slot,
                    include_non_sail_joint_hole =
                        include_non_sail_joint_hole,
                    include_strengthener_joint_hole =
                        include_strengthener_joint_hole,
                    batten_height = batten_height
                );
        }
    }

    module side_battens_native_assembly() {
        // First opposing pair engages the two sail-crossbar slots.
        opposing_side_batten_pair_native(
            include_upper_slot = true,
            include_lower_slot = true,
            include_non_sail_joint_hole = false,
            include_strengthener_joint_hole = true
        );

        // Perpendicular pair: no top-bar joint, but keep lower slots.
        // v6.1.0: top flush with the cage roof (same bottom datum).
        rotate([0, 0, 90])
            opposing_side_batten_pair_native(
                include_upper_slot = false,
                include_lower_slot = true,
                include_non_sail_joint_hole = false,
                batten_height = non_sail_batten_height
            );
    }



    // ============================================================
    // BOTTOM SAIL BARS
    // ============================================================

    module bottom_sail_bar_part(slot_from_positive_y = true) {
        difference() {
            cube([
                bottom_sail_bar_length,
                bottom_sail_bar_width,
                bottom_sail_bar_thickness
            ]);

            slot_y = slot_from_positive_y
                ? bottom_sail_bar_width - bottom_sail_bar_slot_depth
                : 0;

            translate([
                bottom_sail_bar_inner_overhang,
                slot_y,
                -cage_epsilon
            ])
                cube([
                    bottom_sail_bar_slot_width,
                    bottom_sail_bar_slot_depth + cage_epsilon,
                    bottom_sail_bar_thickness + 2 * cage_epsilon
                ]);

            // No second (strengthener) mortise here any more: the rail
            // keeps only its own batten slot. The joint strengthener now
            // rests on the rail via its own notch's horizontal shelf and
            // is screwed down from above -- see joint_strengthener_part().
        }
    }

    module bottom_sail_bars_native_assembly() {
        batten_top_z = side_batten_top_native_z;

        batten_bottom_z = batten_top_z - side_batten_height;
        bottom_bar_z = batten_bottom_z + side_batten_end_margin;
        bottom_bar_inner_x = bottom_sail_bar_inner_radius;

        sf_wood([0.56, 0.39, 0.39], colored) {
            // Right bar points radially outward along +X.
            translate([
                bottom_bar_inner_x,
                -bottom_sail_bar_width / 2,
                bottom_bar_z
            ])
                bottom_sail_bar_part(slot_from_positive_y = true);

            // Left bar is the identical outward-pointing mirror.
            rotate([0, 0, 180])
                translate([
                    bottom_bar_inner_x,
                    -bottom_sail_bar_width / 2,
                    bottom_bar_z
                ])
                    bottom_sail_bar_part(slot_from_positive_y = true);
        }
    }



    // ============================================================
    // LOWER SAIL-BAR JOINT STRENGTHENERS
    // ============================================================

    module joint_strengthener_part() {
        difference() {
            // Rotated slat: board thickness runs radially in X,
            // while the 24 mm face width runs tangentially in Y. Bottom
            // face (Z=0) sits flush on the rail's own top surface -- no
            // notch, no fastener into the rail itself.
            cube([
                joint_strengthener_thickness,
                joint_strengthener_width,
                joint_strengthener_height
            ]);

            // Through the broad front face (X thickness), never the side edge.
            translate([
                -cage_epsilon,
                joint_strengthener_width / 2,
                joint_strengthener_m6_z_local
            ])
                rotate([0, 90, 0])
                    cylinder(
                        h = joint_strengthener_thickness + 2 * cage_epsilon,
                        d = batten_cage_m6_hole_diameter,
                        $fn = 72
                    );
        }
    }

    module joint_strengtheners_native_assembly() {
        batten_top_z = side_batten_top_native_z;

        batten_bottom_z = batten_top_z - side_batten_height;
        bottom_bar_z = batten_bottom_z + side_batten_end_margin;
        strengthener_z =
            bottom_bar_z + bottom_sail_bar_thickness;

        strengthener_inner_x =
            top_sail_bar_slot_centre_radius
            + side_batten_thickness / 2;

        sf_wood([0.35, 0.92, 0.34], colored) {
            // Right joint: rotated slat sits radially flush beside the batten,
            // resting on top of the bottom rail.
            translate([
                strengthener_inner_x,
                -joint_strengthener_width / 2,
                strengthener_z
            ])
                joint_strengthener_part();

            // Left joint: identical mirrored arrangement.
            rotate([0, 0, 180])
                translate([
                    strengthener_inner_x,
                    -joint_strengthener_width / 2,
                    strengthener_z
                ])
                    joint_strengthener_part();
        }
    }



    // ============================================================
    // SAILS
    // ============================================================

    module right_sail_native() {
        batten_top_z = side_batten_top_native_z;

        batten_bottom_z = batten_top_z - side_batten_height;
        bottom_bar_z = batten_bottom_z + side_batten_end_margin;

        sail_bottom_z =
            bottom_bar_z + bottom_sail_bar_thickness;
        sail_top_z = cage_total_height + top_sail_bar_thickness;   // half underside (v6.0.0: +t)

        // Begin immediately beyond the outer face of the joint
        // strengthener and follow the two rail endpoints outward.
        sail_inner_radius =
            top_sail_bar_slot_centre_radius
            + side_batten_thickness / 2
            + joint_strengthener_thickness;

        sail_top_outer_radius = top_sail_bar_length / 2;
        sail_bottom_outer_radius =
            bottom_sail_bar_inner_radius
            + bottom_sail_bar_length;

        assert(sail_top_outer_radius > sail_inner_radius,
            "The top rail leaves no width for the sail.");
        assert(sail_bottom_outer_radius > sail_top_outer_radius,
            "The lower sail rail must extend beyond the upper rail.");
        assert(sail_top_z > sail_bottom_z,
            "The sail rails leave no vertical space for the sail.");

        // Draw in X/Z, then extrude 0.1 mm symmetrically through Y.
        // Straight tabs extend the trapezoid past each rail edge, square
        // across that edge's full width, so the membrane can be folded
        // over the rail and stapled. The sail stays one flat 2D shape.
        translate([0, sail_thickness / 2, 0])
            rotate([90, 0, 0])
                linear_extrude(height = sail_thickness)
                    polygon(points = [
                        [sail_inner_radius, sail_bottom_z - sail_tab_height],
                        [sail_bottom_outer_radius, sail_bottom_z - sail_tab_height],
                        [sail_bottom_outer_radius, sail_bottom_z],
                        [sail_top_outer_radius, sail_top_z],
                        [sail_top_outer_radius, sail_top_z + sail_tab_height],
                        [sail_inner_radius, sail_top_z + sail_tab_height]
                    ]);
    }

    module sails_native_assembly() {
        color([1, 1, 1]) {
            right_sail_native();

            rotate([0, 0, 180])
                right_sail_native();
        }
    }



    // ============================================================
    // C END PIECES FOR THE PERPENDICULAR BATTENS
    // ============================================================

    module c_end_piece_part(slot_from_positive_y = true) {
        difference() {
            cube([
                c_end_piece_length,
                c_end_piece_width,
                c_end_piece_thickness
            ]);

            slot_y = slot_from_positive_y
                ? c_end_piece_width - bottom_sail_bar_slot_depth
                : 0;

            // Side-opening half-lap creates the C profile. The solid
            // 15 mm outer end closes and strengthens the C joint.
            translate([
                bottom_sail_bar_inner_overhang,
                slot_y,
                -cage_epsilon
            ])
                cube([
                    side_batten_thickness,
                    bottom_sail_bar_slot_depth + cage_epsilon,
                    c_end_piece_thickness + 2 * cage_epsilon
                ]);

        }
    }

    module c_end_piece_pair_native() {
        batten_top_z = side_batten_top_native_z;

        batten_bottom_z = batten_top_z - side_batten_height;
        c_piece_z = batten_bottom_z + side_batten_end_margin;

        sf_wood([1.0, 0.58, 0.26], colored) {
            translate([
                bottom_sail_bar_inner_radius,
                -c_end_piece_width / 2,
                c_piece_z
            ])
                c_end_piece_part(slot_from_positive_y = true);

            rotate([0, 0, 180])
                translate([
                    bottom_sail_bar_inner_radius,
                    -c_end_piece_width / 2,
                    c_piece_z
                ])
                    c_end_piece_part(slot_from_positive_y = true);
        }
    }

    module c_end_pieces_native_assembly() {
        // Rotate the compact pair onto the two non-sail battens.
        rotate([0, 0, 90])
            c_end_piece_pair_native();
    }



    // ============================================================
    // VISUAL M6 BOLT PLACEHOLDERS
    // ============================================================

    module cage_batten_bolts_native_assembly() {
        shaft_start_radius = cage_inner_cavity_radius - 1;
        head_radius_position = cage_notch_root_radius + side_batten_thickness;
        color([0.15,0.15,0.15])
            for(a=[0:90:270]) rotate([0,0,a])
                for(z=cage_mount_z_positions) {
                    translate([shaft_start_radius,0,z]) rotate([0,90,0])
                        cylinder(d=3,h=head_radius_position-shaft_start_radius,$fn=48);
                    translate([head_radius_position,0,z]) rotate([0,90,0])
                        cylinder(d=6,h=2,$fn=48);
                }
    }

    module sail_strengthener_bolts_native() {
        // Head on the bottle-facing batten face, away from the sail.
        // Reverse insertion through the same two coaxial holes: shank outward.
        bolt_head_radius = top_sail_bar_slot_centre_radius
            - side_batten_thickness / 2;
        bolt_z = side_batten_bottom_native_z
            + side_batten_strengthener_m6_z_local;

        for (angle = [0, 180])
            rotate([0, 0, angle])
                translate([bolt_head_radius, 0, bolt_z])
                    rotate([0, 90, 0])
                        m6_bolt_placeholder(
                            grip_length = joint_strengthener_thickness
                                + side_batten_thickness,
                            // End flush so the exposed tip also clears the sail.
                            tip_extension = 0
                        );
    }




    // ============================================================
    // CONTROL TOWER + CAP + CAGE (reference only)
    // ============================================================
    //
    // Reference geometry for checking the frame fits around the actual
    // control head, all gated by the one show_control_tower switch.
    // Positioned in this module's own cage-native frame by inverting
    // src/Full_Turtle.scad's placement chain: hope_turtle_sail_apparatus()
    // places the bottle/cap/cage/frame as four sibling groups sharing one
    // "local" (pre-outer-flip) coordinate space --
    //   bottle:      translate(0,0,0)                            . p
    //   cap:         translate(0,0,control_assembly_z)            . p
    //   cage:        translate(0,0,control_assembly_z)
    //                  . rotateZ(90) . rotateX(180)                . p
    //   sail_frame:  translate(0,0,control_assembly_z+cage_bearing_tip_native_z)
    //                  . rotateZ(90) . rotateZ(90) . rotateX(180)  . p
    // (cage_vertical_position=0, cx=cy=0 at these defaults). Composing each
    // target's transform with the frame transform's inverse gives, for a
    // point p in the target's own native space, its equivalent point in
    // this module's own frame-native space:
    //   bottle:  translate(0,0, control_assembly_z + cage_bearing_tip_native_z) . rotateY(180) . p
    //   cap:     translate(0,0, cage_bearing_tip_native_z)                      . rotateY(180) . p
    //   cage:    translate(0,0, cage_bearing_tip_native_z)                      . rotateZ(90)  . p
    // (rotateY(180) on the bottle/cap looks like an odd choice next to
    // rotateX(180)/rotateZ(90) above, but it is the correct composed
    // result, not a guess -- verified against the cage line by hand: it
    // reduces to "translate by cage_bearing_tip_native_z, rotate 90 about
    // Z", exactly matching this file's own existing use of
    // cage_bearing_tip_native_z as the frame-native Z where the cap's
    // outer face / cage bearing-tip plane sits.) Inspection aid only; not
    // itself a fabrication or fit reference for the cap/cage interfaces.
    module control_reference_native() {
        translate([0, 0, control_assembly_z + cage_bearing_tip_native_z])
            rotate([0, 180, 0])
                cut_bottle(
                    bottle_d      = bottle_diameter,
                    bottle_h      = bottle_height,
                    cap_d         = cap_diameter,
                    cap_h         = cap_height,
                    collar_d      = collar_diameter,
                    collar_h      = bottle_collar_height,
                    neck_d        = cap_diameter - 3,
                    neck_h        = bottle_neck_height,
                    top_dome_h    = top_dome_height,
                    bottom_dome_h = bottom_dome_height,
                    dome_p        = bottle_dome_power,
                    base_ratio    = bottle_bottom_base_ratio,
                    steps         = bottle_profile_steps,
                    cut_height    = bottle_cut_height,
                    socket_d      = bottle_socket_diameter,
                    socket_h      = insert_total_h
                );
        translate([0, 0, cage_bearing_tip_native_z]) {
            rotate([0, 180, 0])
                color([0.78, 0.78, 0.82])
                    control_cap();
            rotate([0, 0, 90])
                color([0.74, 0.77, 0.79])
                    control_cage(button_angle = cage_button_angle);
        }
    }

    module sail_frame_native_group() {
        top_sail_bar_native_assembly();
        side_battens_native_assembly();
        bottom_sail_bars_native_assembly();
        joint_strengtheners_native_assembly();
        c_end_pieces_native_assembly();
        if(show_sails) sails_native_assembly();
        if(show_hardware) {
            cage_batten_bolts_native_assembly();
            sail_strengthener_bolts_native();
            top_bar_screws_native();
        }
        if(show_control_tower)
            control_reference_native();
    }

    // All parts share the cage's native coordinates. "assembly" raises the
    // batten bottoms to Z=0 for an upright inspection view; "native_assembly"
    // leaves them in cage-native Z so the full turtle can apply its own
    // control-head install transform.
    if(part=="assembly")
        translate([0,0,-side_batten_bottom_native_z]) sail_frame_native_group();
    else if(part=="native_assembly")
        sail_frame_native_group();
    else if(part=="top_bar_half") top_bar_half_part();
    else if(part=="top_bar_connector") top_bar_connector_part();
    else if(part=="sail_batten")
        side_batten_part(include_strengthener_joint_hole=true);
    else if(part=="non_sail_batten")
        side_batten_part(include_upper_slot=false,include_non_sail_joint_hole=false,
                         batten_height=non_sail_batten_height);
    else if(part=="bottom_bars") bottom_sail_bars_native_assembly();
    else if(part=="strengtheners") joint_strengtheners_native_assembly();
    else if(part=="c_end_pieces") c_end_pieces_native_assembly();
    else if(part=="sails") sails_native_assembly();
    else assert(false,str("Unknown part: ",part));
    echo("Cage mount hole diameter / vertical pitch = ",
         cage_mount_hole_diameter,cage_slot_vertical_centre_z-cage_lower_mount_z);
    echo("SAIL CROSSBAR: halves 2 x ", top_bar_half_length,
         " | connector ", top_bar_connector_length,
         " | connector shaft hole / M3 pilot = ", top_bar_connector_axle_hole_d, top_bar_m3_pilot_d,
         " | span ", top_sail_bar_length, " | bottom rails 2 x ", bottom_sail_bar_length,
         " | sail / non-sail batten h = ", side_batten_height, non_sail_batten_height,
         " | upper notch = ", side_batten_upper_notch_height);
    echo("Cage mount centres from batten bottom = ",
         [for(z=cage_mount_z_positions) z-side_batten_bottom_native_z]);
}
// [bundle] end   <../lib/sail_frame.scad>


// ============================================================================
// LIGHTWEIGHT ROTATIONAL PROFILES
// ============================================================================

// Shared material selector for wooden geometry only.
// wood_color() + m6_bolt_placeholder() now come from lib/util.scad
// [bundle] begin use <../lib/util.scad>
// [bundle] already inlined: util.scad
// [bundle] end   <../lib/util.scad>


// ============================================================================
// DIMENSION REPORT
// ============================================================================

echo("Bottle diameter = ", bottle_diameter, " mm");
echo("Ecojoiner port diameter basis = ", port_height, " mm");
echo("Bottle total height = ", bottle_height, " mm");

echo("Dome power = ", dome_power);

echo("Bottom dome height = ", bottom_dome_height, " mm");
echo("Straight body height = ", straight_body_height, " mm");
echo("Top dome height = ", top_dome_height, " mm");

echo("Bottle neck diameter = cap diameter - 3 = ",
     bottle_neck_diameter, " mm");
echo("Bottle neck height = ", bottle_neck_height, " mm");

echo("User-set collar diameter = ",
     collar_diameter, " mm");
echo("Collar height = ", collar_height, " mm");

echo("Cap diameter = ", cap_diameter, " mm");
echo("Cap height = ", cap_height, " mm");

echo("Profile steps = ", profile_steps);



// ============================================================================
// INPUT VARIABLES — retained from source file
// ============================================================================

slat_thickness = 12.000;
port_length = 82.000;
// Ecojoiner bottle dimensions are NOT separate values.
// They are aliases of the shared canonical bottle specification.
port_height = bottle_diameter;
ecojoiner_bottle_height = bottle_height;
ecojoiner_cap_diameter = cap_diameter;
// v7.0.0: the Ecojoiner John / rear-fin shaft / ballast slat / head slat holes
// are M5 bite holes (p_m5_hole_d()): one centred clamp hole + one centred
// collar-lock hole per John end; this alias only feeds the alignment asserts
// + echoes below.
screw_diameter = p_m5_hole_d();
m6_clearance_diameter = p_m6_clearance_d();   // sail-batten <-> cage bolts (unchanged)
fit_clearance = 0.200;


// ============================================================================
// LAYOUT CONTROLS
// ============================================================================

piece_gap = 35;


// ============================================================================
// DERIVED DIMENSIONS
// ============================================================================

john_height =
    port_height - 2 * slat_thickness;

john_length =
    2 * port_length
    + port_height
    + 4 * slat_thickness;

slot_width =
    slat_thickness + fit_clearance;

standard_slot_depth =
    ceil(john_height / 2);

long_end_span =
    port_length;

little_end_span =
    port_length + slat_thickness;

screw_side_offset =
    p_screw_side_offset();   // was a stale literal 25 after v4.2.0

screw_y_center =
    john_height / 2;


// Final Key dimensions restored from the original Ecojoiner source.
final_key_length =
    port_height + 4 * slat_thickness;

final_key_width =
    2 * slat_thickness;




// ============================================================================
// SAFETY CHECKS
// ============================================================================

assert(john_height > 0,
       "Bottle diameter must be greater than twice the wood thickness.");

assert(port_height == bottle_diameter,
       "Ecojoiner port_height must equal canonical bottle_diameter.");

assert(ecojoiner_cap_diameter < john_height,
       "Cap hole too large for John height.");

assert(collar_diameter < john_height,
       "Collar hole too large for John height.");


// ============================================================================
// 2D HELPERS
// ============================================================================

// [M7] module top_slot() -> lib


// [M7] module center_hole() -> lib


// [M7] module screw_holes_2d() -> lib


// ============================================================================
// JOHN PROFILES
// ============================================================================

// [M7] module long_john_2d() -> lib


// [M7] module little_john_2d() -> lib


// ============================================================================
// 3D PARTS
// ============================================================================

// [M7] module long_john() -> lib


// [M7] module little_john() -> lib


// ============================================================================
// FINAL KEY
// ============================================================================
//
// Original Ecojoiner Final Key:
//   length    = port_height + 4 * slat_thickness
//   width     = 2 * slat_thickness
//   thickness = slat_thickness
//
// Keys use their diagnostic color or the shared light-wood finish.

// [M7] module final_key() -> lib


// ============================================================================
// BOTTLE CLAMP (v5.0.0)
// ============================================================================
//
// The 12 mm presser disk + M6 bolt is gone. Each Little / Master John port
// end now carries one centred black M5 clamp screw (biting into the wood) + acorn
// nut, and since v7.0.0 one centred M5 collar-lock screw at the bottle neck --
// all in lib/ecojoiner.scad (eco_m5_clamp(), eco_m5_collar_lock()).


// ============================================================================
// VERTICAL ORIENTATION + RECTANGLE ASSEMBLY
// ============================================================================
//
// The two Little Johns remain upright with their slots opening DOWN from
// their top edges.
//
// The two Long Johns are perpendicular to them and are flipped 180 degrees
// about their own long axes. This makes the Long John slots open UP from
// the ground edge, allowing the two sets of slots to interlock.
//
// Coordinate mapping:
//
// Little John:
//   local X (length)    -> world X
//   local Y (height)    -> world Z
//   local Z (thickness) -> world Y
//
// Long John, flipped:
//   local X (length)    -> world -Y
//   local Y (height)    -> world -Z
//   local Z (thickness) -> world X
//
// All four pieces remain on the same Z=0 ground plane.


// Slot centres along each John.
little_slot_1_x =
    little_end_span + slat_thickness / 2;

little_slot_2_x =
    john_length
    - little_end_span
    - slat_thickness / 2;

long_slot_1_x =
    long_end_span + slat_thickness / 2;

long_slot_2_x =
    john_length
    - long_end_span
    - slat_thickness / 2;


// Rectangle dimensions measured between slot centre-lines.
rectangle_x =
    little_slot_2_x - little_slot_1_x;

rectangle_y =
    long_slot_2_x - long_slot_1_x;


// --------------------------------------------------------------------------
// Standing Little John
// --------------------------------------------------------------------------
//
// thickness is centred on target world-Y.

// [M7] module standing_little_john() -> lib


// --------------------------------------------------------------------------
// Standing + 180° flipped Long John
// --------------------------------------------------------------------------
//
// Long John is perpendicular to the Little Johns.
//
// The 180° flip is around its own long horizontal axis:
// local top becomes world bottom, so its slots open upward.
//
// thickness is centred on target world-X.
//
// target_y_for_slot2 positions Long John's second slot on world Y=0.
// Its first slot then lands automatically at rectangle_y.

// [M7] module standing_flipped_long_john() -> lib


// ============================================================================
// INTERLOCKED RECTANGLE
// ============================================================================
//
// Little John slot centres:
//   X = little_slot_1_x, little_slot_2_x
//
// Long John slot centres:
//   Y = 0, rectangle_y
//
// Each crossing is therefore slot-to-slot.

// [M7] module john_rectangle() -> lib


// ============================================================================
// TRIPLE RECTANGLE ASSEMBLY
// ============================================================================
//
// Frame 1 remains in the original orientation.
//
// Frame 2 is an exact duplicate, rotated 90° and spun 90° about the shared
// geometric centre.
//
// Frame 3 duplicates Frame 2 and applies ANOTHER 90° rotate + 90° spin about
// the same shared centre. This fills the remaining orthogonal plane.
//
// Because every transform is performed about the same frame centre, the
// circular centre holes remain referenced to the same 3D point.

frame_center = [
    john_length / 2,
    rectangle_y / 2,
    john_height / 2
];

frame_step_tilt = 90;
frame_step_spin = 90;


// --------------------------------------------------------------------------
// Generic centered transform
// --------------------------------------------------------------------------

// [M7] module centered_rectangle() -> lib


// --------------------------------------------------------------------------
// Three orthogonal rectangles
// --------------------------------------------------------------------------

// Frame geometry is rendered later inside complete_turtle_scene().


// ============================================================================
// FOUR FINAL KEYS
// ============================================================================
//
// In the user's inspection view, the four remaining rectangular openings
// around the central circular hole are the end-on shape of a Final Key:
//
//      12 mm x 24 mm
//      (wood thickness x 2 wood thicknesses)
//
// Each key therefore runs through the assembly along Y.
//
// The opening centres are derived from the central John face rather than
// hard-coded:
//
//   horizontal offset = half John height + half key thickness
//   vertical offset   = half John height + half key width
//
// This places the inner edge of each key directly against the central
// 55 mm John envelope and fills the four quadrant openings symmetrically.

// After rotating each key 90 degrees about its long axis,
// the 24 mm width runs horizontally and the 12 mm wood thickness
// runs vertically in the user's inspection view.
final_key_x_offset =
    john_height / 2 + final_key_width / 2;

final_key_z_offset =
    john_height / 2 + slat_thickness / 2;


// A Final Key is originally modeled:
//   X = length
//   Y = width
//   Z = thickness
//
// Rotate it so:
//   length    -> world Y
//   width     -> world Z
//   thickness -> world X
//
// It is centered through the 115 mm inner frame depth.
// Since key length is 127 mm, it protrudes equally from both sides.

// [M7] module inserted_final_key() -> lib


// Final Keys are rendered later inside complete_turtle_scene().

// ============================================================================
// DIMENSION REPORT
// ============================================================================

echo("John length = ", john_length, " mm");
echo("John height = ", john_height, " mm");
echo("Wood thickness = ", slat_thickness, " mm");

echo("Little John slot centres = ",
     little_slot_1_x, ", ", little_slot_2_x, " mm");

echo("Long John slot centres = ",
     long_slot_1_x, ", ", long_slot_2_x, " mm");

echo("Rectangle X between slot centres = ", rectangle_x, " mm");
echo("Rectangle Y between slot centres = ", rectangle_y, " mm");
echo("Shared frame centre = ", frame_center);
echo("Frame step tilt = ", frame_step_tilt, " deg");
echo("Frame step spin = ", frame_step_spin, " deg");
echo("Rectangle count = 3");
echo("Final Key count = 4");
echo("Little John count across 3 rectangles = 6");
echo("M5 clamp bolts = 12 (1 centred per Little/Master John port end); acorn-capped except where a fin/ballast slat fills the port | M5 collar-lock bolts = 12 (bare)");
eco_echo_clamp();
echo("Final Key length = ", final_key_length, " mm");
echo("Final Key width = ", final_key_width, " mm");
echo("Final Key thickness = ", slat_thickness, " mm");
echo("Final Key X offset = ", final_key_x_offset, " mm");
echo("Final Key Z offset = ", final_key_z_offset, " mm");

echo("Long John count = 2");
echo("Little John count = 2");


// ============================================================================
// CANONICAL BOTTLES — ONE CAP-FIRST IN EACH OF SIX PORTS
// ============================================================================
//
// The Ecojoiner has six orthogonal ports:
//   +X, -X, +Y, -Y, +Z, -Z
//
// Each bottle is inserted cap-first toward the shared Ecojoiner centre.
// All six bottle axes pass through frame_center.
//
// `bottle_insertion` is measured inward from the OUTERMOST John surface.
// Base insertion is cap_height. The additional bottle_inward_shift below
// also moves the collar/body inward; total insertion is 99 mm at defaults.

// Base cap engagement, before applying the separate inward shift.
bottle_insertion = cap_height;


// Central reference point of the Ecojoiner.
assembly_center = frame_center;


// Distance from the Ecojoiner centre to the OUTERMOST John face
// along the bottle-port axis.
//
// IMPORTANT:
// `john_height / 2` is only the half-width of a John and is NOT the
// axial outer face of the port.  The outermost face is one half of the
// full John length from the assembly centre.
port_outer_offset =
    john_length / 2;


// Bottle origin distance from the Ecojoiner centre.
//
// The bottle's local cap top is at local Z = bottle_height.
// After rotation, the bottle origin must sit this far outside the port so
// the cap top ends up bottle_insertion + bottle_inward_shift inside the face.
// Move every bottle INWARD by exactly one shared port height from the
// corrected outer-face datum.
bottle_inward_shift =
    port_height;

bottle_origin_offset =
    port_outer_offset
    + bottle_height
    - bottle_insertion
    - bottle_inward_shift;


// For the +Y ballast bottle:
//   outermost John face = assembly_center[1] + port_outer_offset
//   cap tip/top         = bottle origin Y - bottle_height
//
// Total cap-tip insertion includes both cap_height and bottle_inward_shift.
ballast_bottle_outer_john_y =
    assembly_center[1] + port_outer_offset;

ballast_bottle_origin_y =
    assembly_center[1] + bottle_origin_offset;

ballast_bottle_cap_top_y =
    ballast_bottle_origin_y - bottle_height;

ballast_bottle_actual_insertion =
    ballast_bottle_outer_john_y - ballast_bottle_cap_top_y;

// Requested adjustment: shift bottle inward by exactly one port_height.
assert(
    abs(
        ballast_bottle_actual_insertion
        - (cap_height + port_height)
    ) < 0.001,
    "Ballast bottle must be shifted inward by exactly one port_height."
);


assert(
    abs(bottle_insertion - cap_height) < 0.001,
    "Bottle insertion must equal cap_height exactly."
);

// v7.0.0 collar lock: lib/ecojoiner.scad places the lock screw p_eco_lock_x()
// in from each John's outer end, on the neck of a bottle whose support ring
// rests on the crossing Little John (p_port_length() in). The mock-up bottles
// here are seated one port_height deep instead -- the same only when
// port_height == port_length (82 mm bottle). Report the difference; at a
// nonzero value the rendered shank and mock-up neck do not line up. OPEN
// DESIGN QUESTION (v7.0.0): seat the mock-ups on the ring stop instead.
collar_lock_local_z =
    bottle_origin_offset - (port_outer_offset - p_eco_lock_x());
collar_lock_seating_offset = port_height - port_length;
echo("Collar lock axis, bottle-local Z = ", collar_lock_local_z,
     " | mock-up neck = ", neck_z0, "..", collar_z0,
     " | mock-up seated deeper than the ring stop by ", collar_lock_seating_offset, " mm");


// ============================================================================
// BOTTLE PLACEMENT HELPER
// ============================================================================

module bottle_at_port(direction = "+Y") {

    if (direction == "+Y") {
        translate([
            assembly_center[0],
            assembly_center[1] + bottle_origin_offset,
            assembly_center[2]
        ])
            rotate([90, 0, 0])
                parametric_bottle();
    }

    else if (direction == "-Y") {
        translate([
            assembly_center[0],
            assembly_center[1] - bottle_origin_offset,
            assembly_center[2]
        ])
            rotate([-90, 0, 0])
                parametric_bottle();
    }

    else if (direction == "+X") {
        translate([
            assembly_center[0] + bottle_origin_offset,
            assembly_center[1],
            assembly_center[2]
        ])
            rotate([0, -90, 0])
                parametric_bottle();
    }

    else if (direction == "-X") {
        translate([
            assembly_center[0] - bottle_origin_offset,
            assembly_center[1],
            assembly_center[2]
        ])
            rotate([0, 90, 0])
                parametric_bottle();
    }

    else if (direction == "+Z") {
        translate([
            assembly_center[0],
            assembly_center[1],
            assembly_center[2] + bottle_origin_offset
        ])
            rotate([180, 0, 0])
                parametric_bottle();
    }

    else if (direction == "-Z") {
        translate([
            assembly_center[0],
            assembly_center[1],
            assembly_center[2] - bottle_origin_offset
        ])
            parametric_bottle();
    }
}


// ============================================================================
// SIX-BOTTLE ASSEMBLY
// ============================================================================

// Bottles are rendered later inside complete_turtle_scene().


echo("Ordinary Ecojoiner bottles shown = 5");
echo("Integrated sail-apparatus bottles shown = 1");
echo("Total Hope Turtle bottle count = 6");
echo("Bottle insertion depth = cap_height = ",
     bottle_insertion, " mm");
echo("Bottle collar height (whole bottle shifted inward) = ",
     collar_height, " mm");
echo("Bottle origin offset from centre = ",
     bottle_origin_offset, " mm");

echo("Ballast bottle outermost John face Y = ",
     ballast_bottle_outer_john_y, " mm");
echo("Ballast bottle cap top Y = ",
     ballast_bottle_cap_top_y, " mm");
echo("Bottle inward shift = one port_height = ",
     bottle_inward_shift, " mm");
echo("Verified ballast bottle insertion relative to outer face = ",
     ballast_bottle_actual_insertion, " mm");


// ============================================================================
// BALLAST ASSEMBLY — FITTED AROUND THE +Y BOTTLE
// ============================================================================
//
// Adapted from the canonical Turtle bottom-ballast assembly.
// This copy uses the CURRENT Ecojoiner + canonical bottle dimensions:
//
//   wood thickness  = slat_thickness
//   bottle diameter = bottle_diameter
//   bottle height   = bottle_height
//   cap dimensions  = canonical bottle values
//
// The ballast is rotated so its two long green slats run along the +Y bottle.
// The two +Y-port clamp screws run through these slats (no acorn nuts); so do
// the two collar-lock screws.

ballast_fin_board_width = fin_board_width;

// Explicit aliases for auditability: ballast uses the SAME bottle values.
ballast_bottle_diameter =
    bottle_diameter;

ballast_bottle_height =
    bottle_height;


// --------------------------------------------------------------------------
// GREEN CORE SLATS
// --------------------------------------------------------------------------

ballast_core_width =
    ballast_bottle_diameter - 2 * slat_thickness;

assert(ballast_core_width == port_height - 2 * slat_thickness,
       "Ballast slat width must use the same bottle diameter as the Ecojoiner.");

// Green ballast-slat height.
//
// Base relationship was:
//   bottle_height - cap_height + 4.5 * slat_thickness
//
// Increase by another 1.5 * slat_thickness:
//
ballast_core_height =
    bottle_height
    - cap_height
    + 6.0 * slat_thickness;

assert(
    abs(
        ballast_core_height
        - (bottle_height - cap_height + 6.0 * slat_thickness)
    ) < 0.001,
    "Ballast green-slat height must follow the expanded canonical formula."
);

ballast_lower_lobe_height =
    2 * slat_thickness;

ballast_upper_lobe_height =
    2 * slat_thickness;

ballast_core_slot_height =
    slat_thickness;

ballast_core_slot_depth =
    ballast_core_width / 2;

ballast_neck_width =
    ballast_bottle_diameter - 3 * slat_thickness;

ballast_shoulder_step =
    ballast_core_width - ballast_neck_width;

// Top shoulder geometry.
//
// The 45-degree cut STARTS on the outer edge at or below the outer John's
// port end (port_length + t below the seated slat top), and at least one
// board width below the old one-port_height start (v5.6.0) -- see
// bl_upper_diag_from_top() in lib/ballast_fin.scad.
ballast_upper_diagonal_start =
    ballast_core_height - (max(port_height, port_length) + slat_thickness);

// Because this is a 45-degree cut, moving inward by ballast_shoulder_step
// also moves downward by the same amount.
ballast_upper_neck_start =
    ballast_upper_diagonal_start - ballast_shoulder_step;

assert(
    abs(ballast_upper_diagonal_start - bl_upper_diag_start()) < 0.001
    && ballast_core_height - ballast_upper_diagonal_start
       >= port_length + slat_thickness - 0.001,
    "Top ballast shoulder cut must match lib and begin at or below the John's port end."
);

ballast_core_slot_z0 =
    ballast_lower_lobe_height;

ballast_core_slot_z1 =
    ballast_core_slot_z0 + ballast_core_slot_height;

ballast_lower_full_return =
    ballast_core_slot_z1 + ballast_upper_lobe_height;

ballast_lower_neck_start =
    ballast_lower_full_return + ballast_shoulder_step;


// M5 clamp hole (centred on the slat width since v7.0.0; the collar-lock hole
// sits p_eco_lock_from_clamp() nearer the slat top -- lib/ballast_fin.scad).
//
// The adjacent Little John hole is `screw_side_offset` from the OUTER end
// of the John. The seated ballast-slat top is farther inward by:
//
//     slat_thickness + port_length
//
// Therefore the ballast hole must sit this far DOWN from the slat top.
//
ballast_core_mount_hole_diameter =
    screw_diameter;

ballast_core_mount_hole_from_top =
    port_length
    + slat_thickness
    - screw_side_offset;

ballast_core_mount_hole_x =
    ballast_core_width / 2;

ballast_core_mount_hole_y =
    ballast_core_height
    - ballast_core_mount_hole_from_top;


// --------------------------------------------------------------------------
// ORANGE BOTTOM BOARD
// --------------------------------------------------------------------------

ballast_board_length =
    p_ballast_board_len();   // v5.5.0: 3.5 * bottle_diameter + 2 * t

ballast_board_width =
    ballast_fin_board_width;

ballast_board_slot_width =
    slat_thickness;

ballast_board_slot_depth =
    ballast_fin_board_width / 3;

ballast_center_slot_depth =
    ballast_bottle_diameter / 2;

ballast_center_slot =
    ballast_board_length / 2;

// The two green ballast slats must CLEAR the bottle, not have their
// centre-lines separated by the bottle diameter.
//
// Each slat is slat_thickness wide in the radial direction. Therefore:
//
//   clear gap between inner slat faces = bottle_diameter
//
// requires:
//
//   slat centre-to-centre spacing = bottle_diameter + slat_thickness
//
ballast_slat_center_spacing =
    ballast_bottle_diameter + slat_thickness;

ballast_left_slot =
    ballast_center_slot - ballast_slat_center_spacing / 2;

ballast_right_slot =
    ballast_center_slot + ballast_slat_center_spacing / 2;


ballast_bottle_clear_gap =
    ballast_slat_center_spacing - slat_thickness;

assert(abs(ballast_bottle_clear_gap - ballast_bottle_diameter) < 0.001,
       "Ballast slat inner-face gap must equal shared bottle_diameter.");

assert(abs(port_height - bottle_diameter) < 0.001,
       "Ecojoiner port_height must equal canonical bottle_diameter.");

assert(abs(ecojoiner_bottle_height - bottle_height) < 0.001,
       "Ecojoiner bottle-height reference must equal canonical bottle_height.");

assert(abs(ballast_bottle_diameter - bottle_diameter) < 0.001,
       "Ballast bottle diameter must equal canonical bottle_diameter.");

assert(abs(ballast_bottle_height - bottle_height) < 0.001,
       "Ballast bottle height must equal canonical bottle_height.");

ballast_end_slot_offset =
    3 * slat_thickness;      // v5.5.0: was 2 * t

assert(abs(ballast_board_length - bl_board_len()) < 0.001
       && abs(ballast_end_slot_offset - bl_end_slot_offset()) < 0.001,
       "Full-turtle ballast board aliases must match lib/ballast_fin.scad.");

ballast_left_end_slot_x0 =
    ballast_end_slot_offset;

ballast_right_end_slot_x0 =
    ballast_board_length
    - ballast_end_slot_offset
    - ballast_board_slot_width;


// --------------------------------------------------------------------------
// RED LOCK FEET
// --------------------------------------------------------------------------

ballast_lock_width =
    5 * slat_thickness;

ballast_lock_height =
    5 * slat_thickness;

ballast_lock_thickness =
    slat_thickness;

ballast_lock_slot_depth =
    ballast_lock_width / 2;

ballast_lock_slot_height =
    slat_thickness;

ballast_lock_chamfer =
    1.5 * slat_thickness;


// --------------------------------------------------------------------------
// YELLOW BALLAST FIN
// --------------------------------------------------------------------------

ballast_fin_length =
    3 * ballast_bottle_diameter;

ballast_fin_height =
    ballast_fin_board_width;

ballast_fin_thickness =
    slat_thickness;

ballast_fin_lower_protrusion =
    2 * slat_thickness;

ballast_fin_slot_height =
    slat_thickness;

ballast_fin_slot_depth =
    ballast_bottle_diameter / 2;


assert(
    abs(ballast_center_slot_depth - ballast_fin_slot_depth) < 0.001,
    "Orange-base and yellow-fin slots must have equal depth."
);

// Bottle-seat clearance in the yellow ballast fin.
//
// Remove one additional board thickness of yellow material so the bottle
// clears the fin instead of intersecting it.
ballast_fin_bottle_clearance_extra =
    slat_thickness;

ballast_fin_upper_cut_depth =
    ballast_bottle_diameter
    + ballast_fin_bottle_clearance_extra;

ballast_fin_upper_cut_z0 =
    ballast_fin_lower_protrusion
    + ballast_fin_slot_height
    + 1.5 * slat_thickness;

ballast_fin_front_chamfer =
    1.5 * slat_thickness;


// ============================================================================
// BALLAST PART MODULES
// ============================================================================

// [M7] module ballast_core_profile_2d() -> lib


// [M7] module ballast_core_slat_part() -> lib


// [M7] module ballast_bottom_board_part() -> lib


// [M7] module ballast_lock_profile_2d() -> lib


// [M7] module ballast_lock_part() -> lib


// [M7] module ballast_fin_profile_2d() -> lib


// [M7] module ballast_fin_part() -> lib


// ============================================================================
// BALLAST LOCAL ASSEMBLY
// ============================================================================

// [M7] module ballast_installed_green_slat() -> lib


// [M7] module ballast_installed_lock() -> lib


// Inspection control for the yellow ballast fin.
//
// Pull the fin completely out of its mating slot in the OPPOSITE direction
// so both the FULL fin shape and the orange ballast-board slot/surface can be
// inspected independently.
//
// Set this back to 0 when we are ready to re-seat the fin.
ballast_fin_inspection_pullout = 0;

// [M7] module ballast_installed_fin() -> lib


// [M7] module local_ballast_assembly() -> lib


// ============================================================================
// POSITION BALLAST AROUND THE +Y BOTTLE
// ============================================================================
//
// Local ballast Z is its long green-slat direction.
// rotate([90,0,0]) maps:
//
//   ballast X -> world X
//   ballast Y -> world Z
//   ballast Z -> world -Y
//
// This makes the two green slats run parallel to the protruding +Y bottle.
//
// The assembly is centered around the bottle axis in X and Z.
//
// First-pass axial fit:
// The FULL-WIDTH upper ends of the green slats abut the +Y ends of the two
// Johns that form this bottle port. Those John ends lie one half John-length
// from the shared center.

positive_y_john_end =
    assembly_center[1] + john_length / 2;

// The true port entrance is the INNER face of the outer John.
// The outer face is `positive_y_john_end`; move inward by exactly one
// shared board thickness.
ballast_port_entrance_y =
    positive_y_john_end - slat_thickness;

// The opposite yellow John face is one PORT LENGTH farther in.
//
// Important naming distinction:
//   port_height = shared bottle / opening diameter
//   port_length = axial depth of the Ecojoiner port = 82 mm
//
// This 2 mm distinction is exactly the small gap seen in v22.
ballast_target_john_face_y =
    ballast_port_entrance_y - port_length;


// Exact M5-pair alignment datum.
// The John hole is measured from its outer end.
// The ballast hole is measured downward from its fully seated top.
john_m6_hole_y =
    positive_y_john_end - screw_side_offset;

ballast_m6_hole_after_insertion_y =
    ballast_target_john_face_y
    + ballast_core_mount_hole_from_top;

assert(
    abs(ballast_m6_hole_after_insertion_y - john_m6_hole_y) < 0.001,
    "Ballast M5 hole pair must be coaxial with the adjacent John M5 pair."
);

ballast_x_shift =
    assembly_center[0] - ballast_center_slot;

ballast_z_shift =
    assembly_center[2] - ballast_core_width / 2;

// Because rotated local +Z points toward world -Y:
// worldY = ballast_y_shift - localZ
//
// Align the ACTUAL top of each green ballast slat with the PORT ENTRANCE
// plane before insertion. This is the key datum correction that eliminates
// the extra-board-thickness fudge factor.
ballast_y_shift =
    ballast_port_entrance_y
    + ballast_core_height
    - ballast_core_slot_z0;


// Spin the ballast 90 degrees around the +Y bottle / port axis.
// In ballast-local coordinates that axis is local Z and passes through
// [ballast_center_slot, ballast_core_width/2].
ballast_port_spin = 90;

module installed_ballast_on_positive_y_port() {

    translate([
        ballast_x_shift,
        ballast_y_shift,
        ballast_z_shift
    ])
        rotate([90, 0, 0])
            translate([
                ballast_center_slot,
                ballast_core_width / 2,
                0
            ])
                rotate([0, 0, ballast_port_spin])
                    translate([
                        -ballast_center_slot,
                        -ballast_core_width / 2,
                        0
                    ])
                    {
                        if (sim_component == "" || sim_component == "ballast_frame")
                            local_ballast_assembly(ballast_fin_inspection_pullout,
                                                   enable_color_coding);
                        // v6.7.0: sand box on the board, under the bottle. Not
                        // part of the sim's ballast_frame mesh; export_sim.py
                        // renders its envelope and fill space separately (v6.7.2).
                        // v7.1.1: drawn as its closed outer envelope (one solid,
                        // sand-coloured). The tray + lid with their stepped snap
                        // rings blew OpenSCAD's preview past 100000 CSG elements;
                        // the printable detail lives in Sand_Ballast_Container_*.scad.
                        if (show_sand_ballast && sim_component == "")
                            color(enable_color_coding ? [0.86, 0.74, 0.48] : [0.80, 0.80, 0.78])
                                sb_installed(false, "envelope");
                        if (sim_component == "sand_ballast")
                            sb_installed(false, "envelope");
                        if (sim_component == "sand_ballast_fill")
                            sb_installed(false, "fill");
                    }
}


// Ballast is rendered later inside complete_turtle_scene().


echo("Ballast added around +Y bottle");
echo("Ballast spin around bottle/port axis = ", ballast_port_spin, " deg");
echo("Through-bolted (no acorn) clamp screws on +Y port = 2");
echo("Ballast wood thickness = ", slat_thickness, " mm");
echo("Ballast shared port_height basis = ", port_height, " mm");
echo("Ballast green slat centre spacing = ",
     ballast_slat_center_spacing, " mm");
echo("Ballast clear gap between green slats = ",
     ballast_bottle_clear_gap, " mm");
echo("Unified bottle diameter check: bottle / Ecojoiner / ballast = ",
     bottle_diameter, " / ", port_height, " / ",
     ballast_core_width + 2 * slat_thickness, " mm");
echo("Ballast green slat height = ", ballast_core_height, " mm");
echo("Ballast +Y John abutment = ", positive_y_john_end, " mm");
echo("Ballast moved inward by = ",
     ballast_core_slot_z0, " mm");
echo("Ballast green mount-hole diameter = ",
     ballast_core_mount_hole_diameter, " mm");
echo("Ballast M5 pair from slat top = ",
     ballast_core_mount_hole_from_top, " mm");
echo("John M5 pair Y = ",
     john_m6_hole_y, " mm");
echo("Ballast M5 pair after insertion Y = ",
     ballast_m6_hole_after_insertion_y, " mm");




// ============================================================================
// REAR FIN APPARATUS — ADAPTED FROM THE USER'S FINAL REAR-FIN SCAD
// ============================================================================
//
// MASTER-VARIABLE RULE:
// This apparatus does NOT define its own bottle dimensions or wood thickness.
// It uses the same canonical values as the Ecojoiner + ballast:
//
//   bottle_diameter
//   bottle_height
//   cap_diameter
//   cap_height
//   slat_thickness
//
// It also shares fin_board_width with the ballast fin system.

// Rear-fin aliases are intentionally explicit for easy auditing.
rear_wood_thickness  = slat_thickness;
rear_bottle_height   = bottle_height;
rear_bottle_diameter = bottle_diameter;
rear_cap_diameter    = cap_diameter;
rear_cap_height      = cap_height;

rear_boolean_epsilon = 0.02; // Boolean overlap only, separate from fit clearance

// The rear green-slat hole must follow the mating John, not a fixed offset.
// All coordinates here are before the final turtle orientation.
rear_mount_hole_pre_x =
    assembly_center[0] + john_length / 2 - screw_side_offset;


// --------------------------------------------------------------------------
// DERIVED REAR-FIN DIMENSIONS
// --------------------------------------------------------------------------

rear_joint_slot_thickness =
    rear_wood_thickness;

// v5.3.0: + the 84 mm green/yellow overlap so the bottle base abuts the
// yellow fin's front edge (see p_rear_shaft_len() / install below).
rear_shaft_length =
    p_rear_shaft_len();

rear_shaft_width =
    p_rear_shaft_width();   // == Ecojoiner John height (was a literal 59 until v5.4.0)

rear_shaft_thickness =
    rear_wood_thickness;

rear_shaft_hole_diameter =
    screw_diameter;

// Clear gap between the two complete green shafts.
rear_shaft_gap =
    rear_bottle_diameter;


// --------------------------------------------------------------------------
// YELLOW REAR FIN
// --------------------------------------------------------------------------

// v5.7.0: one board wide (was board + a 15 mm rear tab, wider than the board).
rear_fin_width =
    fin_board_width;

// v7.8.0: follows the full-board solar holders (lib rf_fin_height()).
rear_fin_height =
    rf_fin_height();

rear_fin_thickness =
    rear_wood_thickness;

rear_fin_diagonal_rise =
    (2/3) * rear_bottle_diameter;

rear_fin_diagonal_run =
    rear_fin_diagonal_rise;

rear_fin_bottom_flat =
    rear_fin_width - rear_fin_diagonal_run;


// --------------------------------------------------------------------------
// RED SOLAR-PANEL HOLDER
// --------------------------------------------------------------------------

rear_solar_holder_length =
    solar_panel_width;

rear_solar_holder_height =
    rf_solar_holder_h();   // v7.8.0: one board tall (was 3t)

rear_solar_holder_thickness =
    rear_wood_thickness;

rear_red_yellow_slot_depth =
    rf_solar_slot_depth();   // half the holder height

rear_solar_holder_notch_depth =
    rear_red_yellow_slot_depth;

// v7.10.2: the crossbar is a T (lib rf_solar_band_z()); the old bottom
// chamfers are gone. Kept as the depth of the band of solid wood under the top.
rear_solar_holder_bottom_chamfer =
    p_solar_holder_band_h();

rear_solar_holder_notch_width =
    rear_fin_thickness + rear_solar_slot_clearance;


// --------------------------------------------------------------------------
// SHAFT + HOLDER POSITIONS
// --------------------------------------------------------------------------

// v7.8.0: the shaft datum no longer hangs from the fin top (which now
// follows the taller holders); it comes from lib directly.
rear_upper_shaft_z0 =
    rf_upper_shaft_z0();

rear_upper_shaft_z1 =
    rear_upper_shaft_z0 + rear_shaft_thickness;

rear_lower_shaft_z1 =
    rear_upper_shaft_z0 - rear_shaft_gap;

rear_lower_shaft_z0 =
    rear_lower_shaft_z1 - rear_shaft_thickness;

rear_fin_upper_joint_z0 =
    rear_upper_shaft_z0;

rear_fin_lower_joint_z0 =
    rear_lower_shaft_z0;

rear_fin_solar_notch_width =
    rear_solar_holder_thickness;

rear_fin_solar_notch_depth =
    rear_red_yellow_slot_depth;

rear_fin_solar_right_inset =
    rear_wood_thickness;

rear_fin_solar_notch_x0 =
    rear_fin_width
    - rear_fin_solar_right_inset
    - rear_fin_solar_notch_width;

rear_shaft_rear_x =
    rear_fin_solar_notch_x0;

// Actual green/yellow overlap is X=0..rear_shaft_rear_x.
// Yellow opens from the front, green from the rear, meeting halfway.
rear_joint_slot_depth = rear_shaft_rear_x / 2;
rear_joint_meet_x = rear_joint_slot_depth;

rear_green_slot_inset_x =
    rear_joint_meet_x - rear_half_lap_clearance / 2;

rear_solar_holder_x0 =
    rear_fin_solar_notch_x0;

rear_solar_holder_z0 =
    rear_upper_shaft_z0;

rear_solar_meet_z =
    rear_solar_holder_z0 + rear_solar_holder_notch_depth;

// Local +X points aft. v7.9.0: the panel is CENTRED on the red crossbar
// (its long-side centre holes over the crossbar), overhanging equally fore
// and aft; its underside rests on the crossbar and fin tops. Local Y remains
// centred across the crossbar.
rear_panel_corner_radius = 5;
rear_panel_x0 = rf_panel_x0();
rear_panel_y0 = -solar_panel_width / 2;
rear_panel_mount_z = rear_fin_height;

// Visual M3 fasteners through the panel's two centre holes into the crossbar.
rear_panel_m3_x = rf_panel_hole_x();   // v7.10.0: ~2 mm off the crossbar centre (tilted screws; aft of it since v7.13.0)
rear_panel_m3_y = rf_panel_hole_y();
rear_panel_m3_shaft_diameter = 3;
rear_panel_m3_head_diameter = 5.5;
rear_panel_m3_head_height = 2;
rear_panel_m3_embed_depth = p_solar_panel_screw_len() - solar_panel_thickness;


// --------------------------------------------------------------------------
// REAR-FIN SANITY CHECKS
// --------------------------------------------------------------------------

assert(rear_shaft_length > fin_board_width,
       "Rear-fin shaft_length must exceed fin_board_width.");

assert(rear_lower_shaft_z0 - rear_half_lap_clearance / 2
       >= rear_fin_diagonal_rise,
       "Rear-fin lower shaft intersects the lower 45-degree cut.");

assert(fin_board_width > 2 * rear_wood_thickness,
       "fin_board_width must exceed twice the shared wood thickness.");

assert(rear_joint_slot_depth > 0,
       "Rear-fin joint slot depth must be positive.");

assert(rear_half_lap_clearance >= 0 && rear_solar_slot_clearance >= 0
       && rear_half_lap_clearance < rear_wood_thickness
       && rear_half_lap_clearance < rear_bottle_diameter
       && rear_solar_slot_clearance < rear_wood_thickness,
       "Rear-fin clearances must be nonnegative and smaller than the stock/gap.");
assert(rear_joint_slot_depth > rear_half_lap_clearance / 2
       && rear_shaft_width > rear_joint_slot_thickness + rear_half_lap_clearance
       && rear_shaft_rear_x - rear_shaft_length < 0,
       "Rear green/yellow joint leaves insufficient wood.");
assert(rear_fin_bottom_flat > 0
       && rear_fin_solar_notch_x0 > rear_solar_slot_clearance / 2
       && rear_fin_solar_right_inset > rear_solar_slot_clearance / 2,
       "Rear fin must retain wood beside its diagonal and solar slot.");
assert(2 * rf_solar_stem_half(rear_solar_slot_clearance) < rear_solar_holder_length,
       "Solar holder is too narrow for the slot and its stem.");

assert(abs(rear_shaft_gap - bottle_diameter) < 0.001,
       "Rear-fin shaft gap must equal canonical bottle_diameter.");

assert(abs(rear_shaft_thickness - slat_thickness) < 0.001,
       "Rear-fin green shafts must use shared slat_thickness.");

assert(abs(rear_fin_thickness - slat_thickness) < 0.001,
       "Rear fin must use shared slat_thickness.");

assert(abs(rear_solar_holder_thickness - slat_thickness) < 0.001,
       "Rear solar holder must use shared slat_thickness.");

assert(solar_panel_width > 2 * rear_panel_corner_radius
       && solar_panel_height > 2 * rear_panel_corner_radius
       && solar_panel_thickness > 0,
       "Solar panel dimensions must accommodate its 5 mm corner radius.");
assert(abs(rear_solar_holder_z0 + rear_solar_holder_height
           - rear_panel_mount_z) < 0.001,
       "The red crossbar and yellow fin must support the panel in one plane.");
assert(abs(rear_panel_m3_x - (rear_solar_holder_x0 + rear_solar_holder_thickness / 2)) < rear_solar_holder_thickness / 2
       && rear_panel_m3_y + rear_panel_m3_head_diameter / 2 <= solar_panel_width / 2
       && rear_panel_m3_embed_depth < rear_solar_holder_bottom_chamfer,
       "Solar M3s must go through the panel's centre holes into solid crossbar wood.");


// ============================================================================
// REAR-FIN PART MODULES
// ============================================================================

// [M7] module rear_fin_part() -> lib/rear_fin.scad


// [M7] module rear_bottle_holder_shaft() -> lib/rear_fin.scad


// [M7] module rear_solar_panel_holder() -> lib/rear_fin.scad


module rear_solar_panel() {
    // Opaque dark-grey panel, with rounded plan-view corners and a flat base.
    // It follows the rear-fin installation transform, not the rotating sails.
    // v7.9.0: its own two M3 mounting holes, one at the middle of each long
    // side, p_solar_panel_hole_inset() (5) in from the edge.
    // v7.10.0: tilted in the panel frame (lib rf_panel_frame()); rear edge low since v7.13.0.
    color([0.20, 0.22, 0.24])
        rf_panel_frame() translate([-solar_panel_height / 2, rear_panel_y0, 0])
            linear_extrude(height = solar_panel_thickness) difference() {
                hull() {
                    for (x = [rear_panel_corner_radius,
                              solar_panel_height - rear_panel_corner_radius])
                        for (y = [rear_panel_corner_radius,
                                  solar_panel_width - rear_panel_corner_radius])
                            translate([x, y])
                                circle(r = rear_panel_corner_radius, $fn = 48);
                }
                for (y = [p_solar_panel_hole_inset(),
                          solar_panel_width - p_solar_panel_hole_inset()])
                    translate([solar_panel_height / 2, y])
                        circle(d = 3.2, $fn = 16);
            }
}

module rear_solar_panel_screws() {
    // Head undersides sit on the panel. Shanks run through its centre holes
    // and into the red crossbar's top edge. Visual placeholders: no threads.
    // v7.9.0: two centre-hole screws (were four corner screws).
    // v7.10.0: square to the tilted panel.
    color([0, 0, 0])
        for (side = [-1, 1])
            rf_panel_frame() translate([0, side * rear_panel_m3_y, solar_panel_thickness])
                union() {
                    cylinder(d = rear_panel_m3_head_diameter,
                             h = rear_panel_m3_head_height, $fn = 48);
                    translate([0, 0, -solar_panel_thickness - rear_panel_m3_embed_depth])
                        cylinder(d = rear_panel_m3_shaft_diameter,
                                 h = solar_panel_thickness + rear_panel_m3_embed_depth,
                                 $fn = 32);
                }
}

// Wooden parts from lib/rear_fin.scad; the visible solar panel + M3 screws
// stay local (lib/rear_fin.scad only carries a %-reference panel).
module full_rear_fin_assembly() {
    if (sim_component == "" || sim_component == "rear_fin")
    rear_fin(half_lap = rear_half_lap_clearance,
             solar_clear = rear_solar_slot_clearance,
             colored = enable_color_coding);
    if (sim_component == "" || sim_component == "rear_support") {
    bottle_holder_shaft(rear_upper_shaft_z0, half_lap = rear_half_lap_clearance,
                        colored = enable_color_coding);
    bottle_holder_shaft(rear_lower_shaft_z0, half_lap = rear_half_lap_clearance,
                        colored = enable_color_coding);
    solar_panel_holder(solar_clear = rear_solar_slot_clearance,
                       colored = enable_color_coding);
    if (sim_detail != "no_panel") rear_solar_panel();
    rear_solar_panel_screws();
    }
}


// ============================================================================
// POSITION REAR FIN ON THE PHYSICAL 3-O'CLOCK / BACK PORT
// ============================================================================
//
// Final turtle orientation is rotate([-90,0,0]).
//
// Clock-face mapping in the current view:
//   pre -X -> physical 9 o'clock
//   pre +X -> physical 3 o'clock
//   pre -Y -> physical 12 o'clock
//   pre +Y -> physical 6 o'clock / ballast
//
// The rear-fin assembly now belongs on the pre +X bottle.
//
// We still want the yellow rear fin to point physically DOWN.
// Use this right-handed axis mapping:
//
//   rear local +X -> pre +X -> physical 3 o'clock / outward
//   rear local +Y -> pre -Z
//   rear local +Z -> pre +Y -> physical DOWN
//
// The yellow fin's front edge is rear-local X = 0. Align that edge with the
// ACTUAL base of the +X bottle, so the fin butts against the bottle bottom and
// holds it in the port. (Until v5.3.0 the bottle base was aligned with the
// shafts' rear end, X = rear_shaft_rear_x, which put the first 84 mm of the
// fin inside the bottle; the shafts were lengthened by that 84 mm so their
// front end and John hole pair did not move.)

rear_target_bottle_base_pre_x =
    assembly_center[0]
    + bottle_origin_offset;

// Centre of the virtual bottle between the two green rear-fin shafts.
rear_local_bottle_axis_z =
    rear_lower_shaft_z1
    + rear_shaft_gap / 2;

// Solve translation so:
//   transformed [0, 0, rear_local_bottle_axis_z]
//   = actual +X bottle base centre.
rear_install_pre_x =
    rear_target_bottle_base_pre_x;

rear_install_pre_y =
    assembly_center[1]
    - rear_local_bottle_axis_z;

rear_install_pre_z =
    assembly_center[2];

// Evaluate only after the shaft geometry and installation offset are defined.
// Same alignment formula as v6; the corrected declaration order avoids undef.
rear_shaft_hole_from_front =
    rear_mount_hole_pre_x
    - (rear_install_pre_x + rear_shaft_rear_x - rear_shaft_length);

assert(rear_shaft_hole_from_front > rear_shaft_hole_diameter / 2
       && rear_shaft_hole_from_front
          < rear_shaft_length - rear_shaft_hole_diameter / 2,
       "Rear-fin mounting hole must remain within the green slat.");
assert(abs(rear_install_pre_x + rear_shaft_rear_x - rear_shaft_length
           + rear_shaft_hole_from_front - rear_mount_hole_pre_x) < 0.001,
       "Rear-fin and John mounting-hole axes must coincide.");
// Likewise the ballast's green core slats bolt flush against Little Johns.
assert(abs(bl_core_w() - eco_john_height()) < 0.001,
       "Ballast core slat width must equal the Ecojoiner John height.");
// The green shaft bolts flush against a Little John: same width, so their
// edges and M5 pairs line up (v5.4.0; the shaft was a fixed 59 before).
assert(abs(rear_shaft_width - eco_john_height()) < 0.001,
       "Rear shaft width must equal the Ecojoiner John height.");
// The lib shaft drills its hole pair at p_rear_shaft_hole_from_front(); the
// install transform above must put the John's pair at that same distance.
assert(abs(rear_shaft_hole_from_front - p_rear_shaft_hole_from_front()) < 0.001,
       "Rear shaft: lib hole position disagrees with the install transform.");
echo("Rear fin: yellow fin front edge abuts the +X bottle base; shaft length = ",
     rear_shaft_length, " | hole pair from shaft front = ", rear_shaft_hole_from_front);
assert(rear_shaft_rear_x - rear_shaft_length + rear_shaft_hole_from_front
       + rear_shaft_hole_diameter / 2 < 0,
       "Rear mounting hole must stay forward of the green/yellow joint.");

// Independent cross-check (Y axis): the assert above only checks X (the
// hole's distance along the shaft, "hole_from_front") against a value that
// is DEFINED FROM the same terms it is compared to, so it can never fail --
// it does not prove the shaft is actually flush against the John it bolts
// to. This block checks the other axis, the boards' stacking direction,
// against an independently-derived source: the target Little John's own
// board extent from lib/ecojoiner.scad (eco_slat_t(), eco_rectangle_y()),
// versus each shaft's own board Z-extent pushed through the real install
// transform. ecojoiner_and_bottles() suppresses exactly these two Little
// John hole pairs -- "the two Pressers on the physical 3-o'clock port ... for
// the rear-fin green shafts" -- so these are the correct targets.
//
// Each shaft's board occupies local Z in [z0, z0+t]; the installed
// transform maps local Z to world Y via world_y = 2*rear_local_bottle_axis_z
// + rear_install_pre_y - local_z (see installed_rear_fin_on_3oclock_port()),
// so the board's world-Y span runs from that value at local Z = z0+t (the
// "near", touching edge) to the same value at local Z = z0 (the "far" edge).
// Which edge is the touching one flips between the two shafts because they
// mate to Little Johns on opposite sides of the rectangle (opposite
// inside_sign in eco_standing_little_john) -- so this checks both edges
// rather than assuming one.
rear_upper_shaft_hole_y_far  =
    2 * rear_local_bottle_axis_z + rear_install_pre_y - rear_upper_shaft_z0;
rear_upper_shaft_hole_y_near =
    rear_upper_shaft_hole_y_far - rear_shaft_thickness;
rear_lower_shaft_hole_y_far  =
    2 * rear_local_bottle_axis_z + rear_install_pre_y - rear_lower_shaft_z0;
rear_lower_shaft_hole_y_near =
    rear_lower_shaft_hole_y_far - rear_shaft_thickness;

rear_john_target_a_y = 0 + eco_slat_t() / 2;                  // target_y=0 Little John's inner face
rear_john_target_b_y = eco_rectangle_y() - eco_slat_t() / 2;  // target_y=eco_rectangle_y() Little John's inner face

assert(
    abs(rear_upper_shaft_hole_y_near - rear_john_target_a_y) < 0.001 ||
    abs(rear_upper_shaft_hole_y_far  - rear_john_target_a_y) < 0.001,
    "Rear-fin upper shaft board must sit flush against its Little John hole (Y axis)."
);
assert(
    abs(rear_lower_shaft_hole_y_near - rear_john_target_b_y) < 0.001 ||
    abs(rear_lower_shaft_hole_y_far  - rear_john_target_b_y) < 0.001,
    "Rear-fin lower shaft board must sit flush against its Little John hole (Y axis)."
);


module installed_rear_fin_on_3oclock_port() {

    multmatrix([
        [1,  0, 0, rear_install_pre_x],
        [0,  0, 1, rear_install_pre_y],
        [0, -1, 0, rear_install_pre_z],
        [0,  0, 0, 1]
    ])
        // Flip the complete rear-fin apparatus 180 degrees around the
        // 3-o'clock bottle / shaft axis (rear-fin local X axis).
        //
        // Rotate about the bottle-axis datum used to position the assembly,
        // so the port and axial placement stay unchanged.
        translate([
            rear_shaft_rear_x,
            0,
            rear_local_bottle_axis_z
        ])
            rotate([180, 0, 0])
                translate([
                    -rear_shaft_rear_x,
                    0,
                    -rear_local_bottle_axis_z
                ])
                    full_rear_fin_assembly();
}



// ============================================================================
// HEAD FIN (v5.8.0, EXPERIMENTAL) -- PHYSICAL 9-O'CLOCK / FRONT PORT
// ============================================================================
//
// lib/head_fin.scad is the rear fin's mirror on the pre -X port: two flat
// slats above and below the front bottle, bolted to frame 1's Little John M5
// pairs on that port, and a vertical triangular fin abutting the bottle base.
// Head-local frame: X = 0 at the fin rear edge / bottle base, +X outward;
// bottle axis on local Y = Z = 0; slats stacked in local Z.
//
// Right-handed axis mapping (v6.3.0: the fin is no longer up/down symmetric,
// so head local +Z must be physically UP):
//   head local +X -> pre -X -> physical 9 o'clock / outward
//   head local +Y -> pre -Z
//   head local +Z -> pre -Y -> physical UP (12 o'clock)

head_install_pre = [assembly_center[0] - bottle_origin_offset,
                    assembly_center[1],
                    assembly_center[2]];

// M5-pair alignment (X): the slat hole, pushed through the install, must hit
// the -X John hole pair (screw_side_offset in from that John's outer end).
head_mount_hole_pre_x =
    assembly_center[0] - john_length / 2 + screw_side_offset;
head_slat_hole_pre_x =
    head_install_pre[0] - (hf_slat_front_x() + p_head_slat_hole_from_front());
assert(abs(head_slat_hole_pre_x - head_mount_hole_pre_x) < 0.001,
       "Head-fin slat and -X John mounting-hole axes must coincide.");
assert(abs(hf_slat_width() - eco_john_height()) < 0.001,
       "Head slat width must equal the Ecojoiner John height.");

// Flush check (Y): local Z maps to pre Y = assembly_center[1] - local_z. Each
// slat's board must touch the inner face of the Little John it bolts to --
// the same targets as the rear-fin shafts, since both ports belong to frame 1.
head_upper_slat_y = [assembly_center[1] - hf_upper_slat_z0(),
                     assembly_center[1] - hf_upper_slat_z0() - slat_thickness];
head_lower_slat_y = [assembly_center[1] - hf_lower_slat_z0(),
                     assembly_center[1] - hf_lower_slat_z0() - slat_thickness];
head_john_target_a_y = 0 + eco_slat_t() / 2;
head_john_target_b_y = eco_rectangle_y() - eco_slat_t() / 2;
assert(min([for (y = head_upper_slat_y) for (j = [head_john_target_a_y, head_john_target_b_y])
            abs(y - j)]) < 0.001
       && min([for (y = head_lower_slat_y) for (j = [head_john_target_a_y, head_john_target_b_y])
               abs(y - j)]) < 0.001,
       "Head-fin slat boards must sit flush against their Little John holes (Y axis).");

module installed_head_fin_on_9oclock_port() {
    multmatrix([
        [-1,  0,  0, head_install_pre[0]],
        [ 0,  0, -1, head_install_pre[1]],
        [ 0, -1,  0, head_install_pre[2]],
        [ 0, 0, 0, 1]
    ])
        if (sim_component == "front_fin") head_fin(colored=enable_color_coding);
        else if (sim_component == "front_support") {
            head_slat(hf_upper_slat_z0(), colored=enable_color_coding);
            head_slat(hf_lower_slat_z0(), colored=enable_color_coding);
        } else head_fin_assembly(half_lap = rear_half_lap_clearance,
                          colored = enable_color_coding);
}

echo("Head fin: rear edge abuts the -X bottle base; slat length = ",
     hf_slat_length(), " | hole pair from slat front = ", p_head_slat_hole_from_front());

// --------------------------------------------------------------------------
// Rear-fin diagnostics
// --------------------------------------------------------------------------

echo("Rear shaft length = ", rear_shaft_length, " mm");
echo("Rear green/yellow nominal slot depth = ", rear_joint_slot_depth, " mm");
echo("Rear green/yellow slot width = ",
     rear_joint_slot_thickness + rear_half_lap_clearance, " mm");
echo("Rear solar slot width / total clearance = ",
     rear_solar_holder_notch_width, rear_solar_slot_clearance, " mm");
echo("Rear panel width / height / thickness = ",
     solar_panel_width, solar_panel_height, solar_panel_thickness, " mm");

echo("Rear fin uses shared wood thickness = ",
     rear_wood_thickness, " mm");

echo("Rear fin uses shared bottle diameter = ",
     rear_bottle_diameter, " mm");

echo("Rear fin uses shared bottle height = ",
     rear_bottle_height, " mm");

echo("Rear fin target = physical 3-o’clock / back port (pre +X)");
echo("Rear fin source port = pre-orientation +X bottle");
echo("Rear fin rotated 180 deg around 3-o’clock bottle axis; yellow fin points DOWN");


// ============================================================================
// SELF-CONTAINED TOP SAIL APPARATUS
// ============================================================================
// The module is embedded below: no include, companion file, or global aliases.
// Every shared dimension is passed explicitly from the canonical turtle values.

// BEGIN SELF-CONTAINED SAIL MODULE — fixed body / rotating cage split
// Explicit parameters isolate all sail dimensions and helper modules.
// Full-assembly datum: blue-cap tip = [0,0,0]; bottle points upward (+Z).
module hope_turtle_sail_apparatus(
    bottle_diameter = 82,
    bottle_height = 305,
    cap_diameter = 31,
    cap_height = 17,
    collar_diameter = 34,
    top_dome_height = 62,
    bottom_dome_height = 25,
    board_width = 12,
    batten_cage_m6_hole_diameter = 6.4,
    cage_mount_hole_diameter = 3.2,
    cage_wave_segments = 240,
    cage_valley_wall_height = 10,
    cage_peak_extension = 20,
    cage_lower_hole_from_tip = 10,
    cage_button_angle = 0,
    side_batten_height = p_side_batten_h(),
    cage_vertical_position = 0,
    cage_rotation_angle = 0,
    sail_frame_rotation_angle = 90,
    cage_exploded_view = 0,
    bottle_dome_power = 2.5,
    bottle_neck_height = 5,
    bottle_collar_height = 1,
    bottle_bottom_base_ratio = 0.88,
    bottle_profile_steps = 16,
    curve_segments = 180,
    part = "full_assembly"
) {
    $fn = curve_segments;
    cage_epsilon = 0.02;
    m6_bolt_shaft_diameter = 6;
    m6_bolt_head_diameter = 12;
    m6_bolt_head_thickness = 4;
    // Assembly alignment, independent of the user-controlled rotor angle.
    cage_mount_alignment_angle = 90;

    assert(curve_segments >= 12, "Use at least 12 curve segments.");
    assert(board_width > 0, "Board thickness must be positive.");
    if (part == "full_assembly") {
        echo("SAIL: fixed control tower and independently rotating cage/sails");
        echo("SAIL shared bottle / wood dimensions = ", bottle_diameter, board_width);
    }

    // Integration controls
    bottle_cut_extra_height = 5;
    bottle_wall_thickness = 0.5;
    insert_shaft_radial_clearance = 1.0;

    bottle_cut_height =
        bottom_dome_height + bottle_cut_extra_height;

    bottle_socket_diameter =
        bottle_diameter - 2 * bottle_wall_thickness;

    // ============================================================
    // TOP SAIL BAR
    // ============================================================
    top_sail_bar_length = p_top_crossbar_len();   // 504 tip to tip (split into halves + connector)
    top_sail_bar_width = 22;
    top_sail_bar_thickness = board_width;

    top_sail_bar_slot_depth = 11;
    // v6.5.0: battens are board stock -> slot = board thickness (was 10).
    top_sail_bar_slot_width = board_width;
    // TB-08: round shaft + running clearance (was Ø12 for the hex corners).
    // v6.0.0: the shaft now passes the split crossbar's centre connector.
    top_sail_bar_axle_hole_diameter = p_sail_connector_axle_hole_d();

    // ============================================================
    // SIDE BATTENS
    // ============================================================
    side_batten_width = 20;
    side_batten_thickness = top_sail_bar_slot_width;

    // Both end slots match the board width exactly.
    side_batten_notch_height = board_width;
    side_batten_notch_depth = side_batten_width / 2;
    side_batten_end_margin = 15;
    side_batten_upper_notch_height = 2 * top_sail_bar_thickness;   // v6.0.0: connector + half
    side_batten_top_margin = side_batten_end_margin;   // v6.1.0

    // ============================================================
    // BOTTOM SAIL BARS
    // ============================================================
    bottom_sail_bar_length = p_bottom_rail_len();   // 264 (v6.3.0: 3 x bottle_d + t)
    bottom_sail_bar_width = top_sail_bar_width;
    bottom_sail_bar_thickness = board_width;

    bottom_sail_bar_slot_width = side_batten_thickness;
    bottom_sail_bar_slot_depth = bottom_sail_bar_width / 2;
    bottom_sail_bar_bottle_clearance = 1;

    // Compact C-shaped retainers for the perpendicular battens.
    c_end_piece_width = bottom_sail_bar_width;
    c_end_piece_thickness = board_width;
    c_end_piece_outer_extension = 15;

    // Lower sail-bar / batten joint strengtheners from the PNG.
    joint_strengthener_width = 24;
    joint_strengthener_above_bar = 24;
    joint_strengthener_below_bar = 15;
    joint_strengthener_thickness = board_width;
    joint_strengthener_slot_depth = 12;
    joint_strengthener_slot_height = bottom_sail_bar_thickness;
    joint_strengthener_height =
        joint_strengthener_above_bar
        + bottom_sail_bar_thickness
        + joint_strengthener_below_bar;

    // Front-facing M6 bolt through the centre of the solid upper section.
    joint_strengthener_m6_z_local =
        joint_strengthener_below_bar + joint_strengthener_slot_height
        + joint_strengthener_above_bar / 2;
    side_batten_strengthener_m6_z_local =
        side_batten_end_margin + bottom_sail_bar_thickness
        + joint_strengthener_above_bar / 2;

    // ============================================================
    // SAILS
    // ============================================================
    sail_thickness = 0.1;

    // ============================================================
    // MASTER REFERENCE
    // ============================================================
    cx = 0;
    cy = 0;

    // ============================================================
    // CAP TOP / CUP SHELL CONTROL
    // ============================================================
    insert_shaft_diameter =
        bottle_socket_diameter
        - 2 * insert_shaft_radial_clearance;

    // Increased by 9 mm to strengthen the inner closures of the
    // lower sail bars and C end pieces.
    insert_shaft_to_top_disk_diameter_step = 21;

    control_cap_diameter =
        insert_shaft_diameter
        + insert_shaft_to_top_disk_diameter_step;

    top_disk_od = control_cap_diameter;

    top_disk_thickness = p_cap_roof_t();   // TB-03: 5 mm (was 8.0). control_assembly_z follows.
    cup_wall_thickness = 4;   // adjustable

    // v7.1.0: the control unit is the PVC control tower, not a cut
    // bottle. Its plug's bottle mouth replaces the bottle's, so the mouth tip
    // stays at the old cap tip (native Z = bottle_height) and the cap's outer
    // face sits one closed-tower length below it (18; was the bottle cut
    // plane minus the roof, 25 -- the head and sails rise 7 mm).
    control_assembly_z =
        bottle_height - ct_overall_len();

    // ============================================================
    // INSERT SHAFT (OUTER SHAPE)
    // ============================================================
    insert_total_h      = 35.0;

    plug_top_od = insert_shaft_diameter;
    plug_bottom_od = plug_top_od;

    entry_chamfer_h     = 1.0;
    entry_chamfer_delta = 1.0;

    // ============================================================
    // SILICONE BAND CHANNEL SYSTEM
    // ============================================================
    //
    // Two indented circumferential channels on the OUTSIDE of the shaft.
    //
    band_channels_enable = true;
    band_count           = 1;

    band1_center_z_local = 16.0;
    band2_center_z_local = 36.0;

    band_channel_w       = 13.0;  // axial height
    band_channel_depth   = 1.1;   // radial depth inward from outer surface

    // ============================================================
    // BUTTONS
    // ============================================================
    // v7.1.0: follow the master cap (control_cap_master()): Ø16.5 at a true
    // 23.2 mm radius, both slid 6 mm off the axis line
    button_upper_d      = p_cap_button_d();
    button_axis         = "y";
    button_offset       = p_cap_button_offset();
    hole_spacing_cc     = sqrt(pow(p_cap_button_center_r(), 2) - pow(button_offset, 2));

    button_preview_height_above_cap = 2;

    // ============================================================
    // CENTER SHAFT / SERVO TOP HOLE
    // ============================================================
    shaft_hole_d        = 8.6;

    // ============================================================
    // SAIL SHAFT (TB-08: uniform round, no hex)
    // ============================================================
    round_shaft_diameter   = p_axle_round_d();   // 5, steel rod (v6.4.0; was a literal 8.0)
    round_shaft_length     = 30.0;  // length inside the cap cavity
    round_shaft_extension_above_cap = 1.0;
    shaft_upper_length     = 23.0; // continues up through the cage hub + sail bar (was hex_shaft_length)

    // ============================================================
    // DERIVED
    // ============================================================
    plug_total_h = top_disk_thickness + insert_total_h;
    disk_r       = top_disk_od / 2;

    // Inner cavity diameters for cup shell
    inner_top_od_raw    = plug_top_od    - 2 * cup_wall_thickness;
    inner_bottom_od_raw = plug_bottom_od - 2 * cup_wall_thickness;

    inner_top_od        = max(1.0, inner_top_od_raw);
    inner_bottom_od     = max(1.0, inner_bottom_od_raw);

    inner_chamfer_delta = max(0, entry_chamfer_delta);
    inner_tip_od        = max(0.5, inner_bottom_od - inner_chamfer_delta);

    // ============================================================
    // HELPERS
    // ============================================================
// [M7] function clamp() -> lib/util.scad

// [M7] function taper_od_at() -> lib/control_cap.scad (cap_taper_od_at)

    // ============================================================
    // WARNINGS
    // ============================================================
    if (hole_spacing_cc + button_upper_d/2 > disk_r)
        echo("WARNING: button holes may exceed top disk.");

    if (plug_top_od < plug_bottom_od)
        echo("WARNING: plug_top_od should not be smaller than plug_bottom_od.");

    if (entry_chamfer_h > insert_total_h)
        echo("WARNING: entry_chamfer_h exceeds insert_total_h.");

    if (inner_top_od_raw <= 0)
        echo("WARNING: cup_wall_thickness too large for plug_top_od.");

    if (inner_bottom_od_raw <= 0)
        echo("WARNING: cup_wall_thickness too large for plug_bottom_od.");

    // ============================================================
    // BASE BODY
    // ============================================================
// [M7] module removed -> lib/control_cap.scad

    // ============================================================
    // OUTER SILICONE BAND CHANNEL CUTS
    // ============================================================
    //
    // These remove material only in the OUTER annular shell region.
    // They do not cut the whole shaft away.
    //
// [M7] module removed -> lib/control_cap.scad

// [M7] module removed -> lib/control_cap.scad

    // ============================================================
    // OUTER BODY
    // ============================================================
// [M7] module removed -> lib/control_cap.scad

    // ============================================================
    // CUP INTERIOR CAVITY
    // ============================================================
// [M7] module removed -> lib/control_cap.scad

    // ============================================================
    // SERVO AXLE / CENTER HOLE CUT
    // ============================================================
// [M7] module removed -> lib/control_cap.scad

    // ============================================================
    // BUTTON HOLES
    // ============================================================
// [M7] module removed -> lib/control_cap.scad

// [M7] module removed -> lib/control_cap.scad

    module button_preview_cylinders() {
        color([1.0, 0.25, 0.65])
            if (button_axis == "x") {
                button_preview_cylinder_at(cx + hole_spacing_cc, cy + button_offset);
                button_preview_cylinder_at(cx - hole_spacing_cc, cy + button_offset);
            } else {
                button_preview_cylinder_at(cx + button_offset, cy + hole_spacing_cc);
                button_preview_cylinder_at(cx + button_offset, cy - hole_spacing_cc);
            }
    }

    module button_preview_cylinder_at(x, y) {
        translate([
            x,
            y,
            -button_preview_height_above_cap
        ])
            cylinder(
                h = top_disk_thickness
                    + button_preview_height_above_cap,
                d = button_upper_d
            );
    }

    // ============================================================
    // SAIL SHAFT (TB-08: uniform round, no hex)
    // ============================================================
    //
    // Installed orientation:
    // - Ø8 mm round shaft extends 30 mm into the cup cavity
    // - shaft passes through the 8 mm cap roof
    // - shaft projects 1 mm beyond the cap's outer face
    // - same Ø8 shaft continues on up through the cage hub + sail bar,
    //   locked to the cage by a radial M3 set screw
    //
// [M7] module turtle_control_axle() -> lib/sail_shaft.scad sail_shaft()

// [M7] module printable_turtle_control_axle() -> lib/sail_shaft.scad sail_shaft()

    // ============================================================
    // CONTROL CAP
    // ============================================================
// [M7] module removed -> lib/control_cap.scad

    // ============================================================
    // TURTLE CONTROL CAGE
    // ============================================================

    cage_surface_thickness = p_cage_roof_t();   // roof underside fixed; top drops as this thins
    cage_side_wall_thickness = 6.5;

    // Preserve 1 mm radial running clearance around the top disk.
    control_cap_to_cage_diametral_clearance = 2;
    cage_inner_cavity_diameter =
        control_cap_diameter
        + control_cap_to_cage_diametral_clearance;

    cage_outer_diameter =
        cage_inner_cavity_diameter
        + 2 * cage_side_wall_thickness;

    // TB-08: plain round shaft bore through the hub (was a hex bore).
    cage_shaft_hole_diameter = p_axle_shaft_hole_d();

    cage_top_hole_diameter = p_cage_top_hole_d();
    cage_top_hole_angle = cage_button_angle;

    cage_bearing_diameter = 9;
    cage_bearing_count = 8;
    cage_bearing_contact_edge_overhang = 0.25;
    cage_bearing_pcd =
        control_cap_diameter
        - cage_bearing_diameter
        + 2 * cage_bearing_contact_edge_overhang;

    cage_total_height = p_cage_total_h(); // skirt depth + roof thickness (48 at defaults)
    cage_hub_diameter = 29;
    // Recessed clip pocket around the axle: removed for prototyping
    // (lib/control_cage.scad top_pocket = false). Constants kept for the
    // day a shaft clip returns.
    cage_clip_pocket_diameter = 26;
    cage_clip_pocket_depth = 4;

    cage_notch_count = 4;
    cage_notch_width = 22.5;
    cage_notch_depth = 3.7;

    cage_outer_radius = cage_outer_diameter / 2;
    cage_inner_cavity_radius = cage_inner_cavity_diameter / 2;
    cage_notch_root_radius = cage_outer_radius - cage_notch_depth;

    // Clean radial relationship between bottle, battens, and lower bars.
    bottle_outer_radius = bottle_diameter / 2;
    side_batten_to_bottle_clearance =
        cage_notch_root_radius - bottle_outer_radius;
    bottom_sail_bar_inner_radius =
        bottle_outer_radius + bottom_sail_bar_bottle_clearance;
    bottom_sail_bar_inner_overhang =
        cage_notch_root_radius - bottom_sail_bar_inner_radius;

    c_end_piece_length =
        bottom_sail_bar_inner_overhang
        + side_batten_thickness
        + c_end_piece_outer_extension;

    // The strengthener sits immediately outward of the main batten.
    joint_strengthener_rail_slot_offset =
        bottom_sail_bar_inner_overhang
        + side_batten_thickness;

    // Place each sail-bar slot so its inward-facing edge is flush
    // with the inner/root surface of the corresponding cage notch.
    top_sail_bar_slot_centre_radius =
        cage_notch_root_radius + top_sail_bar_slot_width / 2;
    cage_surface_under_z =
        cage_total_height - cage_surface_thickness;
    cage_side_wall_height =
        cage_surface_under_z + cage_epsilon;

    // One shared native-Z datum keeps all four cage and batten holes aligned.
    cage_slot_vertical_centre_z = cage_surface_under_z / 2;
    cage_wall_tip_z = -cage_peak_extension;
    cage_lower_mount_z = cage_wall_tip_z + cage_lower_hole_from_tip;
    cage_mount_z_positions = [cage_slot_vertical_centre_z, cage_lower_mount_z];
    cage_wave_n = max(48, 4 * ceil(cage_wave_segments / 4));
    function cage_edge_z(a) = cage_wall_tip_z
        + (cage_surface_under_z + cage_peak_extension - cage_valley_wall_height)
            * (1 - cos(4*a)) / 2;
    side_batten_top_native_z =
        cage_total_height
        + side_batten_upper_notch_height
        + side_batten_top_margin;
    side_batten_bottom_native_z =
        side_batten_top_native_z - side_batten_height;
    side_batten_cage_hole_z_local =
        cage_slot_vertical_centre_z - side_batten_bottom_native_z;

    // Lower M6 joint shared by each non-sail batten and orange C piece.
    non_sail_joint_m6_z_local =
        side_batten_end_margin + c_end_piece_thickness / 2;
    c_end_piece_m6_x_local =
        bottom_sail_bar_inner_overhang + side_batten_thickness / 2;
    // Button positions remain fixed at the cap's 24 mm radius.
    cage_top_hole_radial_position = hole_spacing_cc;
    cage_top_hole_edge_to_centre =
        cage_outer_radius - cage_top_hole_radial_position;

    // In the cage's native coordinates, this is the bearing-tip plane.
    cage_bearing_tip_native_z =
        cage_surface_under_z - cage_bearing_diameter / 2;

    assert(cage_valley_wall_height > 0
           && cage_valley_wall_height < cage_surface_under_z
           && cage_peak_extension >= 0);
    assert(cage_mount_hole_diameter > 0
           && cage_mount_hole_diameter < cage_notch_width);
    assert(cage_lower_mount_z - cage_mount_hole_diameter / 2 >
           cage_edge_z(asin(cage_mount_hole_diameter / 2 / cage_inner_cavity_radius)) + 2,
           "Lower M3 hole needs 2 mm material to the sine edge.");
    assert(min(cage_mount_z_positions) - side_batten_bottom_native_z
           > cage_mount_hole_diameter / 2
           && max(cage_mount_z_positions) - side_batten_bottom_native_z
           < side_batten_height - cage_mount_hole_diameter / 2);
    // (clip-pocket dimension assert removed with the pocket -- top_pocket = false)
    assert(cage_hub_diameter > cage_shaft_hole_diameter,
           "Shaft hub must clear the shaft bore.");
    // opening uncovers the hub's set-screw face -- only needed with the set screw on (v6.5.2)
    assert(!p_cage_setscrew_enabled()
           || cage_top_hole_radial_position - cage_top_hole_diameter/2
              < cage_hub_diameter/2);
    assert(cage_top_hole_radial_position - cage_top_hole_diameter/2
           > cage_shaft_hole_diameter/2 + 2);
    assert(cage_top_hole_radial_position + cage_top_hole_diameter/2
           < cage_bearing_pcd/2 - cage_bearing_diameter/2);
    assert(round_shaft_extension_above_cap + shaft_upper_length
           > cage_bearing_diameter/2 + cage_surface_thickness + top_sail_bar_thickness,
           "Sail shaft must reach through the cage roof and sail bar.");

    assert(cage_outer_diameter > 0,
        "Cage outer diameter must be greater than zero.");
    assert(cage_surface_thickness > 0,
        "Cage surface thickness must be greater than zero.");
    assert(cage_total_height > cage_surface_thickness,
        "Cage height must exceed its surface thickness.");
    assert(cage_side_wall_thickness > 0
           && cage_inner_cavity_diameter > 0,
        "Cage side-wall thickness leaves no inner cavity.");
    assert(cage_notch_count > 0
           && cage_notch_width > 0
           && cage_notch_depth > 0
           && cage_notch_depth < cage_side_wall_thickness,
        "Cage notches must be shallower than the side wall.");
    assert(cage_bearing_count > 0
           && cage_bearing_diameter > 0,
        "Cage bearing dimensions must be positive.");
    assert(cage_bearing_pcd / 2
           + cage_bearing_diameter / 2
           < cage_inner_cavity_radius,
        "The cage bearings do not fit inside the cavity.");
    assert(cage_top_hole_radial_position
           + cage_top_hole_diameter / 2
           < cage_outer_radius,
        "The cage top hole breaks through the circular edge.");
    assert(top_sail_bar_width <= cage_notch_width,
        "The top sail bar is wider than the cage side slots.");
    assert(
        abs(top_sail_bar_slot_depth
            - top_sail_bar_width / 2) < 0.001,
        "Top sail bar slots must reach the bar centreline."
    );
    assert(cage_shaft_hole_diameter < top_sail_bar_width,
        "The shaft opening does not fit within the top sail bar.");
    assert(round_shaft_diameter < top_sail_bar_axle_hole_diameter,
        "The sail shaft does not fit through the sail bar axle hole.");
    assert(
        top_sail_bar_slot_centre_radius + top_sail_bar_slot_width / 2
            < top_sail_bar_length / 2,
        "Top sail bar slots fall outside the bar."
    );
    assert(side_batten_width <= cage_notch_width,
        "The side battens are too wide for the cage slots.");
    assert(side_batten_thickness <= top_sail_bar_slot_width,
        "The side battens are too thick for the sail-bar slots.");
    assert(side_batten_notch_height == top_sail_bar_thickness,
        "The batten slots must exactly match the sail-bar board width.");
    assert(bottom_sail_bar_thickness == side_batten_notch_height,
        "The bottom sail bars must match the lower batten slots.");
    assert(bottom_sail_bar_slot_width == side_batten_thickness,
        "The bottom sail-bar slots must match the batten thickness.");
    assert(side_batten_to_bottle_clearance > 0,
        "The side battens overlap the bottle.");
    assert(bottom_sail_bar_inner_overhang >= 0,
        "The requested bottom-bar clearance exceeds the batten clearance.");
    assert(c_end_piece_thickness == side_batten_notch_height,
        "The C end pieces must match the lower batten slots.");
    assert(bottom_sail_bar_inner_overhang >= 10,
        "The bottle-side closure must be at least 10 mm long.");
    assert(c_end_piece_outer_extension >= 10,
        "The outer C-piece closure must be at least 10 mm long.");
    assert(joint_strengthener_below_bar == side_batten_end_margin,
        "The strengthener bottom must align with the batten bottom.");
    assert(joint_strengthener_slot_depth <= joint_strengthener_width,
        "The strengthener slot is deeper than the slat width.");
    assert(joint_strengthener_above_bar > m6_bolt_head_diameter
           && joint_strengthener_width > m6_bolt_head_diameter,
        "The supporter upper face must fit the M6 bolt head.");
    assert(side_batten_strengthener_m6_z_local
           + batten_cage_m6_hole_diameter / 2 < side_batten_height,
        "The supporter M6 hole must remain inside the batten.");
    assert(side_batten_cage_hole_z_local
           > batten_cage_m6_hole_diameter / 2
           && side_batten_cage_hole_z_local
           < side_batten_height - batten_cage_m6_hole_diameter / 2,
        "The M6 cage-fastening hole falls outside the batten.");
    assert(non_sail_joint_m6_z_local
           < side_batten_height - batten_cage_m6_hole_diameter / 2,
        "The lower M6 joint hole falls outside the batten.");

    echo("Side batten to bottle clearance = ",
         side_batten_to_bottle_clearance, " mm");
    echo("Bottom sail bar to bottle clearance = ",
         bottom_sail_bar_bottle_clearance, " mm");
    echo("Bottom sail bar inward protrusion = ",
         bottom_sail_bar_inner_overhang, " mm");
    echo("Bottom sail bar inner-edge radius = ",
         bottom_sail_bar_inner_radius, " mm");
    echo("Cage M3 mount heights / hole diameter = ",
         cage_mount_z_positions, cage_mount_hole_diameter);

// [M7] module cage_side_notch_profile() -> lib/control_cage.scad

// [M7] module cage_notched_outer_profile() -> lib/control_cage.scad

// [M7] module cage_centre_hex_2d() -> lib/control_cage.scad

// [M7] module cage_centre_hex_reinforcing_wall() -> lib/control_cage.scad

// [M7] module cage_surface_plate() -> lib/control_cage.scad

// [M7] module cage_underside_bearing() -> lib/control_cage.scad

// [M7] module cage_surface_part() -> lib/control_cage.scad

// [M7] module cage_wave_ring() -> lib/control_cage.scad

// [M7] module cage_side_walls_part() -> lib/control_cage.scad

// [M7] module cage_assembly_native() -> lib/control_cage.scad

    // Turn the cage upside down over the cap. At position 0, the
    // hemispherical bearing tips lie exactly on the cap's Z=0 surface.
    module positioned_cage_assembly() {
        translate([cx, cy, control_assembly_z - cage_vertical_position])
            rotate([0, 0, cage_mount_alignment_angle])
                rotate([180, 0, 0])
                    color([0.74, 0.77, 0.79])
                        control_cage(button_angle = cage_button_angle,
                                     wave_segments = cage_wave_segments,
                                     fn = printed_part_fn);
    }

    // ============================================================
    // TOP SAIL BAR
    // ============================================================

    // ============================================================
    // BUZDAĞI BOTTLE
    // ============================================================

    bottle_neck_diameter = cap_diameter - 3;

    bottle_collar_diameter = collar_diameter;

    bottle_bottom_base_diameter =
        bottle_diameter * bottle_bottom_base_ratio;

    bottle_straight_body_height =
        bottle_height
        - bottom_dome_height
        - top_dome_height
        - bottle_neck_height
        - bottle_collar_height
        - cap_height;

    bottle_body_z0 = bottom_dome_height;
    bottle_top_dome_z0 =
        bottle_body_z0 + bottle_straight_body_height;
    bottle_neck_z0 =
        bottle_top_dome_z0 + top_dome_height;
    bottle_collar_z0 =
        bottle_neck_z0 + bottle_neck_height;
    bottle_cap_z0 =
        bottle_collar_z0 + bottle_collar_height;

    assert(bottle_diameter > 0,
        "Bottle diameter must be positive.");
    assert(cap_diameter > 3,
        "Bottle cap diameter must exceed 3 mm.");
    assert(bottle_neck_diameter > 0,
        "Derived bottle-neck diameter must be positive.");
    assert(bottle_collar_diameter > 0,
        "Derived bottle-collar diameter must be positive.");
    assert(bottle_straight_body_height > 0,
        "Bottle height is too short for the selected dimensions.");
    assert(
        abs((bottle_cap_z0 + cap_height) - bottle_height)
            < 0.001,
        "Bottle components do not sum to bottle_height."
    );
    assert(bottle_cut_height >= bottle_body_z0,
        "Bottle cut must reach the straight body section.");
    assert(
        bottle_cut_height + insert_total_h
            <= bottle_top_dome_z0,
        "The control-cap socket extends beyond the straight body."
    );
    assert(
        abs(plug_top_od
            - (bottle_socket_diameter
               - 2 * insert_shaft_radial_clearance))
            < 0.001,
        "Insert-shaft diameter no longer follows bottle diameter."
    );
    assert(
        abs(
            (bottle_socket_diameter - plug_top_od) / 2
            - insert_shaft_radial_clearance
        ) < 0.001,
        "Insert shaft does not have the requested radial clearance."
    );
    assert(top_disk_od > bottle_diameter,
        "The top disk must remain outside the cut bottle.");
    assert(cage_inner_cavity_diameter > bottle_diameter,
        "The rotating cage does not clear the bottle.");


    // Cut bottle from lib/bottle_mockup.scad (lower dome removed + cap socket).
    module positioned_buzdagi_bottle() {
        translate([cx, cy, 0])
            cut_bottle(bottle_d      = bottle_diameter,
                       bottle_h      = bottle_height,
                       cap_d         = cap_diameter,
                       cap_h         = cap_height,
                       collar_d      = collar_diameter,
                       collar_h      = bottle_collar_height,
                       neck_d        = bottle_neck_diameter,
                       neck_h        = bottle_neck_height,
                       top_dome_h    = top_dome_height,
                       bottom_dome_h = bottom_dome_height,
                       dome_p        = bottle_dome_power,
                       base_ratio    = bottle_bottom_base_ratio,
                       steps         = bottle_profile_steps,
                       cut_height    = bottle_cut_height,
                       socket_d      = bottle_socket_diameter,
                       socket_h      = insert_total_h);
    }

    // Wooden sail frame from lib/sail_frame.scad, placed in the cage's native
    // frame with the same install transform the deleted positioned_* modules used.
    module positioned_sail_frame() {
        translate([cx, cy,
                   control_assembly_z + cage_bearing_tip_native_z - cage_vertical_position])
            rotate([0, 0, cage_mount_alignment_angle])
                rotate([0, 0, sail_frame_rotation_angle])
                    rotate([180, 0, 0])
                        sail_frame(part = "native_assembly",
                                   board_width = board_width,
                                   side_batten_height = side_batten_height,
                                   cage_mount_hole_diameter = cage_mount_hole_diameter,
                                   batten_cage_m6_hole_diameter = batten_cage_m6_hole_diameter,
                                   cage_wave_segments = cage_wave_segments,
                                   cage_valley_wall_height = cage_valley_wall_height,
                                   cage_peak_extension = cage_peak_extension,
                                   cage_lower_hole_from_tip = cage_lower_hole_from_tip,
                                   colored = enable_color_coding,
                                   show_hardware = true,
                                   show_sails = sim_detail != "no_sails");
    }

    // ============================================================
    // FINAL OUTPUT
    // ============================================================
    // v7.1.0: the control tower (pipe + plug + circuit boards) in the
    // native frame. Tower Z runs the other way from native Z: its plug
    // end (tower Z = 0, the pipe's bottom end) sits one mouth + roof below
    // the mouth tip at native Z = bottle_height, its cap end at
    // control_assembly_z + roof.
    module positioned_control_tower() {
        translate([cx, cy, bottle_height - ct_mouth_len() - top_disk_thickness])
            mirror([0, 0, 1])
                control_tower(show_cap = false, show_cage = false,  // drawn by the head units
                                  fn = printed_part_fn);
    }

    module fixed_control_tower_unit() {
        // Upright coordinates, with the plug's mouth (cap) tip at the origin.
        translate([0, 0, bottle_height])
        rotate([180, 0, 0]) {
            translate([cx, cy, control_assembly_z]) {
                color([0.78, 0.78, 0.82])
                    control_cap_master(fn = printed_part_fn);
                button_preview_cylinders();
            }
            positioned_control_tower();
        }
    }

    module rotating_cage_sail_unit() {
        // One rigid moving group in the same upright coordinate frame.
        // Keep the shaft with the cage so their set-screw lock stays engaged.
        translate([0, 0, bottle_height])
        rotate([180, 0, 0]) {
            translate([cx, cy,
                       control_assembly_z - (p_axle_upper_len() + p_axle_round_ext())])
                color([0.95, 0.65, 0.12])
                    sail_shaft();
            positioned_cage_assembly();
            positioned_sail_frame();
        }
    }

    module complete_sail_assembly() {
        if (sim_component == "" || sim_component == "control_housing") fixed_control_tower_unit();
        if (sim_component == "" || sim_component == "sail_unit")
        rotate([0, 0, cage_rotation_angle])
            rotating_cage_sail_unit();
    }

    // All geometry is emitted only by this module, never by an include.
    if (part == "full_assembly") {
        complete_sail_assembly();
    }
    else if (part == "control_cap") {
        control_cap_master();
    }
    else if (part == "control_tower") {
        positioned_control_tower();
    }
    else if (part == "axle") {
        sail_shaft();  // upper end already on Z=0
    }
    else if (part == "buttons") {
        button_preview_cylinders();
    }
    else if (part == "cage_assembly") {
        positioned_cage_assembly();
        positioned_sail_frame();
    }
    else if (part == "cage_surface") {
        translate([0, 0, cage_bearing_diameter / 2])
            control_cage();
    }
    else if (part == "cage_side_walls") {
        control_cage();
    }
    else if (part == "top_sail_bar")   { sail_frame(part = "top_bar_half", board_width = board_width);
                                         sail_frame(part = "top_bar_connector", board_width = board_width); }
    else if (part == "side_battens")   { sail_frame(part = "sail_batten", board_width = board_width); }
    else if (part == "bottom_sail_bars") { sail_frame(part = "bottom_bars", board_width = board_width); }
    else if (part == "joint_strengtheners") { sail_frame(part = "strengtheners", board_width = board_width); }
    else if (part == "c_end_pieces")   { sail_frame(part = "c_end_pieces", board_width = board_width); }
    else if (part == "sails")          { sail_frame(part = "sails", board_width = board_width); }
    else if (part == "bottle") {
        positioned_buzdagi_bottle();
    }
    else {
        assert(false, str("Unknown part selection: ", part));
    }

}
// END SELF-CONTAINED SAIL MODULE


// The former top bottle occupies pre-orientation -Y, physical +Z.
// Preserve its exact seating: cap_height plus the existing inward bottle shift.
top_port_outer_face_y = assembly_center[1] - port_outer_offset;
top_sail_cap_insertion = bottle_insertion + bottle_inward_shift;
top_sail_cap_tip_y = top_port_outer_face_y + top_sail_cap_insertion;
top_sail_cap_tip = [assembly_center[0], top_sail_cap_tip_y, assembly_center[2]];

module installed_sail_apparatus_on_top_port() {
    // Local cap tip is the origin; +Z points out of the top port.
    // Final turtle Rx(-90) cancels this Rx(+90), leaving the apparatus upright.
    // Permanent 90-degree installation clocking; not a user rotation control.
    translate(top_sail_cap_tip)
        rotate([90, 0, 0])
            rotate([0, 0, 90])
                hope_turtle_sail_apparatus(
                    bottle_diameter = bottle_diameter,
                    bottle_height = bottle_height,
                    cap_diameter = cap_diameter,
                    cap_height = cap_height,
                    collar_diameter = collar_diameter,
                    top_dome_height = top_dome_height,
                    bottom_dome_height = bottom_dome_height,
                    board_width = slat_thickness,
                    batten_cage_m6_hole_diameter = m6_clearance_diameter,
                    cage_mount_hole_diameter = cage_mount_hole_diameter,
                    cage_wave_segments = cage_wave_segments,
                    cage_valley_wall_height = cage_valley_wall_height,
                    cage_peak_extension = cage_peak_extension,
                    cage_lower_hole_from_tip = cage_lower_hole_from_tip,
                    cage_button_angle = cage_button_angle,
                    side_batten_height = side_batten_height,
                    cage_vertical_position = cage_vertical_position,
                    cage_rotation_angle = cage_rotation_angle,
                    sail_frame_rotation_angle = sail_frame_rotation_angle,
                    cage_exploded_view = cage_exploded_view,
                    bottle_dome_power = dome_power,
                    bottle_neck_height = bottle_neck_height,
                    bottle_collar_height = collar_height,
                    bottle_bottom_base_ratio = bottom_base_ratio,
                    bottle_profile_steps = profile_steps,
                    curve_segments = sail_curve_segments,
                    part = "full_assembly"
                );
}

assert(abs(top_sail_cap_tip_y
           - (assembly_center[1] - bottle_origin_offset + bottle_height)) < 0.001,
    "Sail blue-cap tip must exactly replace the former top-bottle tip.");
assert(abs(top_sail_cap_insertion - (cap_height + port_height)) < 0.001,
    "Top sail bottle must preserve the turtle's existing seating depth.");
assert(bottle_diameter == port_height,
    "Sail bottle and Ecojoiner must share the same bottle diameter.");
echo("TOP SAIL cap-tip world XYZ = ",
     [top_sail_cap_tip[0], top_sail_cap_tip[2], -top_sail_cap_tip[1]]);
echo("TOP SAIL bottle/cap/cage centre axis world XY = ",
     [assembly_center[0], assembly_center[2]]);


// ============================================================================
// FINAL PHYSICAL ASSEMBLY — EXACT PORT-DATUM SEATING
// ============================================================================
//
// Geometry strategy:
//
//   1. The ballast's green-slat TOP is first aligned with the INNER face
//      of the bottom Ecojoiner John — the actual entrance to the port.
//
//   2. The entire ballast is then inserted by EXACTLY `port_length`.
//
//   3. Because every board uses `slat_thickness`, the final green-slat top
//      lands exactly on the underside / mating face of the yellow John.
//
// `port_height` remains the shared bottle/opening diameter;
// `port_length` is the 82 mm axial insertion distance.

// Insert the ballast through the actual axial depth of the port.
ballast_vertical_lift =
    port_length;


// --------------------------------------------------------------------------
// ECOJOINER + BOTTLES
// --------------------------------------------------------------------------

module ecojoiner_and_bottles() {
    ecc = enable_color_coding;

    if (sim_component == "" || sim_component == "frame") {
    // Frame 1: through-bolt (no acorns) the two clamp pairs on the physical 3-o'clock port
    // (pre-orientation +X) for the rear-fin green shafts, and the two on the physical
    // 9-o'clock port (pre-orientation -X) for the head-fin slats (v5.8.0).
    eco_centered_rectangle([0, 0, 0], true, true, ecc);

    eco_centered_rectangle([0, frame_step_tilt, frame_step_spin],
                           false, false, ecc);

    // Frame 3: through-bolt only the physical DOWN ballast-port clamp pairs
    // (pre-orientation +Y).
    eco_centered_rectangle([frame_step_tilt, 0, frame_step_spin],
                           true, false, ecc);

    // Four Final Keys.
    eco_inserted_final_key(-final_key_x_offset,  final_key_z_offset, ecc);
    eco_inserted_final_key( final_key_x_offset,  final_key_z_offset, ecc);
    eco_inserted_final_key(-final_key_x_offset, -final_key_z_offset, ecc);
    eco_inserted_final_key( final_key_x_offset, -final_key_z_offset, ecc);


    }
    // Five ordinary bottles. The physical top port receives the integrated
    // sail apparatus and its own cap-down bottle below.
    if (sim_component == "" || sim_component == "bottle_rear") bottle_at_port("+X");
    if (sim_component == "" || sim_component == "bottle_front") bottle_at_port("-X");

    if (sim_component == "" || sim_component == "bottle_bottom") bottle_at_port("+Y");

    if (sim_component == "" || sim_component == "bottle_starboard") bottle_at_port("+Z");
    if (sim_component == "" || sim_component == "bottle_port") bottle_at_port("-Z");
}


// --------------------------------------------------------------------------
// FINAL SCENE
// --------------------------------------------------------------------------
//
// In the pre-rotation coordinate system, translating ballast toward -Y
// becomes a physical upward movement after the fixed turtle orientation.

// The fixed scene rotation maps [x,y,z] to [x,z,-y]. All horizontal
// bottle axes therefore lie at world Z = -assembly_center[1].
water_surface_z = -assembly_center[1];
water_origin = [assembly_center[0] - water_cube_size / 2,
                assembly_center[2] - water_cube_size / 2,
                water_surface_z - water_cube_size];

assert(water_cube_size > 0 && water_transparency >= 0 && water_transparency <= 1,
       "Water size must be positive and transparency between 0 and 1.");

module water_preview() {
    // Keep separate from turtle solids: this depicts a waterline, not buoyancy.
    if (show_water && $preview)
        color([0.10, 0.45, 0.95, 1 - water_transparency])
            translate(water_origin)
                cube([water_cube_size, water_cube_size, water_cube_size]);
}

module full_turtle_scene(include_top_sail = true) {
    rotate([-90, 0, 0]) {
        ecojoiner_and_bottles();

        if (include_top_sail && (sim_component == "" || sim_component == "control_housing" || sim_component == "sail_unit"))
            installed_sail_apparatus_on_top_port();

        if (sim_component == "" || sim_component == "ballast_frame"
            || sim_component == "sand_ballast" || sim_component == "sand_ballast_fill")
        translate([0, -ballast_vertical_lift, 0])
            installed_ballast_on_positive_y_port();

        // Rear apparatus around / behind the physical rear bottle.
        if (sim_component == "" || sim_component == "rear_fin" || sim_component == "rear_support")
            installed_rear_fin_on_3oclock_port();

        // Head fin around / ahead of the physical front bottle (v5.8.0).
        if (sim_component == "" || sim_component == "front_fin" || sim_component == "front_support")
            installed_head_fin_on_9oclock_port();
    }
    water_preview();
}


// Simulator metadata in final CAD world millimetres. Ruler directions +world Z.
if (sim_component != "") {
    echo("SIM_ORIGIN", [assembly_center[0],assembly_center[2],-assembly_center[1]]);
    for (face=[-1,1]) {
        echo("SIM_RULER", "front", face,
            [head_install_pre[0]-fr_x("head"),assembly_center[2]-face*hf_t()/2,-assembly_center[1]],
            fr_range("head",0));
        echo("SIM_RULER", "rear", face,
            [rear_install_pre_x+fr_x("rear"),assembly_center[2]+face*rf_t()/2,-assembly_center[1]],
            fr_range("rear",rf_ruler_zero()));
    }
}

if (assembly_view == "full_turtle") {
    full_turtle_scene();
} else if (assembly_view == "top_sail") {
    // Exactly the same transform and master dimensions as the complete scene.
    rotate([-90, 0, 0])
        installed_sail_apparatus_on_top_port();
} else if (assembly_view == "core") {
    full_turtle_scene(include_top_sail = false);
} else {
    assert(false, str("Unknown assembly_view: ", assembly_view));
}


// ============================================================================
// EXACT-SEATING ASSERTIONS
// ============================================================================

// v6.7.0: the sand box is sized from lib's sb_bottle_gap(); check it against
// the placed geometry (board inner face after insertion vs. bottle base).
ballast_board_to_bottle_gap =
    (ballast_y_shift - slat_thickness - ballast_vertical_lift)
    - ballast_bottle_origin_y;
assert(abs(ballast_board_to_bottle_gap - sb_bottle_gap()) < 0.001,
       str("Sand ballast: placed board-to-bottle gap ", ballast_board_to_bottle_gap,
           " != lib sb_bottle_gap() ", sb_bottle_gap()));
echo("Ballast board inner face to bottle base = ", ballast_board_to_bottle_gap, " mm");

// Before insertion, green slat top is exactly at the port entrance.
ballast_top_before_insertion_y =
    ballast_port_entrance_y;

// After insertion, it must equal the target yellow John face.
ballast_top_after_insertion_y =
    ballast_top_before_insertion_y
    - ballast_vertical_lift;

assert(
    abs(ballast_top_after_insertion_y - ballast_target_john_face_y) < 0.001,
    "Ballast slat top must be flush with yellow John mating face."
);


// ============================================================================
// CONSISTENCY / DATUM REPORT
// ============================================================================

echo("SHARED board thickness = ", slat_thickness, " mm");
echo("Integrated sail board thickness = ",
     slat_thickness, " mm");

echo("SHARED bottle diameter = ", bottle_diameter, " mm");
echo("Integrated sail bottle diameter = ",
     bottle_diameter, " mm");
echo("Ecojoiner port_height = ", port_height, " mm");
echo("Ballast bottle diameter = ", ballast_bottle_diameter, " mm");

echo("SHARED bottle height = ", bottle_height, " mm");
echo("Ecojoiner bottle-height reference = ",
     ecojoiner_bottle_height, " mm");
echo("Ballast bottle height = ", ballast_bottle_height, " mm");

echo("User-set collar diameter = ", collar_diameter, " mm");

echo("Outer bottom John face Y = ",
     positive_y_john_end, " mm");
echo("Port entrance inner face Y = ",
     ballast_port_entrance_y, " mm");
echo("Target yellow John face Y = ",
     ballast_target_john_face_y, " mm");

echo("Shared bottle/opening diameter (port_height) = ",
     port_height, " mm");
echo("Actual Ecojoiner axial port depth (port_length) = ",
     port_length, " mm");
echo("Ballast vertical lift = port_length = ",
     ballast_vertical_lift, " mm");

echo("Ballast top after insertion Y = ",
     ballast_top_after_insertion_y, " mm");
echo("Top sail cap insertion = ",
     top_sail_cap_insertion, " mm");


echo("Top 45-degree cut begins below slat top = ",
     ballast_core_height - ballast_upper_diagonal_start, " mm");
echo("Top shoulder inward step = ",
     ballast_shoulder_step, " mm");
echo("Ballast M5 pair down from slat top = ",
     ballast_core_mount_hole_from_top, " mm");
echo("Green ballast slat height = ", ballast_core_height, " mm");
echo("  formula: bottle_height - cap_height + 6.0 * slat_thickness");
echo("  = ", bottle_height, " - ", cap_height,
     " + 6.0 * ", slat_thickness,
     " = ", ballast_core_height, " mm");

echo("Yellow ballast fin inspection pullout = ",
     ballast_fin_inspection_pullout, " mm");


echo("Yellow ballast-fin bottle-seat cut depth = ",
     ballast_fin_upper_cut_depth, " mm");
echo("  bottle diameter = ", ballast_bottle_diameter, " mm");
echo("  extra clearance removed = one slat_thickness = ",
     ballast_fin_bottle_clearance_extra, " mm");

echo("Through-bolted clamp pairs on physical DOWN ballast port = 2");
echo("Through-bolted clamp pairs on physical 3-o’clock rear-fin port = 2");
echo("Through-bolted clamp pairs on physical 9-o’clock head-fin port = 2");

echo("Ballast orange center-slot depth = ",
     ballast_center_slot_depth, " mm");
echo("Ballast yellow-fin slot depth = ",
     ballast_fin_slot_depth, " mm");
echo("Ballast slots re-seated equally; inspection pullout = ",
     ballast_fin_inspection_pullout, " mm");

echo("Physical ballast direction = -Z (bottom / underwater)");
