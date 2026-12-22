// ==========================================================================
//  Turtle Body -- OLED bezel v1.1  (fixed component, standalone)
// --------------------------------------------------------------------------
//  v1.1 (2026-11-26): the foundation sits OVER the OLED with a flat top;
//  the solid facade prints flat-side down with a curved top and clicks onto
//  male pegs. Supersedes v1 (skirt-over-foundation with side V snaps).
//  Module dimensions updated to caliper measurements the same day. Foundation
//  was 3.5 mm in total (now 4.5), sits flush on the mounting surface around the PCB
//  (no spacers, no wire exits), and frames the
//  glass rather than covering it; screw heads hide in the facade.
//
//  2026-12-15, after the first foundation print: the PCB's square corners hit
//  the pocket's rounded corners and the side walls were too shallow. Pocket
//  corners are now square, PCB clearance 0.2 -> 0.5 per side, footprint
//  39 x 37 -> 40 x 38, and the walls reach 1 mm further down (back_gap), so
//  the foundation is 4.5 mm tall. The facade follows: reprint both parts.
//
//  Two printed parts for the turtle's primary display, a 1.3" 128x64
//  SSD1106/SH1106 I2C OLED module (PCB 36 x 34 x 1.0, four Ø3 corner holes
//  at 30.5 x 28.5, glass 34.5 wide, active area 29.42 x 14.7).
//
//    FOUNDATION  4.5 mm tall in total. Its rim sits flush on the mounting
//                surface all round the PCB; a pocket in its underside takes
//                the PCB and 1 mm of parts behind it, and the pocket ceiling bears on the PCB front.
//                A window the size of the glass opens through it, so the
//                glass shows and the flat top stands 0.5 mm above the glass.
//                The four OLED screws go foundation -> PCB -> mounting
//                surface, so the same screws hold both; the heads sit on the
//                foundation's top. Four male snap pegs stand up from the top.
//    FACADE      a solid frame, flush with the foundation's sides, that sits
//                on the flat top, covers the glass edges with a 0.5 mm air
//                gap and hides the screw heads in pockets in its underside.
//                Its flat underside prints on the bed, so the top can curve:
//                a rounded outer edge and a rounded window lip. Four female
//                holes in the underside click over the pegs.
//
//    section through Y (installed):
//
//            ____facade_____  window  _____facade____
//           (     (head)    \_______/               )
//           |_peg_hole_|__screw_|_______________|_____|  <- flat joint
//           |foundation|    glass (gap above)    |    |
//           |  rim  ======== PCB ================| rim|
//   ===================== mounting surface =================
//
//  Local frame: origin = PCB centre in XY, Z = 0 = mounting surface,
//  +Y = header edge (pins VCC GND SCL SDA), +Z = toward the viewer.
//  Units mm. Fits marked "per side" are radial/one-sided.
//
//  The PCB's back stands back_gap (1 mm) off the mounting surface, which makes
//  room for the parts and solder joints there. Nothing printed supports the
//  PCB from behind. There is no wire exit in the bezel: wires (or the header)
//  go through the mounting surface, which must clear anything taller than 1 mm.
//
//  NOT a build/ bundle: fixed_components/ is outside build/build.py and
//  lib/params.scad -- edit this file directly.
//
//  !! The 2026-12-15 revision is not printed, fitted or tested. PCB, hole and glass positions are the
//  !! user's caliper measurements (2026-11-26); glass width and active area
//  !! are the seller's table. Those measurements still place the bottom
//  !! holes' top edges 0.25 mm under the glass, which cannot be right -- see
//  !! the echo; re-measure the bottom hole-to-glass gap.
//
//  Print (Ender 3, 0.16 mm layers): foundation top-up (pegs up). The PCB
//  pocket ceiling is a 1.96 mm (12-layer) step bridged across ~36 mm above
//  and below the glass window; it bears on the PCB, so sag only adds clamp.
//  Facade flat-underside down. No supports.
//
//  SPDX-License-Identifier: CERN-OHL-S-2.0
// ==========================================================================

/* [Part] */
part = "assembly";         // [assembly, foundation, facade, print]
explode = 0;               // assembly only: lift the facade by this much

