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
printed_part_fn = 48;   // cap, cage, control container in this assembly only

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
fin_board_width       = 93;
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
use <../lib/params.scad>
use <../lib/bottle_mockup.scad>
use <../lib/ecojoiner.scad>
use <../lib/ballast_fin.scad>
use <../lib/sand_ballast.scad>   // v6.7.0 EXPERIMENTAL: sand box under the bottom bottle
use <../lib/rear_fin.scad>      // wooden parts; the visible solar panel + screws stay embedded below
use <../lib/fin_ruler.scad>
use <../lib/head_fin.scad>      // v5.8.0 EXPERIMENTAL: front (head) fin on the -X port
use <../lib/control_cap.scad>   // v7.1.0: control_cap_master() -- the production cap
use <../lib/control_container.scad>   // v7.1.0: PVC control container (replaces the cut bottle)
use <../lib/sail_shaft.scad>    // TB-04/TB-08: 59 mm uniform round shaft + magnet recess
use <../lib/control_cage.scad>
use <../lib/sail_frame.scad>   // wooden sail frame (TB-01/TB-02)


// ============================================================================
// LIGHTWEIGHT ROTATIONAL PROFILES
// ============================================================================

// Shared material selector for wooden geometry only.
// wood_color() + m6_bolt_placeholder() now come from lib/util.scad
use <../lib/util.scad>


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

rear_fin_height =
    3 * rear_bottle_diameter;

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
    3 * rear_wood_thickness;

rear_solar_holder_thickness =
    rear_wood_thickness;

rear_red_yellow_slot_depth =
    1.5 * rear_wood_thickness;

rear_solar_holder_notch_depth =
    rear_red_yellow_slot_depth;

rear_solar_holder_bottom_chamfer =
    1.5 * rear_wood_thickness;

rear_solar_holder_notch_width =
    rear_fin_thickness + rear_solar_slot_clearance;


// --------------------------------------------------------------------------
// SHAFT + HOLDER POSITIONS
// --------------------------------------------------------------------------

rear_upper_green_top_offset =
    2 * rear_wood_thickness;

rear_upper_shaft_z1 =
    rear_fin_height - rear_upper_green_top_offset;

rear_upper_shaft_z0 =
    rear_upper_shaft_z1 - rear_shaft_thickness;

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

// Local +X points aft; the panel extends forward from the red crossbar.
// Its rear edge is flush with the holder's rear face, and its underside
// rests on the holder's top. Local Y remains centered across the crossbar.
rear_panel_corner_radius = 5;
rear_panel_x0 = rear_solar_holder_x0 + rear_solar_holder_thickness
                - solar_panel_height;
rear_panel_y0 = -solar_panel_width / 2;
rear_panel_mount_z = rear_fin_height;

// Visual M3 fasteners at the two holder-side panel corners.
// Center over the wooden crossbar; keep heads clear of rounded edges.
rear_panel_m3_side_inset = p_solar_panel_m3_inset();
rear_panel_m3_x = rear_solar_holder_x0 + rear_solar_holder_thickness / 2;
// v7.3.0: the panel's FRONT corners screw into the front solar holder.
rear_panel_front_m3_x = rf_front_holder_cx();
rear_panel_m3_y = solar_panel_width / 2 - rear_panel_m3_side_inset;
rear_panel_m3_shaft_diameter = 3;
rear_panel_m3_head_diameter = 6;
rear_panel_m3_head_height = 2;
rear_panel_m3_embed_depth = 10;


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
assert(2 * rear_solar_holder_bottom_chamfer + rear_solar_holder_notch_width
       < rear_solar_holder_length,
       "Solar holder is too narrow for the slot and corner chamfers.");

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
assert(rear_solar_holder_thickness > rear_panel_m3_head_diameter
       && rear_panel_m3_side_inset >= rear_panel_corner_radius
                                       + rear_panel_m3_head_diameter / 2
       && rear_panel_m3_y > rear_panel_m3_head_diameter / 2
       && rear_panel_m3_embed_depth < rear_solar_holder_height
                                    - rear_solar_holder_bottom_chamfer,
       "Solar M3 placeholders must fit on the panel and within solid holder wood.");


// ============================================================================
// REAR-FIN PART MODULES
// ============================================================================

// [M7] module rear_fin_part() -> lib/rear_fin.scad


// [M7] module rear_bottle_holder_shaft() -> lib/rear_fin.scad


// [M7] module rear_solar_panel_holder() -> lib/rear_fin.scad


