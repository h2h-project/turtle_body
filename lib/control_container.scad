// ==========================================================================
//  Turtle Body -- control container  (lib module)
// --------------------------------------------------------------------------
//  The control unit (v7.1.0; was the cut 1.5 L control bottle): a length of
//  transparent PVC pipe (p_ctrl_pipe_*(), Ø85 / Ø81 nominal) holding the
//  circuit boards, closed at the BOTTOM by the CONTROL PLUG and at the TOP by
//  the master control cap (lib/control_cap.scad, control_cap_master() --
//  NOT emitted here; the full turtle and anything else place it with
//  cc_top_pose()).
//
//  Container frame: Z = 0 is the pipe's bottom end, the pipe runs to
//  Z = pipe_len, axis on X = Y = 0. The plug's disk sits under the bottom
//  end (outer face at -roof_t) with its bottle mouth below that; the cap's
//  disk sits on the top end (outer face at pipe_len + roof_t). The boards
//  run along Y, either side of the cap's legs: centred on the legs, i.e.
//  slid p_cap_tab_side_offset() along X (cc_board_x()), and the plug's
//  board spacer slides with them.
//
//  Layout chain: the cap insert's lip (pipe_len - cap insert_len) -> 1 mm
//  -> board tops -> board_h -> board bottoms -> 1 mm -> plug insert top.
//  The plug insert height is whatever is left (cc_plug_insert_h()).
//
//  Not built, fitted or tested: the pipe dimensions are nominal, the seal
//  of the insert groove against a smooth PVC bore is unverified, and the
//  Ecojoiner port must be filed open by hand to take the Ø85 pipe.
//  Definitions only -- no top-level geometry.
// ==========================================================================

use <params.scad>
use <control_cap.scad>

// ---- circuit boards ("Turtle Board Design" v2.3) ----------------------
function cc_board_w()         = 72;
function cc_board_h()         = 200;   // drawing's overall dim (its hole pitch sums to 210)
function cc_board_t()         = 6;     // envelope per board (PCB 1-2 mm + components)
function cc_board_gap()       = p_cap_tab_width();   // inner faces apart = the legs' width (22)
function cc_board_corner()    = 3;
function cc_board_m3_d()      = 3.2;
function cc_board_m3_inset()  = 6;     // M3 centres from each edge
function cc_board_big_d()     = 17;
function cc_board_big_n()     = 3;
function cc_board_big_pitch() = 50;    // centred on the board height
function cc_board_top_gap()   = 1;     // cap insert lip -> board tops
function cc_board_plug_gap()  = 1;     // board bottoms -> plug insert top
function cc_spacer_h()        = 14;    // plug's board spacer, above the plug insert

// ---- layout (container frame) -----------------------------------------
function cc_lip_z(pipe_len = p_ctrl_pipe_len(), cap_insert_len = p_cap_insert_len()) =
    pipe_len - cap_insert_len;
function cc_board_top_z(pipe_len = p_ctrl_pipe_len(), cap_insert_len = p_cap_insert_len(),
                        top_gap = cc_board_top_gap()) =
    cc_lip_z(pipe_len, cap_insert_len) - top_gap;
function cc_board_bottom_z(pipe_len = p_ctrl_pipe_len(), cap_insert_len = p_cap_insert_len(),
                           top_gap = cc_board_top_gap(), board_h = cc_board_h()) =
    cc_board_top_z(pipe_len, cap_insert_len, top_gap) - board_h;
function cc_plug_insert_h(pipe_len = p_ctrl_pipe_len(), cap_insert_len = p_cap_insert_len(),
                          top_gap = cc_board_top_gap(), board_h = cc_board_h(),
                          plug_gap = cc_board_plug_gap()) =
    cc_board_bottom_z(pipe_len, cap_insert_len, top_gap, board_h) - plug_gap;   // 17

