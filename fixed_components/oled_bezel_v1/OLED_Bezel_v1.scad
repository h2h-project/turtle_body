// ==========================================================================
//  Turtle Body -- OLED bezel v1  (fixed component, standalone)
// --------------------------------------------------------------------------
//  SUPERSEDED by ../oled_bezel_v1.1 (foundation over the OLED, solid curved
//  facade on pegs). Kept for reference.
//
//  Two printed parts for the turtle's primary display, a 1.3" 128x64
//  SSD1106/SH1106 I2C OLED module (PCB 36 x 34, 4 corner holes, glass
//  34.5 x 23.0 x 1.4, active area 29.42 x 14.7).
//
//    FOUNDATION  a frame that goes around the OLED PCB. The PCB drops into
//                its pocket and rests on four corner pads; the SAME four
//                screws go through the PCB holes and the pads into the board,
//                so the OLED and the foundation are clamped down together.
//                The pads hold the PCB rear_clear above the board, which
//                leaves room for the parts on the back of the PCB and for the
//                wires, which leave through a slot on the header (+Y) side.
//    FACADE      the cosmetic frame. It snaps over the foundation: two
//                V beads inside its side skirts click into V grooves on the
//                foundation's +/-X walls. Its plate rests on the foundation's
//                top edge (a positive stop), so it never presses on the glass,
//                and it hides the screw heads. Pry it off at the notch on the
//                -Y (ribbon-cable) side.
//
//  Local frame: origin = PCB centre in XY, Z = 0 = the board surface,
//  +Y = the header edge (pins VCC GND SCL SDA), +Z = toward the viewer.
//  Units mm. Clearances marked "per side" are radial/one-sided.
//
//  NOT a build/ bundle: fixed_components/ is outside build/build.py and
//  lib/params.scad -- edit this file directly.
//
//  !! Not printed, fitted or tested. The hole pitch in Y, the glass and
//  !! active-area offsets in Y were READ OFF THE SELLER'S PHOTO, not measured.
//
//  Print: part = "foundation" board-face down; part = "facade" front-face
//  down (the "print" part lays both out in those poses).
//
//  SPDX-License-Identifier: CERN-OHL-S-2.0
// ==========================================================================

/* [Part] */
part = "assembly";         // [assembly, foundation, facade, print]
explode = 0;               // assembly only: lift the facade by this much

/* [OLED module -- measure yours] */
pcb_w          = 36.0;
pcb_h          = 34.0;
pcb_t          = 1.2;
hole_pitch_x   = 31.0;
hole_pitch_y   = 30.0;     // read off photo, MEASURE
pcb_hole_d     = 2.5;
glass_w        = 34.5;
glass_h        = 23.0;
glass_t        = 1.4;
glass_tape     = 0.2;
glass_offset_y = 0.8;      // from photo, MEASURE
active_w       = 29.42;
active_h       = 14.7;
active_offset_y= 2.3;      // from photo, MEASURE
flex_w         = 14.5;

/* [Screws -- 4x] */
screw_clear_d  = 2.4;
screw_head_d   = 4.0;
screw_head_h   = 1.8;

/* [Foundation] */
pcb_fit        = 0.2;
wall_t         = 2.4;
rear_clear     = 3.0;
pad_margin     = 3.0;
glass_gap      = 0.3;
cable_slot_w   = 14.0;
flex_relief_w  = 17.0;
flex_relief_d  = 0.8;
found_r        = 2.0;

/* [Facade] */
plate_t        = 2.0;
skirt_t        = 1.6;
skirt_fit      = 0.15;
skirt_lift     = 0.4;
window_margin  = 0.8;
window_r       = 0.8;
view_chamfer   = 1.0;
edge_chamfer   = 1.0;
entry_chamfer  = 0.6;
pry_w          = 6.0;
pry_h          = 1.2;

/* [Snap] */
snap_z         = 2.0;
snap_depth     = 0.4;
snap_len_frac  = 0.6;

/* [Render] */
$fn = 48;

// ---- derived ------------------------------------------------------------
eps          = 0.01;
pocket_w     = pcb_w + 2 * pcb_fit;
pocket_h     = pcb_h + 2 * pcb_fit;
pocket_r     = 0.6;
found_w      = pocket_w + 2 * wall_t;
found_h      = pocket_h + 2 * wall_t;
pcb_z0       = rear_clear;
pcb_top      = rear_clear + pcb_t;
glass_top    = pcb_top + glass_tape + glass_t;
stack_above  = max(glass_tape + glass_t, screw_head_h);
found_top    = pcb_top + stack_above + glass_gap;

cav_w        = found_w + 2 * skirt_fit;
cav_h        = found_h + 2 * skirt_fit;
cav_r        = found_r + skirt_fit;
fac_w        = cav_w + 2 * skirt_t;
fac_h        = cav_h + 2 * skirt_t;
fac_r        = cav_r + skirt_t;
fac_top      = found_top + plate_t;

win_w        = active_w + 2 * window_margin;
win_h        = active_h + 2 * window_margin;
snap_len     = snap_len_frac * found_h;
holes        = [for (sx = [-1, 1], sy = [-1, 1]) [sx * hole_pitch_x / 2, sy * hole_pitch_y / 2]];