/* [OLED module -- measured 2026-11-26 unless noted] */
pcb_w          = 36.0;     // X (seller drawing)
pcb_h          = 34.0;     // Y (seller drawing)
pcb_t          = 1.0;      // measured
hole_pitch_x   = 30.5;     // centre-to-centre, measured
hole_pitch_y   = 28.5;     // centre-to-centre, user value 2026-11-26
pcb_hole_d     = 3.0;      // measured
glass_w        = 34.5;     // seller table
glass_t        = 2.0;      // glass + adhesive: PCB with glass measures 3.0
glass_from_top = 5.8;      // +Y PCB edge -> glass top edge, measured
glass_from_bot = 4.0;      // glass bottom edge -> -Y PCB edge, measured
active_w       = 29.42;    // seller table
active_h       = 14.7;     // seller table (64 px x 0.23)
active_from_glass_bot = 4.0; // dark glass below the pixels, measured
flex_w         = 14.5;     // ribbon (FPC) on the lower (-Y) front edge (seller drawing)
header_w       = 11.0;     // 4 x 2.54 pitch + pads, centred on the +Y edge
header_y_in    = 3.2;      // header pads reach this far in from the +Y edge

/* [Screws -- 4x M2.5 pan head] */
screw_clear_d  = 2.9;      // M2.5 clearance (PCB holes are Ø3)
screw_head_d   = 5.0;      // DIN 7985 M2.5
screw_head_h   = 2.0;
head_fit       = 0.2;      // per side, head pocket in the facade underside
head_gap       = 0.2;      // pocket deeper than the head

/* [Foundation] */
found_t        = 4.5;      // whole foundation height, mounting surface to top (3.5 + back_gap)
back_gap       = 1.0;      // side walls reach this far past the PCB's back (user, 2026-12-15)
found_over     = 2.0;      // footprint past the PCB edge, per side
pcb_fit        = 0.5;      // per side, PCB in the underside pocket (0.2 was too tight in print)
pcb_pocket_r   = 0;        // pocket corners: square, like the PCB's (0.6 hit the PCB corners)
pcb_seat       = 0.04;     // pocket ceiling this far below the PCB front, so the
                           // foundation clamps the PCB, not the rim
glass_fit      = 0.3;      // per side, glass in the foundation window
found_r        = 2.0;      // outer corner radius
relief_d       = 0.8;      // blind underside relief over header solder joints and the FPC

/* [Facade] */
facade_h       = 3.5;      // thickness at the flat top
facade_over    = 0.0;      // facade overhang past the foundation per side (0 = flush)
edge_round_r   = 1.5;      // rounded outer top edge
window_margin  = 0.8;      // window past the active area, per side (at the underside)
window_r       = 0.8;      // window corner radius (at the underside)
window_round_r = 1.2;      // rounded window lip
steps          = 10;       // curve facets per quarter round

/* [Snap pegs] */
peg_d          = 3.0;      // 3.0 so a peg fits the 5.2 mm band below the glass
peg_h          = 2.0;
peg_x          = 8.0;      // pegs at +/-peg_x, centred in the bands above and below the window
peg_tip_chamfer= 0.4;
peg_slit_w     = 0.8;      // slit across the peg so it can squeeze
peg_slit_depth = 1.6;
peg_bump       = 0.2;      // radial V bump on the peg
peg_bump_z     = 1.2;      // bump centre above the foundation top
peg_fit        = 0.15;     // per side, peg in the hole (bump interference = peg_bump - peg_fit)
hole_extra     = 0.3;      // hole deeper than the peg

/* [Render] */
$fn = 48;

// ---- derived ------------------------------------------------------------
eps          = 0.01;
glass_h      = pcb_h - glass_from_top - glass_from_bot;
glass_offset_y = (glass_from_bot - glass_from_top) / 2;   // glass centre vs PCB centre (+Y)
glass_y0     = -pcb_h / 2 + glass_from_bot;
glass_y1     = pcb_h / 2 - glass_from_top;
active_offset_y = glass_y0 + active_from_glass_bot + active_h / 2;

found_w      = pcb_w + 2 * found_over;
found_h      = pcb_h + 2 * found_over;
pcb_top      = back_gap + pcb_t;
glass_top    = pcb_top + glass_t;
found_top    = found_t;
pocket_ceil  = pcb_top - pcb_seat;
gp_w         = glass_w + 2 * glass_fit;                 // foundation (glass) window
gp_h         = glass_h + 2 * glass_fit;
head_pocket_d= screw_head_d + 2 * head_fit;
head_pocket_h= screw_head_h + head_gap;