// bottle-mouth length below the plug disk (neck + ring + cap)
function cc_mouth_len() = p_bottle_neck_h() + p_bottle_collar_h() + p_bottle_cap_h();   // 23
// mouth tip -> cap outer face: the whole closed container, end to end
function cc_overall_len(pipe_len = p_ctrl_pipe_len(), roof_t = p_cap_roof_t()) =
    cc_mouth_len() + roof_t + pipe_len + roof_t;                                         // 287

// boards + plug spacer follow the cap legs' sideways slide
function cc_board_x() = p_cap_tab_side_offset();

// The boards must fit inside the pipe bore: the worst point is the outer
// face's square corner (conservative -- ignores the corner rounding).
function cc_board_reach_r(gap, w, t, x_off = 0) =
    sqrt(pow(abs(x_off) + gap / 2 + t, 2) + pow(w / 2, 2));

// the transparent pipe, Z = 0 .. len
module cc_pvc_pipe(od = p_ctrl_pipe_od(), id = p_ctrl_pipe_id(), len = p_ctrl_pipe_len(),
                   fn = undef) {
    nn = fn == undef ? p_fn_plastic() : fn;
    assert(od > id && id > 0 && len > 0, "cc_pvc_pipe: need od > id > 0 and a positive length.");
    difference() {
        cylinder(h = len, d = od, $fn = nn);
        translate([0, 0, -p_eps()]) cylinder(h = len + 2 * p_eps(), d = id, $fn = nn);
    }
}