assert(win_w <= glass_w && active_offset_y + win_h / 2 <= glass_offset_y + glass_h / 2
       && active_offset_y - win_h / 2 >= glass_offset_y - glass_h / 2, "window runs past the glass");
assert(hole_pitch_y / 2 - screw_head_d / 2 > active_offset_y + win_h / 2, "screw heads show through the window");
assert(snap_depth > skirt_fit, "bead never engages");
assert(snap_z - snap_depth > skirt_lift + entry_chamfer, "bead overlaps the skirt entry chamfer");

module rrect(w, h, r) {
    rr = min(r, min(w, h) / 2 - eps);
    offset(r = rr) square([w - 2 * rr, h - 2 * rr], center = true);
}
module rprism(w, h, r, z0, z1) { translate([0, 0, z0]) linear_extrude(height = z1 - z0) rrect(w, h, r); }
module chamfer_prism(w, h, r, z0, d) {
    hull() {
        rprism(w, h, r, z0, z0 + eps);
        rprism(w + 2 * d, h + 2 * d, r + d, z0 + d - eps, z0 + d);
    }
}
module v_strip(x, z, len, d) {
    translate([x, 0, z]) rotate([0, 45, 0]) cube([d * sqrt(2), len, d * sqrt(2)], center = true);
}

module oled_bezel_foundation() {
    difference() {
        union() {
            difference() {
                rprism(found_w, found_h, found_r, 0, found_top);
                rprism(pocket_w, pocket_h, pocket_r, -eps, found_top + eps);
            }
            for (h = holes)
                intersection() {
                    rprism(pocket_w, pocket_h, pocket_r, 0, pcb_z0);
                    translate([h.x > 0 ? h.x - pad_margin : -pocket_w / 2 - 1,
                               h.y > 0 ? h.y - pad_margin : -pocket_h / 2 - 1, -1])
                        cube([pocket_w / 2 - abs(h.x) + pad_margin + 1,
                              pocket_h / 2 - abs(h.y) + pad_margin + 1, pcb_z0 + 2]);
                }
        }
        for (h = holes) translate([h.x, h.y, -1]) cylinder(d = screw_clear_d, h = pcb_z0 + 2);
        translate([-cable_slot_w / 2, pocket_h / 2 - 1, -eps]) cube([cable_slot_w, wall_t + 2, pcb_z0 + eps]);
        translate([-flex_relief_w / 2, -pocket_h / 2 - flex_relief_d, pcb_z0])
            cube([flex_relief_w, flex_relief_d + 1, found_top]);
        for (s = [-1, 1]) v_strip(s * found_w / 2, snap_z, snap_len, snap_depth);
    }
}

module oled_bezel_facade() {
    difference() {
        hull() {
            rprism(fac_w, fac_h, fac_r, skirt_lift, fac_top - edge_chamfer);
            rprism(fac_w - 2 * edge_chamfer, fac_h - 2 * edge_chamfer, fac_r - edge_chamfer, fac_top - eps, fac_top);
        }
        rprism(cav_w, cav_h, cav_r, skirt_lift - 1, found_top);
        translate([0, 0, skirt_lift + entry_chamfer]) mirror([0, 0, 1])
            chamfer_prism(cav_w, cav_h, cav_r, 0, entry_chamfer + eps);
        translate([0, active_offset_y, 0]) {
            rprism(win_w, win_h, window_r, found_top - eps, fac_top + 1);
            chamfer_prism(win_w, win_h, window_r, fac_top - view_chamfer, view_chamfer + eps);
        }
        translate([-(cable_slot_w + 1) / 2, cav_h / 2 - 1, skirt_lift - 1]) cube([cable_slot_w + 1, skirt_t + 2, rear_clear + 1]);
        translate([-pry_w / 2, -fac_h / 2 - 1, skirt_lift - 1]) cube([pry_w, skirt_t + 1 + eps, pry_h + 1]);
    }
    intersection() {
        for (s = [-1, 1]) v_strip(s * cav_w / 2, snap_z, snap_len, snap_depth);
        rprism(fac_w, fac_h, fac_r, skirt_lift, found_top);
    }
}

module oled_module_ref() {
    color([0.1, 0.3, 0.75]) translate([0, 0, pcb_z0]) linear_extrude(height = pcb_t)
        difference() { square([pcb_w, pcb_h], center = true); for (h = holes) translate(h) circle(d = pcb_hole_d); }
    color([0.05, 0.05, 0.08]) translate([-glass_w / 2, glass_offset_y - glass_h / 2, pcb_top + glass_tape]) cube([glass_w, glass_h, glass_t]);
    color("silver") for (h = holes) translate([h.x, h.y, pcb_top]) cylinder(d = screw_head_d, h = screw_head_h);
}

if (part == "foundation") {
    oled_bezel_foundation();
} else if (part == "facade") {
    translate([0, 0, fac_top]) mirror([0, 0, 1]) oled_bezel_facade();
} else if (part == "print") {
    translate([-(found_w / 2 + 3), 0, 0]) oled_bezel_foundation();
    translate([fac_w / 2 + 3, 0, fac_top]) mirror([0, 0, 1]) oled_bezel_facade();
} else {
    color([0.55, 0.55, 0.55]) oled_bezel_foundation();
    %oled_module_ref();
    color([0.15, 0.55, 0.45], 0.85) translate([0, 0, explode]) oled_bezel_facade();
}
