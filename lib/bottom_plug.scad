// ==========================================================================
//  Turtle Body -- bottom plug, 3D PRINTED  (lib module, v8.4.0)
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

use <params.scad>
use <control_cap.scad>
use <control_board.scad>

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