win_w        = active_w + 2 * window_margin;            // facade window (underside)
win_h        = active_h + 2 * window_margin;
fw_top       = glass_offset_y + gp_h / 2;               // foundation window edges
fw_bot       = glass_offset_y - gp_h / 2;

holes        = [for (sx = [-1, 1], sy = [-1, 1]) [sx * hole_pitch_x / 2, sy * hole_pitch_y / 2]];

// does a circle of radius r at p overlap the glass window rectangle?
function hits_glass(p, r) =
    let(dx = max(abs(p.x) - gp_w / 2, 0),
        dy = max(p.y - (glass_offset_y + gp_h / 2), (glass_offset_y - gp_h / 2) - p.y, 0))
    dx * dx + dy * dy < r * r;

fac_w        = found_w + 2 * facade_over;
fac_h        = found_h + 2 * facade_over;
fac_r        = found_r + facade_over;

peg_y_top    = (fw_top + found_h / 2) / 2;
peg_y_bot    = (fw_bot - found_h / 2) / 2;
pegs         = [for (sx = [-1, 1], y = [peg_y_top, peg_y_bot]) [sx * peg_x, y]];
peg_hole_d   = peg_d + 2 * peg_fit;

// facade top height at distance `in` from its outer edge (rounded edge profile)
function fac_z_at(in) = in >= edge_round_r ? facade_h
    : facade_h - edge_round_r + sqrt(pow(edge_round_r, 2) - pow(edge_round_r - in, 2));

// ---- checks -------------------------------------------------------------
assert(glass_h > active_from_glass_bot + active_h, "active area does not fit on the glass");
assert(hole_pitch_x / 2 + pcb_hole_d / 2 < pcb_w / 2 && hole_pitch_y / 2 + pcb_hole_d / 2 < pcb_h / 2,
       "screw holes fall off the PCB");
assert(screw_clear_d <= pcb_hole_d, "screw clearance larger than the PCB hole");
assert(win_w <= glass_w && active_offset_y + win_h / 2 <= glass_y1 && active_offset_y - win_h / 2 >= glass_y0,
       "facade window runs past the glass");
assert(found_top - glass_top >= 0.3, "foundation top less than 0.3 mm above the glass -- facade would touch it");
assert(found_over - pcb_fit >= 1.2, "side wall around the PCB thinner than 1.2 mm");
assert(found_r - sqrt(2) * max(0, found_r - (found_over - pcb_fit)) >= 1.2,
       "foundation wall thinner than 1.2 mm at the pocket corners");
assert(pcb_seat >= 0 && pocket_ceil > 0, "PCB pocket ceiling must sit at or just below the PCB front");
assert(gp_w / 2 <= found_w / 2 - 0.8 && gp_h / 2 + abs(glass_offset_y) <= found_h / 2 - 0.8,
       "less than 0.8 mm of foundation wall beside the glass window");
assert(min(found_h / 2 - fw_top, fw_bot + found_h / 2) >= peg_d + 2,
       "band above/below the window too narrow for the pegs");
for (p = pegs, h = holes)
    assert(norm(p - h) >= peg_d / 2 + head_pocket_d / 2 + 0.8, "peg too close to a screw-head pocket");
for (h = holes)
    assert(abs(h.x) - head_pocket_d / 2 >= win_w / 2 + window_round_r + 0.5
           || h.y - head_pocket_d / 2 >= active_offset_y + win_h / 2 + window_round_r + 0.5
           || h.y + head_pocket_d / 2 <= active_offset_y - win_h / 2 - window_round_r - 0.5,
           "screw-head pocket breaks into the facade window");
for (h = holes)
    assert(fac_z_at(min(fac_w / 2 - abs(h.x), fac_h / 2 - abs(h.y)) - head_pocket_d / 2) >= head_pocket_h + 1.0,
           "less than 1 mm of facade over a screw head");
assert(screw_head_d / 2 <= min(found_w / 2 - hole_pitch_x / 2, found_h / 2 - hole_pitch_y / 2) + 0.5,
       "screw head hangs well past the foundation edge");
