// ==========================================================================
//  Turtle Body -- control tower  (lib module)
// --------------------------------------------------------------------------
//  The control unit (v7.1.0; was the cut 1.5 L control bottle): a length of
//  transparent PVC pipe (p_ctrl_pipe_*(), Ø85 / Ø81 nominal) holding the
//  circuit boards, closed at the BOTTOM by the CONTROL PLUG and at the TOP by
//  the master control cap (lib/control_cap.scad, control_cap_master() --
//  NOT emitted here; the full turtle and anything else place it with
//  ct_top_pose()).
//
//  Tower frame: Z = 0 is the pipe's bottom end, the pipe runs to
//  Z = pipe_len, axis on X = Y = 0. The plug's disk sits under the bottom
//  end (outer face at -roof_t) with its bottle mouth below that; the cap's
//  disk sits on the top end (outer face at pipe_len + roof_t). The boards
//  run along Y, either side of the cap's legs: centred on the legs, i.e.
//  slid p_cap_tab_side_offset() along X (ct_board_x()), and the plug's
//  board cheeks and the wooden board spacer (ct_wood_spacer()) slide with them.
//
//  Layout chain: the cap insert's lip (pipe_len - cap insert_len) -> 1 mm
//  -> board tops -> board_h -> board bottoms -> 1 mm -> plug insert top.
//  The plug insert height is whatever is left (ct_plug_insert_h()).
//
//  Not built, fitted or tested: the pipe dimensions are nominal, the seal
//  of the insert groove against a smooth PVC bore is unverified, and the
//  Ecojoiner port must be filed open by hand to take the Ø85 pipe.
//  Definitions only -- no top-level geometry.
// ==========================================================================

use <params.scad>
use <control_cap.scad>
use <control_cage.scad>

// ---- circuit boards ("Turtle Board Design" v2.3) ----------------------
function ct_board_w()         = 72;
function ct_board_h()         = 200;   // drawing's overall dim (its hole pitch sums to 210)
function ct_board_t()         = 6;     // envelope per board (PCB 1-2 mm + components)
function ct_board_gap()       = p_cap_tab_width();   // inner faces apart = the legs' width (22)
function ct_board_corner()    = 3;
function ct_board_m3_d()      = 3.2;
function ct_board_m3_inset()  = 6;     // M3 centres from each edge
function ct_board_big_d()     = 17;
function ct_board_big_n()     = 3;
function ct_board_big_pitch() = 50;    // centred on the board height
function ct_board_top_gap()   = 1;     // cap insert lip -> board tops
function ct_board_plug_gap()  = 1;     // board bottoms -> plug insert top
// v7.6.0: the boards' bottom ends are held as in the board drawing -- a
// WOODEN spacer block between them (board-gap thick, one stock thickness
// tall, flush with the board bottoms, the bottom M3 pair through all
// three) -- and the plug's two printed CHEEKS press the sandwich from
// outside, rising ct_cheek_rise() above the board bottoms.
function ct_wood_spacer_len()      = ct_board_w() - 1;   // 71 (drawing)
function ct_wood_spacer_h()        = p_wood_t();         // 12 (drawing; one stock thickness)
function ct_wood_spacer_corner_r() = 6;                  // rounded board-end corners (drawing)
// INTERIM (v7.7.0): with the legs' 6 mm slide the boards' outer corners run
// into the pipe wall (see the WARNING echo), so -- as done by hand with a
// knife on the prototype -- the boards are shaved along their whole length
// to the pipe bore less this radial clearance. To be fixed properly later.
function ct_board_shave_clearance() = 0.5;
function ct_cheek_rise()           = 11;    // cheek top above the board bottoms
function ct_cheek_clearance()      = 0.5;   // per side, cheek face -> board envelope: 1 mm total over the sandwich (v7.6.2; was 0.1)
function ct_cheek_slot_w()         = 6.5;   // vertical slot for the M3 screw heads (Ø5.5-6 heads)
function ct_cheek_slot_depth()     = 1;     // into the cheek face: the heads stand ~1 mm proud of the boards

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
function ct_mouth_len() = p_bottle_neck_h() + p_bottle_collar_h() + p_bottle_cap_h();   // 23
// mouth tip -> cap outer face: the whole closed tower, end to end
function ct_overall_len(pipe_len = p_ctrl_pipe_len(), roof_t = p_cap_roof_t()) =
    ct_mouth_len() + roof_t + pipe_len + roof_t;                                         // 287

