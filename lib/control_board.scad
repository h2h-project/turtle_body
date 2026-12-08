// ==========================================================================
//  Turtle Body -- control tower circuit board  (lib module, v7.12.1)
// --------------------------------------------------------------------------
//  One of the two circuit boards ("Turtle Board Design" v2.3) that stand in
//  the control tower's PVC pipe, either side of the master cap's two legs.
//  Moved here from lib/control_tower.scad so the board is its own
//  foundation file: lib/control_tower.scad (and through it the full turtle)
//  places two of these, src/components/Control_Board.scad exports one, and
//  the HopeTurtles.org control tower generator renders that bundle.
//
//  Each board is modelled as its full `t` envelope (PCB + components), not
//  the bare PCB.
//
//  CURVED EDGES. The boards follow the cap legs' sideways slide
//  (ct_board_x() = p_cap_tab_side_offset(), 6 mm), so they sit off the pipe
//  axis and the +X board's outer corners would run into the pipe wall
//  (reach r 42.7 against the Ø81 bore). ct_board_fitted() trims both long
//  edges to an arc of the pipe bore less ct_board_bore_clearance(), centred
//  on the pipe axis -- what was knife-trimmed on the prototype (v7.7.0
//  "shave"). The arc depends on where the board sits, so it takes
//  `axis_d`: the distance from the pipe axis to the board's INNER face,
//  measured outward (ct_board_axis_d(side)). A board that already fits
//  (the -X one at the defaults) comes out unchanged.
//
//  Board frame (ct_board, ct_board_fitted): X = thickness, 0 at the inner
//  face (toward the other board) .. t outward; Y = width, centred on the
//  pipe axis; Z = 0 at the board bottom .. h at its top.
//
//  Nominal: board sizes from the drawing (its hole pitch sums to 210, not
//  the 200 overall), the 5 mm thickness is the user's, the pipe bore is not
//  calipered. Not built, fitted or tested.
//  Definitions only -- no top-level geometry.
// ==========================================================================

use <params.scad>

// ---- board ("Turtle Board Design" v2.3) -------------------------------
function ct_board_w()         = 72;
function ct_board_h()         = 200;   // drawing's overall dim (its hole pitch sums to 210)
function ct_board_t()         = 5;     // board thickness (user, v7.15.0; was a 6 mm PCB + components envelope)
function ct_board_gap()       = p_cap_tab_width();   // inner faces apart = the legs' width (22)
function ct_board_corner()    = 3;
function ct_board_m3_d()      = 3.2;
function ct_board_m3_inset()  = 6;     // M3 centres from each edge
function ct_board_big_d()     = 17;
function ct_board_big_n()     = 3;
function ct_board_big_pitch() = 50;    // centred on the board height
function ct_board_top_gap()   = 1;     // cap insert lip -> board tops
function ct_board_plug_gap()  = 1;     // board bottoms -> plug insert top
// radial clearance from the curved edges to the pipe bore (v7.7.0 shave)
function ct_board_bore_clearance() = 0.5;

// boards (and the wood spacer and plug cheeks) follow the cap legs' slide
function ct_board_x() = p_cap_tab_side_offset();

// Pipe axis -> a board's inner face, measured outward. side = +1 is the
// board on +X (pushed out by the slide), -1 the one on -X.
function ct_board_axis_d(side = 1, gap = ct_board_gap(), x_off = ct_board_x()) =
    side > 0 ? gap / 2 + x_off : gap / 2 - x_off;

// The boards must fit inside the pipe bore: the worst point is the outer
// face's square corner (conservative -- ignores the corner rounding).
function ct_board_reach_r(gap, w, t, x_off = 0) =
    sqrt(pow(abs(x_off) + gap / 2 + t, 2) + pow(w / 2, 2));
// one board's outer-corner reach, from its own axis distance
function ct_board_corner_r(axis_d, w = ct_board_w(), t = ct_board_t()) =
    sqrt(pow(axis_d + t, 2) + pow(w / 2, 2));
// usable width at a face `x` mm out from the pipe axis, inside the arc
function ct_board_face_w(x, bore_d = p_ctrl_pipe_id(), clearance = ct_board_bore_clearance(),
                         w = ct_board_w()) =
    let(r = bore_d / 2 - clearance)
        x >= r ? 0 : min(w, 2 * sqrt(r * r - x * x));