// The control plug: control_cap() with no side tabs, no button holes, no
// shaft bore / O-ring gland, no etch line, and the USB-C hole through the
// middle of the board spacer (on the axis when there is no spacer).
// Same local frame as the cap: disk outer face on Z = 0, insert up.
//
// solid = true fills the insert cavity, so the plug is a solid puck.
// spacer = true adds the BOARD SPACER: a block standing up from the insert
// top into the gap between the two circuit boards -- spacer_t thick across
// the boards (= the board gap), spacer_w along them, spacer_h tall, centred
// at X = spacer_x (boards' gap centre), boards running along Y. It is
// clipped to the insert's own cylinder so it never reaches the pipe wall.
// Two horizontal M3 bores (across the boards, along X) at Y = +-spacer_m3_y,
// spacer_m3_z above the insert top, line up with the boards' bottom M3
// holes so one screw each side clamps board + spacer + board. The USB-C
// hole runs on the axis through the disk, the filled insert and the spacer.
//
// mouth = true adds a BOTTLE MOUTH below the outer face (Z < 0): the plug
// disk face stands in for the bottle's top dome, and below it come
//   Z 0 .. -neck_h            NECK, Ø neck_d -- the M5 collar-lock's seat
//   next collar_h             support RING, Ø collar_d -- catches on the screw
//   next cap_h                lidded CAP, Ø cap_d
// all from the bottle p_*(). With the plug disk flush with the pipe, the
// whole container slides into an Ecojoiner port (filed open to take the
// Ø85 pipe) until the ring meets the crossing Little John, exactly like a
// bottle, and the port's M5 collar lock lands in the neck. The USB-C hole
// runs through it all.
module control_plug(disk_od       = p_ctrl_pipe_od(),
                    roof_t        = p_cap_roof_t(),
                    insert_len    = p_cap_insert_len(),
                    insert_od     = p_insert_shaft_d(),
                    insert_wall_t = p_cap_insert_wall_t(),
                    chamfer_h     = p_cap_entry_chamfer_h(),
                    chamfer_delta = p_cap_entry_chamfer_delta(),
                    band_enable   = true,
                    band_count    = p_cap_band_count(),
                    band_z1       = p_cap_band_z(),
                    band_z2       = p_seal_groove2_from_shoulder(),
                    band_w        = p_cap_band_w(),
                    band_depth    = p_cap_band_depth(),
                    usbc_hole_d   = p_cap_usbc_d(),
                    solid         = true,
                    spacer        = true,
                    spacer_h      = cc_spacer_h(),
                    spacer_t      = cc_board_gap(),
                    spacer_w      = cc_board_w(),
                    spacer_x      = 0,
                    spacer_m3_d   = cc_board_m3_d(),
                    spacer_m3_y   = cc_board_w() / 2 - cc_board_m3_inset(),
                    spacer_m3_z   = cc_board_plug_gap() + cc_board_m3_inset(),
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
    // v7.2.1: the USB-C hole runs through the middle of the board spacer, so
    // it slides with it (spacer_x) rather than staying on the plug axis
    usbc_x = spacer ? spacer_x : 0;
    if (spacer) {
        assert(spacer_h > 0 && spacer_t > usbc_hole_d && spacer_w > 0,
               "control_plug: spacer must be positive and thicker than the USB-C hole.");
        assert(spacer_m3_y - spacer_m3_d / 2 > usbc_hole_d / 2,
               "control_plug: spacer M3 bores run into the USB-C hole.");
        assert(spacer_m3_z - spacer_m3_d / 2 > 0 && spacer_m3_z + spacer_m3_d / 2 < spacer_h,
               "control_plug: spacer M3 bores must sit inside the spacer height.");
        assert(sqrt(pow(abs(spacer_x) + spacer_t / 2, 2) + pow(spacer_m3_y + spacer_m3_d / 2, 2))
               < insert_od / 2,
               "control_plug: spacer M3 bores fall outside the clipped spacer.");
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
                        oring_gland = false, side_tabs = false, etch_line = false,
                        button_holes = false, axle_bore = false,
                        usbc_hole = false,   // cut below, full length, at usbc_x
                        fn = nn);
            if (solid)   // fill the cavity, overlapping its wall
                translate([0, 0, roof_t - e])
                    cylinder(h = insert_len + e, d = inner_d + 2 * e, $fn = nn);
            if (spacer)
                intersection() {
                    translate([spacer_x - spacer_t / 2, -spacer_w / 2, top_z - e])
                        cube([spacer_t, spacer_w, spacer_h + e]);
                    translate([0, 0, top_z - 2 * e])
                        cylinder(h = spacer_h + 4 * e, d = insert_od, $fn = nn);
                }
        }
        // USB-C hole straight through mouth, disk, filled insert and spacer
        translate([usbc_x, 0, -(mouth ? mouth_h : 0) - e])
            cylinder(h = (mouth ? mouth_h : 0) + top_z + (spacer ? spacer_h : 0) + 2 * e,
                     d = usbc_hole_d, $fn = nn);
        if (spacer)
            for (y = [-spacer_m3_y, spacer_m3_y])
                translate([spacer_x - spacer_t / 2 - e, y, top_z + spacer_m3_z])
                    rotate([0, 90, 0])
                        cylinder(h = spacer_t + 2 * e, d = spacer_m3_d, $fn = 32);
    }
    if (spacer)
        echo(str("PLUG: board spacer ", spacer_t, " x ", spacer_w, " x ", spacer_h,
                 " mm, M3 bores Ø", spacer_m3_d, " at Y ±", spacer_m3_y, ", ",
                 spacer_m3_z, " mm above the insert top."));
    if (mouth)
        echo(str("PLUG: bottle mouth ", mouth_h, " mm below the disk -- neck Ø", neck_d, " x ", neck_h,
                 " (M5 collar-lock seat), ring Ø", collar_d,
                 " x ", collar_h, ", cap Ø", mouth_cap_d, " x ", mouth_cap_h, "."));
    echo(str("PLUG: USB-C Ø", usbc_hole_d, " at X ", usbc_x, " through ",
             (mouth ? mouth_h : 0) + top_z + (spacer ? spacer_h : 0), " mm of plug; thinnest wall ",
             mouth ? min(neck_d, mouth_cap_d) / 2 - (abs(usbc_x) + usbc_hole_d / 2) : "n/a",
             " mm (neck)."));
}

