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
//  Not built, fitted or tested. Slat inventory code: CT-BS (v8.2.1).
//  Definitions only -- no top-level geometry.
// ==========================================================================

use <params.scad>
use <control_board.scad>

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
