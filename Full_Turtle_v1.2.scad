// ==========================================================================
//  GENERATED FILE -- DO NOT EDIT.
//  Produced by build/build.py from src/Full_Turtle.scad
//  Turtle Sim version 8.11.0
//  Edit lib/ and src/ instead, then run: python3 build/build.py
// ==========================================================================
/*
  Hope Turtle — Comprehensive Parametric Assembly, revision 11 (self-contained)
  Ecojoiner body, shared bottles, ballast, rear fin, and sail apparatus
  Rear-fin update: complementary half-laps and centered 0.2 mm fit clearance.
  Top (turtle v1.2): PVC control tower + cage-less sail frame + Hugger.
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
printed_part_fn = 48;   // cap, control tower, axle hardware in this assembly only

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

// v8.9.0: engraved turtle_labels artwork (lib/labels/, vendored by
// build/sync_labels.py): the HopeTurtles.org logo on the upper head-fin slat
// (v8.11.0) and the aid label on two Ecojoiner Long John ends (v8.10.0, v8.11.0).
// Drawn dark grey in F5. Turn off for a faster F6 render; never drawn for the sim export.
show_labels = true;

// EXPERIMENTAL (v6.7.0): printed U-shaped sand box under the bottom bottle,
// around the yellow ballast fin (lib/sand_ballast.scad). Not seen by the sim.
show_sand_ballast = true;   // sim: rendered alone as sim_component "sand_ballast" / "sand_ballast_fill"

// Water is a visual F5 preview layer, excluded from F6 and mesh exports.
// Units are mm: 2000 x 2000 x 2000 = 8 cubic metres.
show_water = true;
water_cube_size = 2000;
water_transparency = 0.63; // 63% transparent = alpha 0.37; increase for a clearer view.

// Top apparatus controls.
// Rotates the sail frame, Hugger, axle and flange about the axle; the control
// tower stays fixed. 0 = the installed pose (sails along the turtle's
// length, as in v1.1); positive = counterclockwise viewed from above.
// This is the input for future animation or control code (for example 360*$t).
sail_rotation_angle = 0; // [0:1:360]
sail_curve_segments = 90;   // v7.2.0: was 180; sets $fn for the whole sail frame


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
//  Turtle Sim -- shared dimension contract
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

// ---- printed bottom plug vs the Ecojoiner port (v8.4.0, lib/bottom_plug.scad) ----
// Two of the port's four inner faces stand p_port_height() (84) apart, so the
// plug disk is turned under that, not to the pipe OD (85, which cut into them).
// The neck is longer than a bottle's 5: the collar-lock M5 sits
// p_eco_lock_x() (77) deep, rounded up toward a bottle's sloping dome, but the
// plug has a flat disk there -- it needs >= 6.5 to clear the Ø5 shank.
function p_plug_port_clearance() = 0.2;   // per side
function p_plug_disk_d()  = min(p_ctrl_pipe_od(), p_port_height() - 2 * p_plug_port_clearance());  // 83.6
function p_plug_cap_d()   = p_bottle_cap_d() - 2 * p_plug_port_clearance();   // 30.6 in the Long John's Ø31 hole
function p_plug_neck_h()  = 7;
function p_plug_pocket_wall() = 4;        // insert wall left round the pocket between the boards (v8.5.2); 0 = no pocket
// v8.5.7: the solar wire (Ø3.5) leaves through a gland in the cap's end face
// (v8.5.8: PG9, so the cable's 8 mm plug passes uncut; the thin cable is built
// up to 5-6 mm with adhesive-lined heat shrink where the gland grips); the USB-C port sits in the floor of the larger hollow (they
// were the other way round in v8.5.6)
function p_plug_gland_d()     = 15.5;     // PG9 hole (thread 15.2); its nut must pass the Ø24 neck bore
function p_plug_usbc_d()      = 12.2;     // USB-C port hole: the size the user test-fitted on "6. ctrl-cap" (v8.5.9; was 11)
function p_plug_usbc_nut_d()  = 22;       // round recess outside for the USB-C connector's nut / flange
function p_plug_usbc_floor()  = 3;        // floor left there for the connector to clamp
// v8.6.2 (user): tray for the GY-273 compass on the pocket floor, beside the
// neck bore, away from the servo, axle and encoder magnet. Listed board sizes
// run 18 x 13 to 19 x 16, so the tray is loose and uses no screws; measure yours.
function p_plug_compass_x()      = 19.2;  // inside, across the board gap
function p_plug_compass_y()      = 16.2;  // inside, outward from the bore
function p_plug_compass_rail_h() = 3;     // board underside above the floor (solder joints)
function p_plug_compass_fence_h() = 6;    // corner fences above the floor
function p_plug_mouth_wall() = 2;         // neck + cap are a hollow tube (v8.5.1); 0 = solid
function p_plug_mouth_floor() = 3;        // the cap's end face, with the solar gland hole (v8.5.7); 0 = open end
// v8.5.10 (user): the disk's port side slopes all the way from the neck to the
// rim (flat to r 25 then 15 deg in v8.5.x), keeping the 4.5 rise, so a lock screw that comes in high is guided down to the neck.
// The slope takes 4.5 mm off the rim, hence a 6.5 disk (5 left only 0.5 mm
// under the pipe end).
function p_plug_flat_r()    = p_bottle_neck_d() / 2;   // 14: the slope starts at the neck
// v8.7.0 (user): 25 mm under the circuit boards (was 18), to keep the compass
// further from them. The boards hang from the cap and the pipe stays 10 in, so
// the disk is thicker by p_plug_pocket_drop() and the pocket sinks into it; the
// floor under the pocket stays p_plug_floor_t().
function p_plug_floor_t()     = 6.5;
function p_plug_pocket_drop() = 7;
function p_plug_disk_t()    = p_plug_floor_t() + p_plug_pocket_drop();   // 13.5
function p_plug_slope_rise() = 4.5;  // neck to rim; the angle follows, ~9.2 deg
function p_plug_min_rim()   = 1.5;   // least disk left at the rim, under the pipe end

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
// to hold the shaft O-ring gland. The plug's disk is p_plug_disk_t().
function p_cap_master_lip()       = 4;    // disk overhang past the pipe OD (grip to pull it)
function p_cap_master_disk_d()    = p_ctrl_pipe_od() + 2 * p_cap_master_lip();   // 93
function p_cap_master_roof_t()    = 6.5;  // 7 before v8.3.0, 5 before v8.0.0
function p_cap_master_oring_gland_from_face() = p_cap_master_roof_t() / 2;       // 3.25: centred in the roof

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
// and its cavity was Ø72.5 (wall 3.5, 2 mm under the O-ring grooves).
// v8.2.2 (user): cavity Ø72.4 (wall 3.55) and grooves 0.4 deeper, 1.65 mm under them.
function p_cap_master_insert_d()  = p_insert_shaft_d();  // 79.5
function p_cap_master_cavity_d()  = 72.4; // 72.5 before v8.2.2, 73 in v7.14.0 (the old cap), 71 before
function p_cap_master_wall_t()    = (p_cap_master_insert_d() - p_cap_master_cavity_d()) / 2;  // 3.55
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
function p_cap_seal_groove_depth()  = (p_insert_shaft_d() - p_cap_seal_groove_root_d()) / 2;  // 1.5 (shared; the plug has its own)
// v8.6.1 (user): the printed plug's groove, root Ø76.1. A 74 x 3 ring gets
// ~18 % squeeze and ~2.8 % stretch (25 % / 3.4 % at the 1.5 depth before).
function p_plug_seal_groove_depth() = 1.7;
// v8.2.2 (user): the printed master cap's grooves are cut deeper than the shared
// root: root Ø75.7, squeeze ~11.7 %, stretch ~2.3 %. The wooden
// parts keep p_cap_seal_groove_root_d() (25 % squeeze).
function p_cap_master_groove_extra_depth() = 0.4;
function p_cap_master_seal_groove_depth() = (p_cap_master_insert_d() - p_cap_seal_groove_root_d()) / 2
                                          + p_cap_master_groove_extra_depth();  // 1.9 (master cap, Ø79.5)
// v8.3.0 (user): groove 2, nearest the lip, is back at the shared Ø76.5 root so
// one cap tests two rings: 72 x 3 in groove 1, 73 x 2.65 in groove 2.
function p_cap_master_seal_groove2_depth() = (p_cap_master_insert_d() - p_cap_seal_groove_root_d()) / 2;  // 1.5
function p_cap_master_groove_min_wall() = 1.65; // insert wall left under each O-ring groove (2 before v8.2.2)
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
function p_hugger_bolt_d()       = 3;     // M3 wood screw, one per lug, down through the rail into the lug
function p_hugger_bolt_len()     = 25;    // M3 x 25 (v8.0.1; was an M3 x 30 bolt + nut): head on the rail
                                          // top, it self-taps into the lug's p_sail_m3_pilot_pla() pilot
function p_hugger_min_bite()     = 6;     // least thread in the PLA (~2 x d) for any M3 into the Hugger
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
// Master cap outer face above the Ecojoiner's top face, in the full turtle:
// the printed plug's bottle mouth seats like a bottle (cap tip a cap height
// + a port height inside the port's outer face), then plug disk + pipe +
// master cap roof. The frame's low end (rails, Hugger, batten bottoms) is
// set from this; src/Full_Turtle.scad asserts it against its own placement.
function p_ctrl_cap_face_above_eco() =
    p_plug_disk_t() + p_ctrl_pipe_len() + p_cap_master_roof_t()
    + (p_plug_neck_h() + p_bottle_collar_h() + p_bottle_cap_h())
    - p_bottle_cap_h() - p_port_height();                                  // 198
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
function p_sail_hc_screw_len()   = 20;    // half <-> connector: outboard of the batten up from under the
                                          // half; inboard (v8.2.0) down from the connector top. Both M3 x 20,
                                          // 8 mm into the second bar. The v8.0.0 M3 x 35 top bars -> batten
                                          // screw is gone (user, 2026-12-10).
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
// v8.8.0 (user): the rear shafts, head slats and ballast core slats all end
// p_eco_slat_depth() inside the port, against the core's crossing boards. The old
// shaft formula ran (2/3)(board - 2t) + ... past the clamp hole whatever the
// port length, 37 mm INTO those boards at defaults (44 at a 55 mm taper).
function p_eco_slat_depth() = p_port_length() + p_wood_t();                    // 94 from the John's outer end
// bottle base (seated one port height deep) -> slat front end
function p_rear_shaft_reach() = p_bottle_h() - p_bottle_cap_h() - p_port_height()
                              + p_eco_slat_depth();                            // 298 (335.3 before v8.8.0)
function p_rear_shaft_len() = p_rear_shaft_reach() + p_rear_shaft_rear_x();     // 369 (406.3 before v8.8.0)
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
// v8.9.0 / v8.11.0 (user): engraved turtle_labels artwork (vendored by
// build/sync_labels.py into lib/labels/). v8.11.0 moved the HopeTurtles.org
// logo from the rear upper shaft to the UPPER HEAD-FIN SLAT's top face (sky
// facing, over the bow bottle): it runs the full open stretch from the end of
// the Ecojoiner (the slat's first p_eco_slat_depth()) to the fin's rear edge,
// p_head_logo_end_gap() short of each, and stays p_label_margin() off the edges.
function p_label_engrave_depth() = 0.3;   // same as the fin rulers' fr_depth()
function p_label_margin()        = 8;
function p_head_logo_end_gap()   = 4;     // 204 open -> logo 196 x 22.9
function p_head_logo_min_w()     = 100;   // below this the 2 mm tagline is unreadable: assert
// v8.10.0 (user): engraved labels are drawn dark grey (display only; F5 colours
// the recess faces with it, F6/STL carry no colour).
function p_label_color()         = [0.22, 0.22, 0.22];
// v8.10.0 (user): turtle_labels master/aid.svg on the upper flat Long John of the
// third Ecojoiner frame, on its sky-facing face over the port-side (-Z) bottle,
// in the end span outside its slot. v8.11.0: and on the same face / end of the
// first frame's front Long John (its upper end, facing the bow). Scaled to fit p_label_margin() clear,
// never enlarged; an assert fails below p_eco_aid_min_scale().
function p_eco_aid_min_scale()   = 0.6;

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
// v8.6.0: the crossbar moved forward over the rear end of the upper green
// shaft, so its bottom edge now rests on that shaft's TOP face: one stock
// thickness shorter (85 -> 73). Panel height unchanged.
function p_solar_holder_h()        = p_fin_board_w() - 10 - p_wood_t();   // 73
// v8.6.0: yellow-fin wood left behind the crossbar's slot (nominal; less half
// the slot clearance). Was t = 12, a thin tab that could snap off (user, 2026-12-18).
function p_solar_slot_rear_wood()  = 2 * p_wood_t();                      // 24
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
function p_head_slat_reach()  = p_rear_shaft_reach();   // 298: bottle base -> slat front
function p_head_slat_len()    = p_head_slat_reach() + p_head_slat_overlap();  // 346
function p_head_slat_width()  = p_rear_shaft_width();                    // 60 == John height
function p_head_slat_hole_from_front() = p_rear_shaft_hole_from_front(); // 77: same reach -> same John holes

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
//  Turtle Sim -- lightweight bottle mock-up  (lib module)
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
//  Turtle Sim -- Ecojoiner core frame  (lib module)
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
//  Turtle Sim -- shared helper modules and functions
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

// ---- 3D segment distance (v8.0.0: sail-frame screw-clash check) ----------
function v_sub(a, b) = [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
function v_add(a, b) = [a[0] + b[0], a[1] + b[1], a[2] + b[2]];
function v_mul(a, k) = [a[0] * k, a[1] * k, a[2] * k];
function clamp01(x) = min(1, max(0, x));
// Closest distance between segments p1-q1 and p2-q2
// (Ericson, Real-Time Collision Detection 5.1.9).
function seg_dist(p1, q1, p2, q2) =
    let(d1 = v_sub(q1, p1), d2 = v_sub(q2, p2), rr = v_sub(p1, p2),
        a = d1 * d1, e = d2 * d2, f = d2 * rr, c = d1 * rr, b = d1 * d2, den = a * e - b * b,
        s0 = den > 1e-9 ? clamp01((b * f - c * e) / den) : 0,
        t0 = (b * s0 + f) / e,
        st = t0 < 0 ? [clamp01(-c / a), 0] : t0 > 1 ? [clamp01((b - c) / a), 1] : [s0, t0])
    norm(v_sub(v_add(p1, v_mul(d1, st[0])), v_add(p2, v_mul(d2, st[1]))));
// [bundle] end   <util.scad>
// [bundle] begin use <labels/aid.scad>
// ==========================================================================
//  GENERATED FILE -- DO NOT EDIT. Written by build/sync_labels.py from the
//  turtle_labels repository. Edit the master SVG there (in Inkscape), then
//  run: python3 build/build.py   (or build/sync_labels.py)
//
//  source: turtle_labels/master/aid.svg
// source-sha256: eb782e040e29df7e8be1261cd22b88ddea586a04b2cc1939daae48dd6a4174f8 format 3
//  turtle_labels commit: e86036c + uncommitted edits
//  Artwork: CC BY-SA 4.0 (turtle_labels). Glyph outlines from OFL fonts.
//
//  Outline in mm at the master's own size, centred on the origin, Y up as
//  the artwork reads. 25 contours, 724 points (thinned to 0.01 mm).
// ==========================================================================

function lbl_aid_size() = [48.332, 62.951];

// offset: glyph contours touch at single points (serif joins, overlapping
// variable-font outlines); extruded as is, that is a non-closed mesh that CGAL
// silently drops from a difference(). A 1 um grow separates them.
module lbl_aid() offset(delta = 0.001) polygon(lbl_aid_points(), lbl_aid_paths());

function lbl_aid_paths() = [
    [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83],
    [84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,116,117,118,119,120,121,122,123,124,125,126,127,128,129,130,131,132,133,134,135,136,137,138,139,140,141,142,143,144,145,146,147,148,149,150,151,152,153,154,155,156,157,158,159,160,161,162,163,164,165,166,167],
    [168,169,170,171,172,173,174,175,176,177,178,179],
    [180,181,182,183,184,185,186,187,188,189],
    [190,191,192,193,194,195,196,197,198,199,200,201,202,203,204,205,206,207,208,209,210,211,212,213,214,215,216,217,218,219,220,221,222,223,224,225,226,227,228,229,230,231,232,233,234,235,236,237,238,239,240,241,242],
    [243,244,245,246,247,248,249,250,251,252,253,254,255,256,257,258,259,260,261,262,263,264,265,266,267,268,269,270,271,272,273,274,275,276,277,278,279,280,281,282],
    [283,284,285,286],
    [287,288,289,290],
    [291,292,293,294,295,296,297,298,299,300,301,302,303,304,305,306,307,308,309,310,311,312,313,314,315,316,317,318],
    [319,320,321,322,323,324,325,326,327,328,329,330,331,332,333,334,335,336,337,338,339,340,341,342,343,344,345,346],
    [347,348,349,350],
    [351,352,353,354],
    [355,356,357,358,359,360,361,362,363,364,365,366,367,368,369,370,371,372,373,374,375,376,377,378,379,380,381,382,383,384,385,386,387,388,389,390,391,392,393,394,395,396,397,398,399,400,401,402,403,404,405,406,407,408,409,410,411,412,413,414,415,416,417,418,419,420,421],
    [422,423,424,425],
    [426,427,428,429],
    [430,431,432,433],
    [434,435,436,437],
    [438,439,440,441,442,443,444,445,446,447,448,449,450,451,452,453,454,455,456,457,458,459,460,461,462,463,464,465,466,467,468,469,470,471,472,473,474,475,476,477,478,479,480,481,482,483,484,485,486,487,488,489,490,491,492,493,494,495,496,497,498,499,500,501,502,503,504,505,506,507,508,509,510,511],
    [512,513,514,515,516,517,518,519,520,521,522,523,524,525,526,527,528,529,530,531,532,533,534,535,536,537,538],
    [539,540,541,542,543,544,545,546,547,548,549,550,551,552,553,554,555,556,557,558,559,560,561,562,563,564,565,566,567,568,569,570,571,572,573,574],
    [575,576,577,578],
    [579,580,581,582,583,584,585,586,587,588,589,590,591,592,593,594,595,596,597,598,599,600,601,602,603,604,605,606,607,608,609,610,611,612,613,614,615,616,617,618,619,620,621,622,623,624,625,626,627,628,629,630,631,632,633,634,635,636],
    [637,638,639,640,641,642,643,644,645,646,647,648,649,650,651,652,653,654,655,656,657,658,659,660,661,662,663,664,665,666,667,668,669,670,671,672,673,674,675,676,677,678,679],
    [680,681,682,683,684,685,686,687,688,689,690,691,692,693,694,695,696,697,698,699,700,701,702,703,704,705,706,707,708,709,710,711,712,713,714,715,716,717,718,719],
    [720,721,722,723]
];

function lbl_aid_points() = [
    [18.447,-31.455],[18.947,-31.394],[19.435,-31.295],[19.907,-31.158],[20.363,-30.986],[20.801,-30.781],[21.22,-30.543],[21.617,-30.274],
    [21.992,-29.977],[22.343,-29.652],[22.668,-29.301],[22.965,-28.926],[23.234,-28.528],[23.472,-28.109],[23.677,-27.671],[23.849,-27.215],
    [23.985,-26.742],[24.085,-26.255],[24.145,-25.755],[24.166,-25.243],[24.166,25.245],[24.145,25.757],[24.085,26.257],[23.985,26.744],
    [23.849,27.216],[23.677,27.673],[23.472,28.111],[23.234,28.529],[22.965,28.927],[22.668,29.302],[22.343,29.653],[21.992,29.978],
    [21.617,30.275],[21.22,30.543],[20.801,30.781],[20.363,30.987],[19.907,31.158],[19.435,31.295],[18.947,31.394],[18.447,31.455],
    [17.936,31.476],[-17.936,31.476],[-18.447,31.455],[-18.947,31.394],[-19.435,31.295],[-19.907,31.158],[-20.363,30.987],[-20.801,30.781],
    [-21.22,30.543],[-21.617,30.275],[-21.992,29.978],[-22.343,29.653],[-22.668,29.302],[-22.965,28.927],[-23.234,28.529],[-23.472,28.111],
    [-23.677,27.673],[-23.849,27.216],[-23.985,26.744],[-24.085,26.257],[-24.145,25.757],[-24.166,25.245],[-24.166,-25.243],[-24.145,-25.755],
    [-24.085,-26.255],[-23.985,-26.742],[-23.849,-27.215],[-23.677,-27.671],[-23.472,-28.109],[-23.234,-28.528],[-22.965,-28.926],[-22.668,-29.301],
    [-22.343,-29.652],[-21.992,-29.977],[-21.617,-30.274],[-21.22,-30.543],[-20.801,-30.781],[-20.363,-30.986],[-19.907,-31.158],[-19.435,-31.295],
    [-18.947,-31.394],[-18.447,-31.455],[-17.936,-31.476],[17.936,-31.476],[-17.936,-30.806],[-18.394,-30.787],[-18.841,-30.733],[-19.277,-30.645],
    [-19.699,-30.524],[-20.107,-30.371],[-20.498,-30.188],[-20.872,-29.976],[-21.226,-29.737],[-21.561,-29.472],[-21.873,-29.182],[-22.163,-28.869],
    [-22.428,-28.535],[-22.667,-28.18],[-22.878,-27.806],[-23.061,-27.415],[-23.214,-27.007],[-23.335,-26.585],[-23.424,-26.149],[-23.478,-25.701],
    [-23.496,-25.243],[-23.496,25.245],[-23.478,25.703],[-23.424,26.151],[-23.335,26.587],[-23.214,27.009],[-23.061,27.416],[-22.878,27.808],
    [-22.667,28.181],[-22.428,28.536],[-22.163,28.87],[-21.873,29.183],[-21.561,29.473],[-21.226,29.737],[-20.872,29.976],[-20.498,30.188],
    [-20.107,30.371],[-19.699,30.524],[-19.277,30.645],[-18.841,30.733],[-18.394,30.787],[-17.936,30.806],[17.936,30.806],[18.394,30.787],
    [18.841,30.733],[19.277,30.645],[19.699,30.524],[20.107,30.371],[20.498,30.188],[20.872,29.976],[21.227,29.737],[21.562,29.473],
    [21.874,29.183],[22.164,28.87],[22.429,28.536],[22.668,28.181],[22.88,27.808],[23.063,27.416],[23.216,27.009],[23.337,26.587],
    [23.426,26.151],[23.48,25.703],[23.498,25.245],[23.498,-25.243],[23.48,-25.701],[23.426,-26.149],[23.337,-26.585],[23.216,-27.007],
    [23.063,-27.415],[22.88,-27.806],[22.668,-28.18],[22.429,-28.535],[22.164,-28.869],[21.874,-29.182],[21.562,-29.472],[21.227,-29.737],
    [20.872,-29.976],[20.498,-30.188],[20.107,-30.371],[19.699,-30.524],[19.277,-30.645],[18.841,-30.733],[18.394,-30.787],[17.936,-30.806],
    [-14.85,13.297],[-16.591,13.297],[-15.239,15.98],[-13.691,15.98],[-14.85,13.297],[-7.363,13.297],[-5.836,9.734],[-2.341,9.734],
    [-9.714,25.788],[-12.555,25.788],[-19.929,9.734],[-16.389,9.734],[-7.363,13.297],[-8.513,15.98],[-13.691,15.98],[-11.092,21.996],
    [-11.518,22.992],[-10.661,22.992],[-11.092,21.996],[-8.513,15.98],[-7.212,15.98],[-5.881,13.297],[11.532,9.736],[12.549,9.793],
    [13.271,9.886],[13.732,9.971],[14.394,10.134],[14.815,10.267],[15.221,10.418],[15.611,10.589],[15.988,10.78],[16.348,10.99],
    [16.691,11.217],[17.171,11.587],[17.469,11.854],[17.882,12.284],[18.254,12.752],[18.479,13.084],[18.687,13.432],[18.875,13.8],
    [19.121,14.38],[19.259,14.786],[19.379,15.206],[19.52,15.864],[19.589,16.322],[19.656,17.036],[19.679,17.784],[19.668,18.281],
    [19.638,18.764],[19.554,19.46],[19.473,19.906],[19.313,20.546],[19.181,20.954],[19.029,21.348],[18.857,21.726],[18.664,22.09],
    [18.457,22.442],[18.231,22.777],[17.859,23.248],[17.588,23.54],[17.3,23.815],[16.993,24.073],[16.668,24.314],[16.148,24.643],
    [15.778,24.841],[15.396,25.021],[14.999,25.182],[14.586,25.324],[13.938,25.502],[13.487,25.596],[12.782,25.703],[12.043,25.767],
    [11.268,25.788],[5.045,25.788],[5.045,9.734],[8.563,12.575],[8.563,22.947],[11.02,22.947],[11.522,22.934],[11.997,22.895],
    [12.447,22.831],[12.871,22.74],[13.269,22.624],[13.642,22.482],[13.989,22.314],[14.31,22.121],[14.606,21.901],[14.876,21.656],
    [15.12,21.385],[15.339,21.088],[15.531,20.765],[15.698,20.417],[15.84,20.043],[15.956,19.642],[16.046,19.216],[16.11,18.765],
    [16.148,18.287],[16.158,17.525],[16.11,16.79],[16.046,16.332],[15.901,15.694],[15.698,15.116],[15.531,14.763],[15.339,14.436],
    [15.12,14.135],[14.876,13.86],[14.606,13.616],[14.31,13.398],[13.989,13.205],[13.642,13.038],[13.269,12.896],[12.871,12.781],
    [12.447,12.691],[11.763,12.604],[11.02,12.575],[2.186,25.788],[-1.331,25.788],[-1.331,9.734],[2.186,9.734],[19.77,4.927],
    [17.339,4.927],[17.339,-5.642],[19.77,-5.642],[6.982,-3.903],[7.037,-3.903],[6.775,-3.876],[6.579,-3.813],[6.436,-3.735],
    [6.277,-3.604],[6.157,-3.456],[6.064,-3.276],[5.997,-3.066],[5.957,-2.824],[5.944,-2.552],[5.944,4.927],[3.512,4.927],
    [3.513,-3.244],[3.541,-3.704],[3.586,-4.019],[3.652,-4.307],[3.739,-4.57],[3.886,-4.88],[4.019,-5.078],[4.114,-5.191],
    [4.274,-5.336],[4.391,-5.417],[4.517,-5.486],[4.723,-5.566],[4.948,-5.617],[5.192,-5.64],[6.982,-5.642],[-2.565,-3.903],
    [-2.51,-3.903],[-2.772,-3.876],[-2.969,-3.813],[-3.145,-3.712],[-3.303,-3.57],[-3.416,-3.414],[-3.503,-3.226],[-3.563,-3.008],
    [-3.59,-2.824],[-3.603,-2.552],[-3.603,4.927],[-6.035,4.927],[-6.034,-3.244],[-6.017,-3.594],[-5.978,-3.917],[-5.92,-4.214],
    [-5.809,-4.57],[-5.661,-4.88],[-5.529,-5.078],[-5.433,-5.191],[-5.329,-5.291],[-5.156,-5.417],[-4.963,-5.516],[-4.824,-5.566],
    [-4.599,-5.617],[-4.355,-5.64],[-2.565,-5.642],[11.363,3.426],[10.344,3.426],[10.344,2.407],[11.363,2.407],[0.919,2.848],
    [-0.1,2.848],[-0.1,1.829],[0.919,1.829],[8.049,-5.64],[8.7,-5.593],[9.433,-5.484],[10.248,-5.312],[11.145,-5.078],
    [12.277,-4.732],[13.399,-4.346],[14.38,-3.961],[15.221,-3.577],[15.221,-1.838],[14.307,-2.207],[13.457,-2.515],[12.545,-2.797],
    [12.371,-2.842],[12.214,-2.862],[11.997,-2.851],[11.772,-2.795],[11.538,-2.695],[11.356,-2.592],[11.217,-2.493],[11.116,-2.386],
    [11.011,-2.211],[10.952,-2.054],[10.904,-1.813],[10.888,-1.606],[10.895,-1.417],[10.938,-1.25],[11.018,-1.089],[11.134,-0.935],
    [11.409,-0.694],[11.623,-0.558],[11.859,-0.437],[12.111,-0.338],[12.383,-0.259],[12.675,-0.199],[12.987,-0.16],[13.319,-0.14],
    [13.672,-0.14],[13.672,1.598],[12.615,1.547],[11.717,1.453],[10.977,1.316],[10.525,1.185],[10.163,1.029],[9.837,0.815],
    [9.368,0.427],[9.003,0.04],[8.859,-0.154],[8.741,-0.347],[8.612,-0.637],[8.558,-0.83],[8.53,-1.023],[8.519,-1.387],
    [8.535,-1.645],[8.573,-1.891],[8.631,-2.124],[8.711,-2.345],[8.811,-2.553],[8.938,-2.753],[9.128,-2.989],[9.317,-3.19],
    [9.794,-3.625],[9.336,-3.747],[8.839,-3.834],[8.304,-3.886],[7.703,-3.903],[7.703,-5.642],[1.768,1.15],[0.749,1.15],
    [0.749,0.131],[1.768,0.131],[0.07,1.15],[-0.949,1.15],[-0.949,0.131],[0.07,0.131],[-12.751,0.131],[-13.77,0.131],
    [-13.77,-0.888],[-12.751,-0.888],[-14.449,0.131],[-15.468,0.131],[-15.468,-0.888],[-14.449,-0.888],[-15.162,-5.71],[-14.147,-5.684],
    [-13.187,-5.618],[-12.503,-5.541],[-11.64,-5.403],[-10.832,-5.224],[-10.197,-5.035],[-9.661,-4.812],[-9.186,-4.546],[-8.771,-4.236],
    [-8.416,-3.883],[-8.196,-3.59],[-8.078,-3.376],[-7.982,-3.146],[-7.908,-2.901],[-7.856,-2.64],[-7.818,-2.219],[-7.82,-1.918],
    [-7.845,-1.602],[-7.922,-1.098],[-10.354,-1.098],[-10.288,-1.381],[-10.273,-1.596],[-10.301,-1.888],[-10.356,-2.111],[-10.442,-2.336],
    [-10.595,-2.625],[-10.745,-2.8],[-10.955,-2.969],[-11.325,-3.188],[-11.672,-3.345],[-12.225,-3.548],[-12.756,-3.706],[-13.091,-3.785],
    [-13.562,-3.868],[-14.059,-3.925],[-14.582,-3.957],[-15.049,-3.964],[-15.328,-3.949],[-15.648,-3.903],[-15.954,-3.827],[-16.408,-3.656],
    [-16.707,-3.51],[-16.948,-3.357],[-17.131,-3.196],[-17.256,-3.027],[-17.307,-2.91],[-17.333,-2.79],[-17.328,-2.544],[-17.293,-2.297],
    [-17.211,-1.985],[-17.114,-1.733],[-16.99,-1.478],[-19.421,-1.478],[-19.542,-1.673],[-19.642,-1.881],[-19.766,-2.26],[-19.813,-2.506],
    [-19.841,-2.766],[-19.843,-3.233],[-19.797,-3.595],[-19.757,-3.766],[-19.644,-4.085],[-19.487,-4.376],[-19.285,-4.639],[-19.168,-4.759],
    [-18.899,-4.978],[-18.586,-5.169],[-18.228,-5.331],[-17.826,-5.464],[-17.608,-5.52],[-17.134,-5.606],[-16.568,-5.666],[-15.911,-5.701],
    [-0.055,-5.64],[0.19,-5.617],[0.415,-5.566],[0.62,-5.486],[0.806,-5.378],[0.972,-5.242],[1.119,-5.078],[1.251,-4.88],
    [1.366,-4.652],[1.51,-4.214],[1.569,-3.917],[1.607,-3.594],[1.625,-3.122],[1.625,-1.567],[-0.806,-1.567],[-0.814,-2.759],
    [-0.86,-3.066],[-0.947,-3.324],[-1.019,-3.456],[-1.107,-3.57],[-1.201,-3.661],[-1.333,-3.757],[-1.479,-3.829],[-1.597,-3.867],
    [-1.9,-3.903],[-1.844,-3.903],[-1.844,-5.642],[17.284,-9.038],[19.75,-8.515],[19.75,-7.639],[18.949,-7.783],[18.798,-7.79],
    [18.659,-7.772],[18.455,-7.698],[18.322,-7.598],[18.241,-7.467],[18.215,-7.306],[18.232,-7.131],[18.286,-6.998],[18.374,-6.906],
    [18.503,-6.854],[18.744,-6.825],[19.028,-6.832],[19.373,-6.881],[19.695,-6.96],[19.695,-6.111],[19.397,-6.024],[19.093,-5.975],
    [18.826,-5.961],[18.416,-5.978],[18.139,-6.016],[17.857,-6.094],[17.681,-6.181],[17.51,-6.33],[17.377,-6.535],[17.286,-6.793],
    [17.233,-7.174],[17.247,-7.456],[17.318,-7.701],[17.409,-7.851],[17.562,-7.965],[17.814,-8.053],[17.284,-8.176],[5.049,-19.12],
    [5.049,-12.38],[1.612,-12.38],[1.612,-20.522],[13.967,-24.277],[14.509,-24.247],[15.023,-24.186],[15.739,-24.038],[16.39,-23.822],
    [16.976,-23.538],[17.157,-23.428],[17.497,-23.185],[17.808,-22.913],[17.953,-22.765],[18.091,-22.608],[18.345,-22.271],[18.571,-21.901],
    [18.673,-21.704],[18.938,-21.065],[19.139,-20.353],[19.238,-19.839],[19.309,-19.292],[19.362,-18.412],[19.362,-17.795],[19.334,-17.208],
    [19.238,-16.396],[19.079,-15.666],[18.938,-15.225],[18.769,-14.82],[18.571,-14.451],[18.345,-14.119],[18.091,-13.823],[17.808,-13.561],
    [17.654,-13.44],[17.491,-13.326],[17.14,-13.116],[16.756,-12.933],[16.337,-12.776],[15.645,-12.59],[14.877,-12.462],[14.322,-12.41],
    [13.733,-12.383],[8.015,-12.38],[8.015,-18.102],[8.047,-19.007],[8.103,-19.569],[8.239,-20.353],[8.439,-21.065],[8.702,-21.704],
    [8.912,-22.09],[9.028,-22.271],[9.151,-22.443],[9.417,-22.765],[9.562,-22.913],[9.873,-23.185],[10.213,-23.428],[10.582,-23.64],
    [11.19,-23.902],[11.631,-24.038],[12.101,-24.144],[12.861,-24.247],[13.403,-24.277],[13.465,-21.728],[13.06,-21.656],[12.874,-21.594],
    [12.699,-21.514],[12.536,-21.416],[12.384,-21.3],[12.243,-21.167],[11.995,-20.846],[11.888,-20.659],[11.708,-20.232],[11.634,-19.991],
    [11.522,-19.457],[11.454,-18.851],[11.437,-18.522],[11.432,-14.945],[13.675,-14.951],[14.123,-14.997],[14.55,-15.105],[14.763,-15.191],
    [14.962,-15.305],[15.147,-15.446],[15.318,-15.615],[15.444,-15.772],[15.58,-15.999],[15.672,-16.205],[15.75,-16.433],[15.851,-16.885],
    [15.907,-17.331],[15.935,-17.832],[15.933,-18.456],[15.888,-19.111],[15.798,-19.692],[15.736,-19.956],[15.578,-20.428],[15.482,-20.637],
    [15.257,-21.001],[15.127,-21.155],[14.986,-21.291],[14.834,-21.409],[14.671,-21.509],[14.496,-21.591],[14.31,-21.655],[13.905,-21.728],
    [-14.631,-24.447],[-13.621,-24.055],[-12.717,-23.643],[-11.914,-23.21],[-11.208,-22.748],[-10.892,-22.505],[-10.602,-22.256],[-10.269,-21.937],
    [-10.026,-21.677],[-9.802,-21.415],[-9.551,-21.082],[-9.327,-20.74],[-9.165,-20.451],[-9.02,-20.145],[-8.891,-19.824],[-8.679,-19.138],
    [-8.501,-18.353],[-8.39,-17.567],[-8.328,-16.804],[-8.3,-16.064],[-8.296,-12.38],[-11.785,-12.38],[-11.785,-15.61],[-11.802,-16.526],
    [-11.836,-17.151],[-11.889,-17.723],[-12.019,-18.558],[-12.122,-18.987],[-12.243,-19.366],[-12.387,-19.713],[-12.558,-20.036],[-12.756,-20.335],
    [-12.982,-20.609],[-13.324,-20.937],[-13.613,-21.155],[-16.064,-12.38],[-19.615,-12.38],[-16.728,-22.443],[-19.356,-23.388],[-19.356,-26.16],
    [-1.364,-12.38],[-4.801,-12.38],[-4.801,-24.011],[-1.364,-24.011]
];
// [bundle] end   <labels/aid.scad>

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

// ---- the aid label (v8.10.0) ------------------------------------------
// turtle_labels master/aid.svg (vendored by build/sync_labels.py), engraved in
// a Long John's local z = 0 face, centred in the end span past its x = L slot.
// On the upper flat Long John of the third frame that face points at the sky
// and that end lies over the port-side (pre -Z) bottle. The label's top points
// toward the Long John's middle (the turtle's centre) and it is mirrored so it
// reads correctly seen from the -z side. v8.11.0: the first frame's front Long
// John carries it on the same face and end, which there is its upper end facing
// the bow; flip = true turns it 180 deg so its top points up (toward x = L).
function eco_aid_x0() = eco_long_slot_2_x() + eco_slot_width() / 2;       // 214.1
function eco_aid_scale() = min(1,
    (eco_john_height() - 2 * p_label_margin()) / lbl_aid_size()[0],
    (eco_john_length() - eco_aid_x0() - 2 * p_label_margin()) / lbl_aid_size()[1]);

module eco_aid_recess(flip = false) {
    assert(eco_aid_scale() >= p_eco_aid_min_scale(),
           str("ecojoiner: the aid label would be shrunk to ", eco_aid_scale(),
               " (min ", p_eco_aid_min_scale(), ") to fit the Long John end."));
    color(p_label_color())
        translate([(eco_aid_x0() + eco_john_length()) / 2, eco_john_height() / 2,
                   -p_eps()])
            linear_extrude(height = p_label_engrave_depth() + p_eps())
                mirror([0, 1, 0]) rotate(flip ? -90 : 90) scale(eco_aid_scale()) lbl_aid();
}

// ---- 3D parts -------------------------------------------------------
// The label cutter stays outside wood_color(): an outer color() overrides the
// cutter's own, and the recess would preview in wood colour, not dark grey.
module eco_long_john(colored = true, aid_label = false, aid_flip = false)
    difference() {
        wood_color("yellow", colored, p_wood_shade_eco())
            linear_extrude(height = eco_slat_t()) eco_long_john_2d();
        if (aid_label) eco_aid_recess(aid_flip);
    }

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

module eco_standing_flipped_long_john(target_x = 0, colored = true, aid_label = false,
                                      aid_flip = false)
    multmatrix([[0, 0, 1, target_x - eco_slat_t() / 2],
                [-1, 0, 0, eco_long_slot_2_x()],
                [0, -1, 0, eco_john_height()],
                [0, 0, 0, 1]])
        eco_long_john(colored, aid_label, aid_flip);

// master_first_john turns this rectangle's first standing Little John (the one
// at target_y = 0) into the deeper-slotted Master John. Exactly one of the
// three rectangles in eco_ecojoiner_only() sets it.
module eco_john_rectangle(suppress_positive_port_pressers = false,
                          suppress_negative_port_pressers = false,
                          colored = true,
                          master_first_john = false,
                          aid_label = false, aid_flip = false) {
    eco_standing_little_john(0, +1, suppress_positive_port_pressers,
                             suppress_negative_port_pressers, colored,
                             is_master = master_first_john);
    eco_standing_little_john(eco_rectangle_y(), -1, suppress_positive_port_pressers,
                             suppress_negative_port_pressers, colored);
    // aid_label (v8.10.0): on the first Long John -- the upper flat one in the
    // third frame, the front one in the first frame (v8.11.0, aid_flip)
    eco_standing_flipped_long_john(eco_little_slot_1_x(), colored, aid_label, aid_flip);
    eco_standing_flipped_long_john(eco_little_slot_2_x(), colored);
}

// master_first_john is last so the four positional callers in src/Full_Turtle.scad
// (rot, suppress+, suppress-, colored) are unaffected.
module eco_centered_rectangle(rot = [0, 0, 0],
                              suppress_positive_port_pressers = false,
                              suppress_negative_port_pressers = false,
                              colored = true,
                              master_first_john = false,
                              aid_label = false, aid_flip = false) {
    fc = eco_frame_center();
    translate(fc) rotate(rot) translate([-fc[0], -fc[1], -fc[2]])
        eco_john_rectangle(suppress_positive_port_pressers,
                           suppress_negative_port_pressers, colored,
                           master_first_john = master_first_john,
                           aid_label = aid_label, aid_flip = aid_flip);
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
module eco_ecojoiner_only(colored = true, labels = true) {
    eco_assert_valid();
    eco_centered_rectangle([0, 0, 0], colored = colored,
                           aid_label = labels, aid_flip = true);   // front, faces the bow
    eco_centered_rectangle([0, 90, 90], colored = colored);
    // Third (last-seated) rectangle: its first standing John is the Master John.
    eco_centered_rectangle([90, 0, 90], colored = colored, master_first_john = true,
                           aid_label = labels);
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
//  Turtle Sim -- bottom ballast attachment  (lib module)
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
//  Turtle Sim -- sand ballast container  (lib module)  EXPERIMENTAL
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
//  Turtle Sim -- rear fin + solar-panel support  (lib module)
// --------------------------------------------------------------------------
//  One yellow vertical fin, two green bottle-holder shafts and one red solar
//  crossbar. v7.9.0: the panel is centred on the crossbar and screwed down
//  through its two long-side centre holes (the v7.3.0-v7.8.0 front solar
//  holder is gone). In the standalone the panel + bottle are %-reference only
//  and excluded from F6/STL. See CLAUDE.md s11.
//
//  Shaft length = 298 reach + 71 = 369 (v8.8.0: ends against the core's crossing
//  boards, p_eco_slat_depth(); was 406.3, 37 mm into them) (v5.3.0: + the fin
//  overlap, so the bottle base abuts the fin's front edge at X = 0; v5.7.0:
//  the fin is one board wide, so that overlap is 93 - 24 = 69, was 84).
//  Half-lap and solar-joint clearances are 0.2 mm TOTAL, centred on the
//  12 mm board (slot opening 12.2 mm, not 12.4). TB-07: the green-slat
//  M5 mounting-hole pair is p_rear_shaft_hole_from_front() (77 mm at defaults),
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
function rf_fin_height()    = rf_solar_holder_z0() + rf_solar_holder_h();         // 301
function rf_diag()          = (2/3) * p_bottle_d();                              // 54.667
function rf_shaft_length()  = p_rear_shaft_len();                               // 369 (406.3 before v8.8.0)
function rf_shaft_width()   = p_rear_shaft_width();                             // 60 (== John height)
function rf_solar_holder_len() = p_solar_panel_w();                            // 148
function rf_solar_holder_h()   = p_solar_holder_h();                            // 73 (85 v7.10.3-v8.5.10)
// v8.6.0: the crossbar rests on the upper shaft's top face
function rf_solar_holder_z0()  = rf_upper_shaft_z0() + rf_t();                  // 228 (216 before)
// v7.10.2: T profile -- band under the panel + stem around the fin slot.
// Height of the band's underside, and the stem's half-width.
function rf_solar_band_z()     = rf_solar_holder_h() - p_solar_holder_band_h();    // 49
function rf_solar_stem_half(clear) = (rf_t() + clear) / 2 + p_solar_holder_stem_margin(); // 30.1
// Half the holder height, but always ending >= t/2 below the band (thick stock).
function rf_solar_slot_depth() = min(rf_solar_holder_h() / 2,
                                     rf_solar_band_z() - rf_t() / 2);           // 36.5
// v8.6.0: 2t of fin behind the slot; no longer tied to the shafts' rear end
function rf_solar_notch_x0()   = rf_fin_width() - p_solar_slot_rear_wood() - rf_t(); // 59 (71 before)
function rf_shaft_rear_x()     = p_rear_shaft_rear_x();                          // 71
function rf_shaft_front_x()    = rf_shaft_rear_x() - rf_shaft_length();
function rf_joint_meet_x()     = rf_shaft_rear_x() / 2;
function rf_upper_shaft_z0()   = 3 * p_bottle_d() - 3 * rf_t();                  // 216, unchanged by v7.8.0
// v7.11.1: the shafts clamp the bottle at the PORT height (bottle + the
// builder's connection fit), flush with the Little Johns they bolt to -- the
// website generator's rule, lifted here. Equal to p_bottle_d() at defaults.
function rf_lower_shaft_z0()   = rf_upper_shaft_z0() - p_port_height() - rf_t();
function rf_solar_meet_z()     = rf_solar_holder_z0() + rf_solar_slot_depth();

// ---- solar panel (v7.9.0: centred on the red crossbar) ----
// The panel's centre line (its two long-side mounting holes) sits over the
// red crossbar's centre; it overhangs equally fore and aft.
function rf_panel_cx()         = rf_solar_notch_x0() + rf_t() / 2;                   // 65 (crossbar centre = tilt pivot)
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
function rf_panel_hole_x()     = rf_panel_cx() - rf_panel_pilot_drift() / 2;        // 66.6
function rf_panel_x0()         = rf_panel_hole_x() - p_solar_panel_h() / 2 * cos(rf_panel_tilt()); // front edge (plan)
function rf_fin_top_front()    = rf_panel_z_at(0);                                   // 318.4
function rf_fin_top_rear()     = rf_panel_z_at(rf_fin_width());                      // 293.0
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
        translate([rf_solar_notch_x0(), 0, rf_solar_holder_z0()]) difference() {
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
//  Turtle Sim -- head fin: front fin  (lib module)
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
// [bundle] begin use <labels/hopeturtles_org.scad>
// ==========================================================================
//  GENERATED FILE -- DO NOT EDIT. Written by build/sync_labels.py from the
//  turtle_labels repository. Edit the master SVG there (in Inkscape), then
//  run: python3 build/build.py   (or build/sync_labels.py)
//
//  source: turtle_labels/master/hopeturtles-org.svg
// source-sha256: 21fbb056e4477f1cce45155497002562261af8907df3ecba8230a78713283b22 format 3
//  turtle_labels commit: e86036c + uncommitted edits
//  Artwork: CC BY-SA 4.0 (turtle_labels). Glyph outlines from OFL fonts.
//
//  Outline in mm at the master's own size, centred on the origin, Y up as
//  the artwork reads. 51 contours, 2671 points (thinned to 0.01 mm).
// ==========================================================================

function lbl_hopeturtles_org_size() = [232.303, 27.163];

// offset: glyph contours touch at single points (serif joins, overlapping
// variable-font outlines); extruded as is, that is a non-closed mesh that CGAL
// silently drops from a difference(). A 1 um grow separates them.
module lbl_hopeturtles_org() offset(delta = 0.001) polygon(lbl_hopeturtles_org_points(), lbl_hopeturtles_org_paths());

function lbl_hopeturtles_org_paths() = [
    [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40],
    [41,42,43,44],
    [45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100,101,102,103,104,105,106,107,108,109,110,111,112,113,114,115,116,117,118,119,120,121,122,123,124,125,126,127,128,129,130,131,132,133,134,135,136,137,138,139,140,141,142,143],
    [144,145,146,147],
    [148,149,150,151,152,153,154,155,156,157,158,159,160,161,162,163,164,165,166,167,168,169,170,171,172,173,174,175,176],
    [177,178,179,180,181,182,183,184,185,186,187,188,189,190,191,192,193,194,195,196,197,198,199,200],
    [201,202,203,204,205,206,207,208,209,210,211,212,213,214,215,216,217,218,219,220],
    [221,222,223,224,225,226,227,228,229,230,231,232,233,234,235,236,237,238,239,240],
    [241,242,243,244,245,246,247,248],
    [249,250,251,252,253,254,255,256,257,258,259,260,261,262,263,264,265,266,267,268,269,270,271,272,273,274,275,276,277,278,279,280,281,282,283,284,285,286,287,288,289,290,291,292,293,294,295,296,297,298,299,300,301,302],
    [303,304,305,306,307,308,309,310,311,312,313,314,315,316,317,318,319,320,321,322,323,324,325,326,327,328,329,330,331,332,333,334,335,336,337,338,339,340,341,342,343,344,345,346,347,348,349,350,351,352,353,354,355,356,357,358,359,360,361,362,363,364,365,366,367,368,369,370,371,372,373,374,375,376,377,378,379,380,381],
    [382,383,384,385,386,387,388,389,390,391,392,393,394,395,396,397,398,399,400,401,402,403,404,405,406,407,408,409,410,411,412,413,414,415,416,417,418,419,420,421,422,423,424,425,426,427,428,429,430,431,432,433,434,435,436,437,438,439,440,441,442,443,444,445,446,447,448,449,450,451,452,453,454,455,456,457,458,459,460,461,462],
    [463,464,465,466,467,468,469,470,471,472,473,474,475,476,477,478,479,480,481,482,483,484,485,486,487,488,489,490],
    [491,492,493,494,495,496,497,498,499,500,501,502,503,504,505,506,507,508,509,510,511,512,513,514,515,516,517,518,519,520,521,522,523,524,525,526,527,528,529,530,531,532,533,534,535,536,537],
    [538,539,540,541,542,543,544,545,546,547,548,549,550,551,552,553,554,555,556,557,558,559,560,561,562,563,564,565,566,567,568,569],
    [570,571,572,573,574,575,576,577,578,579,580,581,582,583,584,585,586,587,588,589,590,591,592,593,594,595,596,597,598,599,600,601,602,603,604,605,606,607,608,609,610,611,612,613,614,615,616],
    [617,618,619,620,621,622,623,624,625,626,627,628,629,630,631,632,633,634,635,636,637,638,639,640,641,642,643,644,645,646,647,648],
    [649,650,651,652,653,654,655,656,657,658,659,660,661,662,663,664,665,666,667,668,669,670,671,672,673,674,675,676,677,678,679,680,681,682,683,684,685,686,687,688,689,690,691,692],
    [693,694,695,696,697,698,699,700,701,702,703,704,705,706,707,708,709,710,711,712,713,714,715,716,717,718,719,720,721,722,723,724,725,726,727,728,729,730,731,732,733,734,735],
    [736,737,738,739,740,741,742,743,744,745,746,747,748,749,750,751,752,753,754,755,756,757,758,759,760,761,762,763,764,765,766,767,768,769,770,771,772,773,774,775,776,777,778,779,780,781,782,783,784],
    [785,786,787,788,789,790,791,792,793,794,795,796,797,798,799,800,801,802,803],
    [804,805,806,807,808,809,810,811,812,813,814,815,816,817,818,819,820,821,822,823,824,825,826,827,828,829,830,831,832,833,834,835,836,837,838,839,840,841,842,843,844,845,846,847,848,849,850,851,852,853],
    [854,855,856,857,858,859,860,861,862,863,864,865,866,867,868,869,870,871,872],
    [873,874,875,876,877,878,879,880,881,882,883,884,885,886,887,888,889,890,891,892,893,894,895,896,897,898,899,900,901,902,903,904,905,906],
    [907,908,909,910,911,912,913,914,915,916,917,918,919,920,921,922,923,924,925,926,927,928,929,930,931,932,933,934,935,936,937,938],
    [939,940,941,942,943,944,945,946,947,948,949,950,951,952,953,954,955,956,957,958,959,960,961,962,963,964,965,966,967,968,969,970,971,972,973,974,975,976,977,978,979,980,981],
    [982,983,984,985,986,987,988,989,990,991,992,993,994,995,996,997,998,999,1000,1001,1002,1003,1004,1005,1006,1007,1008,1009,1010,1011,1012,1013,1014,1015,1016,1017,1018,1019,1020,1021,1022,1023,1024],
    [1025,1026,1027,1028,1029,1030,1031,1032,1033,1034,1035,1036,1037,1038,1039,1040,1041,1042,1043,1044,1045,1046,1047,1048,1049,1050,1051,1052,1053],
    [1054,1055,1056,1057,1058,1059,1060,1061,1062,1063,1064,1065,1066,1067,1068,1069,1070,1071,1072,1073,1074,1075,1076,1077,1078,1079,1080,1081],
    [1082,1083,1084,1085],
    [1086,1087,1088,1089,1090,1091,1092,1093,1094,1095],
    [1096,1097,1098,1099,1100,1101,1102,1103,1104,1105,1106,1107,1108,1109,1110,1111,1112,1113,1114,1115,1116,1117,1118,1119,1120,1121,1122,1123,1124,1125,1126,1127,1128,1129,1130,1131,1132,1133,1134,1135,1136,1137,1138,1139,1140,1141,1142,1143,1144,1145,1146,1147,1148,1149,1150,1151,1152,1153,1154,1155,1156,1157,1158,1159,1160,1161],
    [1162,1163,1164,1165,1166,1167,1168,1169,1170,1171,1172,1173,1174,1175,1176,1177,1178,1179,1180,1181,1182,1183,1184,1185],
    [1186,1187,1188,1189,1190,1191,1192,1193,1194,1195,1196,1197,1198,1199,1200,1201,1202,1203,1204,1205,1206,1207,1208,1209,1210,1211,1212,1213,1214,1215,1216,1217,1218,1219,1220,1221,1222,1223,1224,1225,1226,1227,1228,1229,1230,1231,1232,1233,1234,1235,1236,1237,1238,1239,1240,1241,1242,1243,1244,1245,1246,1247,1248,1249,1250,1251,1252,1253,1254,1255,1256,1257,1258,1259,1260,1261,1262,1263,1264,1265,1266,1267,1268,1269,1270],
    [1271,1272,1273,1274,1275,1276,1277,1278,1279,1280,1281,1282,1283,1284,1285,1286,1287,1288,1289,1290,1291,1292,1293,1294,1295,1296,1297,1298,1299,1300,1301,1302,1303,1304,1305,1306,1307,1308,1309,1310,1311,1312,1313,1314,1315,1316,1317,1318,1319,1320,1321,1322,1323,1324,1325,1326,1327,1328,1329,1330,1331,1332,1333,1334,1335,1336,1337,1338,1339,1340,1341,1342,1343,1344,1345,1346,1347,1348,1349,1350,1351,1352,1353,1354,1355,1356,1357,1358,1359,1360,1361,1362,1363,1364,1365,1366,1367,1368,1369,1370,1371,1372,1373,1374,1375,1376,1377,1378,1379,1380,1381,1382,1383,1384,1385,1386,1387,1388,1389,1390,1391,1392,1393,1394,1395,1396,1397,1398,1399,1400,1401,1402,1403,1404,1405,1406,1407,1408,1409,1410,1411,1412,1413,1414,1415,1416,1417,1418,1419,1420,1421,1422,1423,1424,1425,1426,1427],
    [1428,1429,1430,1431,1432,1433,1434,1435,1436,1437,1438,1439,1440,1441,1442,1443,1444,1445,1446,1447,1448,1449,1450,1451,1452,1453,1454,1455,1456,1457,1458,1459,1460,1461,1462,1463,1464,1465,1466,1467,1468,1469,1470,1471,1472,1473,1474,1475,1476,1477,1478,1479,1480,1481,1482,1483,1484,1485,1486,1487,1488,1489,1490,1491,1492,1493,1494,1495,1496,1497,1498,1499,1500,1501,1502,1503,1504,1505,1506,1507,1508,1509,1510,1511,1512,1513,1514,1515,1516,1517,1518,1519,1520,1521,1522,1523,1524,1525,1526,1527,1528,1529,1530,1531,1532,1533,1534,1535,1536,1537,1538,1539,1540,1541,1542,1543,1544,1545,1546,1547,1548,1549,1550,1551,1552,1553],
    [1554,1555,1556,1557,1558,1559,1560,1561,1562,1563,1564,1565,1566,1567,1568,1569,1570,1571,1572,1573,1574,1575,1576,1577,1578,1579,1580,1581,1582,1583,1584,1585,1586],
    [1587,1588,1589,1590,1591,1592,1593,1594,1595,1596,1597,1598,1599,1600,1601,1602,1603,1604,1605,1606,1607,1608,1609,1610,1611,1612,1613,1614,1615,1616,1617,1618,1619,1620,1621,1622,1623,1624,1625,1626,1627,1628,1629,1630,1631,1632,1633,1634,1635,1636,1637,1638,1639,1640,1641,1642,1643,1644,1645,1646,1647,1648,1649,1650,1651,1652,1653,1654,1655,1656,1657,1658,1659,1660,1661,1662,1663,1664,1665,1666,1667,1668,1669,1670,1671,1672,1673,1674,1675,1676,1677,1678,1679,1680,1681,1682,1683,1684,1685,1686,1687,1688,1689],
    [1690,1691,1692,1693,1694,1695,1696,1697,1698,1699,1700,1701,1702,1703,1704,1705,1706,1707,1708,1709,1710,1711,1712,1713,1714,1715,1716,1717,1718,1719,1720,1721,1722,1723,1724,1725,1726,1727,1728,1729,1730,1731,1732,1733,1734,1735,1736,1737,1738,1739],
    [1740,1741,1742,1743,1744,1745,1746,1747,1748,1749,1750,1751,1752,1753,1754,1755,1756,1757,1758,1759,1760,1761,1762,1763,1764,1765,1766,1767,1768,1769,1770,1771,1772,1773,1774,1775,1776,1777,1778,1779,1780,1781,1782,1783,1784,1785,1786,1787,1788,1789,1790,1791,1792,1793,1794,1795,1796,1797,1798,1799,1800,1801,1802,1803,1804,1805,1806,1807,1808,1809,1810,1811,1812,1813,1814,1815,1816,1817,1818,1819,1820,1821,1822,1823,1824,1825,1826,1827,1828,1829,1830,1831,1832,1833,1834,1835,1836,1837,1838,1839,1840,1841,1842,1843,1844,1845,1846,1847,1848,1849,1850,1851,1852,1853,1854,1855,1856,1857,1858,1859,1860,1861,1862],
    [1863,1864,1865,1866,1867,1868,1869,1870,1871,1872,1873,1874,1875,1876,1877,1878,1879,1880,1881,1882,1883,1884,1885,1886,1887,1888,1889,1890,1891,1892,1893,1894,1895],
    [1896,1897,1898,1899,1900,1901,1902,1903,1904,1905,1906,1907,1908,1909,1910,1911,1912,1913,1914,1915,1916,1917,1918,1919,1920,1921,1922,1923,1924,1925,1926,1927,1928,1929,1930,1931,1932,1933,1934,1935,1936,1937,1938,1939,1940,1941,1942,1943,1944,1945,1946,1947,1948,1949,1950,1951,1952,1953,1954,1955,1956,1957,1958,1959,1960,1961,1962,1963,1964,1965,1966,1967,1968,1969,1970,1971,1972,1973,1974,1975,1976,1977,1978,1979,1980,1981,1982,1983,1984,1985,1986,1987,1988,1989,1990,1991,1992,1993,1994,1995],
    [1996,1997,1998,1999,2000,2001,2002,2003,2004,2005,2006,2007,2008,2009,2010,2011,2012,2013,2014,2015,2016,2017,2018,2019,2020,2021,2022,2023,2024,2025,2026,2027,2028,2029,2030,2031,2032,2033,2034,2035,2036,2037,2038,2039,2040,2041,2042,2043,2044,2045,2046,2047,2048,2049,2050,2051,2052,2053,2054,2055,2056,2057,2058,2059],
    [2060,2061,2062,2063,2064,2065,2066,2067,2068,2069,2070,2071,2072,2073,2074,2075,2076,2077,2078,2079,2080,2081,2082,2083,2084,2085,2086,2087,2088,2089,2090,2091,2092,2093,2094,2095,2096,2097,2098,2099,2100,2101,2102,2103,2104,2105,2106,2107,2108,2109,2110,2111,2112,2113,2114,2115,2116,2117,2118,2119,2120,2121,2122,2123,2124,2125,2126,2127,2128,2129,2130,2131,2132,2133,2134,2135,2136,2137,2138,2139,2140,2141,2142,2143,2144,2145,2146,2147,2148,2149,2150,2151,2152],
    [2153,2154,2155,2156,2157,2158,2159,2160,2161,2162,2163,2164,2165,2166,2167,2168,2169,2170,2171,2172,2173,2174,2175,2176,2177,2178,2179,2180,2181,2182,2183,2184,2185,2186,2187,2188,2189,2190,2191,2192,2193,2194,2195,2196,2197,2198,2199,2200,2201,2202,2203,2204,2205,2206,2207,2208,2209,2210,2211,2212,2213,2214,2215,2216,2217,2218,2219,2220,2221,2222,2223,2224,2225,2226,2227,2228,2229,2230],
    [2231,2232,2233,2234,2235,2236,2237,2238,2239,2240,2241,2242,2243,2244,2245,2246,2247,2248,2249,2250,2251,2252,2253,2254,2255,2256,2257,2258,2259,2260,2261,2262,2263,2264,2265,2266,2267,2268,2269,2270,2271,2272,2273,2274,2275,2276,2277,2278,2279,2280,2281,2282,2283,2284,2285,2286,2287,2288,2289,2290,2291,2292,2293,2294,2295,2296,2297,2298,2299,2300,2301,2302,2303,2304,2305,2306,2307,2308,2309,2310,2311,2312,2313,2314,2315,2316,2317,2318,2319,2320,2321,2322,2323,2324,2325,2326,2327,2328,2329,2330,2331,2332,2333,2334,2335,2336,2337,2338,2339,2340,2341,2342,2343,2344,2345,2346,2347,2348,2349,2350,2351,2352,2353,2354,2355,2356,2357,2358,2359,2360,2361,2362,2363,2364,2365,2366,2367,2368,2369,2370,2371,2372,2373,2374,2375,2376,2377,2378,2379,2380,2381,2382,2383,2384,2385,2386,2387,2388,2389,2390,2391,2392,2393,2394,2395,2396,2397],
    [2398,2399,2400,2401,2402,2403,2404,2405,2406,2407,2408,2409,2410,2411,2412,2413,2414,2415,2416,2417,2418,2419,2420,2421,2422,2423,2424,2425,2426,2427,2428,2429,2430,2431,2432,2433,2434,2435,2436,2437,2438,2439,2440,2441,2442,2443,2444,2445,2446,2447,2448,2449,2450,2451,2452,2453],
    [2454,2455,2456,2457,2458,2459,2460,2461,2462,2463,2464,2465,2466,2467,2468,2469,2470,2471,2472,2473,2474,2475,2476,2477,2478,2479,2480,2481,2482,2483,2484,2485,2486,2487,2488,2489,2490,2491,2492,2493,2494,2495,2496,2497,2498,2499],
    [2500,2501,2502,2503,2504,2505,2506,2507,2508,2509,2510,2511,2512,2513,2514,2515,2516,2517,2518,2519,2520,2521,2522,2523,2524,2525,2526,2527,2528,2529,2530,2531,2532,2533,2534,2535,2536,2537,2538,2539,2540,2541,2542,2543,2544,2545,2546,2547,2548,2549,2550,2551,2552,2553,2554,2555,2556,2557,2558,2559,2560,2561,2562,2563,2564,2565,2566,2567,2568,2569,2570,2571,2572,2573,2574],
    [2575,2576,2577,2578,2579,2580,2581,2582,2583,2584,2585,2586,2587,2588,2589,2590,2591,2592,2593,2594,2595,2596,2597,2598,2599,2600,2601,2602,2603,2604,2605,2606,2607,2608,2609,2610,2611,2612,2613,2614,2615,2616,2617,2618,2619,2620,2621,2622,2623,2624,2625,2626,2627,2628,2629,2630,2631,2632,2633,2634,2635,2636,2637,2638],
    [2639,2640,2641,2642,2643,2644,2645,2646,2647,2648,2649,2650,2651,2652,2653,2654,2655,2656,2657,2658,2659,2660,2661,2662,2663,2664,2665,2666,2667,2668,2669,2670]
];

function lbl_hopeturtles_org_points() = [
    [24.888,-5.618],[25.216,-5.549],[25.602,-8.554],[27.923,-8.554],[28.31,-5.549],[28.637,-5.618],[28.637,-8.554],[30.868,-8.554],
    [30.866,-6.747],[30.82,-6.495],[30.716,-6.295],[30.587,-6.163],[30.487,-6.089],[30.201,-5.958],[28.637,-5.618],[28.637,13.582],
    [25.602,13.582],[25.216,10.577],[24.888,10.646],[24.888,13.582],[22.657,13.582],[22.659,11.775],[22.699,11.523],[22.745,11.402],
    [22.807,11.298],[22.865,11.231],[22.995,11.134],[23.148,11.053],[23.323,10.986],[24.888,10.646],[24.888,-5.618],[23.323,-5.958],
    [23.148,-6.025],[22.995,-6.106],[22.865,-6.203],[22.807,-6.27],[22.745,-6.374],[22.699,-6.495],[22.659,-6.747],[22.657,-8.554],
    [24.888,-8.554],[100.342,13.529],[99.658,13.529],[99.658,8.548],[100.342,8.548],[-104.293,-5.902],[-103.876,-5.816],[-103.519,-8.554],
    [-101.704,-8.554],[-101.347,-5.816],[-100.931,-5.902],[-100.931,-8.554],[-98.729,-8.554],[-98.731,-6.937],[-98.771,-6.721],[-98.817,-6.618],
    [-98.88,-6.529],[-99.084,-6.343],[-99.306,-6.242],[-100.931,-5.902],[-100.931,2.514],[-100.456,2.982],[-99.96,3.385],[-99.442,3.724],
    [-99.175,3.869],[-98.903,3.994],[-98.625,4.098],[-98.342,4.18],[-97.859,4.269],[-97.562,4.294],[-97.223,4.297],[-96.706,4.247],
    [-96.247,4.13],[-95.94,3.999],[-95.665,3.83],[-95.499,3.697],[-95.348,3.547],[-95.08,3.201],[-94.866,2.803],[-94.709,2.352],
    [-94.628,1.979],[-94.58,1.577],[-94.564,1.145],[-94.564,-8.554],[-92.005,-8.554],[-91.648,-5.816],[-91.232,-5.901],[-91.232,-8.554],
    [-89.03,-8.554],[-89.034,-6.903],[-89.075,-6.694],[-89.175,-6.508],[-89.356,-6.343],[-89.577,-6.242],[-91.232,-5.901],[-91.232,1.145],
    [-91.245,1.645],[-91.285,2.125],[-91.352,2.587],[-91.446,3.03],[-91.567,3.455],[-91.714,3.861],[-91.946,4.376],[-92.145,4.738],
    [-92.37,5.073],[-92.62,5.381],[-92.993,5.749],[-93.411,6.071],[-93.875,6.35],[-94.383,6.573],[-94.937,6.737],[-95.537,6.841],
    [-96.181,6.886],[-96.778,6.875],[-97.326,6.818],[-97.845,6.716],[-98.335,6.569],[-98.797,6.377],[-99.447,6.03],[-99.964,5.69],
    [-100.458,5.301],[-100.931,4.864],[-100.931,13.492],[-103.519,13.492],[-103.876,10.755],[-104.293,10.841],[-104.293,13.492],[-106.494,13.492],
    [-106.49,11.871],[-106.466,11.713],[-106.43,11.6],[-106.316,11.41],[-106.098,11.267],[-105.82,11.161],[-104.293,10.841],[-104.293,-5.902],
    [-105.92,-6.242],[-106.152,-6.343],[-106.25,-6.412],[-106.35,-6.508],[-106.45,-6.694],[-106.49,-6.903],[-106.494,-8.554],[-104.293,-8.554],
    [102.081,13.448],[101.289,13.448],[101.289,12.731],[102.081,12.731],[92.703,8.549],[93.069,8.574],[93.342,8.619],[93.658,8.708],
    [93.891,8.805],[94.155,8.956],[94.388,9.139],[94.588,9.353],[94.725,9.547],[94.841,9.762],[94.954,10.058],[95.018,10.316],
    [95.065,10.665],[95.076,11.04],[95.05,11.402],[94.989,11.736],[94.913,11.982],[94.814,12.21],[94.694,12.42],[94.591,12.565],
    [94.435,12.739],[94.305,12.856],[94.112,12.993],[93.898,13.11],[93.665,13.207],[93.281,13.309],[92.855,13.361],[90.935,13.367],
    [90.935,8.548],[91.632,9.13],[91.632,12.785],[92.579,12.785],[92.917,12.767],[93.22,12.712],[93.487,12.621],[93.607,12.562],
    [93.821,12.416],[93.999,12.234],[94.074,12.129],[94.199,11.893],[94.248,11.761],[94.319,11.47],[94.355,11.142],[94.359,10.964],
    [94.331,10.536],[94.248,10.164],[94.108,9.849],[93.956,9.638],[93.769,9.463],[93.546,9.325],[93.288,9.223],[93.072,9.172],
    [92.752,9.135],[66.503,10.707],[66.097,10.707],[66.097,11.282],[66.503,11.282],[66.503,10.707],[69.203,10.707],[69.203,8.548],
    [69.893,8.548],[69.893,13.367],[69.203,13.367],[69.203,11.282],[69.602,11.282],[69.602,10.707],[69.203,10.707],[69.203,11.282],
    [66.503,11.282],[66.503,13.367],[65.812,13.367],[65.812,8.548],[66.503,8.548],[33.184,10.707],[32.778,10.707],[32.778,11.282],
    [33.184,11.282],[33.184,10.707],[35.885,10.707],[35.885,8.548],[36.575,8.548],[36.575,13.367],[35.885,13.367],[35.885,11.282],
    [36.284,11.282],[36.284,10.707],[35.885,10.707],[35.885,11.282],[33.184,11.282],[33.184,13.367],[32.494,13.367],[32.494,8.548],
    [33.184,8.548],[59.383,11.959],[58.442,11.959],[58.442,13.049],[57.758,12.812],[57.758,11.959],[58.442,11.959],[58.442,11.431],
    [59.383,11.431],[-31.967,-5.623],[-31.61,-5.549],[-31.253,-8.554],[-28.575,-8.554],[-28.218,-5.549],[-27.861,-5.623],[-27.861,-8.554],
    [-25.63,-8.554],[-25.632,-6.747],[-25.678,-6.495],[-25.782,-6.295],[-25.889,-6.183],[-26.012,-6.089],[-26.298,-5.958],[-27.861,-5.623],
    [-27.861,9.654],[-24.192,9.654],[-24.321,10.368],[-21.435,9.654],[-24.192,9.654],[-23.856,7.817],[-23.798,7.629],[-23.725,7.463],
    [-23.637,7.32],[-23.556,7.224],[-23.46,7.153],[-23.348,7.099],[-23.073,7.041],[-21.435,7.036],[-21.435,12.986],[-38.423,12.986],
    [-38.423,7.036],[-36.764,7.041],[-36.505,7.099],[-36.396,7.153],[-36.302,7.224],[-36.193,7.347],[-36.119,7.463],[-36.014,7.74],
    [-35.666,9.654],[-38.423,9.654],[-35.537,10.368],[-35.666,9.654],[-31.967,9.654],[-31.967,-5.623],[-33.484,-5.946],[-33.654,-6.01],
    [-33.804,-6.089],[-33.96,-6.203],[-34.046,-6.295],[-34.15,-6.495],[-34.196,-6.747],[-34.198,-8.554],[-31.967,-8.554],[75.598,8.549],
    [75.599,10.524],[75.618,10.741],[75.654,10.896],[75.708,11.036],[75.779,11.16],[75.947,11.334],[76.063,11.405],[76.192,11.453],
    [76.451,11.487],[76.662,11.462],[76.763,11.425],[76.85,11.372],[76.906,11.322],[76.982,11.217],[77.055,11.021],[77.094,10.684],
    [77.094,8.549],[77.778,8.549],[77.778,10.524],[77.791,10.699],[77.833,10.896],[77.887,11.036],[77.958,11.16],[78.126,11.334],
    [78.241,11.405],[78.368,11.453],[78.623,11.486],[78.837,11.462],[78.938,11.425],[79.024,11.372],[79.095,11.303],[79.154,11.217],
    [79.235,10.988],[79.266,10.684],[79.266,8.549],[79.95,8.549],[79.95,10.667],[79.938,10.93],[79.915,11.108],[79.864,11.32],
    [79.79,11.505],[79.693,11.661],[79.574,11.792],[79.469,11.872],[79.352,11.937],[79.176,11.999],[78.977,12.034],[78.768,12.041],
    [78.555,12.02],[78.395,11.982],[78.207,11.908],[78.034,11.804],[77.885,11.679],[77.762,11.532],[77.674,11.382],[77.757,11.06],
    [77.595,11.175],[77.674,11.382],[77.608,11.531],[77.525,11.662],[77.425,11.773],[77.312,11.865],[77.073,11.98],[76.826,12.031],
    [76.559,12.039],[76.328,12.007],[76.086,11.923],[75.9,11.81],[75.718,11.636],[75.561,11.387],[75.571,11.269],[75.503,11.243],
    [75.561,11.385],[75.51,11.959],[74.86,11.959],[74.892,11.673],[74.915,11.094],[74.915,8.548],[42.28,8.549],[42.28,10.478],
    [42.294,10.699],[42.325,10.859],[42.374,11.002],[42.441,11.13],[42.527,11.242],[42.629,11.334],[42.84,11.443],[42.98,11.476],
    [43.133,11.487],[43.37,11.454],[43.531,11.372],[43.604,11.303],[43.663,11.217],[43.737,11.021],[43.766,10.846],[43.776,10.641],
    [43.776,8.549],[44.459,8.549],[44.459,10.478],[44.473,10.699],[44.504,10.859],[44.553,11.002],[44.62,11.13],[44.781,11.313],
    [44.893,11.389],[45.017,11.443],[45.155,11.476],[45.305,11.486],[45.519,11.462],[45.62,11.425],[45.706,11.372],[45.777,11.303],
    [45.836,11.217],[45.917,10.988],[45.948,10.684],[45.948,8.549],[46.632,8.549],[46.632,10.667],[46.62,10.93],[46.597,11.108],
    [46.546,11.32],[46.472,11.505],[46.375,11.661],[46.256,11.792],[46.151,11.872],[46.034,11.937],[45.858,11.999],[45.659,12.034],
    [45.45,12.041],[45.278,12.027],[45.077,11.982],[44.889,11.908],[44.716,11.804],[44.567,11.679],[44.444,11.532],[44.356,11.382],
    [44.439,11.06],[44.276,11.175],[44.356,11.382],[44.29,11.531],[44.206,11.662],[44.134,11.747],[43.994,11.865],[43.755,11.98],
    [43.508,12.031],[43.241,12.039],[43.01,12.007],[42.767,11.923],[42.582,11.81],[42.4,11.636],[42.242,11.385],[42.253,11.269],
    [42.185,11.243],[42.242,11.385],[42.192,11.959],[41.542,11.959],[41.577,11.625],[41.595,11.189],[41.597,8.548],[110.979,8.55],
    [110.979,10.477],[110.998,10.676],[111.056,10.887],[111.131,11.041],[111.232,11.174],[111.359,11.284],[111.512,11.37],[111.697,11.422],
    [111.913,11.44],[112.121,11.423],[112.313,11.372],[112.327,11.995],[112.084,12.038],[111.81,12.026],[111.558,11.958],[111.323,11.833],
    [111.125,11.653],[110.998,11.456],[110.95,11.344],[110.973,11.1],[110.892,11.134],[110.95,11.344],[110.892,11.959],[110.242,11.959],
    [110.274,11.673],[110.296,11.165],[110.297,8.548],[82.29,8.501],[82.505,8.52],[82.703,8.566],[82.884,8.639],[83.079,8.763],
    [83.242,8.925],[83.375,9.133],[83.375,9.38],[83.456,9.346],[83.375,9.133],[83.375,8.548],[84.052,8.548],[84.052,11.959],
    [83.375,11.959],[83.375,11.407],[83.456,11.194],[83.375,11.14],[83.375,11.407],[83.243,11.614],[83.109,11.748],[82.918,11.879],
    [82.74,11.96],[82.505,12.02],[82.29,12.04],[82.07,12.032],[81.863,11.995],[81.669,11.931],[81.488,11.839],[81.323,11.72],
    [81.178,11.579],[81.052,11.415],[80.944,11.228],[80.842,10.98],[80.783,10.754],[80.747,10.513],[80.735,10.254],[80.747,9.995],
    [80.781,9.753],[80.838,9.528],[80.918,9.32],[81.022,9.134],[81.145,8.971],[81.286,8.83],[81.446,8.711],[81.625,8.619],
    [81.818,8.553],[82.068,8.509],[82.407,9.042],[82.186,9.062],[81.991,9.12],[81.821,9.217],[81.676,9.354],[81.564,9.529],
    [81.483,9.738],[81.435,9.979],[81.419,10.254],[81.435,10.529],[81.483,10.771],[81.564,10.982],[81.676,11.161],[81.821,11.306],
    [81.991,11.409],[82.186,11.472],[82.407,11.492],[82.624,11.472],[82.815,11.413],[82.979,11.313],[83.118,11.174],[83.23,10.998],
    [83.311,10.789],[83.352,10.596],[83.375,10.326],[83.365,10.043],[83.323,9.792],[83.249,9.576],[83.143,9.393],[83.009,9.246],
    [82.815,9.122],[82.624,9.062],[48.971,8.501],[49.227,8.527],[49.422,8.578],[49.599,8.657],[49.761,8.763],[49.924,8.925],
    [50.057,9.133],[50.057,9.38],[50.138,9.346],[50.057,9.133],[50.057,8.548],[50.733,8.548],[50.733,11.959],[50.057,11.959],
    [50.057,11.407],[50.138,11.194],[50.057,11.14],[50.057,11.407],[49.948,11.584],[49.791,11.748],[49.599,11.879],[49.422,11.96],
    [49.227,12.013],[49.016,12.038],[48.752,12.032],[48.545,11.995],[48.351,11.931],[48.169,11.839],[48.005,11.72],[47.86,11.579],
    [47.757,11.449],[47.626,11.228],[47.538,11.022],[47.464,10.754],[47.429,10.513],[47.417,10.254],[47.428,9.995],[47.472,9.706],
    [47.534,9.485],[47.619,9.281],[47.727,9.1],[47.853,8.941],[47.998,8.804],[48.163,8.69],[48.345,8.604],[48.54,8.543],
    [48.749,8.509],[49.089,9.042],[48.868,9.062],[48.673,9.12],[48.503,9.217],[48.358,9.354],[48.245,9.529],[48.165,9.738],
    [48.124,9.928],[48.101,10.196],[48.111,10.476],[48.165,10.771],[48.245,10.982],[48.358,11.161],[48.503,11.306],[48.673,11.409],
    [48.868,11.472],[49.089,11.492],[49.306,11.472],[49.497,11.413],[49.691,11.289],[49.825,11.142],[49.931,10.959],[50.005,10.743],
    [50.041,10.545],[50.057,10.267],[50.041,9.99],[50.005,9.792],[49.931,9.576],[49.825,9.393],[49.691,9.246],[49.497,9.122],
    [49.306,9.062],[85.73,8.548],[85.73,10.536],[85.746,10.706],[85.782,10.862],[85.838,11.003],[85.915,11.13],[86.013,11.241],
    [86.099,11.312],[86.226,11.388],[86.367,11.442],[86.522,11.475],[86.69,11.486],[86.952,11.453],[87.061,11.412],[87.154,11.356],
    [87.281,11.216],[87.334,11.111],[87.372,10.987],[87.408,10.683],[87.408,8.548],[88.092,8.548],[88.092,10.667],[88.064,11.048],
    [88.015,11.268],[87.896,11.546],[87.721,11.762],[87.574,11.872],[87.308,11.985],[86.986,12.037],[86.659,12.027],[86.389,11.965],
    [86.142,11.851],[85.929,11.691],[85.804,11.548],[85.72,11.416],[85.694,11.365],[85.702,11.269],[85.635,11.228],[85.694,11.365],
    [85.641,11.959],[84.992,11.959],[85.025,11.648],[85.046,11.117],[85.047,8.548],[52.411,8.548],[52.412,10.536],[52.427,10.706],
    [52.463,10.862],[52.52,11.003],[52.597,11.13],[52.695,11.241],[52.811,11.333],[53.048,11.442],[53.203,11.475],[53.372,11.486],
    [53.634,11.453],[53.743,11.412],[53.836,11.356],[53.963,11.216],[54.054,10.987],[54.079,10.845],[54.09,10.639],[54.09,8.548],
    [54.773,8.548],[54.773,10.667],[54.746,11.048],[54.697,11.268],[54.577,11.546],[54.403,11.762],[54.256,11.872],[53.989,11.985],
    [53.668,12.037],[53.341,12.027],[53.071,11.965],[52.824,11.851],[52.611,11.691],[52.509,11.579],[52.402,11.416],[52.376,11.365],
    [52.384,11.269],[52.317,11.228],[52.376,11.365],[52.323,11.959],[51.674,11.959],[51.707,11.648],[51.727,11.165],[51.728,8.548],
    [97.556,8.501],[97.882,8.529],[98.237,8.616],[98.559,8.758],[98.819,8.941],[98.609,9.427],[98.41,9.287],[98.202,9.178],
    [97.986,9.102],[97.791,9.061],[97.562,9.042],[97.329,9.054],[97.146,9.091],[96.946,9.173],[96.842,9.241],[96.721,9.353],
    [96.621,9.493],[96.543,9.659],[96.477,9.904],[96.444,10.24],[96.37,10.24],[96.375,10.646],[96.468,10.646],[96.444,10.24],
    [98.88,10.24],[98.869,10.609],[98.815,10.932],[98.698,11.255],[98.532,11.53],[98.346,11.724],[98.122,11.876],[97.866,11.979],
    [97.533,12.036],[97.211,12.031],[96.904,11.973],[96.589,11.839],[96.315,11.639],[96.092,11.383],[95.938,11.113],[95.835,10.809],
    [95.778,10.422],[95.787,10.002],[95.849,9.663],[95.963,9.36],[96.126,9.097],[96.333,8.88],[96.586,8.71],[96.879,8.589],
    [97.208,8.519],[98.284,10.456],[98.274,10.646],[96.468,10.646],[96.521,10.869],[96.588,11.032],[96.7,11.207],[96.841,11.349],
    [96.972,11.434],[97.157,11.503],[97.322,11.529],[97.536,11.526],[97.689,11.497],[97.855,11.427],[97.97,11.346],[98.089,11.211],
    [98.209,10.967],[98.274,10.646],[98.48,10.646],[98.284,10.402],[108.195,8.501],[108.521,8.529],[108.876,8.616],[109.198,8.758],
    [109.458,8.941],[109.247,9.427],[109.048,9.287],[108.867,9.19],[108.651,9.11],[108.429,9.061],[108.2,9.042],[107.968,9.054],
    [107.742,9.105],[107.585,9.173],[107.48,9.241],[107.359,9.353],[107.259,9.493],[107.199,9.615],[107.116,9.904],[107.083,10.24],
    [107.008,10.24],[107.014,10.646],[107.107,10.646],[107.084,10.426],[107.083,10.24],[109.519,10.24],[109.508,10.609],[109.453,10.932],
    [109.354,11.217],[109.194,11.499],[108.985,11.724],[108.761,11.876],[108.465,11.989],[108.172,12.036],[107.849,12.031],[107.543,11.973],
    [107.228,11.839],[106.954,11.639],[106.73,11.383],[106.559,11.071],[106.463,10.763],[106.417,10.422],[106.426,10.002],[106.488,9.663],
    [106.602,9.36],[106.765,9.097],[106.972,8.88],[107.225,8.71],[107.518,8.589],[107.847,8.519],[108.922,10.456],[108.912,10.646],
    [107.107,10.646],[107.146,10.825],[107.226,11.032],[107.339,11.207],[107.48,11.349],[107.61,11.434],[107.795,11.503],[107.961,11.529],
    [108.175,11.526],[108.327,11.497],[108.494,11.427],[108.608,11.346],[108.728,11.211],[108.847,10.967],[108.912,10.646],[109.119,10.646],
    [108.922,10.402],[61.531,8.501],[61.861,8.535],[62.2,8.639],[62.498,8.811],[62.629,8.919],[62.745,9.04],[62.848,9.176],
    [62.936,9.326],[63.057,9.624],[63.133,10.009],[63.144,10.379],[63.103,10.728],[62.994,11.085],[62.848,11.36],[62.629,11.621],
    [62.354,11.824],[62.078,11.949],[61.77,12.021],[61.381,12.038],[61.005,11.986],[60.711,11.884],[60.452,11.73],[60.208,11.498],
    [60.019,11.208],[59.889,10.867],[59.828,10.533],[59.82,10.113],[59.877,9.716],[59.98,9.408],[60.131,9.141],[60.323,8.919],
    [60.594,8.717],[60.875,8.592],[61.188,8.52],[61.434,9.043],[61.216,9.07],[60.99,9.154],[60.832,9.267],[60.702,9.419],
    [60.605,9.608],[60.54,9.834],[60.505,10.098],[60.502,10.389],[60.531,10.652],[60.592,10.881],[60.685,11.074],[60.811,11.235],
    [60.965,11.358],[61.106,11.428],[61.305,11.479],[61.526,11.491],[61.738,11.463],[61.924,11.396],[62.112,11.262],[62.24,11.109],
    [62.34,10.922],[62.407,10.701],[62.443,10.444],[62.446,10.155],[62.417,9.884],[62.371,9.694],[62.284,9.49],[62.166,9.323],
    [62.022,9.195],[61.853,9.105],[61.656,9.055],[72.214,8.501],[72.409,8.519],[72.592,8.562],[72.763,8.631],[72.922,8.724],
    [73.063,8.843],[73.183,8.984],[73.264,9.116],[73.264,9.273],[73.345,9.299],[73.264,9.116],[73.264,8.548],[73.927,8.548],
    [73.927,11.959],[73.243,11.959],[73.243,10],[73.227,9.832],[73.191,9.678],[73.135,9.538],[73.058,9.412],[72.961,9.3],
    [72.851,9.208],[72.728,9.138],[72.592,9.089],[72.323,9.056],[72.065,9.087],[71.958,9.127],[71.866,9.181],[71.741,9.318],
    [71.653,9.541],[71.619,9.875],[71.619,11.959],[70.936,11.959],[70.936,9.8],[70.974,9.431],[71.048,9.169],[71.135,8.991],
    [71.217,8.875],[71.312,8.775],[71.461,8.667],[71.634,8.585],[71.78,8.542],[71.996,8.508],[38.896,8.501],[39.091,8.519],
    [39.274,8.562],[39.445,8.631],[39.604,8.724],[39.745,8.843],[39.842,8.954],[39.945,9.115],[39.945,9.273],[40.026,9.299],
    [39.945,9.116],[39.945,8.548],[40.609,8.548],[40.609,11.959],[39.925,11.959],[39.924,10],[39.909,9.832],[39.873,9.678],
    [39.816,9.538],[39.739,9.412],[39.642,9.3],[39.533,9.208],[39.41,9.138],[39.274,9.089],[39.005,9.056],[38.747,9.087],
    [38.569,9.166],[38.488,9.233],[38.423,9.318],[38.335,9.541],[38.301,9.833],[38.301,11.959],[37.617,11.959],[37.62,9.735],
    [37.655,9.431],[37.729,9.169],[37.816,8.991],[37.898,8.875],[38.029,8.745],[38.143,8.667],[38.27,8.603],[38.462,8.542],
    [38.678,8.508],[112.923,7.012],[113.367,7.117],[113.587,7.202],[113.735,7.277],[113.901,7.387],[114.055,7.52],[114.2,7.673],
    [114.336,7.856],[114.443,8.034],[114.561,8.278],[116.152,11.959],[115.468,11.959],[114.379,9.318],[114.466,9.103],[114.141,8.352],
    [114.023,8.626],[114.128,8.866],[114.29,9.103],[114.379,9.318],[113.302,11.959],[112.592,11.959],[114.023,8.626],[113.822,8.183],
    [113.723,8.033],[113.61,7.909],[113.457,7.793],[113.253,7.689],[113.034,7.607],[112.774,7.54],[58.882,8.5],[59.181,8.527],
    [59.376,8.575],[59.376,9.13],[59.21,9.09],[59.064,9.076],[58.922,9.08],[58.789,9.106],[58.694,9.143],[58.614,9.2],
    [58.548,9.275],[58.489,9.387],[58.46,9.495],[58.442,9.694],[58.442,11.431],[57.758,11.431],[57.758,11.959],[57.095,11.959],
    [57.095,11.431],[57.758,11.431],[57.761,9.552],[57.805,9.249],[57.901,8.995],[58.049,8.791],[58.177,8.687],[58.285,8.623],
    [58.444,8.559],[58.576,8.527],[102.02,11.959],[101.337,11.959],[101.337,8.548],[102.02,8.548],[106.121,11.952],[105.438,11.952],
    [104.349,9.317],[104.436,9.103],[104.26,9.103],[104.349,9.317],[103.272,11.952],[102.562,11.952],[104.023,8.548],[104.639,8.548],
    [17.355,-8.791],[17.912,-8.759],[18.459,-8.684],[18.888,-8.591],[19.414,-8.435],[19.92,-8.239],[20.396,-8.011],[20.842,-7.748],
    [21.259,-7.453],[20.128,-5.638],[20.02,-5.495],[19.905,-5.392],[19.807,-5.34],[19.705,-5.314],[19.597,-5.313],[19.479,-5.335],
    [19.259,-5.418],[18.703,-5.709],[18.387,-5.797],[18.2,-5.815],[18.018,-5.813],[17.697,-5.755],[17.506,-5.677],[17.335,-5.569],
    [17.183,-5.43],[17.084,-5.298],[16.976,-5.102],[16.915,-4.939],[16.858,-4.701],[16.829,-4.439],[16.826,3.972],[20.842,3.972],
    [20.842,6.59],[16.826,6.59],[16.826,11.38],[14.892,11.38],[14.691,11.366],[14.465,11.303],[14.286,11.191],[14.155,11.028],
    [14.089,10.874],[13.285,6.62],[10.816,6.203],[10.824,4.569],[10.868,4.381],[10.966,4.209],[11.111,4.086],[11.306,4],
    [11.53,3.972],[13.077,3.972],[13.077,-4.537],[13.088,-4.927],[13.144,-5.48],[13.248,-5.994],[13.401,-6.469],[13.53,-6.764],
    [13.762,-7.174],[13.945,-7.426],[14.148,-7.661],[14.498,-7.975],[14.754,-8.156],[15.028,-8.314],[15.319,-8.45],[15.629,-8.563],
    [16.127,-8.69],[16.664,-8.766],[-115.704,8.675],[-115.587,8.748],[-115.488,8.889],[-115.448,8.98],[-115.393,9.193],[-115.373,9.43],
    [-115.393,9.666],[-115.448,9.879],[-115.488,9.97],[-115.587,10.111],[-115.644,10.157],[-115.765,10.194],[-115.826,10.185],[-115.943,10.111],
    [-115.995,10.048],[-116.082,9.879],[-116.137,9.666],[-116.152,9.549],[-116.152,9.31],[-116.137,9.193],[-116.082,8.98],[-115.995,8.811],
    [-115.886,8.703],[-115.826,8.675],[0.492,-5.618],[0.819,-5.549],[1.206,-8.554],[3.527,-8.554],[3.914,-5.549],[4.241,-5.618],
    [4.241,-8.554],[6.472,-8.554],[6.47,-6.747],[6.424,-6.495],[6.32,-6.295],[6.117,-6.106],[5.974,-6.025],[5.805,-5.958],
    [4.241,-5.618],[4.241,0.967],[4.476,1.42],[4.666,1.731],[4.866,2.016],[5.149,2.356],[5.451,2.651],[5.691,2.843],
    [5.944,3.007],[6.212,3.143],[6.494,3.25],[6.691,3.307],[6.998,3.367],[7.32,3.4],[7.628,3.406],[7.989,3.384],
    [9.164,3.228],[9.433,3.26],[9.536,3.3],[9.617,3.356],[9.708,3.473],[9.762,3.627],[10.251,6.501],[9.946,6.672],
    [9.603,6.805],[9.091,6.944],[8.681,6.997],[8.27,7.004],[7.738,6.956],[7.354,6.878],[6.86,6.717],[6.504,6.555],
    [6.047,6.281],[5.725,6.036],[5.315,5.665],[4.925,5.244],[4.645,4.895],[4.375,4.518],[4.033,3.972],[3.805,5.885],
    [3.744,6.104],[3.664,6.286],[3.586,6.405],[3.475,6.524],[3.369,6.605],[3.269,6.653],[3.108,6.701],[2.916,6.729],
    [1.206,6.739],[0.819,3.734],[0.492,3.803],[0.492,6.739],[-1.739,6.739],[-1.735,4.893],[-1.687,4.649],[-1.589,4.455],
    [-1.531,4.388],[-1.401,4.292],[-1.248,4.21],[-1.074,4.143],[0.492,3.803],[0.492,-5.618],[-1.074,-5.958],[-1.248,-6.025],
    [-1.401,-6.106],[-1.531,-6.203],[-1.589,-6.27],[-1.687,-6.464],[-1.735,-6.708],[-1.739,-8.554],[0.492,-8.554],[53.133,-8.79],
    [53.684,-8.767],[54.381,-8.692],[55.036,-8.567],[55.499,-8.44],[55.937,-8.285],[56.352,-8.1],[56.862,-7.81],[57.211,-7.567],
    [57.634,-7.21],[57.918,-6.917],[58.253,-6.494],[58.47,-6.152],[58.708,-5.671],[58.848,-5.292],[58.982,-4.761],[59.043,-4.344],
    [59.073,-3.764],[59.052,-3.293],[58.992,-2.859],[58.859,-2.366],[58.707,-2.012],[58.515,-1.694],[58.231,-1.333],[57.903,-1.009],
    [57.607,-0.777],[57.284,-0.569],[56.685,-0.233],[56.145,0.022],[55.675,0.21],[55.228,0.366],[53.456,0.939],[53.051,1.1],
    [52.683,1.272],[52.29,1.494],[52.065,1.663],[51.886,1.857],[51.73,2.128],[51.672,2.308],[51.636,2.565],[51.645,2.829],
    [51.678,3.014],[51.731,3.186],[51.828,3.385],[51.933,3.531],[52.102,3.697],[52.302,3.843],[52.531,3.972],[52.789,4.081],
    [53.07,4.167],[53.308,4.217],[53.623,4.256],[53.955,4.269],[54.248,4.261],[54.601,4.227],[54.938,4.167],[55.853,3.905],
    [56.068,2.633],[56.108,2.484],[56.187,2.283],[56.287,2.109],[56.387,1.985],[56.509,1.887],[56.69,1.808],[56.909,1.773],
    [58.359,1.77],[58.359,3.942],[56.484,3.704],[55.853,3.905],[55.711,4.745],[58.359,4.091],[58.359,5.816],[57.28,6.255],
    [56.079,6.654],[55.411,6.826],[54.706,6.933],[54.09,6.973],[53.495,6.971],[52.839,6.923],[52.215,6.828],[51.625,6.685],
    [51.068,6.495],[50.675,6.321],[50.196,6.054],[49.759,5.75],[49.365,5.407],[49.014,5.026],[48.709,4.608],[48.466,4.16],
    [48.322,3.806],[48.179,3.313],[48.093,2.792],[48.066,2.385],[48.085,1.774],[48.167,1.227],[48.278,0.824],[48.43,0.452],
    [48.622,0.111],[48.906,-0.277],[49.165,-0.558],[49.453,-0.813],[49.854,-1.094],[50.381,-1.389],[50.846,-1.614],[51.234,-1.781],
    [51.739,-1.972],[53.901,-2.687],[54.35,-2.878],[54.679,-3.059],[55.124,-3.382],[55.329,-3.624],[55.418,-3.791],[55.481,-3.974],
    [55.519,-4.173],[55.532,-4.388],[55.518,-4.623],[55.476,-4.844],[55.406,-5.051],[55.307,-5.245],[55.181,-5.426],[55.026,-5.593],
    [54.843,-5.747],[54.633,-5.879],[54.394,-5.989],[54.219,-6.05],[53.933,-6.122],[53.619,-6.172],[53.033,-6.203],[52.238,-6.165],
    [51.756,-6.103],[51.285,-6.01],[50.92,-5.911],[50.541,-5.781],[50.326,-4.507],[50.274,-4.323],[50.192,-4.127],[50.107,-3.984],
    [49.99,-3.837],[49.897,-3.761],[49.718,-3.683],[49.49,-3.647],[48.035,-3.645],[48.035,-5.459],[49.82,-5.4],[49.985,-5.518],
    [50.139,-5.605],[50.541,-5.781],[50.683,-6.62],[48.035,-5.965],[48.035,-7.988],[48.653,-8.177],[49.331,-8.349],[50.067,-8.505],
    [50.718,-8.62],[51.373,-8.706],[51.897,-8.753],[52.551,-8.786],[39.847,-8.791],[40.752,-8.743],[41.656,-8.62],[42.111,-8.529],
    [42.568,-8.414],[42.905,-8.311],[43.345,-8.15],[43.776,-7.963],[44.093,-7.806],[44.512,-7.573],[44.914,-7.311],[45.201,-7.096],
    [45.476,-6.865],[45.824,-6.531],[46.071,-6.263],[44.887,-4.803],[44.765,-4.705],[44.666,-4.649],[44.523,-4.596],[44.368,-4.57],
    [44.2,-4.57],[44.061,-4.589],[43.747,-4.675],[43.448,-4.795],[42.464,-5.251],[41.588,-5.61],[41.106,-5.767],[40.704,-5.853],
    [40.383,-5.893],[40.061,-5.906],[39.723,-5.895],[39.397,-5.864],[39.085,-5.812],[38.786,-5.739],[38.5,-5.645],[38.226,-5.531],
    [37.966,-5.395],[37.719,-5.239],[37.486,-5.062],[37.265,-4.864],[37.065,-4.646],[36.88,-4.406],[36.634,-4.008],[36.49,-3.716],
    [36.362,-3.404],[36.201,-2.896],[36.041,-2.147],[35.958,-1.616],[35.956,-1.383],[45.327,-1.383],[45.584,-1.365],[45.789,-1.309],
    [45.915,-1.238],[46.026,-1.115],[46.083,-0.977],[46.137,-0.748],[46.177,-0.395],[46.19,-0.035],[46.182,0.467],[46.138,1.078],
    [46.022,1.852],[45.838,2.578],[45.722,2.923],[45.588,3.256],[45.275,3.887],[44.911,4.463],[44.49,4.982],[44.136,5.333],
    [43.751,5.653],[43.187,6.029],[42.579,6.353],[41.933,6.612],[41.247,6.802],[40.521,6.923],[39.754,6.975],[39.121,6.967],
    [38.488,6.913],[38.08,6.853],[37.683,6.772],[37.296,6.671],[36.92,6.549],[36.376,6.329],[36.027,6.157],[35.688,5.965],
    [35.362,5.761],[35.051,5.543],[34.755,5.309],[34.474,5.061],[34.208,4.797],[33.956,4.519],[33.72,4.226],[33.498,3.918],
    [33.194,3.428],[32.844,2.739],[32.696,2.382],[32.567,2.016],[32.456,1.641],[32.364,1.257],[32.29,0.865],[32.235,0.463],
    [32.18,-0.367],[32.187,-1.062],[32.26,-1.993],[32.364,-2.661],[32.456,-3.093],[32.567,-3.513],[32.696,-3.922],[32.844,-4.319],
    [33.1,-4.894],[33.297,-5.255],[33.51,-5.6],[33.738,-5.929],[33.98,-6.241],[34.372,-6.68],[34.652,-6.953],[34.946,-7.209],
    [35.256,-7.45],[35.58,-7.674],[36.093,-7.972],[36.45,-8.144],[36.819,-8.296],[37.394,-8.486],[37.793,-8.587],[38.203,-8.668],
    [38.626,-8.728],[39.06,-8.769],[36.015,0.848],[36.101,1.33],[36.175,1.633],[36.31,2.057],[36.417,2.321],[36.601,2.687],
    [36.74,2.912],[36.974,3.22],[37.146,3.407],[37.437,3.654],[37.648,3.797],[37.988,3.978],[38.232,4.076],[38.621,4.19],
    [38.897,4.243],[39.336,4.29],[39.645,4.299],[39.953,4.289],[40.385,4.238],[40.783,4.142],[41.028,4.054],[41.259,3.946],
    [41.575,3.747],[41.767,3.59],[41.943,3.413],[42.178,3.116],[42.377,2.795],[42.489,2.568],[42.628,2.209],[42.7,1.957],
    [42.778,1.56],[42.82,1.14],[42.828,0.848],[-68.978,-10.937],[-68.561,-10.844],[-68.204,-13.582],[-66.389,-13.582],[-66.032,-10.844],
    [-65.616,-10.937],[-65.616,-13.582],[-63.414,-13.582],[-63.419,-11.96],[-63.466,-11.744],[-63.516,-11.637],[-63.583,-11.542],[-63.746,-11.403],
    [-63.991,-11.298],[-65.616,-10.937],[-65.616,-7.155],[-65.154,-7.587],[-64.828,-7.84],[-64.574,-8.01],[-64.042,-8.303],[-63.762,-8.424],
    [-63.465,-8.528],[-63.15,-8.612],[-62.818,-8.677],[-62.227,-8.745],[-61.515,-8.759],[-61.116,-8.738],[-60.729,-8.697],[-60.354,-8.634],
    [-59.991,-8.551],[-59.469,-8.387],[-59.136,-8.252],[-58.815,-8.095],[-58.355,-7.822],[-57.923,-7.499],[-57.395,-7.014],[-56.921,-6.471],
    [-56.502,-5.871],[-56.138,-5.214],[-55.898,-4.682],[-55.754,-4.311],[-55.513,-3.543],[-55.336,-2.742],[-55.272,-2.329],[-55.205,-1.694],
    [-55.173,-0.818],[-55.188,-0.135],[-55.214,0.305],[-55.306,1.15],[-55.45,1.947],[-55.646,2.697],[-55.764,3.054],[-55.965,3.571],
    [-56.277,4.212],[-56.638,4.79],[-57.05,5.306],[-57.512,5.761],[-57.888,6.061],[-58.149,6.238],[-58.562,6.466],[-59.001,6.65],
    [-59.465,6.79],[-59.954,6.886],[-60.469,6.937],[-61.138,6.94],[-61.74,6.885],[-62.173,6.808],[-62.59,6.701],[-63.12,6.509],
    [-63.5,6.329],[-63.982,6.048],[-64.444,5.733],[-64.883,5.384],[-65.302,5.002],[-65.794,4.478],[-66.062,6.025],[-66.103,6.143],
    [-66.183,6.298],[-66.325,6.46],[-66.508,6.573],[-66.671,6.624],[-66.793,6.643],[-68.204,6.649],[-68.561,3.912],[-68.978,3.998],
    [-68.978,6.649],[-71.179,6.649],[-71.175,5.028],[-71.125,4.784],[-71.079,4.68],[-71.001,4.567],[-70.783,4.424],[-70.506,4.318],
    [-68.978,3.998],[-68.978,-10.937],[-70.605,-11.298],[-70.811,-11.375],[-71.001,-11.499],[-71.079,-11.612],[-71.125,-11.716],[-71.175,-11.96],
    [-71.179,-13.582],[-68.978,-13.582],[-62.584,-6.232],[-63.032,-6.203],[-63.462,-6.134],[-63.872,-6.023],[-64.265,-5.869],[-64.641,-5.649],
    [-64.932,-5.43],[-65.281,-5.102],[-65.616,-4.716],[-65.616,2.306],[-65.162,2.852],[-64.771,3.242],[-64.287,3.631],[-63.863,3.889],
    [-63.391,4.085],[-62.875,4.218],[-62.314,4.288],[-61.956,4.299],[-61.626,4.286],[-61.164,4.217],[-60.879,4.139],[-60.484,3.972],
    [-60.243,3.828],[-59.915,3.563],[-59.718,3.353],[-59.457,2.99],[-59.226,2.571],[-59.033,2.097],[-58.924,1.752],[-58.833,1.383],
    [-58.726,0.785],[-58.658,0.134],[-58.626,-0.571],[-58.629,-1.164],[-58.664,-1.823],[-58.715,-2.29],[-58.813,-2.874],[-58.947,-3.415],
    [-59.071,-3.793],[-59.214,-4.138],[-59.376,-4.456],[-59.557,-4.75],[-59.827,-5.102],[-60.051,-5.336],[-60.38,-5.608],[-60.731,-5.833],
    [-61.017,-5.969],[-61.324,-6.077],[-61.765,-6.177],[-62.118,-6.219],[-45.929,-8.761],[-45.487,-8.747],[-44.931,-8.702],[-44.034,-8.569],
    [-43.578,-8.473],[-43.125,-8.354],[-42.363,-8.089],[-41.943,-7.904],[-41.533,-7.696],[-41.233,-7.522],[-40.947,-7.332],[-40.677,-7.125],
    [-40.421,-6.903],[-40.18,-6.665],[-39.881,-6.322],[-40.908,-5.02],[-41.018,-4.931],[-41.14,-4.865],[-41.382,-4.808],[-41.67,-4.827],
    [-41.973,-4.913],[-42.267,-5.033],[-43.258,-5.497],[-44.242,-5.914],[-44.742,-6.075],[-45.159,-6.159],[-45.409,-6.189],[-45.742,-6.203],
    [-46.115,-6.192],[-46.473,-6.157],[-46.815,-6.099],[-47.141,-6.018],[-47.453,-5.913],[-47.748,-5.785],[-48.029,-5.635],[-48.293,-5.461],
    [-48.543,-5.263],[-48.777,-5.043],[-49.095,-4.662],[-49.284,-4.383],[-49.455,-4.082],[-49.607,-3.761],[-49.741,-3.419],[-49.857,-3.056],
    [-49.954,-2.672],[-50.032,-2.267],[-50.092,-1.842],[-50.115,-1.621],[-50.115,-1.264],[-40.506,-1.264],[-40.275,-1.248],[-40.089,-1.198],
    [-39.973,-1.133],[-39.867,-1.023],[-39.81,-0.898],[-39.756,-0.692],[-39.716,-0.376],[-39.703,-0.056],[-39.711,0.437],[-39.754,1.047],
    [-39.871,1.816],[-40.054,2.536],[-40.236,3.042],[-40.377,3.365],[-40.535,3.674],[-40.883,4.265],[-41.283,4.798],[-41.735,5.274],
    [-42.24,5.693],[-42.797,6.054],[-43.245,6.286],[-43.879,6.535],[-44.553,6.719],[-45.268,6.835],[-46.023,6.885],[-46.647,6.878],
    [-47.065,6.848],[-47.473,6.799],[-48.064,6.689],[-48.445,6.59],[-48.815,6.473],[-49.175,6.335],[-49.523,6.178],[-50.026,5.906],
    [-50.346,5.702],[-50.651,5.483],[-50.941,5.25],[-51.216,5.001],[-51.477,4.738],[-51.722,4.46],[-51.953,4.167],[-52.168,3.859],
    [-52.464,3.369],[-52.803,2.68],[-53.07,1.96],[-53.267,1.207],[-53.392,0.42],[-53.445,-0.4],[-53.439,-1.098],[-53.392,-1.806],
    [-53.267,-2.706],[-53.178,-3.137],[-53.07,-3.556],[-52.946,-3.963],[-52.803,-4.356],[-52.555,-4.924],[-52.363,-5.284],[-52.156,-5.628],
    [-51.818,-6.113],[-51.574,-6.415],[-51.316,-6.701],[-51.042,-6.97],[-50.753,-7.222],[-50.45,-7.458],[-50.131,-7.677],[-49.622,-7.967],
    [-49.267,-8.133],[-48.901,-8.281],[-48.332,-8.465],[-47.939,-8.563],[-47.536,-8.642],[-47.122,-8.7],[-46.697,-8.74],[-50.056,0.788],
    [-49.996,1.132],[-49.879,1.618],[-49.732,2.069],[-49.554,2.485],[-49.419,2.744],[-49.19,3.102],[-48.93,3.425],[-48.736,3.621],
    [-48.525,3.798],[-48.18,4.026],[-47.802,4.21],[-47.531,4.309],[-47.246,4.387],[-46.789,4.468],[-46.466,4.498],[-46.129,4.507],
    [-45.809,4.497],[-45.505,4.464],[-45.078,4.376],[-44.813,4.29],[-44.563,4.183],[-44.217,3.983],[-44.006,3.822],[-43.718,3.541],
    [-43.46,3.222],[-43.239,2.88],[-43.114,2.638],[-42.96,2.254],[-42.88,1.983],[-42.793,1.556],[-42.757,1.258],[-42.737,0.788],
    [-80.023,-8.759],[-79.136,-8.702],[-78.507,-8.609],[-78.104,-8.524],[-77.715,-8.419],[-77.34,-8.295],[-76.979,-8.152],[-76.631,-7.991],
    [-76.297,-7.81],[-75.814,-7.498],[-75.512,-7.271],[-75.225,-7.028],[-74.954,-6.77],[-74.698,-6.496],[-74.458,-6.207],[-74.233,-5.902],
    [-74.023,-5.582],[-73.829,-5.246],[-73.648,-4.893],[-73.482,-4.524],[-73.335,-4.143],[-73.205,-3.75],[-73.046,-3.139],[-72.963,-2.716],
    [-72.899,-2.282],[-72.825,-1.378],[-72.825,-0.443],[-72.899,0.449],[-72.963,0.878],[-73.046,1.294],[-73.148,1.699],[-73.268,2.092],
    [-73.482,2.658],[-73.829,3.372],[-74.023,3.707],[-74.233,4.026],[-74.576,4.474],[-74.824,4.753],[-75.088,5.015],[-75.512,5.379],
    [-75.814,5.602],[-76.132,5.808],[-76.803,6.178],[-77.158,6.335],[-77.526,6.473],[-77.908,6.59],[-78.304,6.689],[-78.923,6.799],
    [-79.353,6.848],[-79.796,6.878],[-80.7,6.878],[-81.349,6.826],[-81.767,6.767],[-82.174,6.689],[-82.57,6.59],[-82.954,6.473],
    [-83.327,6.335],[-83.689,6.178],[-84.04,6.001],[-84.375,5.808],[-84.694,5.602],[-84.997,5.379],[-85.286,5.141],[-85.559,4.886],
    [-85.942,4.474],[-86.179,4.179],[-86.4,3.868],[-86.607,3.541],[-86.799,3.198],[-86.968,2.841],[-87.12,2.472],[-87.314,1.897],
    [-87.468,1.294],[-87.611,0.449],[-87.683,-0.443],[-87.683,-1.378],[-87.611,-2.282],[-87.511,-2.929],[-87.421,-3.346],[-87.314,-3.75],
    [-87.189,-4.143],[-87.047,-4.524],[-86.799,-5.073],[-86.607,-5.416],[-86.4,-5.744],[-86.179,-6.056],[-85.942,-6.353],[-85.691,-6.635],
    [-85.424,-6.901],[-85.143,-7.151],[-84.847,-7.386],[-84.375,-7.71],[-83.866,-7.991],[-83.51,-8.152],[-83.142,-8.295],[-82.763,-8.419],
    [-82.373,-8.524],[-81.972,-8.609],[-81.559,-8.676],[-80.7,-8.752],[-80.453,-6.2],[-80.837,-6.172],[-81.374,-6.08],[-81.864,-5.926],
    [-82.164,-5.789],[-82.444,-5.625],[-82.824,-5.327],[-83.158,-4.968],[-83.354,-4.692],[-83.612,-4.231],[-83.759,-3.897],[-83.887,-3.54],
    [-84.041,-2.963],[-84.12,-2.552],[-84.201,-1.893],[-84.238,-1.184],[-84.231,-0.449],[-84.189,0.167],[-84.114,0.743],[-84.006,1.277],
    [-83.864,1.772],[-83.73,2.122],[-83.516,2.552],[-83.266,2.938],[-83.055,3.197],[-82.743,3.504],[-82.395,3.765],[-82.11,3.929],
    [-81.7,4.104],[-81.253,4.229],[-80.895,4.29],[-80.517,4.323],[-79.991,4.323],[-79.493,4.273],[-79.034,4.173],[-78.714,4.065],
    [-78.322,3.877],[-77.964,3.643],[-77.635,3.369],[-77.345,3.048],[-77.152,2.776],[-76.929,2.371],[-76.786,2.036],[-76.582,1.433],
    [-76.457,0.905],[-76.368,0.334],[-76.325,-0.123],[-76.298,-0.769],[-76.306,-1.437],[-76.358,-2.142],[-76.417,-2.582],[-76.495,-2.999],
    [-76.65,-3.579],[-76.778,-3.936],[-77.006,-4.427],[-77.278,-4.864],[-77.48,-5.119],[-77.702,-5.346],[-77.946,-5.547],[-78.352,-5.798],
    [-78.65,-5.932],[-78.969,-6.039],[-79.487,-6.15],[-79.86,-6.19],[-13.313,-8.79],[-12.601,-8.738],[-12.063,-8.643],[-11.554,-8.5],
    [-11.073,-8.31],[-10.508,-8.011],[-9.862,-7.595],[-9.348,-7.203],[-8.761,-6.679],[-8.503,-7.936],[-8.456,-8.059],[-8.362,-8.218],
    [-8.195,-8.382],[-7.981,-8.492],[-7.719,-8.547],[-5.994,-8.554],[-5.607,-5.549],[-5.28,-5.618],[-5.28,-8.554],[-3.048,-8.554],
    [-3.051,-6.747],[-3.096,-6.495],[-3.201,-6.295],[-3.403,-6.106],[-3.547,-6.025],[-3.716,-5.958],[-5.28,-5.618],[-5.28,6.739],
    [-8.314,6.739],[-8.701,3.734],[-9.028,3.803],[-9.028,6.739],[-11.26,6.739],[-11.258,4.932],[-11.208,4.649],[-11.109,4.455],
    [-11.027,4.368],[-10.893,4.274],[-10.594,4.143],[-9.028,3.803],[-9.028,-4.329],[-9.48,-4.746],[-9.864,-5.048],[-10.256,-5.309],
    [-10.656,-5.53],[-11.071,-5.702],[-11.504,-5.821],[-11.864,-5.88],[-12.331,-5.906],[-12.816,-5.876],[-13.249,-5.787],[-13.63,-5.638],
    [-13.959,-5.43],[-14.235,-5.162],[-14.46,-4.827],[-14.635,-4.443],[-14.76,-4.009],[-14.835,-3.524],[-14.86,-2.99],[-14.86,6.739],
    [-17.924,6.739],[-18.281,3.734],[-18.638,3.808],[-18.638,6.739],[-20.87,6.739],[-20.867,4.932],[-20.822,4.68],[-20.717,4.48],
    [-20.608,4.368],[-20.476,4.274],[-20.325,4.195],[-20.156,4.131],[-18.638,3.808],[-18.638,-2.99],[-18.615,-3.653],[-18.543,-4.285],
    [-18.387,-5.031],[-18.209,-5.594],[-17.982,-6.122],[-17.852,-6.367],[-17.636,-6.717],[-17.393,-7.044],[-17.126,-7.348],[-16.833,-7.629],
    [-16.623,-7.804],[-16.288,-8.048],[-16.051,-8.189],[-15.546,-8.427],[-15.141,-8.567],[-14.858,-8.641],[-14.566,-8.7],[-14.107,-8.762],
    [-13.789,-8.784],[83.512,-6.158],[83.888,-6.08],[84.21,-8.554],[85.85,-8.554],[86.173,-6.08],[86.549,-6.158],[86.549,-8.554],
    [88.539,-8.554],[88.537,-7.093],[88.492,-6.873],[88.403,-6.724],[88.218,-6.556],[88.018,-6.465],[86.549,-6.158],[86.549,0.076],
    [86.764,0.526],[86.94,0.835],[87.192,1.206],[87.396,1.455],[87.686,1.748],[87.918,1.94],[88.164,2.109],[88.425,2.25],
    [88.7,2.361],[88.891,2.419],[89.19,2.482],[89.504,2.516],[89.759,2.522],[90.04,2.505],[90.815,2.379],[91.237,2.334],
    [91.46,2.363],[91.627,2.452],[91.709,2.56],[91.765,2.71],[92.141,4.968],[91.823,5.146],[91.451,5.29],[91.047,5.396],
    [90.656,5.444],[90.265,5.45],[89.767,5.404],[89.408,5.328],[88.951,5.172],[88.624,5.014],[88.31,4.821],[87.912,4.516],
    [87.536,4.168],[87.181,3.772],[86.929,3.444],[86.689,3.09],[86.388,2.576],[86.173,4.565],[86.124,4.737],[86.044,4.898],
    [85.938,5.014],[85.845,5.078],[85.661,5.145],[85.424,5.179],[84.21,5.184],[83.888,2.71],[83.512,2.788],[83.512,5.184],
    [81.522,5.184],[81.526,3.719],[81.58,3.474],[81.683,3.302],[81.88,3.173],[82.131,3.077],[83.512,2.788],[83.512,-6.158],
    [82.041,-6.465],[81.808,-6.571],[81.653,-6.706],[81.571,-6.85],[81.526,-7.063],[81.522,-8.554],[83.512,-8.554],[98.944,-13.445],
    [99.681,-13.406],[100.385,-13.316],[101.054,-13.174],[101.688,-12.98],[102.431,-12.673],[102.973,-12.389],[103.465,-12.068],[103.908,-11.711],
    [104.302,-11.318],[104.564,-10.999],[104.719,-10.779],[104.977,-10.325],[105.166,-9.851],[105.287,-9.358],[105.338,-8.846],[105.339,-8.59],
    [105.316,-8.233],[105.265,-7.903],[105.215,-7.697],[105.118,-7.412],[104.992,-7.152],[104.839,-6.92],[104.659,-6.713],[104.459,-6.526],
    [104.163,-6.302],[103.835,-6.108],[103.568,-5.983],[103.183,-5.842],[102.675,-5.701],[102.138,-5.583],[101.571,-5.49],[100.639,-5.393],
    [98.377,-5.27],[97.762,-5.203],[97.282,-5.106],[97.022,-5.024],[96.792,-4.924],[96.646,-4.83],[96.533,-4.718],[96.453,-4.589],
    [96.397,-4.403],[96.39,-4.226],[96.435,-4.017],[96.524,-3.842],[96.704,-3.612],[96.889,-3.442],[97.114,-3.285],[97.867,-3.419],
    [98.7,-3.446],[99.433,-3.412],[99.853,-3.36],[100.259,-3.283],[100.902,-3.102],[101.269,-2.961],[101.625,-2.796],[101.961,-2.611],
    [102.275,-2.405],[102.565,-2.179],[102.745,-2.016],[102.916,-1.845],[103.152,-1.57],[103.365,-1.275],[103.491,-1.069],[103.654,-0.745],
    [103.745,-0.52],[103.855,-0.168],[103.911,0.076],[103.968,0.456],[103.989,0.719],[103.995,1.081],[103.974,1.438],[103.94,1.7],
    [103.87,2.038],[103.8,2.285],[103.647,2.683],[105.028,2.907],[105.307,2.999],[105.488,3.125],[105.605,3.287],[105.659,3.492],
    [105.663,4.7],[101.792,4.7],[101.324,4.925],[100.823,5.11],[100.289,5.256],[99.726,5.358],[99.137,5.414],[98.55,5.424],
    [97.964,5.392],[97.4,5.317],[96.724,5.162],[96.083,4.94],[95.838,4.833],[95.494,4.654],[94.967,4.311],[94.502,3.911],
    [94.332,3.735],[94.096,3.454],[93.954,3.255],[93.771,2.943],[93.575,2.5],[93.465,2.148],[93.367,1.652],[93.331,1.26],
    [93.325,0.864],[93.347,0.497],[93.418,0.031],[93.503,-0.302],[93.613,-0.621],[93.751,-0.925],[93.915,-1.215],[94.17,-1.576],
    [94.385,-1.827],[94.704,-2.136],[94.967,-2.347],[95.251,-2.542],[95.555,-2.72],[95.313,-2.854],[95.014,-3.047],[94.744,-3.258],
    [94.501,-3.486],[94.287,-3.731],[94.103,-3.989],[93.958,-4.247],[93.852,-4.505],[93.773,-4.828],[93.755,-5.021],[93.757,-5.234],
    [93.805,-5.645],[93.851,-5.832],[93.935,-6.064],[94.076,-6.322],[94.344,-6.619],[94.61,-6.837],[94.964,-7.048],[94.651,-7.176],
    [94.359,-7.317],[94.088,-7.471],[93.838,-7.638],[93.608,-7.819],[93.398,-8.013],[93.152,-8.288],[92.999,-8.506],[92.874,-8.74],
    [92.777,-8.987],[92.707,-9.249],[92.666,-9.526],[92.652,-9.817],[92.669,-10.134],[92.719,-10.438],[92.804,-10.73],[92.97,-11.101],
    [93.133,-11.365],[93.331,-11.617],[93.566,-11.862],[93.925,-12.165],[94.226,-12.373],[94.553,-12.563],[94.906,-12.737],[95.419,-12.943],
    [95.834,-13.076],[96.269,-13.189],[96.725,-13.282],[97.201,-13.354],[97.869,-13.418],[98.393,-13.442],[98.578,-1.509],[98.342,-1.495],
    [98.009,-1.45],[97.702,-1.374],[97.42,-1.268],[97.163,-1.132],[97.006,-1.025],[96.792,-0.838],[96.605,-0.628],[96.449,-0.399],
    [96.361,-0.236],[96.256,0.023],[96.18,0.3],[96.135,0.596],[96.119,0.909],[96.134,1.23],[96.178,1.529],[96.25,1.809],
    [96.352,2.067],[96.482,2.305],[96.586,2.453],[96.765,2.657],[96.9,2.779],[97.128,2.939],[97.295,3.029],[97.571,3.14],
    [97.771,3.198],[98.095,3.261],[98.328,3.287],[98.957,3.295],[99.317,3.261],[99.54,3.223],[99.946,3.107],[100.129,3.029],
    [100.378,2.889],[100.527,2.779],[100.726,2.591],[100.842,2.453],[100.992,2.228],[101.113,1.983],[101.177,1.809],[101.229,1.625],
    [101.282,1.332],[101.306,0.803],[101.293,0.596],[101.247,0.3],[101.172,0.023],[101.105,-0.152],[100.93,-0.477],[100.822,-0.628],
    [100.636,-0.838],[100.352,-1.08],[100.016,-1.268],[99.629,-1.403],[99.191,-1.483],[98.952,-1.504],[98.701,-11.268],[98.088,-11.242],
    [97.614,-11.191],[97.09,-11.095],[96.628,-10.969],[96.295,-10.835],[96.006,-10.672],[95.76,-10.478],[95.561,-10.257],[95.468,-10.115],
    [95.394,-9.965],[95.339,-9.808],[95.303,-9.644],[95.29,-9.292],[95.336,-9.001],[95.431,-8.73],[95.613,-8.432],[95.859,-8.16],
    [96.198,-7.868],[96.472,-7.676],[96.711,-7.532],[97.292,-7.607],[97.981,-7.674],[100.291,-7.812],[101.044,-7.922],[101.328,-7.989],
    [101.593,-8.073],[101.838,-8.174],[102.065,-8.294],[102.212,-8.404],[102.332,-8.532],[102.45,-8.731],[102.531,-9.025],[102.54,-9.358],
    [102.501,-9.61],[102.398,-9.9],[102.272,-10.113],[102.108,-10.309],[101.863,-10.528],[101.635,-10.682],[101.307,-10.847],[101.012,-10.957],
    [100.514,-11.094],[100.151,-11.167],[99.664,-11.23],[99.248,-11.259],[73.531,-8.74],[74.333,-8.688],[74.902,-8.604],[75.617,-8.432],
    [75.956,-8.32],[76.282,-8.191],[76.596,-8.045],[76.898,-7.881],[77.473,-7.499],[77.867,-7.175],[78.343,-6.694],[78.763,-6.158],
    [78.953,-5.868],[79.128,-5.565],[79.442,-4.912],[79.692,-4.213],[79.875,-3.471],[79.992,-2.686],[80.042,-1.858],[80.035,-1.225],
    [79.992,-0.616],[79.875,0.158],[79.692,0.889],[79.442,1.577],[79.128,2.222],[78.86,2.671],[78.664,2.951],[78.453,3.218],
    [78.229,3.47],[77.991,3.707],[77.739,3.93],[77.473,4.138],[77.047,4.424],[76.441,4.758],[76.12,4.9],[75.788,5.024],
    [75.442,5.13],[75.085,5.219],[74.525,5.319],[73.736,5.39],[72.919,5.39],[72.333,5.343],[71.588,5.219],[71.23,5.13],
    [70.883,5.024],[70.546,4.9],[70.219,4.758],[69.599,4.424],[69.172,4.138],[68.651,3.707],[68.41,3.47],[68.183,3.218],
    [67.769,2.671],[67.409,2.065],[67.118,1.409],[66.943,0.889],[66.804,0.345],[66.675,-0.419],[66.61,-1.225],[66.61,-2.069],
    [66.675,-2.887],[66.804,-3.661],[66.997,-4.392],[67.185,-4.912],[67.409,-5.408],[67.769,-6.015],[68.183,-6.565],[68.651,-7.06],
    [69.172,-7.499],[69.599,-7.791],[70.059,-8.045],[70.713,-8.32],[71.23,-8.482],[71.955,-8.636],[72.722,-8.722],[73.143,-6.427],
    [72.629,-6.38],[72.311,-6.319],[71.868,-6.179],[71.597,-6.056],[71.344,-5.907],[71,-5.638],[70.699,-5.314],[70.521,-5.064],
    [70.288,-4.648],[70.155,-4.346],[70.04,-4.023],[69.9,-3.502],[69.829,-3.13],[69.756,-2.535],[69.723,-1.895],[69.729,-1.23],
    [69.767,-0.674],[69.835,-0.154],[69.932,0.33],[70.06,0.776],[70.227,1.193],[70.375,1.481],[70.601,1.83],[70.792,2.064],
    [71.074,2.341],[71.388,2.577],[71.645,2.725],[72.016,2.883],[72.316,2.972],[72.743,3.051],[73.085,3.081],[73.561,3.081],
    [74.01,3.036],[74.325,2.972],[74.714,2.848],[75.069,2.679],[75.392,2.467],[75.689,2.22],[75.889,2.006],[76.125,1.683],
    [76.28,1.413],[76.456,1.015],[76.64,0.47],[76.753,-0.007],[76.817,-0.39],[76.873,-0.936],[76.897,-1.52],[76.89,-2.123],
    [76.843,-2.76],[76.79,-3.158],[76.677,-3.715],[76.579,-4.059],[76.464,-4.381],[76.257,-4.825],[76.098,-5.094],[75.83,-5.45],
    [75.521,-5.749],[75.291,-5.919],[75.041,-6.064],[74.631,-6.236],[74.177,-6.354],[73.85,-6.403],[73.503,-6.427],[62.946,-8.767],
    [63.328,-8.718],[63.68,-8.598],[64.001,-8.407],[64.292,-8.147],[64.525,-7.844],[64.687,-7.51],[64.779,-7.146],[64.8,-6.756],
    [64.75,-6.385],[64.63,-6.041],[64.44,-5.723],[64.18,-5.434],[63.876,-5.201],[63.542,-5.039],[63.179,-4.947],[62.788,-4.926],
    [62.417,-4.975],[62.073,-5.095],[61.756,-5.286],[61.466,-5.546],[61.234,-5.847],[61.071,-6.175],[60.979,-6.53],[60.958,-6.913],
    [61.008,-7.295],[61.128,-7.647],[61.318,-7.969],[61.578,-8.259],[61.88,-8.492],[62.208,-8.654],[62.562,-8.746]
];
// [bundle] end   <labels/hopeturtles_org.scad>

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
function hf_slat_length()  = p_head_slat_len();       // 346
function hf_slat_width()   = p_head_slat_width();     // 60
function hf_slat_rear_x()  = hf_overlap();
function hf_slat_front_x() = hf_slat_rear_x() - hf_slat_length();   // -298
// The slats sit flush against the port's Little Johns, so they follow the
// PORT height (== bottle diameter here; the HopeTurtles.org generator adds
// the builder's fit offset to it, v6.3.5).
function hf_upper_slat_z0() = p_port_height() / 2;                  // 42
function hf_lower_slat_z0() = -p_port_height() / 2 - hf_t();        // -54

// ---- HopeTurtles.org logo on the upper slat's top face (v8.11.0) ----
// The open stretch from where the slat leaves the Ecojoiner (its first
// p_eco_slat_depth()) to the fin's rear edge (X = 0), p_head_logo_end_gap()
// short of each. Turned 180 deg so it reads for someone on the port side
// (head-local +Y): it runs toward the stern with its top toward starboard.
function hf_logo_x0() = hf_slat_front_x() + p_eco_slat_depth() + p_head_logo_end_gap();  // -200
function hf_logo_x1() = -p_head_logo_end_gap();                                          // -4
function hf_logo_aspect() = lbl_hopeturtles_org_size()[1] / lbl_hopeturtles_org_size()[0];
function hf_logo_w() = min(hf_logo_x1() - hf_logo_x0(),
                           (hf_slat_width() - 2 * p_label_margin()) / hf_logo_aspect()); // 196
function hf_logo_cx() = (hf_logo_x0() + hf_logo_x1()) / 2;

// Cutter for head_slat(z0, logo = true): sunk p_label_engrave_depth() into the
// face at Z = z_top, dark grey in F5.
module hf_logo_recess(z_top) {
    s = hf_logo_w() / lbl_hopeturtles_org_size()[0];
    color(p_label_color())
        translate([hf_logo_cx(), 0, z_top - p_label_engrave_depth()])
            linear_extrude(height = p_label_engrave_depth() + p_eps())
                rotate(180) scale(s) lbl_hopeturtles_org();
}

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
    assert(hf_logo_w() >= p_head_logo_min_w(),
           str("head_fin: only ", hf_logo_w(), " mm of upper slat is open between the ",
               "Ecojoiner and the fin for the logo (min ", p_head_logo_min_w(), ")."));
    assert(hf_logo_x1() < hf_joint_meet_x() - half_lap / 2,
           "head_fin: the logo would run into the slat's half-lap slot.");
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
                 hole_from_front = undef, hole_d = undef, colored = true,
                 logo = false) {
    t = hf_t(); eps = p_eps();
    hff = hole_from_front == undef ? p_head_slat_hole_from_front() : hole_from_front;
    hd  = hole_d == undef ? p_m5_hole_d() : hole_d;
    // v8.11.0: the logo cutter sits outside wood_color() so its dark grey shows
    // in F5 (an outer color() overrides an inner one).
    difference() {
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
        if (logo) hf_logo_recess(z0 + t);
    }
}

module head_fin_assembly(half_lap = p_fit_clearance(), exploded = 0,
                         fn = undef, colored = true, logo = true) {
    hf_assert_valid(half_lap, p_head_slat_hole_from_front(), p_m5_hole_d());
    translate([exploded, 0, 0]) head_fin(half_lap, fn, colored);
    translate([0, 0,  exploded]) head_slat(hf_upper_slat_z0(), half_lap, colored = colored,
                                           logo = logo);
    translate([0, 0, -exploded]) head_slat(hf_lower_slat_z0(), half_lap, colored = colored);

    echo("HEAD FIN: fin = ", hf_fin_width(), " x ", hf_fin_height() + hf_drop(),
         " | slat length = ", hf_slat_length(),
         " | hole from front = ", p_head_slat_hole_from_front(),
         " | half-lap engagement = ", p_head_half_lap_engagement(),
         " | slot opening = ", hf_t() + half_lap);
    echo("HEAD FIN: logo on the upper slat = ", hf_logo_w(), " x ",
         hf_logo_w() * hf_logo_aspect(), " centred at X = ", hf_logo_cx(),
         " (open stretch ", hf_logo_x0(), " .. ", hf_logo_x1(), ")");
}
// [bundle] end   <../lib/head_fin.scad>
// [bundle] begin use <../lib/control_cap.scad>
// ==========================================================================
//  Turtle Sim -- control cap  (lib module)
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
                      band_w, band_depth, band_chamfer = 0, band_depth2 = undef) {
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
    module one_groove(center_z, depth = band_depth) {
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
                    polygon([[max(0.05, r0 - depth), z0], [r0 - c0, z0],
                             [r0 + e, z0 - c0 - e],
                             [r1 + e, z1 + c1 + e],
                             [r1 - c1, z1], [max(0.05, r1 - depth), z1]]);
    }

    difference() {
        base_body();
        if (band_enable) {
            if (band_count >= 1) one_groove(band_z1);
            if (band_count >= 2) one_groove(band_z2, is_undef(band_depth2) ? band_depth : band_depth2);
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
                   band_depth2   = undef,  // groove 2's own depth; undef = band_depth (v8.3.0)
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
    assert(is_undef(band_depth2) || (insert_wall_t > band_depth2 && band_depth2 > band_chamfer),
           "control_cap: groove 2 depth must be between the edge chamfer and the wall thickness.");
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
                               band_chamfer, band_depth2);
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
module control_cap_master(disk_od          = p_cap_master_disk_d(),   // 93 (v8.0.0; was 102)
                          roof_t           = p_cap_master_roof_t(),   // 6.5 (v8.3.0; was 7)
                          boss_d           = p_cap_boss_d(),
                          boss_depth       = p_cap_boss_depth(),
                          insert_len       = p_cap_insert_len(),
                          insert_od        = p_cap_master_insert_d(),  // 79.5 = p_insert_shaft_d() (v7.14.2)
                          insert_wall_t    = p_cap_master_wall_t(),    // 3.55: Ø72.4 cavity (v8.2.2)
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
                          band_depth       = p_cap_master_seal_groove_depth(),  // groove 1 (disk side): 1.9 -> root Ø75.7 (v8.2.2)
                          band_depth2      = p_cap_master_seal_groove2_depth(), // groove 2 (lip side): 1.5 -> root Ø76.5 (v8.3.0)
                          band_chamfer     = p_cap_seal_groove_chamfer(),
                          oring_gland      = true,
                          oring_gland_od   = p_cap_oring_gland_od(),
                          oring_gland_w    = p_cap_oring_gland_w(),
                          oring_gland_z    = p_cap_master_oring_gland_from_face(),   // mid-roof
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
                          usbc_hole        = false, // removed in v8.3.0 (user); the plug keeps its own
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
        if (band_count >= 2 && band_depth2 != band_depth)
            echo(str("CAP: groove 2 (lip side) has its own depth, ", band_depth2, " mm -> root Ø",
                     insert_od - 2 * band_depth2, "; the figures above are groove 1's."));
    }

    // v7.14.0: the cavity leaves (root Ø - cavity Ø) / 2 of wall under each O-ring groove
    groove_wall = insert_wall_t - (band_count >= 2 ? max(band_depth, band_depth2) : band_depth);   // the thinner one
    if (band_enable && band_count > 0) {
        assert(groove_wall >= p_cap_master_groove_min_wall() - 1e-6,
               str("control_cap_master: only ", groove_wall, " mm of wall under the O-ring grooves -- keep >= ",
                   p_cap_master_groove_min_wall(), "."));
        echo(str("CAP: NOTE -- ", groove_wall, " mm of insert wall under the deepest O-ring groove (Ø",
                 insert_od - 2 * insert_wall_t, " cavity)."));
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
                band_w = band_w, band_depth = band_depth, band_depth2 = band_depth2,
                band_chamfer = band_chamfer,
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
//  Turtle Sim -- control tower  (lib module)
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
//  Turtle Sim -- rotating control cage  (lib module)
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
// [bundle] begin use <sail_shaft.scad>
// SPDX-License-Identifier: CERN-OHL-S-2.0
// ==========================================================================
//  Turtle Sim -- sail shaft (axle) and its bought hardware  (lib module)
// --------------------------------------------------------------------------
//  v8.0.0 (turtle v1.2, cage-less tower): one 100 mm Ø5 steel rod
//  (p_axle_len()) through the master cap's bore. A bought rigid FLANGE
//  COUPLING grips it with its own M3 set screw; its hub points up into a
//  bore in the crossbar connector's underside and four M3 come down through
//  the connector into the flange, so the sail frame drives the axle
//  metal-to-metal. The flange rides on a PTFE washer on the cap face and
//  carries the frame. A plain set-screw collar under the cap roof stops the
//  axle (and the frame) lifting out. The magnet recess at the lower end
//  faces the AS5600 inside the tower.
//
//  The shaft is cut from steel, not printed: this is the cut-length and
//  hardware reference. Bought-part sizes are typical listings (params):
//  measure yours. Not built, fitted or tested.
//
//  Frame for the *_installed / hardware modules: Z = 0 on the master cap's
//  OUTER face, axle on the Z axis, +Z up (out of the tower).
//  Definitions only. (v1.1: a 59 mm rod locked to the rotating cage.)
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>

function sh_axle_z0()   = p_axle_top_above_cap() - p_axle_len();    // -80: axle bottom end
function sh_flange_z0() = p_ptfe_washer_t();                         // flange underside on the washer
function sh_collar_z0(roof_t = p_cap_master_roof_t()) =
    -roof_t - p_lower_collar_gap() - p_lower_collar_h();
function sh_hub_bore_d()     = p_flange_hub_d() + 2 * p_flange_hub_bore_clear();
function sh_hub_bore_depth() = p_flange_hub_h() + 0.5;

// The bare rod, bottom end (magnet recess) on Z = 0.
module sail_shaft(len = p_axle_len(), d = p_axle_round_d(), magnet = true,
                  magnet_d = p_magnet_d(), magnet_t = p_magnet_t(), fn = undef) {
    nn = fn == undef ? p_fn_plastic() : fn;
    assert(d > 0 && d < p_cap_axle_bore_d(), "sail_shaft: shaft must clear the cap bore.");
    assert(len > p_axle_top_above_cap() + p_cap_master_roof_t(), "sail_shaft: too short to pass the cap.");
    assert(!magnet || (magnet_d > 0 && magnet_d < d && magnet_t > 0));
    difference() {
        cylinder(d = d, h = len, $fn = nn);
        if (magnet) translate([0, 0, -p_eps()]) cylinder(d = magnet_d, h = magnet_t + p_eps(), $fn = nn);
    }
    echo(str("SAIL SHAFT: Ø", d, " x ", len, " steel rod; top ", p_axle_top_above_cap(),
             " mm above the master cap face, bottom ", -sh_axle_z0(), " mm below it."));
}

module sail_shaft_installed(fn = undef) translate([0, 0, sh_axle_z0()]) sail_shaft(fn = fn);

module ptfe_washer(fn = 48)
    difference() {
        cylinder(d = p_ptfe_washer_od(), h = p_ptfe_washer_t(), $fn = fn);
        translate([0, 0, -0.1]) cylinder(d = p_ptfe_washer_id(), h = p_ptfe_washer_t() + 0.2, $fn = fn);
    }

module flange_holes()
    for (a = [45:90:315]) rotate([0, 0, a]) translate([p_flange_hole_pcd() / 2, 0, 0]) children();

// Flange coupling in its own frame: flange underside on Z = 0, hub up.
// screws = the four M3 coming down through a t-thick connector on top of
// the flange (heads on the connector top) + the hub set screw (+Y).
module flange_coupling(screws = true, wood_t = p_wood_t(), fn = 64) {
    ft = p_flange_t();
    color([0.62, 0.64, 0.68])
        difference() {
            union() {
                cylinder(d = p_flange_d(), h = ft, $fn = fn);
                cylinder(d = p_flange_hub_d(), h = ft + p_flange_hub_h(), $fn = 48);
            }
            translate([0, 0, -0.1]) cylinder(d = p_axle_round_d(), h = ft + p_flange_hub_h() + 0.2, $fn = 32);
            flange_holes() translate([0, 0, -0.1]) cylinder(d = 2.5, h = ft + 0.2, $fn = 16);
        }
    if (screws) color([0.15, 0.15, 0.15]) {
        translate([0, p_axle_round_d() / 2, ft + p_flange_hub_screw_z()]) rotate([-90, 0, 0])
            cylinder(d = 3, h = (p_flange_hub_d() - p_axle_round_d()) / 2, $fn = 16);
        flange_holes() {
            translate([0, 0, ft + wood_t - p_flange_screw_len()]) cylinder(d = 3, h = p_flange_screw_len(), $fn = 16);
            translate([0, 0, ft + wood_t]) cylinder(d = 5.5, h = 2, $fn = 24);
        }
    }
}

// Plain set-screw collar, set screw pointing +X; own frame, bottom on Z = 0.
module lower_collar() {
    color([0.55, 0.57, 0.60])
        difference() {
            cylinder(d = p_lower_collar_od(), h = p_lower_collar_h(), $fn = 48);
            translate([0, 0, -0.1]) cylinder(d = p_axle_round_d(), h = p_lower_collar_h() + 0.2, $fn = 32);
        }
    color([0.15, 0.15, 0.15])
        translate([p_axle_round_d() / 2, 0, p_lower_collar_h() / 2]) rotate([0, 90, 0])
            cylinder(d = 3, h = (p_lower_collar_od() - p_axle_round_d()) / 2, $fn = 16);
}

// The axle and everything on it, in the cap-face frame. The flange and its
// screws turn with the sail frame; draw them inside its rotation.
module axle_hardware(show_axle = true, show_washer = true, show_flange = true,
                     show_collar = true, roof_t = p_cap_master_roof_t(), fn = undef) {
    assert(p_wood_t() - sh_hub_bore_depth() >= 2, "axle hardware: the flange hub leaves too little connector wood above it.");
    assert(p_flange_hole_pcd() / 2 - p_sail_m3_clear_d() / 2 > sh_hub_bore_d() / 2 + 1,
           "axle hardware: the flange screws break into the hub bore.");
    assert(p_flange_screw_len() <= p_wood_t() + p_flange_t() - 0.5, "axle hardware: the flange screws stick out below the flange.");
    assert(p_ptfe_washer_od() >= p_flange_d() - 0.01, "axle hardware: the PTFE washer should cover the flange underside.");
    if (show_axle) color([0.70, 0.72, 0.75]) sail_shaft_installed(fn = fn);
    if (show_washer) color([0.96, 0.96, 0.94]) ptfe_washer();
    if (show_flange) translate([0, 0, sh_flange_z0()]) flange_coupling();
    if (show_collar) translate([0, 0, sh_collar_z0(roof_t)]) lower_collar();
}
// [bundle] end   <sail_shaft.scad>
// [bundle] begin use <control_board.scad>
// ==========================================================================
//  Turtle Sim -- control tower circuit board  (lib module, v7.12.1)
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
//  Turtle Sim -- control board spacer  (lib module, v7.12.1)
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
//  Not built, fitted or tested. Slat inventory code: CT-BS (v8.2.1).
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
// [bundle] begin use <bottom_plug.scad>
// ==========================================================================
//  Turtle Sim -- bottom plug, 3D PRINTED  (lib module, v8.4.0)
// --------------------------------------------------------------------------
//  Closes the BOTTOM end of the control tower's PVC pipe and slides into an
//  Ecojoiner port like a bottle mouth. Split out of lib/control_tower.scad.
//  The WOODEN plug (scads_v1.2/wood_bottom_plug.scad) is a frozen, separate
//  file: nothing here reaches it.
//
//  v8.4.0: the disk is turned to p_plug_disk_d() (p_plug_port_clearance()
//  per side inside the port's 84 mm faces; it was the Ø85 pipe OD), the mouth
//  cap clears its Ø31 hole by the same, and the neck is p_plug_neck_h() (7,
//  a bottle's is 5) so the M5 collar-lock screws clear the disk.
//  v8.5.10: the disk's port side slopes from the neck to the rim, 4.5 up toward
//  the pipe (~9.2 deg), to guide the lock screws onto the neck; disk 6.5 thick, 2.0 at the rim (13.5 / 9.0 since v8.7.0).
//  v8.5.1: the neck and mouth cap are hollow, 2 mm walls, open at the cap end.
//  v8.5.2: a pocket between the boards, down to the disk, 5 mm outside wall.
//  v8.5.3: that pocket opens into the neck's bore; the cap's end is closed by a
//  3 mm face with the USB-C hole, on the axis; outside wall 4 mm.
//  v8.5.4: the larger cheek block is hollow too (4 mm walls, open at the top),
//  and the neck's bore runs straight up through the board seat and cheek face.
//  v8.5.5: the smaller cheek block is hollow the same way.
//  v8.5.7: the cap's end face takes a PG9 gland for the solar wire; the
//  USB-C hole is in the larger hollow's floor, with a nut recess outside.
//  v8.6.2: a tray for the GY-273 compass on the pocket floor, +Y of the bore.
//  v8.7.0: 25 mm from the boards' bottom edges to the pocket floor (was 18):
//  the disk is 13.5 thick and the pocket and both hollows sink 7 into it.
//  The bought Ø85 pipe above the disk still does not fit an unfiled port.
//
//  Also home to the ct_* layout functions the plug height comes from;
//  lib/control_tower.scad uses them from here.
//  Definitions only. Not printed, fitted or tested.
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>
// [bundle] begin use <control_cap.scad>
// [bundle] already inlined: control_cap.scad
// [bundle] end   <control_cap.scad>
// [bundle] begin use <control_board.scad>
// [bundle] already inlined: control_board.scad
// [bundle] end   <control_board.scad>

// ---- board cheeks --------------------------------------------------
function ct_cheek_rise()           = 11;    // cheek top above the board bottoms
function ct_cheek_clearance()      = 0.5;   // per side, cheek face -> board envelope: 1 mm total over the sandwich (v7.6.2; was 0.1)
function ct_cheek_slot_w()         = 6.5;   // vertical slot for the M3 screw heads (Ø5.5-6 heads)
function ct_cheek_slot_depth()     = 1;     // into the cheek face: the heads stand ~1 mm proud of the boards

function ct_color_plug()   = [0.16, 0.62, 0.32];          // green   -- control plug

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
function ct_mouth_len() = p_plug_neck_h() + p_bottle_collar_h() + p_bottle_cap_h();   // 25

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
// the ring from the bottle p_*(), neck and cap from p_plug_*(). The
// whole tower slides into an Ecojoiner port (filed open to take the
// Ø85 pipe; the plug itself clears it) until the ring meets the crossing Little John, exactly like a
// bottle, and the port's M5 collar lock lands in the neck. The USB-C hole
// runs through it all.
module control_plug(disk_od       = p_plug_disk_d(),   // 83.6: clears the port (v8.4.0; was the pipe OD)
                    roof_t        = p_plug_disk_t(),
                    floor_t       = p_plug_floor_t(),   // left under the pocket and hollows (v8.7.0)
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
                    band_depth    = p_plug_seal_groove_depth(),   // 1.7 (v8.6.1)
                    band_chamfer  = p_cap_seal_groove_chamfer(),
                    usbc_hole_d   = p_plug_usbc_d(),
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
                    neck_h        = p_plug_neck_h(),
                    collar_d      = p_collar_d(),
                    collar_h      = p_bottle_collar_h(),
                    mouth_cap_d   = p_plug_cap_d(),
                    mouth_cap_h   = p_bottle_cap_h(),
                    mouth_wall    = p_plug_mouth_wall(),  // hollow neck + cap; 0 = solid
                    mouth_floor   = p_plug_mouth_floor(), // the cap's end face, holds the USB-C hole; 0 = open end
                    pocket_wall   = p_plug_pocket_wall(), // pocket between the boards, this far inside the insert; 0 = none
                    gland_d       = p_plug_gland_d(),     // PG9 solar-wire gland, centre of the cap's end face
                    usbc_nut_d   = p_plug_usbc_nut_d(),
                    usbc_floor   = p_plug_usbc_floor(),
                    flat_r        = p_plug_flat_r(),   // the slope starts here: at the neck (v8.5.10)
                    slope_rise    = p_plug_slope_rise(),   // and climbs this much toward the pipe at the rim (0 = flat)
                    compass       = true,   // GY-273 tray on the pocket floor (v8.6.2)
                    fn            = undef) {
    nn = fn == undef ? p_fn_plastic() : fn;
    top_z = roof_t + insert_len;
    inner_d = insert_od - 2 * insert_wall_t;
    e = p_eps();
    // the USB-C hole sits under the middle of the board gap, so it follows
    // the boards' slide (v7.2.1) and lines up with the wood spacer's hole
    // v8.5.3: with the pocket opened into the hollow neck, the hole is only in
    // the cap's end face, so it sits on the axis (room for the connector's nut)
    through = mouth && mouth_wall > 0 && solid && pocket_wall > 0;
    end_hole_d = through ? gland_d : usbc_hole_d;   // what the cap's end face carries
    usbc_x = usbc_at_x == undef ? (through ? 0 : board_x) : usbc_at_x;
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
    rise  = slope_rise;
    slope = atan(rise / (disk_od / 2 - flat_r));
    assert(rise >= 0 && flat_r < disk_od / 2 && (rise == 0 || flat_r >= neck_d / 2 - 0.001),
           "control_plug: the sloped face must start at the neck or further out.");
    assert(roof_t - rise >= p_plug_min_rim(),
           str("control_plug: the slope leaves only ", roof_t - rise, " mm of disk at the rim, under the pipe end -- thicken the disk."));
    if (mouth) {
        assert(min(neck_d, mouth_cap_d) / 2 - (abs(usbc_x) + end_hole_d / 2) >= 1,
               "control_plug: the neck / cap must leave 1 mm of wall round the (slid) USB-C hole.");
        assert(neck_d < disk_od, "control_plug: the neck must be narrower than the disk.");
        assert(collar_d > neck_d && collar_d > mouth_cap_d,
               "control_plug: the ring must stand proud of the neck and cap.");
        // same collar-lock checks the Ecojoiner makes for a real bottle
        assert(neck_h >= p_m5_bolt_d() - 0.001,
               "control_plug: the neck is shorter than the M5 collar-lock screw is thick.");
        // seated with the ring on the crossing John (p_port_length() deep), the
        // disk must stop short of the collar-lock shank
        assert(p_port_length() - collar_h - neck_h <= p_eco_lock_x() - p_m5_bolt_d() / 2 + 0.001,
               str("control_plug: the neck is too short -- the M5 collar-lock screw would hit the disk. Needs >= ",
                   p_port_length() - collar_h - p_eco_lock_x() + p_m5_bolt_d() / 2, " mm."));
        assert((collar_d - neck_d) / 2 > p_eco_lock_tip_gap(),
               "control_plug: the lock screw tip does not overlap the ring.");
    }
    // v8.5.2: the insert is hollowed between the boards (board_gap wide), down
    // to the disk. What is left under each board is its full-thickness seat.
    pocket   = solid && pocket_wall > 0;
    pocket_r = insert_od / 2 - pocket_wall;
    if (pocket) {
        assert(pocket_wall - band_depth >= 2,
               "control_plug: less than 2 mm of wall between the pocket and the O-ring groove.");
        assert(floor_t > 0 && floor_t <= roof_t, "control_plug: the pocket floor must lie inside the disk.");
        assert(floor_t - max(0, pocket_r - flat_r) * tan(slope) >= 2.9,
               "control_plug: less than 2.9 mm of floor between the pocket and the sloped face.");
        assert(pocket_r > abs(board_x) + board_gap / 2, "control_plug: the pocket wall is too thick for the board gap.");
    }
    hollow = mouth && mouth_wall > 0;
    block_x = cheek_xn - pocket_wall;      // inner side of the hollow in the -X block
    block   = pocket && cheeks && block_x > -pocket_r + 5;
    usbc_side = block && through;          // USB-C port in the floor of the -X hollow (v8.5.7)
    usbc_side_x = (block_x - pocket_r) / 2;    // middle of the -X hollow
    if (usbc_side) {
        assert(usbc_hole_d < block_x + pocket_r - 2, "control_plug: the USB-C hole does not fit the hollow's floor.");
        assert(usbc_nut_d > usbc_hole_d && -usbc_side_x - usbc_nut_d / 2 >= neck_d / 2,
               "control_plug: the USB-C nut recess cuts into the neck.");
        assert(usbc_floor > 0 && usbc_floor <= floor_t, "control_plug: bad USB-C floor thickness.");
        echo(str("PLUG: USB-C hole Ø", usbc_hole_d, " at X ", usbc_side_x, ", hollow ", block_x + pocket_r,
                 " wide there; Ø", usbc_nut_d, " nut recess outside leaves a ", usbc_floor, " mm floor."));
    }
    block_xp = cheek_xp + pocket_wall;     // the same in the smaller +X block (v8.5.5)
    block_p  = pocket && cheeks && block_xp < pocket_r - 5;
    if (block || block_p) {
        assert(pocket_wall - slot_depth >= 2, "control_plug: the screw-head slots leave less than 2 mm of cheek wall.");
        assert(!through || !block || -block_x - (neck_d / 2 - mouth_wall) >= 2,
               "control_plug: less than 2 mm between the neck's bore and the hollow block.");
    }
    if (hollow) {
        assert(neck_d / 2 - mouth_wall >= abs(usbc_x) + end_hole_d / 2,
               "control_plug: the USB-C hole runs into the hollow neck's wall.");
        assert(mouth_floor >= 0 && mouth_cap_h - mouth_floor > 2 * mouth_wall + (mouth_cap_d - neck_d) / 2,
               "control_plug: the mouth cap is too short for the bore to widen inside it.");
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
        if (pocket)
            intersection() {
                translate([board_x - board_gap / 2, -insert_od / 2, floor_t])
                    cube([board_gap, insert_od, top_z - floor_t + e]);
                translate([0, 0, floor_t - e])
                    cylinder(h = top_z - floor_t + 3 * e, r = pocket_r, $fn = nn);
            }
        // the larger (-X) cheek block, hollow from its top down to the disk,
        // pocket_wall thick outside and toward the board (v8.5.4)
        if (block)
            intersection() {
                translate([-insert_od / 2, -insert_od / 2, floor_t])
                    cube([block_x + insert_od / 2, insert_od, top_z - floor_t + cheek_h + e]);
                translate([0, 0, floor_t - e])
                    cylinder(h = top_z - floor_t + cheek_h + 3 * e, r = pocket_r, $fn = nn);
            }
        if (block_p)   // and the smaller (+X) block the same way
            intersection() {
                translate([block_xp, -insert_od / 2, floor_t])
                    cube([insert_od / 2 - block_xp, insert_od, top_z - floor_t + cheek_h + e]);
                translate([0, 0, floor_t - e])
                    cylinder(h = top_z - floor_t + cheek_h + 3 * e, r = pocket_r, $fn = nn);
            }
        if (usbc_side) {   // through hole + flat nut recess from the port side
            translate([usbc_side_x, 0, -e]) cylinder(h = floor_t + 1, d = usbc_hole_d, $fn = nn);
            translate([usbc_side_x, 0, -e]) cylinder(h = floor_t - usbc_floor + e, d = usbc_nut_d, $fn = nn);
        }
        // hollow neck + cap: the neck's bore runs on past the ring by one wall,
        // then widens at 45 deg to the cap's (self-supporting cap end down)
        if (hollow) {
            ri_n = neck_d / 2 - mouth_wall;
            ri_c = max(ri_n, mouth_cap_d / 2 - mouth_wall);
            zw   = -neck_h - collar_h - mouth_wall;
            z_end = mouth_floor > 0 ? -mouth_h + mouth_floor : -mouth_h - 1;
            rotate_extrude($fn = nn)
                polygon([[0, 0], [ri_n, 0], [ri_n, zw], [ri_c, zw - (ri_c - ri_n)],
                         [ri_c, z_end], [0, z_end]]);
        }
        // the neck's bore runs straight up through the pocket floor, the -X
        // board seat and that cheek's face (v8.5.4)
        if (through) {
            ri_n = neck_d / 2 - mouth_wall;
            translate([0, 0, -e])
                cylinder(h = top_z + (cheeks ? cheek_h : 0) + 2 * e, r = ri_n, $fn = nn);
        }
        // sloped port-side face: lead-in for the M5 collar-lock screws
        if (rise > 0)
            rotate_extrude($fn = nn)
                polygon([[flat_r, 0], [flat_r, -e],
                         [disk_od / 2 + 1, -e], [disk_od / 2 + 1, rise + tan(slope)]]);
        // solar gland hole in the end face (or, on a plug that is not hollow
        // right through, the USB-C hole through mouth, disk and insert)
        translate([usbc_x, 0, -(mouth ? mouth_h : 0) - e])
            cylinder(h = through ? mouth_floor + 2 * e : (mouth ? mouth_h : 0) + top_z + 2 * e,
                     d = end_hole_d, $fn = nn);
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
    if (compass && pocket)
        plug_compass_tray(board_x, board_gap, floor_t, pocket_r,
                          through ? neck_d / 2 - mouth_wall : end_hole_d / 2, top_z - floor_t);
    if (pocket)
        echo(str("PLUG: ", top_z - floor_t + ct_board_plug_gap(), " mm from the boards' bottom edges to the pocket floor; ",
                 floor_t, " mm of disk below it."));
    if (cheeks)
        echo(str("PLUG: board cheeks ", cheek_h, " mm above the insert top (", cheek_h - ct_board_plug_gap(),
                 " above the board bottoms), inner faces at X ", cheek_xn, " / ", cheek_xp,
                 " (", cheek_clear, " mm per side off the boards), ", slot_w, " wide x ", slot_depth,
                 " deep full-height screw-head slots at Y ±", board_m3_y, "."));
    if (mouth)
        echo(str("PLUG: bottle mouth ", mouth_h, " mm below the disk -- neck Ø", neck_d, " x ", neck_h,
                 " (M5 collar-lock seat), ring Ø", collar_d,
                 " x ", collar_h, ", cap Ø", mouth_cap_d, " x ", mouth_cap_h, "."));
    echo(str("PLUG: ", through ? "PG9 gland" : "USB-C", " hole Ø", end_hole_d, " at X ", usbc_x, " through ",
             through ? mouth_floor : (mouth && !hollow ? mouth_h : 0) + (pocket ? roof_t : top_z),
             " mm of plug; neck / cap ", hollow ? str("hollow, ", mouth_wall, " mm wall, end face ", mouth_floor, " mm.") : "solid."));
}

// GY-273 tray (v8.6.2): two rails that carry the board's short ends, and four
// corner fences. Open in the middle of every side for the header and wires.
// Stands on the pocket floor, so it prints without support of its own.
module plug_compass_tray(board_x, board_gap, floor_z, pocket_r, bore_r, depth,
                         tx = p_plug_compass_x(), ty = p_plug_compass_y(),
                         rail_h = p_plug_compass_rail_h(), fence_h = p_plug_compass_fence_h()) {
    e = p_eps(); rail_w = 2.5; leg = 4; ft = 1.2;
    y0 = bore_r + 0.2 + ft;              // tray inside, next to the bore
    side = (board_gap - tx) / 2;         // the side fences join the pocket walls
    assert(side >= 1, "compass tray: too wide for the gap between the boards.");
    assert(norm([abs(board_x) + tx / 2, y0 + ty]) <= pocket_r,
           "compass tray: its outer corner runs into the pocket wall.");
    assert(fence_h + 5 <= depth, "compass tray: no room left for the wires under the board spacer.");
    intersection() {
        translate([0, 0, floor_z - e]) cylinder(r = pocket_r + e, h = fence_h + 2 * e, $fn = 96);
        translate([board_x, y0, floor_z - e])
            for (s = [-1, 1]) scale([s, 1, 1]) {
                translate([tx / 2 - rail_w, -ft, 0]) cube([rail_w + side + e, ty + 2 * ft, rail_h + e]);
                for (y = [-ft, ty + ft - leg])                       // side legs
                    translate([tx / 2, y, 0]) cube([side + e, leg, fence_h + e]);
                for (y = [-ft, ty])                                  // end legs
                    translate([tx / 2 - leg, y, 0]) cube([leg + side + e, ft, fence_h + e]);
            }
    }
    echo(str("PLUG: GY-273 tray ", tx, " x ", ty, " inside, centre X ", board_x, " Y ", y0 + ty / 2,
             ", board ", rail_h, " above the floor, ", depth - rail_h, " mm to the insert top."));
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
                              fn          = undef,   // control_tower() passes up to here by position
                              disk_d      = p_plug_disk_d(),
                              neck_h      = p_plug_neck_h(),
                              mouth_cap_d = p_plug_cap_d(),
                              disk_t      = p_plug_disk_t(),
                              floor_t     = p_plug_floor_t(),
                              flat_r      = p_plug_flat_r(),
                              slope_rise  = p_plug_slope_rise(),
                              mouth_wall  = p_plug_mouth_wall(),
                              pocket_wall = p_plug_pocket_wall(),
                              mouth_floor = p_plug_mouth_floor(),
                              gland_d     = p_plug_gland_d(),
                              usbc_hole_d = p_plug_usbc_d(),
                              usbc_nut_d = p_plug_usbc_nut_d(),
                              usbc_floor = p_plug_usbc_floor(),
                              compass    = true) {
    color(ct_color_plug())
        control_plug(disk_od    = min(pipe_od, disk_d),
                     roof_t     = disk_t,
                     floor_t    = floor_t,
                     flat_r     = flat_r,
                     slope_rise = slope_rise,
                     mouth_wall = mouth_wall,
                     pocket_wall = pocket_wall,
                     mouth_floor = mouth_floor,
                     gland_d     = gland_d,
                     usbc_hole_d = usbc_hole_d,
                     usbc_nut_d = usbc_nut_d,
                     usbc_floor = usbc_floor,
                     neck_h     = neck_h,
                     mouth_cap_d = mouth_cap_d,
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
                     compass     = compass,
                     fn          = fn);
}
// [bundle] end   <bottom_plug.scad>

// ---- board sandwich -------------------------------------------------
// The boards (ct_board_*(), ct_board_fitted()) live in lib/control_board.scad
// and the wooden spacer between them (ct_wood_spacer*()) in
// lib/control_board_spacer.scad (v7.12.1). The boards' bottom ends are held
// as in the board drawing -- the WOODEN spacer block between them (board-gap
// thick, one stock thickness tall, flush with the board bottoms, the bottom
// M3 pair through all three) -- and the plug's two printed CHEEKS press the
// sandwich from outside, rising ct_cheek_rise() above the board bottoms
// (lib/bottom_plug.scad, with the plug and the layout functions, v8.4.0).

// ---- colour code (v7.12.2): one colour per piece, so the tower reads at a
// glance. Display only -- the printed parts can be any filament colour.
function ct_color_cap()    = [0.93, 0.36, 0.66];          // pink    -- master control cap
function ct_color_cage()   = [0.52, 0.26, 0.82];          // purple  -- control cage
function ct_color_board()  = [0.56, 0.24, 0.02];          // brown   -- circuit boards (unchanged)
function ct_color_spacer() = [0.80, 0.63, 0.40];          // light oak -- wooden board spacer
function ct_color_pipe()   = [0.82, 0.93, 1.00, 0.22];    // clear PVC

// ---- layout (tower frame): see lib/bottom_plug.scad ----------------
// mouth tip -> cap outer face: the whole closed tower, end to end
// v8.0.0: the master cap's roof (7) differs from the plug's
function ct_overall_len(pipe_len = p_ctrl_pipe_len(), roof_t = p_plug_disk_t(),
                        cap_roof_t = p_cap_master_roof_t()) =
    ct_mouth_len() + roof_t + pipe_len + cap_roof_t;                                     // 292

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

// Pose the cap (local frame: outer face Z = 0, insert +Z) in the TOP end of
// the pipe: flipped so the insert points down, disk resting on the pipe end.
module ct_top_pose(pipe_len = p_ctrl_pipe_len(), roof_t = p_cap_master_roof_t())
    translate([0, 0, pipe_len + roof_t]) mirror([0, 0, 1]) children();

// Pose the plug in the BOTTOM end: insert up, disk under the pipe end.
module ct_bottom_pose(roof_t = p_plug_disk_t())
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
                         show_cage    = false,  // the RETIRED rotating control cage (v7.7.0; off since v8.0.0)
                         show_axle_hardware = true,   // v8.0.0: axle, PTFE washer, flange coupling, lower collar
                         cage_button_angle = 0, // local; the install turn below adds 90, as in the full turtle
                         cage_mount_angle  = 90,
                         fn           = undef) {
    roof_t     = p_plug_disk_t();          // plug disk
    cap_roof   = p_cap_master_roof_t();   // master cap disk (v8.0.0)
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
    assert(p_cap_master_disk_d() >= pipe_od,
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
            ct_top_pose(pipe_len, cap_roof) control_cap_master(fn = fn);
    if (show_axle_hardware)
        translate([0, 0, pipe_len + cap_roof]) axle_hardware(roof_t = cap_roof, fn = fn);
    if (show_cage)
        color(ct_color_cage())
            ct_top_pose(pipe_len, cap_roof)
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
// [bundle] end   <../lib/control_tower.scad>
// [bundle] begin use <../lib/bottom_plug.scad>
// [bundle] already inlined: bottom_plug.scad
// [bundle] end   <../lib/bottom_plug.scad>
// [bundle] begin use <../lib/sail_shaft.scad>
// [bundle] already inlined: sail_shaft.scad
// [bundle] end   <../lib/sail_shaft.scad>
// [bundle] begin use <../lib/hugger.scad>
// SPDX-License-Identifier: CERN-OHL-S-2.0
// ==========================================================================
//  Hugger -- anti-wobble ring around the control tower (turtle v1.2, v8.0.0)
// --------------------------------------------------------------------------
//  A printed ring that turns with the sail frame, a running fit around the
//  stationary PVC pipe, hanging UNDER the two bottom sail rails. It limits
//  how far the frame can rock on the cap. Four identical lugs at 90 deg
//  (chamfered outer corners) are joined by straight webs, a plate at the
//  band's underside. One M3 x 25 wood screw per lug goes DOWN from the rail
//  top through a clearance hole in the rail and self-taps into a Ø2.5 pilot
//  through the lug (v8.0.1; an M3 bolt into a captive nut before). Its tip
//  must stay inside the lug: nothing may hang below the Hugger, which runs
//  p_hugger_eco_clearance() above the Ecojoiner. The two lugs under the
//  rails also take a radial M3 wood screw from the sail batten (p_sail_bl_*),
//  off centre to miss the vertical one, into its own Ø2.5 pilot.
//  The bore is lined with one strip of UHMW-PE tape (0.28 x 9.5) in a
//  shallow groove at mid-height; the tape is what touches the pipe. Butt
//  the tape ends with a diagonal cut, never overlap them.
//
//  Local frame: axis on Z, band TOP (= rail underside) on Z = 0, the band
//  hangs to Z = -h. Lugs on +-X (under the rails) and +-Y (spares).
//  Print web side (underside) down. Definitions only.
//  Not built, fitted or tested (from sandbox/control_tower_sail_sandbox.scad).
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>

function hug_lug_r_out() = p_sail_batten_r() - p_wood_t() / 2 - p_hugger_lug_gap();   // 67.5
function hug_bolt_r()    = (p_sail_rail_inner_r() + hug_lug_r_out()) / 2;            // 58.25
// vertical screw tip, from the band top; the head sits on the rail top one
// board above
function hug_bolt_end_z() = p_wood_t() - p_hugger_bolt_len();                                // -13
// batten -> lug screw height: mid-band
function hug_bl_z()       = -p_hugger_h() / 2;                                               // -10
// thread in the PLA: vertical screw, radial batten screw (through the batten + the lug gap)
function hug_bite()       = -hug_bolt_end_z();                                                // 13
function hug_bl_bite()    = p_sail_bl_screw_len() - p_wood_t() - p_hugger_lug_gap();         // 12
// tape running face and the radial gap to the pipe
function hug_tape_r_in()  = p_hugger_id() / 2 + p_hugger_tape_groove_d() - p_hugger_tape_t();
function hug_gap()        = hug_tape_r_in() - p_ctrl_pipe_od() / 2;                    // 2.42

module hugger_lug_2d(rail_w = p_top_crossbar_w(), chamfer = p_hugger_lug_chamfer()) {
    x0 = p_hugger_id() / 2 + 0.5; x1 = hug_lug_r_out(); w = rail_w / 2; c = chamfer;
    polygon([[x0, -w], [x1 - c, -w], [x1, -w + c], [x1, w - c], [x1 - c, w], [x0, w]]);
}

// Plan outline: the ring plus four lugs at 90 deg, joined by straight webs.
module hugger_outline_2d(fn = 128)
    hull() {
        circle(r = p_hugger_r_out(), $fn = fn);
        for (a = [0, 90, 180, 270]) rotate(a) hugger_lug_2d();
    }

module hugger_bolt_axes(angles = [0, 90, 180, 270])
    for (a = angles) rotate([0, 0, a]) translate([hug_bolt_r(), 0, 0]) children();

// Radial batten -> lug pilot axis (+X lug; the -X one turned 180 deg), +Z along -X.
module hugger_bl_axis()
    translate([p_sail_batten_r() + p_wood_t() / 2, p_sail_bl_screw_y(), hug_bl_z()]) rotate([0, -90, 0]) children();

module hugger_assert_valid() {
    h = p_hugger_h();
    assert(p_hugger_id() > p_ctrl_pipe_od(), "hugger: the bore must clear the pipe.");
    assert(hug_lug_r_out() > p_hugger_r_out(), "hugger: no room for the lugs before the sail battens.");
    assert(hug_bolt_end_z() >= -h + 2, "hugger: the M3 tip comes within 2 mm of the lug's underside -- shorten p_hugger_bolt_len().");
    assert(hug_bite() >= p_hugger_min_bite(), "hugger: too little thread in the lug -- lengthen p_hugger_bolt_len().");
    assert(hug_bl_bite() >= p_hugger_min_bite(), "hugger: the batten -> lug screw bites too little PLA -- lengthen p_sail_bl_screw_len().");
    assert(hug_bolt_r() - p_sail_m3_clear_d() / 2 - p_sail_rail_inner_r() >= 5,
           "hugger: the M3 is too close to the rail's inner end grain.");
    assert(hug_lug_r_out() - (hug_bolt_r() + p_sail_m3_pilot_pla() / 2) >= 4,
           "hugger: the M3 pilot is too close to the lug's end.");
    assert(p_hugger_tape_groove_w() >= p_hugger_tape_w() && p_hugger_tape_groove_w() <= h - p_hugger_web_h(),
           "hugger: the tape groove must take the tape and leave bore lands above and below it.");
    assert(p_hugger_tape_groove_d() > 0 && p_hugger_tape_groove_d() < p_hugger_tape_t(),
           "hugger: the tape must stand proud of the bore (groove shallower than the tape).");
    assert(hug_gap() > 0, "hugger: the taped bore does not clear the pipe.");
    assert(p_hugger_web_h() > 0 && p_hugger_web_h() <= h, "hugger: web thickness out of range.");
    assert(p_sail_bl_screw_y() - p_sail_m3_pilot_pla() >= 1.5,
           "hugger: the batten -> lug screw passes too close to the vertical M3.");
    assert(p_sail_bl_screw_y() + p_sail_m3_pilot_pla() / 2 <= p_top_crossbar_w() / 2 - p_hugger_lug_chamfer(),
           "hugger: the batten -> lug screw runs into the lug's end chamfer.");
}

// The ring. bl_pilots = the radial batten -> lug pilots in the +-X lugs.
module hugger(bl_pilots = true, fn = 128) {
    h = p_hugger_h();
    hugger_assert_valid();
    difference() {
        union() {
            translate([0, 0, -h]) cylinder(r = p_hugger_r_out(), h = h, $fn = fn);
            translate([0, 0, -h]) {
                linear_extrude(h) for (a = [0, 90, 180, 270]) rotate(a) hugger_lug_2d();
                linear_extrude(p_hugger_web_h()) hugger_outline_2d(fn);
            }
        }
        translate([0, 0, -h - 0.1]) cylinder(r = p_hugger_id() / 2, h = h + 0.2, $fn = fn);
        // tape groove, centred on the band
        translate([0, 0, -h / 2 - p_hugger_tape_groove_w() / 2])
            cylinder(r = p_hugger_id() / 2 + p_hugger_tape_groove_d(), h = p_hugger_tape_groove_w(), $fn = fn);
        // M3 wood-screw pilot, printed through (the screw length sets the depth)
        hugger_bolt_axes() translate([0, 0, -h - 0.1]) cylinder(d = p_sail_m3_pilot_pla(), h = h + 0.2, $fn = 24);
        if (bl_pilots) for (a = [0, 180]) rotate([0, 0, a]) hugger_bl_axis()
            cylinder(d = p_sail_m3_pilot_pla(), h = p_sail_bl_screw_len() + 1, $fn = 24);
    }
}

// The UHMW tape strip as fitted in the groove.
module hugger_tape(fn = 128)
    translate([0, 0, -p_hugger_h() / 2 - p_hugger_tape_w() / 2])
        difference() {
            cylinder(r = p_hugger_id() / 2 + p_hugger_tape_groove_d(), h = p_hugger_tape_w(), $fn = fn);
            translate([0, 0, -0.1]) cylinder(r = hug_tape_r_in(), h = p_hugger_tape_w() + 0.2, $fn = fn);
        }

// M3 x 25 wood screws, head on the rail top, under the two rails (+-X).
module hugger_bolts()
    hugger_bolt_axes([0, 180]) {
        translate([0, 0, hug_bolt_end_z()]) cylinder(d = p_hugger_bolt_d(), h = p_hugger_bolt_len(), $fn = 24);
        translate([0, 0, p_wood_t()]) cylinder(d = 5.5, h = 2.5, $fn = 32);
    }

// Print pose: web side down, on Z = 0.
module hugger_print(fn = 128) translate([0, 0, p_hugger_h()]) hugger(fn = fn);

module hugger_echo()
    echo(str("HUGGER: Ø", p_hugger_id(), " / Ø", 2 * p_hugger_r_out(), " x ", p_hugger_h(), "; UHMW tape ",
             p_hugger_tape_t(), " x ", p_hugger_tape_w(), " in a ", p_hugger_tape_groove_w(), " x ",
             p_hugger_tape_groove_d(), " groove -> ", hug_gap(), " mm radial running gap to the Ø",
             p_ctrl_pipe_od(), " pipe (nominal). Lugs to r ", hug_lug_r_out(), "; one M3 x ", p_hugger_bolt_len(),
             " wood screw per lug at r ", hug_bolt_r(), " into a Ø", p_sail_m3_pilot_pla(), " pilot, ", hug_bite(),
             " mm in the PLA (tip ", hug_bolt_end_z() + p_hugger_h(), " above the underside); batten screw ",
             hug_bl_bite(), " mm in the PLA."));
// [bundle] end   <../lib/hugger.scad>
// [bundle] begin use <../lib/sail_frame.scad>
// SPDX-License-Identifier: CERN-OHL-S-2.0
// ==========================================================================
//  Turtle Sim -- cage-less sail frame  (lib module, turtle v1.2, v8.0.0)
// --------------------------------------------------------------------------
//  The wooden sail frame on the control tower, with no rotating cage
//  (from sandbox/control_tower_sail_sandbox.scad, 2026-12-09):
//   - crossbar CONNECTOR on top of a bought flange coupling that grips the
//     axle (lib/sail_shaft.scad), its underside p_sail_connector_gap() over
//     the master cap face; the two crossbar HALVES hang below it, beside the
//     cap disk (layers swapped from v1.1);
//   - two SAIL BATTENS outboard of the halves' tabs, half-lapped with both
//     crossbar layers at the top and with the bottom RAIL near their foot;
//   - two bottom RAILS from the Hugger ring (lib/hugger.scad) out to the tips;
//     the Hugger hangs under them;
//   - two 45 deg BRACES, rail top -> batten outer face;
//   - screw EYES in the rail and half END faces, a cord tied between them;
//   - the SAILS fill each bay from the batten out to the tips;
//   - all joints M3: rail -> batten (rb), batten -> Hugger lug (bl),
//     half <-> connector (hc outboard, hci inboard of the batten), braces; a pairwise
//     check asserts no two screw shanks come within p_sail_screw_min_gap().
//  No non-sail battens, C end pieces or joint strengtheners (v1.1 only).
//
//  Native frame: axle on Z, Z = 0 on the master cap's OUTER face, the sail
//  plane is X/Z (the +X sail and the -X sail, the second turned 180 deg).
//  The frame's low end follows cap_above_eco (default
//  p_ctrl_cap_face_above_eco()): the Hugger runs p_hugger_eco_clearance()
//  above the Ecojoiner's top face, the rails sit on the Hugger, and the
//  batten bottoms are level with the Hugger's underside.
//
//  Not built, fitted or tested. Definitions only; sail_frame() emits.
// ==========================================================================

// [bundle] begin use <params.scad>
// [bundle] already inlined: params.scad
// [bundle] end   <params.scad>
// [bundle] begin use <util.scad>
// [bundle] already inlined: util.scad
// [bundle] end   <util.scad>
// [bundle] begin use <hugger.scad>
// [bundle] already inlined: hugger.scad
// [bundle] end   <hugger.scad>
// [bundle] begin use <sail_shaft.scad>
// [bundle] already inlined: sail_shaft.scad
// [bundle] end   <sail_shaft.scad>

// ---- datums ---------------------------------------------------------------
function sf_t()            = p_wood_t();
function sf_rail_w()       = p_top_crossbar_w();     // 22, rails + halves
function sf_connector_w()  = p_top_crossbar_w();     // 22
function sf_batten_w()     = p_side_batten_w();      // 20
function sf_connector_z0() = p_sail_connector_gap();                           // 4
function sf_half_z0()      = sf_connector_z0() - sf_t();                       // -8
function sf_batten_top()   = sf_half_z0() + 2 * sf_t() + p_sail_batten_top_margin();   // 31
function sf_rail_z0(cap_above_eco = p_ctrl_cap_face_above_eco()) =
    -cap_above_eco + p_hugger_eco_clearance() + p_hugger_h();                  // -165
function sf_batten_z0(cap_above_eco = p_ctrl_cap_face_above_eco()) =
    sf_rail_z0(cap_above_eco) - p_hugger_h();                                  // -185
function sf_batten_h(cap_above_eco = p_ctrl_cap_face_above_eco()) =
    sf_batten_top() - sf_batten_z0(cap_above_eco);                             // 216
function sf_sail_inner()   = p_sail_batten_r() + sf_t() / 2;                   // 80.5: batten outer face
function sf_conn_half_l()  = sf_sail_inner() + p_sail_connector_overhang();    // 95.5
function sf_hc_x()         = sf_sail_inner() + p_sail_connector_overhang() / 2; // half -> connector screw, outboard
function sf_hci_x()        = p_sail_half_inner_r() + p_sail_half_tab() / 2;     // connector -> half screw, inboard (58.5)
// braces
function sf_brace_reach()  = p_sail_brace_leg() + p_sail_brace_w() * sqrt(2);
function sf_brace_mid()    = (p_sail_brace_leg() + sf_brace_reach()) / 2;
function sf_brace_face_h() = p_sail_brace_w() * sqrt(2) / 2;
function sf_brace_floor_h() = sf_brace_face_h() - p_sail_brace_cb_floor();
function sf_brace_into()   = p_sail_brace_screw_len() - sf_brace_floor_h();
// eyes and screws
function sf_eye_c()        = p_sail_eye_neck() + p_sail_eye_wire_d() / 2 + p_sail_eye_id() / 2;

module sf_wood(coded_color, colored = true)
    color(colored ? coded_color : p_wood_shade_sail()) children();

// The whole frame. part: assembly (batten bottoms raised to Z = 0),
// native_assembly (cap-face frame, for the full turtle), top_bar_half,
// top_bar_connector, sail_batten, bottom_bars, braces, sails.
module sail_frame(
    part = "assembly",
    cap_above_eco = p_ctrl_cap_face_above_eco(),
    colored = true,
    show_hardware = true,    // joint screws, Hugger bolts, screw eyes, flange coupling
    show_sails = true,
    show_hugger = true,
    show_braces = true,
    show_tip_lines = true,
    curve_segments = p_fn_curve()
) {
    $fn = curve_segments;
    t       = sf_t();
    rail_w  = sf_rail_w();
    conn_w  = sf_connector_w();
    batten_w = sf_batten_w();
    batten_r = p_sail_batten_r();
    rail_z0  = sf_rail_z0(cap_above_eco);
    batten_z0 = sf_batten_z0(cap_above_eco);
    batten_h  = sf_batten_h(cap_above_eco);
    half_z0   = sf_half_z0();
    conn_z0   = sf_connector_z0();
    half_in   = p_sail_half_inner_r();
    half_tip  = p_sail_half_tip_r();
    rail_in   = p_sail_rail_inner_r();
    rail_tip  = p_sail_rail_tip_r();
    sail_inner = sf_sail_inner();
    hc_x      = sf_hc_x();
    rb_z      = rail_z0 + t / 2;                       // rail mid-height
    bl_z      = rail_z0 + hug_bl_z();                  // in the lug, mid-band
    hci_x     = sf_hci_x();
    eye_bot_z = rail_z0 + t / 2;
    eye_top_z = half_z0 + t / 2;
    brace_mid = sf_brace_mid();
    brace_into = sf_brace_into();
    clear_d   = p_sail_m3_clear_d();
    pilot_wd  = p_sail_m3_pilot_d();
    rail_col  = p_sail_rail_color();
    conn_col  = [0.42, 0.27, 0.27];
    batten_col = [0.18, 0.78, 0.24];
    brace_col = [0.85, 0.62, 0.30];
    hw_col    = [0.15, 0.15, 0.15];

    // ---- checks -------------------------------------------------------------
    assert(curve_segments >= 12, "Use at least 12 curve segments.");
    assert(rail_in > p_ctrl_pipe_od() / 2 + 1, "sail frame: the rails' inner ends reach the pipe.");
    assert(half_in > p_cap_master_disk_d() / 2, "sail frame: the halves run into the cap disk.");
    assert(batten_h > 0 && batten_z0 < rail_z0, "sail frame: no room for the sail battens.");
    assert(t - sh_hub_bore_depth() >= 2, "sail frame: the flange hub leaves too little connector wood above it.");
    assert(brace_into >= 6 && brace_into <= t - 2,
           str("sail frame: brace screws reach ", brace_into, " mm into the 12 mm rail/batten -- want 6 .. 10."));
    assert(p_sail_brace_cb_d() < t - 2, "sail frame: the brace counterbore is too wide for the 12 mm brace.");
    assert(sf_brace_reach() < half_z0 - (rail_z0 + t), "sail frame: the braces reach the crossbar halves.");
    assert(p_sail_rb_screw_len() < rail_w / 2 + batten_w / 2, "sail frame: the rail -> batten screw comes out of the batten.");
    assert(abs(bl_z - rb_z) > t / 2 + 3, "sail frame: the batten -> lug screw runs into the rail.");
    assert(p_sail_hc_screw_len() > t && p_sail_hc_screw_len() <= 2 * t - 2, "sail frame: the half -> connector M3 is the wrong length.");
    assert(p_sail_hc_screw_len() - t >= p_hugger_min_bite(),
           "sail frame: the connector <-> half M3s bite too little of the second bar -- boards over 14 mm need longer screws.");
    assert(hci_x - clear_d / 2 - half_in >= 4 && batten_r - t / 2 - (hci_x + clear_d / 2) >= 4,
           "sail frame: the inboard connector -> half M3 is too close to the half's inner end or the batten slot.");
    assert(p_sail_eye_shank() + 2 < rail_tip - sail_inner, "sail frame: the screw eye is longer than the rail outboard of the batten.");

    // ---- screw axes (+X side; the -X side is it turned 180 deg) --------------
    module both() for (a = [0, 180]) rotate([0, 0, a]) children();
    // rail -> batten: head on the rail's -Y face, pointing +Y
    module rb_axis() translate([batten_r, -rail_w / 2, rb_z]) rotate([-90, 0, 0]) children();
    // batten -> lug: head on the batten's outer face, pointing in (-X)
    module bl_axis() translate([0, 0, rail_z0]) hugger_bl_axis() children();
    // half -> connector: head under the half, pointing up
    module hc_axis() translate([hc_x, 0, half_z0]) children();
    // connector -> half, inboard of the batten: head on the connector top, pointing down
    module hci_axis() translate([hci_x, 0, conn_z0 + t]) mirror([0, 0, 1]) children();
    module brace_foot_axis(z0) translate([sail_inner + brace_mid, 0, rail_z0 + t + z0]) children();
    module brace_top_axis(x0) translate([sail_inner + x0, 0, rail_z0 + t + brace_mid]) rotate([0, 90, 0]) children();
    // eyes: origin on the end face, +Z out along the slat
    module eye_bot_axis() translate([rail_tip, 0, eye_bot_z]) rotate([0, 90, 0]) children();
    module eye_top_axis() translate([half_tip, 0, eye_top_z]) rotate([0, 90, 0]) children();

    // ---- screw-clash check ----------------------------------------------------
    fl_z0 = sh_flange_z0();
    flange_screws = [for (a = [45:90:315]) let(x = p_flange_hole_pcd() / 2 * cos(a), y = p_flange_hole_pcd() / 2 * sin(a))
        [[x, y, fl_z0 + 2 * p_flange_t() + t - p_flange_screw_len()], [x, y, fl_z0 + 2 * p_flange_t() + t], 3, str("flange M3 @", a)]];
    screws = concat([
        [[batten_r, -rail_w / 2, rb_z], [batten_r, -rail_w / 2 + p_sail_rb_screw_len(), rb_z], 3, "rail->batten M3"],
        [[batten_r + t / 2, p_sail_bl_screw_y(), bl_z], [batten_r + t / 2 - p_sail_bl_screw_len(), p_sail_bl_screw_y(), bl_z], 3, "batten->lug M3"],
        [[hug_bolt_r(), 0, rail_z0 + hug_bolt_end_z()], [hug_bolt_r(), 0, rail_z0 + t], p_hugger_bolt_d(), "Hugger M3"],
        [[sail_inner + brace_mid, 0, rail_z0 + t - brace_into], [sail_inner + brace_mid, 0, rail_z0 + t - brace_into + p_sail_brace_screw_len()], 3, "brace foot M3"],
        [[sail_inner - brace_into, 0, rail_z0 + t + brace_mid], [sail_inner - brace_into + p_sail_brace_screw_len(), 0, rail_z0 + t + brace_mid], 3, "brace top M3"],
        [[hc_x, 0, half_z0], [hc_x, 0, half_z0 + p_sail_hc_screw_len()], 3, "half->connector M3"],
        [[hci_x, 0, conn_z0 + t - p_sail_hc_screw_len()], [hci_x, 0, conn_z0 + t], 3, "connector->half M3 (inboard)"],
        [[rail_tip - p_sail_eye_shank(), 0, eye_bot_z], [rail_tip, 0, eye_bot_z], p_sail_eye_wire_d(), "rail eye"],
        [[half_tip - p_sail_eye_shank(), 0, eye_top_z], [half_tip, 0, eye_top_z], p_sail_eye_wire_d(), "half eye"],
        [[0, p_axle_round_d() / 2, fl_z0 + p_flange_t() + p_flange_hub_screw_z()],
         [0, p_flange_hub_d() / 2, fl_z0 + p_flange_t() + p_flange_hub_screw_z()], 3, "hub set screw"]
    ], flange_screws);
    screw_gaps = [for (i = [0:len(screws) - 2]) for (j = [i + 1:len(screws) - 1])
        [seg_dist(screws[i][0], screws[i][1], screws[j][0], screws[j][1]) - (screws[i][2] + screws[j][2]) / 2,
         str(screws[i][3], " / ", screws[j][3])]];
    screw_clashes = [for (g = screw_gaps) if (g[0] < p_sail_screw_min_gap()) str(g[1], ": ", g[0], " mm")];
    assert(len(screw_clashes) == 0, str("sail frame: screws too close or crossing: ", screw_clashes));

    // ---- cuts ----------------------------------------------------------------
    module brace_pilots() both() {
        brace_foot_axis(-brace_into - 0.5) cylinder(d = pilot_wd, h = brace_into + 0.6, $fn = 24);
        brace_top_axis(-brace_into - 0.5) cylinder(d = pilot_wd, h = brace_into + 0.6, $fn = 24);
    }
    module joint_cuts_wood() both() {       // rail + batten holes
        rb_axis() translate([0, 0, -0.1]) cylinder(d = clear_d, h = rail_w / 2 + 0.1, $fn = 24);
        rb_axis() cylinder(d = pilot_wd, h = p_sail_rb_screw_len() + 0.5, $fn = 24);
        bl_axis() translate([0, 0, -0.1]) cylinder(d = clear_d, h = t + 0.2, $fn = 24);
    }

    // ---- parts ---------------------------------------------------------------
    // Crossbar half (+X; the -X half is it turned 180 deg), local Z 0..t.
    module top_half_local()
        difference() {
            translate([half_in, -conn_w / 2, 0]) cube([half_tip - half_in, conn_w, t]);
            translate([batten_r - t / 2, 0, -0.1]) cube([t, conn_w / 2 + 0.1, t + 0.2]);       // batten slot, +Y edge
            translate([hc_x, 0, -0.1]) cylinder(d = clear_d, h = t + 0.2, $fn = 24);
            // inboard connector -> half M3: blind pilot from the top face
            translate([hci_x, 0, t - (p_sail_hc_screw_len() - t) - 0.5]) cylinder(d = pilot_wd, h = p_sail_hc_screw_len() - t + 0.6, $fn = 24);
            translate([half_tip + 0.1, 0, t / 2]) rotate([0, -90, 0])
                cylinder(d = p_sail_eye_pilot_d(), h = p_sail_eye_shank() + 0.6, $fn = 16);
        }
    // Crossbar connector, local Z 0..t: hub bore from below, flange screw
    // holes, half-joint pilots (outboard) and clearance holes (inboard), hex-key hole (+Y).
    module connector_local()
        difference() {
            translate([-sf_conn_half_l(), -conn_w / 2, 0]) cube([2 * sf_conn_half_l(), conn_w, t]);
            translate([-batten_r - t / 2, -conn_w / 2 - 0.1, -0.1]) cube([t, conn_w / 2 + 0.1, t + 0.2]);
            translate([ batten_r - t / 2, 0, -0.1])                  cube([t, conn_w / 2 + 0.1, t + 0.2]);
            translate([0, 0, -0.1]) cylinder(d = p_sail_connector_axle_hole_d(), h = t + 0.2, $fn = 32);
            translate([0, 0, -0.1]) cylinder(d = sh_hub_bore_d(), h = sh_hub_bore_depth() + 0.1, $fn = 48);
            flange_holes() translate([0, 0, -0.1]) cylinder(d = clear_d, h = t + 0.2, $fn = 24);
            for (sx = [-1, 1]) translate([sx * hc_x, 0, -0.1]) cylinder(d = pilot_wd, h = t + 0.2, $fn = 24);
            for (sx = [-1, 1]) translate([sx * hci_x, 0, -0.1]) cylinder(d = clear_d, h = t + 0.2, $fn = 24);
            translate([0, 0, p_flange_hub_screw_z()])   // connector underside = flange top
                rotate([-90, 0, 0]) cylinder(d = p_flange_hub_key_hole_d(), h = conn_w / 2 + 0.1, $fn = 24);
        }
    // Sail batten, local: t x batten_w x batten_h, notches from the +Y edge
    // (upper: 2t, margin below the top; lower: t, at the rail).
    module batten_local()
        difference() {
            cube([t, batten_w, batten_h]);
            translate([-0.1, batten_w / 2, batten_h - p_sail_batten_top_margin() - 2 * t]) cube([t + 0.2, batten_w / 2 + 0.1, 2 * t]);
            translate([-0.1, batten_w / 2, rail_z0 - batten_z0]) cube([t + 0.2, batten_w / 2 + 0.1, t]);
        }
    // In place: the -X batten as modelled, the +X one mirrored (notches face the bars).
    module battens_native()
        difference() {
            for (side = [-1, 1])
                translate([side * batten_r - t / 2, -batten_w / 2, batten_z0])
                    if (side < 0) batten_local();
                    else translate([0, batten_w, 0]) mirror([0, 1, 0]) batten_local();
            if (show_braces) brace_pilots();
            joint_cuts_wood();
        }
    module rails_native()
        difference() {
            both() difference() {
                translate([rail_in, -rail_w / 2, rail_z0]) cube([rail_tip - rail_in, rail_w, t]);
                translate([batten_r - t / 2, 0, rail_z0 - 0.1]) cube([t, rail_w / 2 + 0.1, t + 0.2]);
            }
            hugger_bolt_axes([0, 180]) translate([0, 0, rail_z0 - 0.1]) cylinder(d = clear_d, h = t + 0.2, $fn = 24);
            if (show_braces) brace_pilots();
            joint_cuts_wood();
            both() eye_bot_axis() translate([0, 0, -p_sail_eye_shank() - 0.5])
                cylinder(d = p_sail_eye_pilot_d(), h = p_sail_eye_shank() + 0.6, $fn = 16);
        }
    module brace_2d() {
        zb = rail_z0 + t;
        polygon([[sail_inner + p_sail_brace_leg(), zb], [sail_inner + sf_brace_reach(), zb],
                 [sail_inner, zb + sf_brace_reach()], [sail_inner, zb + p_sail_brace_leg()]]);
    }
    module braces_native()
        difference() {
            both() translate([0, t / 2, 0]) rotate([90, 0, 0]) linear_extrude(height = t) brace_2d();
            both() {
                brace_foot_axis(-0.1) cylinder(d = clear_d, h = sf_brace_face_h() + 1, $fn = 24);
                brace_foot_axis(sf_brace_floor_h()) cylinder(d = p_sail_brace_cb_d(), h = 20, $fn = 32);
                brace_top_axis(-0.1) cylinder(d = clear_d, h = sf_brace_face_h() + 1, $fn = 24);
                brace_top_axis(sf_brace_floor_h()) cylinder(d = p_sail_brace_cb_d(), h = 20, $fn = 32);
            }
        }
    // Sails: from the batten's outer face out to the tips, between the rail
    // tops and the halves' undersides, plus a one-board fold-over tab at each
    // bar; stopped at the brace's outer edge. 0.1 mm membrane.
    module sails_native() {
        z_bot = rail_z0 + t; z_top = half_z0;
        assert(z_top > z_bot, "sail frame: no room left for the sails.");
        both() translate([0, 0.05, 0]) rotate([90, 0, 0]) linear_extrude(height = 0.1)
            difference() {
                polygon([[sail_inner, z_bot - t], [rail_tip, z_bot - t], [rail_tip, z_bot],
                         [half_tip, z_top], [half_tip, z_top + t], [sail_inner, z_top + t]]);
                if (show_braces)
                    polygon([[sail_inner - 1, z_bot], [sail_inner + sf_brace_reach(), z_bot],
                             [sail_inner - 1, z_bot + sf_brace_reach() + 1]]);
            }
    }
    module screw_eye() {   // ring flat (horizontal) so the cord passes straight through
        translate([0, 0, -p_sail_eye_shank()]) cylinder(d = p_sail_eye_wire_d(), h = p_sail_eye_shank() + p_sail_eye_neck() + 0.5, $fn = 16);
        translate([0, 0, sf_eye_c()]) rotate([90, 0, 0])
            rotate_extrude($fn = 32) translate([(p_sail_eye_id() + p_sail_eye_wire_d()) / 2, 0]) circle(d = p_sail_eye_wire_d(), $fn = 12);
    }
    module hardware_native() color(hw_col) both() {
        rb_axis() { cylinder(d = 3, h = p_sail_rb_screw_len(), $fn = 16); translate([0, 0, -2]) cylinder(d = 5.5, h = 2, $fn = 24); }
        if (show_hugger) bl_axis() { cylinder(d = 3, h = p_sail_bl_screw_len(), $fn = 16); translate([0, 0, -2]) cylinder(d = 5.5, h = 2, $fn = 24); }
        hc_axis() { cylinder(d = 3, h = p_sail_hc_screw_len(), $fn = 16); translate([0, 0, -2]) cylinder(d = 5.5, h = 2, $fn = 24); }
        hci_axis() { cylinder(d = 3, h = p_sail_hc_screw_len(), $fn = 16); translate([0, 0, -2]) cylinder(d = 5.5, h = 2, $fn = 24); }
        if (show_braces) {
            brace_foot_axis(-brace_into) cylinder(d = 3, h = p_sail_brace_screw_len(), $fn = 16);
            brace_foot_axis(sf_brace_floor_h()) cylinder(d = 5.5, h = 2, $fn = 24);
            brace_top_axis(-brace_into) cylinder(d = 3, h = p_sail_brace_screw_len(), $fn = 16);
            brace_top_axis(sf_brace_floor_h()) cylinder(d = 5.5, h = 2, $fn = 24);
        }
    }
    module eyes_native() {
        color([0.75, 0.75, 0.78]) both() { eye_bot_axis() screw_eye(); eye_top_axis() screw_eye(); }
        if (show_tip_lines) color([0.9, 0.9, 0.2]) both() hull() {
            translate([rail_tip + sf_eye_c(), 0, eye_bot_z]) sphere(d = p_sail_line_d(), $fn = 12);
            translate([half_tip + sf_eye_c(), 0, eye_top_z]) sphere(d = p_sail_line_d(), $fn = 12);
        }
    }

    module native_group() {
        sf_wood(rail_col, colored) translate([0, 0, half_z0]) both() top_half_local();
        sf_wood(conn_col, colored) translate([0, 0, conn_z0]) connector_local();
        sf_wood(batten_col, colored) battens_native();
        sf_wood(rail_col, colored) rails_native();
        if (show_braces) sf_wood(brace_col, colored) braces_native();
        if (show_hugger) translate([0, 0, rail_z0]) {
            color([0.95, 0.55, 0.10]) hugger();
            color([0.08, 0.08, 0.08]) hugger_tape();
            if (show_hardware) color(hw_col) hugger_bolts();
        }
        if (show_hardware) {
            hardware_native();
            eyes_native();
            translate([0, 0, sh_flange_z0()]) flange_coupling();
        }
        if (show_sails) color([1, 1, 1]) sails_native();
    }

    if (part == "assembly") translate([0, 0, -batten_z0]) native_group();
    else if (part == "native_assembly") native_group();
    else if (part == "top_bar_half") sf_wood(rail_col, colored) top_half_local();
    else if (part == "top_bar_connector") sf_wood(conn_col, colored) connector_local();
    else if (part == "sail_batten") sf_wood(batten_col, colored)
        translate([p_sail_batten_r() + t / 2, batten_w / 2, -batten_z0])
            difference() {   // the -X batten with its holes, moved to the origin
                translate([-batten_r - t / 2, -batten_w / 2, batten_z0]) batten_local();
                if (show_braces) brace_pilots();
                joint_cuts_wood();
            }
    else if (part == "bottom_bars") sf_wood(rail_col, colored) rails_native();
    else if (part == "braces") sf_wood(brace_col, colored) braces_native();
    else if (part == "sails") sails_native();
    else assert(false, str("sail frame: unknown part ", part));

    echo(str("SAIL FRAME: connector ", 2 * sf_conn_half_l(), " long, Z ", conn_z0, " .. ", conn_z0 + t,
             " over the cap face; halves r ", half_in, " .. ", half_tip, " (", half_tip - half_in, " long), Z ", half_z0, " .. ", conn_z0,
             "; sail battens ", t, " x ", batten_w, " x ", batten_h, " at r ", batten_r,
             "; rails r ", rail_in, " .. ", rail_tip, " (", rail_tip - rail_in, " long), Z ", rail_z0, " .. ", rail_z0 + t,
             "; braces ", p_sail_brace_w(), " x ", t, ", long edge ", sf_brace_reach() * sqrt(2),
             "; tip cords ", sqrt(pow(rail_tip - half_tip, 2) + pow(eye_top_z - eye_bot_z, 2)), " mm eye to eye."));
    echo(str("SAIL FRAME: ", len(screws), " screws per side checked pairwise; closest shanks ",
             min([for (g = screw_gaps) g[0]]), " mm apart (need ", p_sail_screw_min_gap(), ")."));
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
    p_solar_slot_rear_wood();   // v8.6.0: 2t (was t)

rear_fin_solar_notch_x0 =
    rear_fin_width
    - rear_fin_solar_right_inset
    - rear_fin_solar_notch_width;

rear_shaft_rear_x =
    p_rear_shaft_rear_x();   // v8.6.0: independent of the solar slot

// Actual green/yellow overlap is X=0..rear_shaft_rear_x.
// Yellow opens from the front, green from the rear, meeting halfway.
rear_joint_slot_depth = rear_shaft_rear_x / 2;
rear_joint_meet_x = rear_joint_slot_depth;

rear_green_slot_inset_x =
    rear_joint_meet_x - rear_half_lap_clearance / 2;

rear_solar_holder_x0 =
    rear_fin_solar_notch_x0;

rear_solar_holder_z0 =
    rf_solar_holder_z0();   // v8.6.0: on the upper shaft's top face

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
                          colored = enable_color_coding,
                          logo = show_labels);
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
// TOP: CONTROL TOWER + CAGE-LESS SAIL FRAME (turtle v1.2, v8.0.0)
// ============================================================================
// Upright local frame: origin = the plug's bottle-mouth (cap) tip, +Z out of
// the top port. The control tower (pipe, plug, boards, master cap) is fixed;
// the sail frame, Hugger, axle, flange coupling and lower collar turn together
// about the axle (sail_rotation_angle). No rotating cage (v1.1 only).
// cap_above_eco = the master cap face above the Ecojoiner's top face, from
// this assembly's own seating; the frame's low end (rails, Hugger, batten
// bottoms) follows it.
module hope_turtle_sail_apparatus(cap_above_eco = p_ctrl_cap_face_above_eco(),
                                  sail_rotation_angle = 0,
                                  curve_segments = 90) {
    cap_face_z = ct_overall_len();                    // master cap outer face above the mouth tip
    tower_z0   = ct_mouth_len() + p_plug_disk_t();     // tower frame Z = 0 (pipe bottom end)
    // buttons in the master cap's holes, poking up past its face (display)
    b_off = p_cap_button_offset();
    b_cc  = sqrt(pow(p_cap_button_center_r(), 2) - pow(b_off, 2));

    assert(abs(cap_above_eco - p_ctrl_cap_face_above_eco()) < 0.001,
           str("TOP: the full turtle seats the tower ", cap_above_eco, " mm from the cap face to the Ecojoiner face, ",
               "but p_ctrl_cap_face_above_eco() is ", p_ctrl_cap_face_above_eco(),
               " -- the standalone sail frame and the website would disagree."));

    module fixed_control_tower_unit() {
        translate([0, 0, tower_z0])
            control_tower(show_cap = true, show_cage = false, show_axle_hardware = false, fn = printed_part_fn);
        color([1.0, 0.25, 0.65])
            for (s = [-1, 1]) translate([b_off, s * b_cc, cap_face_z - p_cap_master_roof_t()])
                cylinder(h = p_cap_master_roof_t() + 2, d = p_cap_button_d());
    }
    // In the sail frame's native frame (Z = 0 on the cap face). The sail
    // plane lies along local X, as v1.1's did after its install turns.
    module rotating_sail_unit()
        translate([0, 0, cap_face_z])
            rotate([0, 0, sail_rotation_angle]) {
                sail_frame(part = "native_assembly", cap_above_eco = cap_above_eco,
                           colored = enable_color_coding, show_hardware = true,
                           show_sails = sim_detail != "no_sails", curve_segments = curve_segments);
                axle_hardware(show_flange = false, fn = printed_part_fn);   // the frame draws the flange
            }

    if (sim_component == "" || sim_component == "control_housing") fixed_control_tower_unit();
    if (sim_component == "" || sim_component == "sail_unit") rotating_sail_unit();
    echo(str("TOP: master cap face ", cap_face_z, " above the mouth tip, ", cap_above_eco,
             " above the Ecojoiner face; Hugger underside ", p_hugger_eco_clearance(), " mm over it."));
}
// END TOP SAIL MODULE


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
                    cap_above_eco = ct_overall_len() - top_sail_cap_insertion,
                    sail_rotation_angle = sail_rotation_angle,
                    curve_segments = sail_curve_segments);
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
echo("TOP SAIL control tower axis world XY = ",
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
    // v8.11.0: the aid label on the front Long John's upper end, facing the bow.
    eco_centered_rectangle([0, 0, 0], true, true, ecc,
                           aid_label = show_labels && sim_component == "",
                           aid_flip = true);

    eco_centered_rectangle([0, frame_step_tilt, frame_step_spin],
                           false, false, ecc);

    // Frame 3: through-bolt only the physical DOWN ballast-port clamp pairs
    // (pre-orientation +Y).
    eco_centered_rectangle([frame_step_tilt, 0, frame_step_spin],
                           true, false, ecc,
                           aid_label = show_labels && sim_component == "");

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