// boards, wood spacer and plug cheeks follow the cap legs' sideways slide
function ct_board_x() = p_cap_tab_side_offset();

// The boards must fit inside the pipe bore: the worst point is the outer
// face's square corner (conservative -- ignores the corner rounding).
function ct_board_reach_r(gap, w, t, x_off = 0) =
    sqrt(pow(abs(x_off) + gap / 2 + t, 2) + pow(w / 2, 2));

// the transparent pipe, Z = 0 .. len
module ct_pvc_pipe(od = p_ctrl_pipe_od(), id = p_ctrl_pipe_id(), len = p_ctrl_pipe_len(),
                   fn = undef) {
    nn = fn == undef ? p_fn_plastic() : fn;
    assert(od > id && id > 0 && len > 0, "ct_pvc_pipe: need od > id > 0 and a positive length.");
    difference() {
        cylinder(h = len, d = od, $fn = nn);
        translate([0, 0, -p_eps()]) cylinder(h = len + 2 * p_eps(), d = id, $fn = nn);
    }
}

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
// all from the bottle p_*(). With the plug disk flush with the pipe, the
// whole tower slides into an Ecojoiner port (filed open to take the
// Ø85 pipe) until the ring meets the crossing Little John, exactly like a
// bottle, and the port's M5 collar lock lands in the neck. The USB-C hole
// runs through it all.
module control_plug(disk_od       = p_ctrl_pipe_od(),
                    roof_t        = p_cap_roof_t(),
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
                    band_depth    = p_cap_seal_groove_depth(),
                    band_chamfer  = p_cap_seal_groove_chamfer(),
                    usbc_hole_d   = p_cap_usbc_d(),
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
                    neck_h        = p_bottle_neck_h(),
                    collar_d      = p_collar_d(),
                    collar_h      = p_bottle_collar_h(),
                    mouth_cap_d   = p_bottle_cap_d(),
                    mouth_cap_h   = p_bottle_cap_h(),
                    fn            = undef) {
    nn = fn == undef ? p_fn_plastic() : fn;
    top_z = roof_t + insert_len;
    inner_d = insert_od - 2 * insert_wall_t;
    e = p_eps();
    // the USB-C hole sits under the middle of the board gap, so it follows
    // the boards' slide (v7.2.1) and lines up with the wood spacer's hole
    usbc_x = board_x;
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
    if (mouth) {
        assert(min(neck_d, mouth_cap_d) / 2 - (abs(usbc_x) + usbc_hole_d / 2) >= 1,
               "control_plug: the neck / cap must leave 1 mm of wall round the (slid) USB-C hole.");
        assert(neck_d < disk_od, "control_plug: the neck must be narrower than the disk.");
        assert(collar_d > neck_d && collar_d > mouth_cap_d,
               "control_plug: the ring must stand proud of the neck and cap.");
        // same collar-lock checks the Ecojoiner makes for a real bottle
        assert(neck_h >= p_m5_bolt_d() - 0.001,
               "control_plug: the neck is shorter than the M5 collar-lock screw is thick.");
        assert((collar_d - neck_d) / 2 > p_eco_lock_tip_gap(),
               "control_plug: the lock screw tip does not overlap the ring.");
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
        // USB-C hole straight through mouth, disk and filled insert
        translate([usbc_x, 0, -(mouth ? mouth_h : 0) - e])
            cylinder(h = (mouth ? mouth_h : 0) + top_z + 2 * e,
                     d = usbc_hole_d, $fn = nn);
        // full-height screw-head slots in each cheek's board-facing side,
        // open at the top so the heads slide down with the boards
        if (cheeks)
            for (y = [-board_m3_y, board_m3_y]) {
                translate([cheek_xp - e, y - slot_w / 2, top_z])
                    cube([slot_depth + e, slot_w, cheek_h + e]);
                translate([cheek_xn - slot_depth, y - slot_w / 2, top_z])
                    cube([slot_depth + e, slot_w, cheek_h + e]);
            }
    }
    if (cheeks)
        echo(str("PLUG: board cheeks ", cheek_h, " mm above the insert top (", cheek_h - ct_board_plug_gap(),
                 " above the board bottoms), inner faces at X ", cheek_xn, " / ", cheek_xp,
                 " (", cheek_clear, " mm per side off the boards), ", slot_w, " wide x ", slot_depth,
                 " deep full-height screw-head slots at Y ±", board_m3_y, "."));
    if (mouth)
        echo(str("PLUG: bottle mouth ", mouth_h, " mm below the disk -- neck Ø", neck_d, " x ", neck_h,
                 " (M5 collar-lock seat), ring Ø", collar_d,
                 " x ", collar_h, ", cap Ø", mouth_cap_d, " x ", mouth_cap_h, "."));
    echo(str("PLUG: USB-C Ø", usbc_hole_d, " at X ", usbc_x, " through ",
             (mouth ? mouth_h : 0) + top_z, " mm of plug; thinnest wall ",
             mouth ? min(neck_d, mouth_cap_d) / 2 - (abs(usbc_x) + usbc_hole_d / 2) : "n/a",
             " mm (neck)."));
}

