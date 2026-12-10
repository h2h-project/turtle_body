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

use <params.scad>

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
