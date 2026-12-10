// ==========================================================================
//  Turtle Body -- wooden bottom plug  (lib module, v7.14.9)
// --------------------------------------------------------------------------
//  Carpentry version of the printed control plug. It IS control_plug()
//  (lib/control_tower.scad) with the wooden insert diameter, a square O-ring
//  groove, and a plain 20 mm base instead of the 5 mm disk + bottle mouth
//  (v7.14.5). The insert and the board grip stay where the printed plug
//  has them. v7.14.6: the USB-C hole is on the centre, a wire hole runs beside
//  it, and the cheeks are plain (no screw-head slots, a wider opening instead). With no bottle neck, the Ecojoiner port's M5 x 55
//  collar-lock screws have nothing to lock behind. Three kinds of piece:
//    wood_bottom_plug_body()    one solid turning, with the two holes drilled
//    wood_bottom_plug_cheeks()  the two board cheeks, sawn separately and
//                               glued on the insert's flat top
//    wood_bottom_plug_spacer()  the block between the circuit boards, with
//                               openings over the plug's two holes (v7.14.9).
//                               Control_Board_Spacer.scad is the one for the
//                               PRINTED plug, whose USB-C hole is off centre.
//  Frame = control_plug(): base outer face at Z = 0, insert up.
//  Definitions only. Not built, fitted or tested.
// ==========================================================================

use <params.scad>
use <control_board.scad>
use <control_board_spacer.scad>
use <control_tower.scad>
use <wood_control_cap.scad>

// user, 2026-12-04
function wbp_base_t()      = 20;   // printed plug: 5
function wbp_cheek_clear() = 1;    // per side, cheek -> board: 34 opening; the screw heads stand ~1 proud
function wbp_wire_d()      = 6;    // wire exit hole
function wbp_wire_y()      = 20;   // its centre, from the USB-C hole's, along the board gap

module wbp_plug(insert_d, usbc_d, base_t, cheeks, fn)
    control_plug(roof_t       = base_t,
                 mouth        = false,
                 insert_len   = ct_plug_insert_h(),
                 insert_od    = insert_d,
                 band_depth   = (insert_d - p_cap_seal_groove_root_d()) / 2,
                 band_chamfer = 0,
                 usbc_hole_d  = usbc_d,
                 board_x      = ct_board_x(),
                 usbc_at_x    = 0,
                 cheek_clear  = wbp_cheek_clear(),
                 slot_depth   = 0,
                 cheeks       = cheeks,
                 fn           = fn);

module wood_bottom_plug_body(insert_d = wcc_insert_d(), usbc_d = p_cap_usbc_d(),
                             base_t = wbp_base_t(),
                             wire_d = wbp_wire_d(), wire_y = wbp_wire_y(), fn = 120) {
    assert(insert_d < p_ctrl_pipe_id(), "wood_bottom_plug: the insert does not fit the pipe.");
    assert(wire_y - wire_d / 2 > usbc_d / 2 + 3, "wood_bottom_plug: the two holes are too close together.");
    difference() {
        wbp_plug(insert_d, usbc_d, base_t, false, fn);
        translate([0, wire_y, -1])
            cylinder(d = wire_d, h = base_t + ct_plug_insert_h() + 2, $fn = 64);
    }
}

// side: 0 = both, 1 = the thin +X cheek, -1 = the wide -X cheek
module wood_bottom_plug_cheeks(insert_d = wcc_insert_d(), side = 0, base_t = wbp_base_t(), fn = 120) {
    s = 2 * insert_d;
    e = p_eps();   // sliced just above the insert top (a cut exactly on it leaves slivers), then set down on it
    translate([0, 0, -e]) intersection() {
        wbp_plug(insert_d, p_cap_usbc_d(), base_t, true, fn);
        translate([side > 0 ? ct_board_x() : side < 0 ? ct_board_x() - s : -s / 2,
                   -s / 2, base_t + ct_plug_insert_h() + e])
            cube([s, s, s]);
    }
}

// Frame = ct_wood_spacer(): centred, Z = 0 at the board bottoms. The boards
// sit ct_board_x() off the plug's centre, so the openings sit that far to -X.
// The USB-C hole runs past the -X face there, hence a slot open to that side.
module wood_bottom_plug_spacer(usbc_d = p_cap_usbc_d(), wire_d = wbp_wire_d(),
                               wire_y = wbp_wire_y(), fn = 120) {
    x = -ct_board_x();
    half = ct_board_gap() / 2;
    h = ct_wood_spacer_h() + 2;
    assert(x - wire_d / 2 > -half + 1.5, "wood_bottom_plug: the wire hole is too close to the spacer's side.");
    assert(wire_y + wire_d / 2 + 3 < ct_board_w() / 2 - ct_board_m3_inset() - ct_board_m3_d() / 2,
           "wood_bottom_plug: the wire hole is too close to the spacer's screw holes.");
    difference() {
        ct_wood_spacer(usbc = false, fn = fn);
        translate([x, 0, -1]) cylinder(d = usbc_d, h = h, $fn = 64);
        translate([-half - 1, -usbc_d / 2, -1]) cube([half + 1 + x, usbc_d, h]);
        translate([x, wire_y, -1]) cylinder(d = wire_d, h = h, $fn = 64);
    }
}

// the spacer where it sits, between the boards above the plug
module wood_bottom_plug_spacer_placed(base_t = wbp_base_t(), usbc_d = p_cap_usbc_d(),
                                      wire_d = wbp_wire_d(), wire_y = wbp_wire_y(), fn = 120)
    translate([ct_board_x(), 0, base_t + ct_plug_insert_h() + ct_board_plug_gap()])
        wood_bottom_plug_spacer(usbc_d, wire_d, wire_y, fn);