assert(peg_x + peg_d / 2 < found_w / 2 - 0.8, "peg too close to the foundation edge");
assert(peg_bump > peg_fit, "peg bump never engages");
assert(peg_bump_z + peg_bump < peg_h - peg_tip_chamfer, "peg bump runs into the tip chamfer");
for (p = pegs)
    assert(fac_z_at(fac_h / 2 - abs(p.y) - peg_hole_d / 2) >= peg_h + hole_extra + 1.0
        && fac_z_at(fac_w / 2 - abs(p.x) - peg_hole_d / 2) >= peg_h + hole_extra + 1.0,
       "less than 1 mm of facade above a peg hole");
assert(win_w / 2 + window_round_r <= fac_w / 2 - edge_round_r - 0.5
       && active_offset_y + win_h / 2 + window_round_r <= fac_h / 2 - edge_round_r - 0.5
       && active_offset_y - win_h / 2 - window_round_r >= -fac_h / 2 + edge_round_r + 0.5,
       "window lip and outer edge rounds overlap -- no flat top left");
assert(window_round_r < facade_h && edge_round_r < facade_h, "rounds deeper than the facade");

for (h = holes) if (hits_glass(h, pcb_hole_d / 2 - glass_fit))
    echo(str("WARNING: PCB hole at ", h, " lies partly under the glass -- the measurements disagree; re-measure"));
for (h = holes) if (hits_glass(h, screw_head_d / 2))
    echo(str("NOTE: screw head at ", h, " overhangs the glass window; it bears on a partial ring of foundation"));
echo(str("OLED bezel v1.1: foundation ", found_w, " x ", found_h, " x ", found_t,
         " (top ", found_top - glass_top, " above the glass, PCB pocket ", pocket_ceil, " deep)",
         " | facade ", fac_w, " x ", fac_h, " x ", facade_h, " | total height ", found_t + facade_h,
         " | glass ", glass_w, " x ", glass_h, " | window ", win_w, " x ", win_h,
         " at y ", active_offset_y, " | peg interference ", peg_bump - peg_fit));

// ---- helpers ------------------------------------------------------------
module rrect(w, h, r) {
    rr = max(0.01, min(r, min(w, h) / 2 - eps));
    offset(r = rr) square([w - 2 * rr, h - 2 * rr], center = true);
}

module rprism(w, h, r, z0, z1) {
    translate([0, 0, z0]) linear_extrude(height = z1 - z0) rrect(w, h, r);
}

module slice(w, h, r, z) { rprism(w, h, r, z - eps, z); }

// ---- foundation ---------------------------------------------------------
module snap_peg() {
    difference() {
        union() {
            cylinder(d = peg_d, h = peg_h - peg_tip_chamfer);
            translate([0, 0, peg_h - peg_tip_chamfer - eps])
                cylinder(d1 = peg_d, d2 = peg_d - 2 * peg_tip_chamfer, h = peg_tip_chamfer + eps);
            // V bump (45 deg both faces)
            translate([0, 0, peg_bump_z - peg_bump])
                cylinder(d1 = peg_d, d2 = peg_d + 2 * peg_bump, h = peg_bump);
            translate([0, 0, peg_bump_z - eps])
                cylinder(d1 = peg_d + 2 * peg_bump, d2 = peg_d, h = peg_bump + eps);
        }
        translate([-peg_slit_w / 2, -peg_d, peg_h - peg_slit_depth])
            cube([peg_slit_w, 2 * peg_d, peg_slit_depth + 1]);
    }
}

module oled_bezel_foundation() {
    difference() {
        rprism(found_w, found_h, found_r, 0, found_top);
        // PCB pocket in the underside; the rim around it sits on the mounting surface
        rprism(pcb_w + 2 * pcb_fit, pcb_h + 2 * pcb_fit, pcb_pocket_r, -1, pocket_ceil);
        // glass window
        translate([0, glass_offset_y, 0]) rprism(gp_w, gp_h, 0.5, -1, found_top + 1);
        // screw clearance
        for (h = holes) translate([h.x, h.y, -1]) cylinder(d = screw_clear_d, h = found_t + 2);
        // blind reliefs over header solder joints (+Y) and the FPC (-Y); inside the PCB outline
        translate([-header_w / 2, pcb_h / 2 - header_y_in, pocket_ceil - eps])
            cube([header_w, header_y_in, relief_d + eps]);
        translate([-(flex_w + 2) / 2, -pcb_h / 2, pocket_ceil - eps])
            cube([flex_w + 2, glass_y0 + pcb_h / 2 + eps, relief_d + eps]);
    }
    for (p = pegs) translate([p.x, p.y, found_top - eps]) snap_peg();
}