// Pose the cap (local frame: outer face Z = 0, insert +Z) in the TOP end of
// the pipe: flipped so the insert points down, disk resting on the pipe end.
module cc_top_pose(pipe_len = p_ctrl_pipe_len(), roof_t = p_cap_roof_t())
    translate([0, 0, pipe_len + roof_t]) mirror([0, 0, 1]) children();

// Pose the plug in the BOTTOM end: insert up, disk under the pipe end.
module cc_bottom_pose(roof_t = p_cap_roof_t())
    translate([0, 0, -roof_t]) children();

// The control container: pipe + plug + circuit boards in the container
// frame, with every fit check. The cap is not emitted (see the header).
// The plug insert height is derived from the board stack.
module control_container(pipe_od      = p_ctrl_pipe_od(),
                         pipe_id      = p_ctrl_pipe_id(),
                         pipe_len     = p_ctrl_pipe_len(),
                         board_h      = cc_board_h(),
                         board_w      = cc_board_w(),
                         board_t      = cc_board_t(),
                         spacer_h     = cc_spacer_h(),
                         spacer_m3_d  = cc_board_m3_d(),
                         show_pipe    = true,
                         show_plug    = true,
                         show_boards  = true,
                         fn           = undef) {
    roof_t     = p_cap_roof_t();
    insert_od  = pipe_id - 2 * p_insert_shaft_radial_clearance();
    plug_h     = cc_plug_insert_h(pipe_len, p_cap_insert_len(), cc_board_top_gap(),
                                  board_h, cc_board_plug_gap());
    board_z0   = cc_board_bottom_z(pipe_len, p_cap_insert_len(), cc_board_top_gap(), board_h);
    gap        = cc_board_gap();
    bx         = cc_board_x();
    reach      = cc_board_reach_r(gap, board_w, board_t, bx);
    cap_reach  = p_cap_insert_len() + p_cap_tab_overhang();
    wall_cut   = reach - pipe_id / 2;     // > 0: the boards' outer corners run into the pipe wall

    assert(pipe_od > pipe_id, "control container: pipe OD must exceed its ID.");
    assert(insert_od < pipe_id, "control container: plug insert does not fit the pipe bore.");
    assert(p_insert_shaft_d() < pipe_id,
           "control container: the cap insert (p_insert_shaft_d()) does not fit the pipe bore.");
    assert(p_cap_disk_d() >= pipe_od,
           "control container: the cap disk must cover the pipe's top end.");
    assert(plug_h >= p_cap_band_w() + p_cap_entry_chamfer_h() + 1,
           str("control container: only ", plug_h, " mm left below the boards for the plug insert -- ",
               "it needs the seal groove + chamfer + 1. Lengthen the pipe or shorten the boards."));
    assert(gap >= p_cap_tab_width(), "control container: the board gap is narrower than the cap legs.");
    assert(p_button_axis() == "y",
           "control container: boards and spacer assume button_axis = \"y\" (legs on +-Y).");
    assert(board_z0 + spacer_h - cc_board_plug_gap() < cc_lip_z(pipe_len) - p_cap_tab_overhang(),
           "control container: the board spacer runs into the cap legs.");

    echo(str("CONTAINER: pipe Ø", pipe_od, " / Ø", pipe_id, " x ", pipe_len,
             " mm; closed length ", cc_overall_len(pipe_len), " mm (mouth tip -> cap face)."));
    echo(str("CONTAINER: boards Z ", board_z0, " .. ", board_z0 + board_h,
             ", reach r ", reach, " (", pipe_id / 2 - reach, " mm to the bore); plug insert ",
             plug_h, " mm, free length between cap legs and plug ", pipe_len - cap_reach - plug_h, " mm."));
    if (wall_cut > 0)
        echo(str("CONTAINER: WARNING -- the boards follow the cap legs' ", bx,
                 " mm sideways slide (p_cap_tab_side_offset()), so their outer corners reach r ",
                 reach, ", ", wall_cut, " mm into the Ø", pipe_id,
                 " pipe wall. They fit with the legs slid at most ",
                 sqrt(pow(pipe_id / 2, 2) - pow(board_w / 2, 2)) - gap / 2 - board_t, " mm."));

    if (show_plug)
        cc_bottom_pose(roof_t)
            control_container_plug(pipe_od, pipe_id, pipe_len, board_h, board_w,
                                   spacer_h, spacer_m3_d, fn);
    if (show_boards)
        color([0.56, 0.24, 0.02])
            translate([bx, 0, board_z0])
                cc_board_pair(gap = gap, w = board_w, h = board_h, t = board_t);
    // translucent pipe LAST: OpenSCAD's preview hides anything drawn after a
    // transparent part behind it (the v7.1.0 boards vanished that way)
    if (show_pipe)
        color([0.80, 0.92, 1.00, 0.30])
            cc_pvc_pipe(od = pipe_od, id = pipe_id, len = pipe_len, fn = fn);
}