// Pose the cap (local frame: outer face Z = 0, insert +Z) in the TOP end of
// the pipe: flipped so the insert points down, disk resting on the pipe end.
module ct_top_pose(pipe_len = p_ctrl_pipe_len(), roof_t = p_cap_roof_t())
    translate([0, 0, pipe_len + roof_t]) mirror([0, 0, 1]) children();

// Pose the plug in the BOTTOM end: insert up, disk under the pipe end.
module ct_bottom_pose(roof_t = p_cap_roof_t())
    translate([0, 0, -roof_t]) children();

// The control tower: pipe + plug + circuit boards + wood spacer, and
// (v7.7.0) the master cap and the control cage on the top end, in the
// tower frame, with every fit check. The full turtle draws its own cap
// and cage, so it passes show_cap = show_cage = false.
// The plug insert height is derived from the board stack.
module control_tower(pipe_od      = p_ctrl_pipe_od(),
                         pipe_id      = p_ctrl_pipe_id(),
                         pipe_len     = p_ctrl_pipe_len(),
                         board_h      = ct_board_h(),
                         board_w      = ct_board_w(),
                         board_t      = ct_board_t(),
                         cheek_rise   = ct_cheek_rise(),
                         cheek_clear  = ct_cheek_clearance(),
                         show_pipe    = true,
                         show_plug    = true,
                         show_boards  = true,
                         show_spacer  = true,
                         board_shave  = true,   // interim: trim the boards to the bore (v7.7.0)
                         show_cap     = true,   // the master control cap on the top end (v7.7.0)
                         show_cage    = true,   // the rotating control cage on the cap (v7.7.0)
                         cage_button_angle = 0, // local; the install turn below adds 90, as in the full turtle
                         cage_mount_angle  = 90,
                         fn           = undef) {
    roof_t     = p_cap_roof_t();
    insert_od  = pipe_id - 2 * p_insert_shaft_radial_clearance();
    plug_h     = ct_plug_insert_h(pipe_len, p_cap_insert_len(), ct_board_top_gap(),
                                  board_h, ct_board_plug_gap());
    board_z0   = ct_board_bottom_z(pipe_len, p_cap_insert_len(), ct_board_top_gap(), board_h);
    gap        = ct_board_gap();
    bx         = ct_board_x();
    reach      = ct_board_reach_r(gap, board_w, board_t, bx);
    cap_reach  = p_cap_insert_len() + p_cap_tab_overhang();
    wall_cut   = reach - pipe_id / 2;     // > 0: the boards' outer corners run into the pipe wall

    assert(pipe_od > pipe_id, "control tower: pipe OD must exceed its ID.");
    assert(insert_od < pipe_id, "control tower: plug insert does not fit the pipe bore.");
    assert(p_insert_shaft_d() < pipe_id,
           "control tower: the cap insert (p_insert_shaft_d()) does not fit the pipe bore.");
    assert(p_cap_disk_d() >= pipe_od,
           "control tower: the cap disk must cover the pipe's top end.");
    assert(plug_h >= p_plug_seal_groove_z() + p_cap_seal_groove_w() / 2 + 1,
           str("control tower: only ", plug_h, " mm left below the boards for the plug insert -- ",
               "it needs to reach 1 mm past the O-ring groove. Lengthen the pipe or shorten the boards."));
    assert(gap >= p_cap_tab_width(), "control tower: the board gap is narrower than the cap legs.");
    assert(p_button_axis() == "y",
           "control tower: boards and spacer assume button_axis = \"y\" (legs on +-Y).");
    assert(board_z0 + max(cheek_rise, ct_wood_spacer_h()) < ct_lip_z(pipe_len) - p_cap_tab_overhang(),
           "control tower: the wood spacer / plug cheeks run into the cap legs.");
    assert(ct_wood_spacer_len() <= board_w,
           "control tower: the wood spacer is longer than the boards are wide.");
    assert(ct_board_m3_inset() + ct_board_m3_d() / 2 < ct_wood_spacer_h(),
           "control tower: the boards' bottom M3 holes miss the wood spacer.");

    echo(str("TOWER: pipe Ø", pipe_od, " / Ø", pipe_id, " x ", pipe_len,
             " mm; closed length ", ct_overall_len(pipe_len), " mm (mouth tip -> cap face)."));
    echo(str("TOWER: boards Z ", board_z0, " .. ", board_z0 + board_h,
             ", reach r ", reach, " (", pipe_id / 2 - reach, " mm to the bore); plug insert ",
             plug_h, " mm, free length between cap legs and plug ", pipe_len - cap_reach - plug_h, " mm."));
    shave_r = pipe_id / 2 - ct_board_shave_clearance();
    if (wall_cut > 0 && !board_shave)
        echo(str("TOWER: WARNING -- the boards follow the cap legs' ", bx,
                 " mm sideways slide (p_cap_tab_side_offset()), so their outer corners reach r ",
                 reach, ", ", wall_cut, " mm into the Ø", pipe_id,
                 " pipe wall. They fit with the legs slid at most ",
                 sqrt(pow(pipe_id / 2, 2) - pow(board_w / 2, 2)) - gap / 2 - board_t, " mm."));
    if (board_shave && reach > shave_r)
        echo(str("TOWER: INTERIM -- boards shaved along their length to r ", shave_r,
                 " (bore less ", ct_board_shave_clearance(), "), up to ", reach - shave_r,
                 " mm off their outer corners, as knife-trimmed on the prototype."));

    if (show_plug)
        ct_bottom_pose(roof_t)
            control_tower_plug(pipe_od, pipe_id, pipe_len, board_h, board_w,
                                   board_t, cheek_rise, cheek_clear, fn);
    if (show_boards)
        color([0.56, 0.24, 0.02])
            intersection() {
                translate([bx, 0, board_z0])
                    ct_board_pair(gap = gap, w = board_w, h = board_h, t = board_t);
                if (board_shave)
                    translate([0, 0, board_z0 - 1])
                        cylinder(h = board_h + 2, r = shave_r, $fn = fn == undef ? p_fn_plastic() : fn);
            }
    // master cap on the top end, and the rotating cage on it -- same
    // relative pose as the full turtle (cage turned over onto the cap face,
    // bearing tips on it, plus the 90 deg install turn)
    if (show_cap)
        color([0.78, 0.78, 0.82])
            ct_top_pose(pipe_len, roof_t) control_cap_master(fn = fn);
    if (show_cage)
        color([0.74, 0.77, 0.79])
            ct_top_pose(pipe_len, roof_t)
                rotate([0, 0, cage_mount_angle]) rotate([180, 0, 0])
                    control_cage(button_angle = cage_button_angle, fn = fn);
    if (show_spacer)
        color([0.83, 0.55, 0.38])
            translate([bx, 0, board_z0])
                ct_wood_spacer(t = gap);
    // translucent pipe LAST: OpenSCAD's preview hides anything drawn after a
    // transparent part behind it (the v7.1.0 boards vanished that way)
    if (show_pipe)
        color([0.80, 0.92, 1.00, 0.30])
            ct_pvc_pipe(od = pipe_od, id = pipe_id, len = pipe_len, fn = fn);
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
                              fn          = undef) {
    color([0.55, 0.60, 0.66])
        control_plug(disk_od    = pipe_od,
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
                     fn          = fn);
}

