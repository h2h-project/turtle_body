// ==========================================================================
//  Turtle Body -- wooden control cap  (lib module, v7.14.8)
// --------------------------------------------------------------------------
//  A plain, turned-wood alternative to the printed control_cap_master().
//  One lathe profile (disk, insert, one O-ring groove, hollow) plus three
//  straight drilled holes. No legs, USB-C hole (it is in the bottom plug,
//  scads_v1.2/wood_bottom_plug.scad, frozen), etch line, groove chamfers or O-ring gland
//  inside the shaft bore, so THE SHAFT BORE IS NOT SEALED.
//
//  The shaft and button holes are exactly where the printed cap has them.
//  The disk is 10 thick (printed master cap: 7 since v8.0.0), so the face
//  the PTFE washer and flange ride on sits higher on the pipe and the steel
//  axle must be cut that much longer to keep its reach below the roof
//  (wcc_shaft_len(); v1.1: the cage sat on it and the rod was 59 + 5).
//
//  Frame = control_cap(): outer face at Z = 0, insert towards +Z.
//  Definitions only. Not built, fitted or tested.
// ==========================================================================

use <params.scad>

// user, 2026-12-04; the insert diameter is shared with the wooden plug
function wcc_disk_t()   = 10;
function wcc_insert_d() = 80;   // 0.5 per side in the Ø81 pipe
function wcc_cavity_d() = 71;   // 4.5 mm wall, 2.75 under the groove
function wcc_button_d() = 17;   // printed cap: 16.5
function wcc_groove_z() = p_cap_insert_len() / 2;   // ONE groove, mid-wall, from the disk
function wcc_shaft_len(disk_t = wcc_disk_t()) = p_axle_len() + disk_t - p_cap_master_roof_t();   // 103.5

module wood_control_cap(disk_d    = p_cap_disk_d(),
                        disk_t    = wcc_disk_t(),
                        insert_d  = wcc_insert_d(),
                        insert_len = p_cap_insert_len(),
                        cavity_d  = wcc_cavity_d(),
                        groove_w  = p_cap_seal_groove_w(),
                        groove_root_d = p_cap_seal_groove_root_d(),
                        groove_z  = wcc_groove_z(),
                        bore_d    = p_cap_axle_bore_d(),
                        button_d  = wcc_button_d(),
                        button_r  = p_cap_button_center_r(),
                        button_offset = p_cap_button_offset(),
                        fn        = 120) {
    e = p_eps();
    total_h = disk_t + insert_len;
    // as control_cap_master(): button_r is the true distance from the centre
    button_y = sqrt(button_r * button_r - button_offset * button_offset);

    assert(insert_d < p_ctrl_pipe_id(), "wood_control_cap: the insert does not fit the pipe.");
    assert(disk_d > insert_d && insert_d > groove_root_d, "wood_control_cap: disk > insert > groove root.");
    assert((groove_root_d - cavity_d) / 2 >= p_cap_master_groove_min_wall(),
           "wood_control_cap: too little wood under the O-ring groove.");
    assert(button_r + button_d / 2 + 2 <= cavity_d / 2, "wood_control_cap: no room for the button nuts in the hollow.");
    assert(button_r - button_d / 2 > bore_d / 2 + 3, "wood_control_cap: the buttons are too close to the shaft bore.");
    assert(groove_z - groove_w / 2 > 0 && groove_z + groove_w / 2 < insert_len, "wood_control_cap: the groove runs off the insert.");

    // what the lathe cuts: [radius, height from the outer face]
    g0 = disk_t + groove_z - groove_w / 2;
    g1 = g0 + groove_w;
    groove_pts = [[insert_d / 2, g0], [groove_root_d / 2, g0], [groove_root_d / 2, g1], [insert_d / 2, g1]];
    profile = concat([[0, 0], [disk_d / 2, 0], [disk_d / 2, disk_t], [insert_d / 2, disk_t]],
                     groove_pts,
                     [[insert_d / 2, total_h], [cavity_d / 2, total_h], [cavity_d / 2, disk_t], [0, disk_t]]);

    module hole(x, y, d)
        translate([x, y, -e]) cylinder(d = d, h = disk_t + 2 * e, $fn = 64);

    difference() {
        rotate_extrude($fn = fn) polygon(profile);
        hole(0, 0, bore_d);
        hole(button_offset,  button_y, button_d);
        hole(button_offset, -button_y, button_d);
    }

    echo(str("WOOD CAP: blank at least Ø", disk_d, " x ", total_h, "; disk ", disk_t, " thick; insert Ø", insert_d,
             " x ", insert_len, "; hollow Ø", cavity_d, " x ", insert_len, " deep; groove ", groove_w,
             " wide, root Ø", groove_root_d, " (", (groove_root_d - cavity_d) / 2, " mm of wood under it), centred ",
             groove_z, " from the disk; buttons at X ", button_offset, ", Y +-", button_y,
             "; steel shaft ", wcc_shaft_len(disk_t), " long."));
}
