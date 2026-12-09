// SPDX-License-Identifier: CERN-OHL-S-2.0
// ==========================================================================
//  Turtle Body -- sail shaft (axle) and its bought hardware  (lib module)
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

use <params.scad>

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