// --------------------------------------------------------------------------
// Circuit boards ("Turtle Board Design" v2.3). Two boards stand upright in
// the pipe, one each side of the cap's two legs, inner faces `gap` apart
// (= the legs' tangential width, p_cap_tab_width()) so the pair sandwiches
// both legs. Pair frame centred on the legs (the tower slides it by
// ct_board_x()). Each is
// modelled as its full `t` envelope (PCB + components), not the bare PCB.
// Pair frame: boards' inner faces at X = +-gap/2, width along Y centred on
// the pipe axis, Z = 0 .. h (top edge at h). Big holes run along the board
// centreline (Y = 0) at `big_pitch`, centred on the board height.
// --------------------------------------------------------------------------
module ct_board(w = ct_board_w(), h = ct_board_h(), t = ct_board_t(),
                corner_r = ct_board_corner(), m3_d = ct_board_m3_d(),
                m3_inset = ct_board_m3_inset(), big_d = ct_board_big_d(),
                big_n = ct_board_big_n(), big_pitch = ct_board_big_pitch(),
                fn = 48) {
    // local: X = thickness 0..t, Y = width -w/2..w/2, Z = 0..h
    difference() {
        hull()
            for (y = [-w / 2 + corner_r, w / 2 - corner_r],
                 z = [corner_r, h - corner_r])
                translate([0, y, z]) rotate([0, 90, 0])
                    cylinder(r = corner_r, h = t, $fn = fn);
        for (y = [-w / 2 + m3_inset, w / 2 - m3_inset],
             z = [m3_inset, h - m3_inset])
            translate([-p_eps(), y, z]) rotate([0, 90, 0])
                cylinder(d = m3_d, h = t + 2 * p_eps(), $fn = fn);
        for (i = [0 : big_n - 1])
            translate([-p_eps(), 0, h / 2 + (i - (big_n - 1) / 2) * big_pitch])
                rotate([0, 90, 0])
                    cylinder(d = big_d, h = t + 2 * p_eps(), $fn = fn);
    }
}