// ---- facade (local: Z = 0 at its flat underside) ------------------------
module facade_outer() {
    hull() {
        slice(fac_w, fac_h, fac_r, eps);
        for (k = [0 : steps]) {
            a  = 90 * k / steps;
            in = edge_round_r * (1 - cos(a));
            slice(fac_w - 2 * in, fac_h - 2 * in, fac_r - in,
                  facade_h - edge_round_r + edge_round_r * sin(a));
        }
    }
}

module facade_window() {
    translate([0, active_offset_y, 0]) {
        rprism(win_w, win_h, window_r, -1, facade_h - window_round_r + eps);
        for (k = [0 : steps - 1])
            hull() for (j = [k, k + 1]) {
                a   = 90 * j / steps;
                out = window_round_r * (1 - cos(a));
                slice(win_w + 2 * out, win_h + 2 * out, window_r + out,
                      facade_h - window_round_r + window_round_r * sin(a) + (j == steps ? 1 : 0));
            }
    }
}

module peg_hole() {
    d = peg_hole_d;
    bz = peg_bump_z;
    translate([0, 0, -eps]) cylinder(d = d, h = peg_h + hole_extra + eps);
    // entry chamfer
    translate([0, 0, -eps]) cylinder(d1 = d + 0.8, d2 = d, h = 0.4);
    // V groove matching the bump
    translate([0, 0, bz - peg_bump]) cylinder(d1 = d, d2 = d + 2 * peg_bump, h = peg_bump);
    translate([0, 0, bz - eps]) cylinder(d1 = d + 2 * peg_bump, d2 = d, h = peg_bump + eps);
}

module oled_bezel_facade() {
    difference() {
        facade_outer();
        facade_window();
        for (p = pegs) translate([p.x, p.y, 0]) peg_hole();
        for (h = holes) translate([h.x, h.y, -1]) cylinder(d = head_pocket_d, h = head_pocket_h + 1);
    }
}

// ---- references (F5 only) -----------------------------------------------
module oled_module_ref() {
    color([0.1, 0.3, 0.75])
        translate([0, 0, back_gap]) linear_extrude(height = pcb_t)
            difference() {
                square([pcb_w, pcb_h], center = true);
                for (h = holes) translate(h) circle(d = pcb_hole_d);
            }
    color([0.05, 0.05, 0.08]) translate([-glass_w / 2, glass_y0, pcb_top])
        cube([glass_w, glass_h, glass_t]);
    color([0.15, 0.4, 0.95]) translate([-active_w / 2, active_offset_y - active_h / 2, glass_top - 0.05])
        cube([active_w, active_h, 0.1]);
    color([0.85, 0.6, 0.15]) translate([-flex_w / 2, -pcb_h / 2 + 1.5, pcb_top])
        cube([flex_w, glass_y0 + pcb_h / 2 - 1.5, 0.3]);
    color("silver") for (h = holes) {
        translate([h.x, h.y, found_top]) cylinder(d = screw_head_d, h = screw_head_h);
    }
}

module board_ref() {
    color([0.6, 0.45, 0.3]) translate([-32, -32, -12]) cube([64, 64, 12]);
}

// ---- dispatch -----------------------------------------------------------
if (part == "foundation") {
    oled_bezel_foundation();                                         // pegs up
} else if (part == "facade") {
    oled_bezel_facade();                                             // flat underside down
} else if (part == "print") {
    translate([-(found_w / 2 + 3), 0, 0]) oled_bezel_foundation();
    translate([fac_w / 2 + 3, 0, 0]) oled_bezel_facade();
} else {
    color([0.55, 0.55, 0.55]) oled_bezel_foundation();
    %oled_module_ref();
    %board_ref();
    color([0.15, 0.55, 0.45], 0.85) translate([0, 0, found_top + explode]) oled_bezel_facade();
}