module rear_solar_panel() {
    // Opaque dark-grey panel, with rounded plan-view corners and a flat base.
    // It follows the rear-fin installation transform, not the rotating sails.
    color([0.20, 0.22, 0.24])
        translate([rear_panel_x0, rear_panel_y0, rear_panel_mount_z])
            linear_extrude(height = solar_panel_thickness)
                hull() {
                    for (x = [rear_panel_corner_radius,
                              solar_panel_height - rear_panel_corner_radius])
                        for (y = [rear_panel_corner_radius,
                                  solar_panel_width - rear_panel_corner_radius])
                            translate([x, y])
                                circle(r = rear_panel_corner_radius, $fn = 48);
                }
}

module rear_solar_panel_screws() {
    // Head undersides sit on the panel. Shanks extend through its thickness
    // and 10 mm into the wood. Visual placeholders: no threads or drilled cuts.
    // v7.3.0: four corners -- rear pair into the red crossbar, front pair
    // into the front solar holder.
    color([0, 0, 0])
        for (side = [-1, 1], x = [rear_panel_m3_x, rear_panel_front_m3_x])
            translate([x, side * rear_panel_m3_y,
                       rear_panel_mount_z + solar_panel_thickness])
                union() {
                    cylinder(d = rear_panel_m3_head_diameter,
                             h = rear_panel_m3_head_height, $fn = 48);
                    translate([0, 0, -solar_panel_thickness - rear_panel_m3_embed_depth])
                        cylinder(d = rear_panel_m3_shaft_diameter,
                                 h = solar_panel_thickness + rear_panel_m3_embed_depth,
                                 $fn = 32);
                }
}

// v7.3.0: the two M3 x 30 screws that hold the front solar holder down on the
// upper green shaft. Heads sit on the counterbore floor, under the panel.
// Visual placeholders only.
module front_solar_holder_screws() {
    head_z = rear_solar_holder_z0 + rear_solar_holder_height - p_solar_m3_cbore_depth();
    color([0, 0, 0])
        for (side = [-1, 1])
            translate([rf_front_holder_cx(), side * p_solar_front_hole_y(), head_z]) {
                cylinder(d = rear_panel_m3_head_diameter,
                         h = rear_panel_m3_head_height, $fn = 32);
                translate([0, 0, -p_solar_front_screw_len()])
                    cylinder(d = rear_panel_m3_shaft_diameter,
                             h = p_solar_front_screw_len(), $fn = 16);
            }
}

assert(abs(rf_front_holder_x0() - rear_panel_x0) < 0.001,
       "Front solar holder must sit flush under the panel's front edge.");
assert(rear_panel_front_m3_x - rear_panel_m3_head_diameter / 2 > rear_panel_x0,
       "Panel front-corner M3 head must sit on the panel.");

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
    front_solar_panel_holder(solar_clear = rear_solar_slot_clearance,
                             colored = enable_color_coding);
    if (sim_detail != "no_panel") rear_solar_panel();
    rear_solar_panel_screws();
    front_solar_holder_screws();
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
        echo("SAIL: fixed control bottle and independently rotating cage/sails");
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

    // v7.1.0: the control unit is the PVC control container, not a cut
    // bottle. Its plug's bottle mouth replaces the bottle's, so the mouth tip
    // stays at the old cap tip (native Z = bottle_height) and the cap's outer
    // face sits one closed-container length below it (18; was the bottle cut
    // plane minus the roof, 25 -- the head and sails rise 7 mm).
    control_assembly_z =
        bottle_height - cc_overall_len();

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
    // v7.1.0: the control container (pipe + plug + circuit boards) in the
    // native frame. Container Z runs the other way from native Z: its plug
    // end (container Z = 0, the pipe's bottom end) sits one mouth + roof below
    // the mouth tip at native Z = bottle_height, its cap end at
    // control_assembly_z + roof.
    module positioned_control_container() {
        translate([cx, cy, bottle_height - cc_mouth_len() - top_disk_thickness])
            mirror([0, 0, 1])
                control_container(fn = printed_part_fn);
    }

    module fixed_control_bottle_unit() {
        // Upright coordinates, with the plug's mouth (cap) tip at the origin.
        translate([0, 0, bottle_height])
        rotate([180, 0, 0]) {
            translate([cx, cy, control_assembly_z]) {
                color([0.78, 0.78, 0.82])
                    control_cap_master(fn = printed_part_fn);
                button_preview_cylinders();
            }
            positioned_control_container();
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
        if (sim_component == "" || sim_component == "control_housing") fixed_control_bottle_unit();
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
    else if (part == "control_container") {
        positioned_control_container();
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
