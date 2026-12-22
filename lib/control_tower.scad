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
//  The board (lib/control_board.scad) and the spacer
//  (lib/control_board_spacer.scad) are their own files since v7.12.1.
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
use <control_cage.scad>    // retired in v8.0.0: drawn only with show_cage = true
use <sail_shaft.scad>
use <control_board.scad>
use <control_board_spacer.scad>
use <bottom_plug.scad>     // the printed plug + ct_* layout functions (v8.4.0)

// ---- board sandwich -------------------------------------------------
// The boards (ct_board_*(), ct_board_fitted()) live in lib/control_board.scad
// and the wooden spacer between them (ct_wood_spacer*()) in
// lib/control_board_spacer.scad (v7.12.1). The boards' bottom ends are held
// as in the board drawing -- the WOODEN spacer block between them (board-gap
// thick, one stock thickness tall, flush with the board bottoms, the bottom
// M3 pair through all three) -- and the plug's two printed CHEEKS press the
// sandwich from outside, rising ct_cheek_rise() above the board bottoms
// (lib/bottom_plug.scad, with the plug and the layout functions, v8.4.0).

// ---- colour code (v7.12.2): one colour per piece, so the tower reads at a
// glance. Display only -- the printed parts can be any filament colour.
function ct_color_cap()    = [0.93, 0.36, 0.66];          // pink    -- master control cap
function ct_color_cage()   = [0.52, 0.26, 0.82];          // purple  -- control cage
function ct_color_board()  = [0.56, 0.24, 0.02];          // brown   -- circuit boards (unchanged)
function ct_color_spacer() = [0.80, 0.63, 0.40];          // light oak -- wooden board spacer
function ct_color_pipe()   = [0.82, 0.93, 1.00, 0.22];    // clear PVC

// ---- layout (tower frame): see lib/bottom_plug.scad ----------------
// mouth tip -> cap outer face: the whole closed tower, end to end
// v8.0.0: the master cap's roof (7) differs from the plug's
function ct_overall_len(pipe_len = p_ctrl_pipe_len(), roof_t = p_plug_disk_t(),
                        cap_roof_t = p_cap_master_roof_t()) =
    ct_mouth_len() + roof_t + pipe_len + cap_roof_t;                                     // 292

// the transparent pipe, Z = 0 .. len
module ct_pvc_pipe(od = p_ctrl_pipe_od(), id = p_ctrl_pipe_id(), len = p_ctrl_pipe_len(),
                   fn = undef) {
    nn = fn == undef ? p_fn_plastic() : fn;
    assert(od > id && id > 0 && len > 0, "ct_pvc_pipe: need od > id > 0 and a positive length.");
    // v7.12.2: swept from its wall section, not cylinder() minus cylinder().
    // Same tube, but a single solid, so OpenSCAD's preview draws it
    // translucent cleanly instead of breaking it into stripes (a
    // difference() is evaluated at draw time in F5).
    rotate_extrude($fn = nn)
        translate([id / 2, 0]) square([(od - id) / 2, len]);
}

// Pose the cap (local frame: outer face Z = 0, insert +Z) in the TOP end of
// the pipe: flipped so the insert points down, disk resting on the pipe end.
module ct_top_pose(pipe_len = p_ctrl_pipe_len(), roof_t = p_cap_master_roof_t())
    translate([0, 0, pipe_len + roof_t]) mirror([0, 0, 1]) children();

// Pose the plug in the BOTTOM end: insert up, disk under the pipe end.
module ct_bottom_pose(roof_t = p_plug_disk_t())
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
                         board_shave  = true,   // curve the boards' long edges to the bore (ct_board_fitted(), v7.7.0 shave)
                         show_cap     = true,   // the master control cap on the top end (v7.7.0)
                         show_cage    = false,  // the RETIRED rotating control cage (v7.7.0; off since v8.0.0)
                         show_axle_hardware = true,   // v8.0.0: axle, PTFE washer, flange coupling, lower collar
                         cage_button_angle = 0, // local; the install turn below adds 90, as in the full turtle
                         cage_mount_angle  = 90,
                         fn           = undef) {
    roof_t     = p_plug_disk_t();          // plug disk
    cap_roof   = p_cap_master_roof_t();   // master cap disk (v8.0.0)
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
    assert(p_cap_master_disk_d() >= pipe_od,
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
    shave_r = pipe_id / 2 - ct_board_bore_clearance();
    if (wall_cut > 0 && !board_shave)
        echo(str("TOWER: WARNING -- the boards follow the cap legs' ", bx,
                 " mm sideways slide (p_cap_tab_side_offset()), so their outer corners reach r ",
                 reach, ", ", wall_cut, " mm into the Ø", pipe_id,
                 " pipe wall. They fit with the legs slid at most ",
                 sqrt(pow(pipe_id / 2, 2) - pow(board_w / 2, 2)) - gap / 2 - board_t, " mm."));
    if (board_shave && reach > shave_r)
        echo(str("TOWER: boards' long edges curved to r ", shave_r,
                 " (bore less ", ct_board_bore_clearance(), "), up to ", reach - shave_r,
                 " mm off their outer corners (lib/control_board.scad; knife-trimmed on the prototype)."));

    if (show_plug)
        ct_bottom_pose(roof_t)
            control_tower_plug(pipe_od, pipe_id, pipe_len, board_h, board_w,
                                   board_t, cheek_rise, cheek_clear, fn);
    if (show_boards)
        color(ct_color_board())
            translate([bx, 0, board_z0])
                ct_board_pair(gap = gap, w = board_w, h = board_h, t = board_t,
                              x_off = bx, bore_d = pipe_id, curved = board_shave,
                              bore_fn = fn);
    // master cap on the top end, and the rotating cage on it -- same
    // relative pose as the full turtle (cage turned over onto the cap face,
    // bearing tips on it, plus the 90 deg install turn)
    if (show_cap)
        color(ct_color_cap())
            ct_top_pose(pipe_len, cap_roof) control_cap_master(fn = fn);
    if (show_axle_hardware)
        translate([0, 0, pipe_len + cap_roof]) axle_hardware(roof_t = cap_roof, fn = fn);
    if (show_cage)
        color(ct_color_cage())
            ct_top_pose(pipe_len, cap_roof)
                rotate([0, 0, cage_mount_angle]) rotate([180, 0, 0])
                    control_cage(button_angle = cage_button_angle, fn = fn);
    if (show_spacer)
        color(ct_color_spacer())
            translate([bx, 0, board_z0])
                ct_wood_spacer(t = gap);
    // translucent pipe LAST: OpenSCAD's preview hides anything drawn after a
    // transparent part behind it (the v7.1.0 boards vanished that way)
    if (show_pipe)
        color(ct_color_pipe())
            ct_pvc_pipe(od = pipe_od, id = pipe_id, len = pipe_len, fn = fn);
}