// The flat board envelope: rounded corners, four M3 corner holes, and the
// big holes along the centreline (Y = 0) at big_pitch, centred on the height.
module ct_board(w = ct_board_w(), h = ct_board_h(), t = ct_board_t(),
                corner_r = ct_board_corner(), m3_d = ct_board_m3_d(),
                m3_inset = ct_board_m3_inset(), big_d = ct_board_big_d(),
                big_n = ct_board_big_n(), big_pitch = ct_board_big_pitch(),
                fn = 48) {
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

// One board with its long edges curved to the pipe bore. axis_d = pipe
// axis -> inner face (ct_board_axis_d()); curved = false gives the flat
// ct_board(). Same board frame as ct_board().
module ct_board_fitted(axis_d    = ct_board_axis_d(1),
                       bore_d    = p_ctrl_pipe_id(),
                       clearance = ct_board_bore_clearance(),
                       curved    = true,
                       w = ct_board_w(), h = ct_board_h(), t = ct_board_t(),
                       corner_r = ct_board_corner(), m3_d = ct_board_m3_d(),
                       m3_inset = ct_board_m3_inset(), big_d = ct_board_big_d(),
                       big_n = ct_board_big_n(), big_pitch = ct_board_big_pitch(),
                       fn = 48, bore_fn = undef) {
    r = bore_d / 2 - clearance;
    reach = ct_board_corner_r(axis_d, w, t);
    w_in  = ct_board_face_w(axis_d, bore_d, clearance, w);
    w_out = ct_board_face_w(axis_d + t, bore_d, clearance, w);
    m3_y  = w / 2 - m3_inset;
    assert(axis_d >= 0, "ct_board_fitted: the board's inner face must not cross the pipe axis.");
    assert(!curved || axis_d + t < r, "ct_board_fitted: the board's outer face lies outside the pipe bore.");
    // the curve must not cut into the corner M3 holes; under 2 mm of envelope
    // outside them is reported (the PCB's own layer may sit nearer the inner face)
    m3_margin = w_out / 2 - (m3_y + m3_d / 2);
    assert(!curved || m3_margin > 0,
           str("ct_board_fitted: the curved edge cuts into the M3 holes (outer-face width ", w_out, ")."));
    if (curved && m3_margin < 2)
        echo(str("BOARD: NOTE -- only ", m3_margin, " mm of the ", t,
                 " mm envelope left outside the M3 holes at the outer face."));
    if (curved)
        intersection() {
            ct_board(w, h, t, corner_r, m3_d, m3_inset, big_d, big_n, big_pitch, fn);
            // clip runs well past both board ends: ending 1 mm out put its end
            // face on the plug's insert top in the tower, and the preview
            // z-fought there
            translate([-axis_d, 0, -h / 2])
                cylinder(h = 2 * h, r = r, $fn = bore_fn == undef ? p_fn_plastic() : bore_fn);
        }
    else
        ct_board(w, h, t, corner_r, m3_d, m3_inset, big_d, big_n, big_pitch, fn);
    echo(str("BOARD: ", w, " x ", h, " x ", t, " envelope, inner face ", axis_d,
             " mm off the pipe axis; ",
             !curved ? str("flat edges (corner reach r ", reach, " vs bore r ", bore_d / 2, ")")
             : reach <= r ? "fits the bore uncut"
             : str("edges curved to r ", r, " (Ø", bore_d, " bore less ", clearance,
                   "): full ", w, " wide at the inner face, ", w_in == w ? "" : str(w_in, " "),
                   w_out, " at the outer face, up to ", reach - r, " mm off the corners"), "."));
}

// Both boards in the pair frame: inner faces at X = +-gap/2, centred on the
// legs. x_off is the pair's own offset from the pipe axis (the tower slides
// the pair by ct_board_x()), so each board's curve is centred on the axis.
module ct_board_pair(gap = ct_board_gap(), w = ct_board_w(), h = ct_board_h(),
                     t = ct_board_t(), corner_r = ct_board_corner(),
                     m3_d = ct_board_m3_d(), m3_inset = ct_board_m3_inset(),
                     big_d = ct_board_big_d(), big_n = ct_board_big_n(),
                     big_pitch = ct_board_big_pitch(),
                     x_off = ct_board_x(), bore_d = p_ctrl_pipe_id(),
                     clearance = ct_board_bore_clearance(), curved = true,
                     fn = 48, bore_fn = undef) {
    translate([gap / 2, 0, 0])
        ct_board_fitted(ct_board_axis_d(1, gap, x_off), bore_d, clearance, curved,
                        w, h, t, corner_r, m3_d, m3_inset, big_d, big_n, big_pitch, fn, bore_fn);
    mirror([1, 0, 0]) translate([gap / 2, 0, 0])
        ct_board_fitted(ct_board_axis_d(-1, gap, x_off), bore_d, clearance, curved,
                        w, h, t, corner_r, m3_d, m3_inset, big_d, big_n, big_pitch, fn, bore_fn);
}