// The plug as it belongs in a given container (insert height derived from
// the board stack), in its own local frame (disk outer face on Z = 0).
module control_container_plug(pipe_od     = p_ctrl_pipe_od(),
                              pipe_id     = p_ctrl_pipe_id(),
                              pipe_len    = p_ctrl_pipe_len(),
                              board_h     = cc_board_h(),
                              board_w     = cc_board_w(),
                              spacer_h    = cc_spacer_h(),
                              spacer_m3_d = cc_board_m3_d(),
                              fn          = undef) {
    color([0.55, 0.60, 0.66])
        control_plug(disk_od    = pipe_od,
                     insert_len = cc_plug_insert_h(pipe_len, p_cap_insert_len(),
                                                   cc_board_top_gap(), board_h,
                                                   cc_board_plug_gap()),
                     insert_od  = pipe_id - 2 * p_insert_shaft_radial_clearance(),
                     spacer_h   = spacer_h,
                     spacer_w   = board_w,
                     spacer_m3_d = spacer_m3_d,
                     spacer_x    = cc_board_x(),
                     spacer_m3_y = board_w / 2 - cc_board_m3_inset(),
                     fn         = fn);
}

// --------------------------------------------------------------------------
// Circuit boards ("Turtle Board Design" v2.3). Two boards stand upright in
// the pipe, one each side of the cap's two legs, inner faces `gap` apart
// (= the legs' tangential width, p_cap_tab_width()) so the pair sandwiches
// both legs. Pair frame centred on the legs (the container slides it by
// cc_board_x()). Each is
// modelled as its full `t` envelope (PCB + components), not the bare PCB.
// Pair frame: boards' inner faces at X = +-gap/2, width along Y centred on
// the pipe axis, Z = 0 .. h (top edge at h). Big holes run along the board
// centreline (Y = 0) at `big_pitch`, centred on the board height.
// --------------------------------------------------------------------------
module cc_board(w = cc_board_w(), h = cc_board_h(), t = cc_board_t(),
                corner_r = cc_board_corner(), m3_d = cc_board_m3_d(),
                m3_inset = cc_board_m3_inset(), big_d = cc_board_big_d(),
                big_n = cc_board_big_n(), big_pitch = cc_board_big_pitch(),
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

module cc_board_pair(gap = cc_board_gap(), w = cc_board_w(), h = cc_board_h(),
                     t = cc_board_t(), corner_r = cc_board_corner(),
                     m3_d = cc_board_m3_d(), m3_inset = cc_board_m3_inset(),
                     big_d = cc_board_big_d(), big_n = cc_board_big_n(),
                     big_pitch = cc_board_big_pitch(), fn = 48) {
    translate([gap / 2, 0, 0])
        cc_board(w, h, t, corner_r, m3_d, m3_inset, big_d, big_n, big_pitch, fn);
    mirror([1, 0, 0]) translate([gap / 2, 0, 0])
        cc_board(w, h, t, corner_r, m3_d, m3_inset, big_d, big_n, big_pitch, fn);
}

