// SPDX-License-Identifier: CERN-OHL-S-2.0
// ==========================================================================
//  Turtle Body -- cage-less sail frame  (lib module, turtle v1.2, v8.0.0)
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

use <params.scad>
use <util.scad>
use <hugger.scad>
use <sail_shaft.scad>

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