module ct_board_pair(gap = ct_board_gap(), w = ct_board_w(), h = ct_board_h(),
                     t = ct_board_t(), corner_r = ct_board_corner(),
                     m3_d = ct_board_m3_d(), m3_inset = ct_board_m3_inset(),
                     big_d = ct_board_big_d(), big_n = ct_board_big_n(),
                     big_pitch = ct_board_big_pitch(), fn = 48) {
    translate([gap / 2, 0, 0])
        ct_board(w, h, t, corner_r, m3_d, m3_inset, big_d, big_n, big_pitch, fn);
    mirror([1, 0, 0]) translate([gap / 2, 0, 0])
        ct_board(w, h, t, corner_r, m3_d, m3_inset, big_d, big_n, big_pitch, fn);
}


// --------------------------------------------------------------------------
// Wooden board spacer (v7.6.0, "Turtle Board Design" v2.3 drawing): a block
// sawn from the 12 mm stock that sits BETWEEN the two boards at their
// bottom ends, flush with the board bottoms, so it is as thick as the board
// gap. Each board's two bottom M3 holes take a screw into the block (the
// heads stand ~1 mm proud of the board, hence the cheek slots). Its two
// corners at the board end are rounded.
// The drawing has no USB-C hole; this block carries one, under the plug's
// USB-C hole, so the cable can reach the boards (usbc = false drops it).
// Local frame = the board-pair frame: thickness along X centred on X = 0,
// length along Y centred, Z = 0 at the board bottoms (rounded edge), up.
// --------------------------------------------------------------------------
module ct_wood_spacer(len = ct_wood_spacer_len(), h = ct_wood_spacer_h(),
                      t = ct_board_gap(), corner_r = ct_wood_spacer_corner_r(),
                      m3_d = ct_board_m3_d(), m3_y = ct_board_w() / 2 - ct_board_m3_inset(),
                      m3_z = ct_board_m3_inset(), usbc = true, usbc_d = p_cap_usbc_d(),
                      fn = 48) {
    r = min(corner_r, h, len / 2);
    assert(m3_y + m3_d / 2 < len / 2, "ct_wood_spacer: the M3 holes run off the block's ends.");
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
