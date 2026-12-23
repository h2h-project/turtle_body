// ==========================================================================
//  Turtle Sim -- Ecojoiner core frame  (lib module)
// --------------------------------------------------------------------------
//  Three interlocked rectangles of Long + Little Johns, four Final Keys and
//  the M5 bottle hardware. v7.0.0: at each Little/Master John port end, ONE
//  black M5 x 25 clamp screw centred across the John height (was a pair),
//  biting into its 5.2 mm hole, with a black acorn nut on the tip bearing on
//  the bottle; plus ONE M5 x 55 COLLAR-LOCK screw, also centred, further in
//  at the bottle's neck. Its bare shank stands in front of the Ø34 support
//  ring, so with a lock on each side of the bottle the ring cannot pass back
//  out (12 clamp + 12 lock screws in all). v5.0.0 replaced the M6 bolt +
//  12 mm presser disk; v5.1.0 dropped the jam nut and wing head. One of the six Little Johns is
//  a "Master John": identical outline, but its two top slots are cut deeper so
//  it can be dropped in last, past the already-seated Johns of the almost-
//  closed frame. Bottle dimensions are sizing inputs only -- this module never
//  emits a bottle. See CLAUDE.md s13.
//
//  Standalone output clamps all six ports. Where the rear-fin shafts and
//  ballast core slats fill the port gap, the full Turtle passes the suppress
//  flags through eco_centered_rectangle(): those clamp screws then bite through
//  John + slat with the bare tip flush at the slat face (on the centreline the
//  slat already meets the bottle); no acorn. The lock screw is the same on
//  every port -- it passes through the slat as well.
//  The suppress_* argument names are kept from the presser era.
//
//  Definitions only. Geometry is emitted by eco_ecojoiner_only() or, for the
//  full assembly, by eco_centered_rectangle() + eco_inserted_final_key().
// ==========================================================================

use <params.scad>
use <util.scad>
use <labels/aid.scad>   // GENERATED from turtle_labels by build/sync_labels.py

// ---- derived dimensions (shared contract in, one definition each) -------
function eco_slat_t()        = p_wood_t();
function eco_port_length()   = p_port_length();
function eco_port_height()   = p_port_height();
function eco_john_height()   = eco_port_height() - 2 * eco_slat_t();          // 58
function eco_john_length()   = 2 * eco_port_length() + eco_port_height()
                             + 4 * eco_slat_t();                             // 294
function eco_slot_width()    = eco_slat_t() + p_fit_clearance();             // 12.2
function eco_slot_depth()    = ceil(eco_john_height() / 2);                  // 29
// The Master John is inserted last, into an almost-closed frame, so its two
// top slots run deeper than a standard John's -- normally half the port
// height, capped at 60% of the slat's own height so enough material stays
// below the groove. Rule lifted from the HopeTurtles.org 6FC generator
// (objects/ecojoiner_6fc.py :: master_slot_depth) -- see CLAUDE.md s19.
function eco_master_slot_depth() = min(floor(eco_port_height() / 2),
                                      floor(eco_john_height() * 0.6));      // 34
function eco_long_end_span()   = eco_port_length();
function eco_little_end_span()  = eco_port_length() + eco_slat_t();
function eco_screw_y_center()  = eco_john_height() / 2;
function eco_final_key_length() = eco_port_height() + 4 * eco_slat_t();      // 130
function eco_final_key_width()  = 2 * eco_slat_t();                          // 24
function eco_little_slot_1_x() = eco_little_end_span() + eco_slat_t() / 2;
function eco_little_slot_2_x() = eco_john_length() - eco_little_end_span() - eco_slat_t() / 2;
function eco_long_slot_2_x()   = eco_john_length() - eco_long_end_span() - eco_slat_t() / 2;
function eco_rectangle_y()     = eco_long_slot_2_x()
                               - (eco_long_end_span() + eco_slat_t() / 2);
function eco_frame_center()    = [eco_john_length() / 2, eco_rectangle_y() / 2,
                                  eco_john_height() / 2];
function eco_final_key_x_offset() = eco_john_height() / 2 + eco_final_key_width() / 2;
function eco_final_key_z_offset() = eco_john_height() / 2 + eco_slat_t() / 2;

// ---- M5 clamp + collar-lock stack (see p_m5_*() / p_eco_lock_*()) -------
// Both screws sit on the John centreline (v7.0.0), aimed at the bottle axis.
// Hole positions along the John, measured from its outer (port) ends.
function eco_clamp_xs() = [p_screw_side_offset(), eco_john_length() - p_screw_side_offset()];
function eco_lock_xs()  = [p_eco_lock_x(), eco_john_length() - p_eco_lock_x()];
// Clear gap between a Little John's port-side face and the bottle at its
// closest point (the bottle is centred between the two Little Johns).
function eco_port_gap() = (eco_rectangle_y() - eco_slat_t() - p_bottle_d()) / 2;   // 12
// Centred screw: distance along the bolt from the John's port face to the
// bottle surface is just the port gap (v7.0.0; the off-centre pair was 16.05).
function eco_clamp_reach() = eco_port_gap();                                    // 12
// Open port, acorn run fully down the thread, dome tip touching the bottle:
// shank tip measured inward from the John's port face, and how far the cap
// screw head then stands off the John's outer face (the adjustable part --
// the screw holds by its bite in the wood).
function eco_clamp_tip()  = eco_clamp_reach() - p_m5_acorn_h() + p_m5_acorn_thread_depth();
function eco_clamp_head_standoff() = p_m5_bolt_len() - eco_slat_t() - eco_clamp_tip();
// Through port (John + rear-fin / ballast slat, no acorn): the bare tip is set
// to just meet the bottle, so the head stands off by whatever is left over.
// On the centreline the slat fills the whole port gap (12 = 12), so the tip
// sits flush with the slat face -- the screw only fastens slat to John there.
function eco_through_room() = eco_port_gap() - eco_slat_t();                   // 0
function eco_through_tip() = min(p_m5_bolt_len() - 2 * eco_slat_t(), eco_through_room());
function eco_through_head_standoff() = p_m5_bolt_len() - 2 * eco_slat_t() - eco_through_tip();
// Footprint that must fit on a John face: the larger of the screw head and
// the acorn's across-corners hex.
function eco_clamp_footprint_d() = max(p_m5_head_d(), p_m5_acorn_af() / cos(30));
// Collar lock: John port face -> neck surface on the centreline, the shank
// tip (stopped p_eco_lock_tip_gap() short), and the head stand-off. The
// fin/ballast slat sits in the gap but does not change the stack: the screw
// passes through it.
function eco_lock_reach() = eco_port_gap() + (p_bottle_d() - p_bottle_neck_d()) / 2;   // 39
function eco_lock_tip()   = eco_lock_reach() - p_eco_lock_tip_gap();                   // 38.5
function eco_lock_head_standoff() = p_eco_lock_bolt_len() - eco_slat_t() - eco_lock_tip();  // 4.5
// Outer face of the crossing Little John (next rectangle), measured from this
// John's outer end: the support ring rests on it. Derived from the frame
// layout, independently of p_eco_lock_x(), which assumes it equals PL.
function eco_ring_stop_x() = eco_john_length() / 2 - eco_rectangle_y() / 2 - eco_slat_t() / 2;  // 82
// Neck span along the John, from its outer end (ring underside = neck end).
function eco_neck_x1() = eco_ring_stop_x() - p_bottle_collar_h();                    // 81
function eco_neck_x0() = eco_neck_x1() - p_bottle_neck_h();                           // 76
// Radial overlap of the lock shank over the support ring.
function eco_lock_ring_overlap() = (p_collar_d() - p_bottle_neck_d()) / 2 - p_eco_lock_tip_gap();  // 2.5

module eco_assert_valid() {
    assert(eco_john_height() > 0,
           "Ecojoiner: bottle diameter must exceed twice the wood thickness.");
    assert(eco_port_height() == p_bottle_d(),
           "Ecojoiner: port_height must equal canonical bottle_diameter.");
    assert(p_bottle_cap_d() < eco_john_height(), "Ecojoiner: cap hole too large for John height.");
    assert(p_collar_d() < eco_john_height(), "Ecojoiner: collar hole too large for John height.");
    assert(eco_master_slot_depth() >= eco_slot_depth(),
           "Ecojoiner: Master John slot must be at least as deep as a standard slot.");
    assert(eco_master_slot_depth() < eco_john_height(),
           "Ecojoiner: Master John slot would cut through the slat.");
    // M5 clamp screw (centred, one per John end)
    assert(eco_clamp_footprint_d() <= eco_john_height(),
           "Ecojoiner: M5 screw head / acorn is wider than the John.");
    assert(p_screw_side_offset() >= eco_clamp_footprint_d() / 2,
           "Ecojoiner: M5 screw head overhangs the John end.");
    assert(eco_clamp_reach() - p_m5_acorn_h() >= 0,
           "Ecojoiner: acorn nut would sit inside the John -- no room in the port gap.");
    assert(eco_clamp_head_standoff() >= 0,
           "Ecojoiner: M5 screw too short to reach the bottle through the John.");
    assert(eco_through_room() >= 0,
           "Ecojoiner: a fin/ballast slat is thicker than the port gap -- it would press into the bottle.");
    assert(eco_through_tip() >= 0,
           "Ecojoiner: M5 screw too short to pass through John + fin/ballast slat.");
    // M5 collar lock (centred, one per John end, at the bottle neck)
    assert(abs(eco_ring_stop_x() - eco_port_length()) < 0.001,
           "Ecojoiner: crossing Little John face is not at p_port_length() -- p_eco_lock_x() datum is wrong.");
    assert(p_collar_d() > p_bottle_neck_d(),
           "Ecojoiner: support ring is no wider than the neck -- nothing for the lock to catch.");
    // v7.12.0: only the ring side is checked. The lock may ride slightly
    // high, onto the dome's slope (which guides it down onto the neck).
    assert(p_eco_lock_x() + p_m5_bolt_d() / 2 <= eco_neck_x1() + 0.001,
           "Ecojoiner: collar-lock shank lands on the support ring -- it must sit on the neck side.");
    assert(eco_lock_ring_overlap() > 0,
           "Ecojoiner: collar-lock tip does not overlap the support ring -- it cannot stop the bottle.");
    assert(eco_lock_head_standoff() >= 0,
           "Ecojoiner: collar-lock screw too short to reach the neck.");
    assert(p_eco_lock_x() + p_m5_head_d() / 2 < eco_little_end_span(),
           "Ecojoiner: collar-lock screw runs into the Little John's top slot.");
    assert(p_eco_lock_from_clamp() >= eco_clamp_footprint_d() / 2 + p_m5_head_d() / 2,
           "Ecojoiner: collar-lock and clamp screws are too close for their heads.");
}

// ---- 2D profiles ------------------------------------------------------
module eco_top_slot(center_x, depth)
    translate([center_x - eco_slot_width() / 2, eco_john_height() - depth])
        square([eco_slot_width(), depth + 1]);

module eco_center_hole(diameter)
    translate([eco_john_length() / 2, eco_john_height() / 2]) circle(d = diameter);

// v7.0.0: at each end one centred M5 clamp hole + one centred collar-lock
// hole, all Ø p_m5_hole_d() bite holes: 4 per Little / Master John.
module eco_screw_holes_2d()
    for (x = concat(eco_clamp_xs(), eco_lock_xs()))
        translate([x, eco_screw_y_center()]) circle(d = p_m5_hole_d(), $fn = 16);

module eco_long_john_2d()
    difference() {
        square([eco_john_length(), eco_john_height()]);
        eco_top_slot(eco_long_end_span() + eco_slat_t() / 2, eco_slot_depth());
        eco_top_slot(eco_john_length() - eco_long_end_span() - eco_slat_t() / 2, eco_slot_depth());
        eco_center_hole(p_bottle_cap_d());
    }

module eco_little_john_2d()
    difference() {
        square([eco_john_length(), eco_john_height()]);
        eco_top_slot(eco_little_end_span() + eco_slat_t() / 2, eco_slot_depth());
        eco_top_slot(eco_john_length() - eco_little_end_span() - eco_slat_t() / 2, eco_slot_depth());
        eco_center_hole(p_collar_d());
        eco_screw_holes_2d();
    }

// A Little John with deeper top slots -- the last piece fitted to the frame.
module eco_master_john_2d()
    difference() {
        square([eco_john_length(), eco_john_height()]);
        eco_top_slot(eco_little_end_span() + eco_slat_t() / 2, eco_master_slot_depth());
        eco_top_slot(eco_john_length() - eco_little_end_span() - eco_slat_t() / 2, eco_master_slot_depth());
        eco_center_hole(p_collar_d());
        eco_screw_holes_2d();
    }

// ---- the aid label (v8.10.0) ------------------------------------------
// turtle_labels master/aid.svg (vendored by build/sync_labels.py), engraved in
// a Long John's local z = 0 face, centred in the end span past its x = L slot.
// On the upper flat Long John of the third frame that face points at the sky
// and that end lies over the port-side (pre -Z) bottle. The label's top points
// toward the Long John's middle (the turtle's centre) and it is mirrored so it
// reads correctly seen from the -z side. v8.11.0: the first frame's front Long
// John carries it on the same face and end, which there is its upper end facing
// the bow; flip = true turns it 180 deg so its top points up (toward x = L).
function eco_aid_x0() = eco_long_slot_2_x() + eco_slot_width() / 2;       // 214.1
function eco_aid_scale() = min(1,
    (eco_john_height() - 2 * p_label_margin()) / lbl_aid_size()[0],
    (eco_john_length() - eco_aid_x0() - 2 * p_label_margin()) / lbl_aid_size()[1]);

module eco_aid_recess(flip = false) {
    assert(eco_aid_scale() >= p_eco_aid_min_scale(),
           str("ecojoiner: the aid label would be shrunk to ", eco_aid_scale(),
               " (min ", p_eco_aid_min_scale(), ") to fit the Long John end."));
    color(p_label_color())
        translate([(eco_aid_x0() + eco_john_length()) / 2, eco_john_height() / 2,
                   -p_eps()])
            linear_extrude(height = p_label_engrave_depth() + p_eps())
                mirror([0, 1, 0]) rotate(flip ? -90 : 90) scale(eco_aid_scale()) lbl_aid();
}

// ---- 3D parts -------------------------------------------------------
// The label cutter stays outside wood_color(): an outer color() overrides the
// cutter's own, and the recess would preview in wood colour, not dark grey.
module eco_long_john(colored = true, aid_label = false, aid_flip = false)
    difference() {
        wood_color("yellow", colored, p_wood_shade_eco())
            linear_extrude(height = eco_slat_t()) eco_long_john_2d();
        if (aid_label) eco_aid_recess(aid_flip);
    }

module eco_little_john(colored = true)
    wood_color("seagreen", colored, p_wood_shade_eco())
        linear_extrude(height = eco_slat_t()) eco_little_john_2d();

// Same family as the Little John; darker tint marks the deeper-slotted one.
module eco_master_john(colored = true)
    wood_color([0.13, 0.42, 0.28], colored, p_wood_shade_eco())
        linear_extrude(height = eco_slat_t()) eco_master_john_2d();

module eco_final_key(colored = true)
    wood_color([0.82, 0.78, 0.05], colored, p_wood_shade_eco())
        cube([eco_final_key_length(), eco_final_key_width(), eco_slat_t()]);

// ---- M5 clamp hardware (visual only: no thread, no torque rating) -------
// Local frame: Z = 0 is the John's port-side face, +Z points into the port
// (toward the bottle), the John occupies Z = -slat_t..0.
function eco_m5_black() = [0.07, 0.07, 0.08];

module eco_m5_hex(af, h) cylinder(d = af / cos(30), h = h, $fn = 6);

// Black socket-head cap screw, kept deliberately plain for fast renders:
// one cylinder for the shank, one for the head. tip_z is the shank tip; the
// head sits below tip_z - bolt_len.
module eco_m5_cap_screw(tip_z, len = undef) color(eco_m5_black()) {
    L  = len == undef ? p_m5_bolt_len() : len;
    z0 = tip_z - L;                              // underside of the head
    translate([0, 0, z0]) cylinder(d = p_m5_bolt_d(), h = L, $fn = 12);
    translate([0, 0, z0 - p_m5_head_h()]) cylinder(d = p_m5_head_d(), h = p_m5_head_h(), $fn = 16);
}

// Black acorn nut whose dome tip is at tip_z: hex body + hemispherical dome.
module eco_m5_acorn(tip_z) color(eco_m5_black()) {
    r = p_m5_acorn_af() / 2;
    base = tip_z - p_m5_acorn_h();
    translate([0, 0, base]) eco_m5_hex(p_m5_acorn_af(), p_m5_acorn_h() - r);
    translate([0, 0, tip_z - r]) intersection() {
        sphere(r = r, $fn = 12);
        translate([-r, -r, 0]) cube([2 * r, 2 * r, r]);
    }
}

// Open port: screw bites through the John, acorn on the tip bears on the
// bottle. Through port: screw bites through John + the fin/ballast slat that
// fills the gap, bare tip just meeting the bottle, no acorn.
module eco_m5_clamp(through = false) {
    if (through) eco_m5_cap_screw(tip_z = eco_slat_t() + eco_through_tip());
    else {
        eco_m5_cap_screw(tip_z = eco_clamp_tip());
        eco_m5_acorn(tip_z = eco_clamp_reach());
    }
}

// Collar lock: bare M5 x 55, tip just short of the neck, same on every port
// (a fin/ballast slat in the gap is simply passed through).
module eco_m5_collar_lock()
    eco_m5_cap_screw(tip_z = eco_lock_tip(), len = p_eco_lock_bolt_len());

// ---- vertical Johns + rectangle -----------------------------------
module eco_standing_little_john(target_y = 0, inside_sign = 1,
                               suppress_far_hole_presser = false,
                               suppress_near_hole_presser = false,
                               colored = true,
                               is_master = false) {
    multmatrix([[1, 0, 0, 0],
                [0, 0, 1, target_y - eco_slat_t() / 2],
                [0, 1, 0, 0],
                [0, 0, 0, 1]])
        if (is_master) eco_master_john(colored);
        else eco_little_john(colored);

    // "suppressed" ports are the ones a rear-fin / ballast slat fills: the
    // clamp screw there bites through John + slat (see eco_m5_clamp()).
    inner_face_y = target_y + inside_sign * eco_slat_t() / 2;
    for (hole_x = eco_clamp_xs()) {
        through = (suppress_far_hole_presser  && hole_x > eco_john_length() / 2)
               || (suppress_near_hole_presser && hole_x < eco_john_length() / 2);
        translate([hole_x, inner_face_y, eco_screw_y_center()])
            rotate([inside_sign > 0 ? -90 : 90, 0, 0])
                eco_m5_clamp(through);
    }
    for (hole_x = eco_lock_xs())
        translate([hole_x, inner_face_y, eco_screw_y_center()])
            rotate([inside_sign > 0 ? -90 : 90, 0, 0])
                eco_m5_collar_lock();
}

module eco_standing_flipped_long_john(target_x = 0, colored = true, aid_label = false,
                                      aid_flip = false)
    multmatrix([[0, 0, 1, target_x - eco_slat_t() / 2],
                [-1, 0, 0, eco_long_slot_2_x()],
                [0, -1, 0, eco_john_height()],
                [0, 0, 0, 1]])
        eco_long_john(colored, aid_label, aid_flip);

// master_first_john turns this rectangle's first standing Little John (the one
// at target_y = 0) into the deeper-slotted Master John. Exactly one of the
// three rectangles in eco_ecojoiner_only() sets it.
module eco_john_rectangle(suppress_positive_port_pressers = false,
                          suppress_negative_port_pressers = false,
                          colored = true,
                          master_first_john = false,
                          aid_label = false, aid_flip = false) {
    eco_standing_little_john(0, +1, suppress_positive_port_pressers,
                             suppress_negative_port_pressers, colored,
                             is_master = master_first_john);
    eco_standing_little_john(eco_rectangle_y(), -1, suppress_positive_port_pressers,
                             suppress_negative_port_pressers, colored);
    // aid_label (v8.10.0): on the first Long John -- the upper flat one in the
    // third frame, the front one in the first frame (v8.11.0, aid_flip)
    eco_standing_flipped_long_john(eco_little_slot_1_x(), colored, aid_label, aid_flip);
    eco_standing_flipped_long_john(eco_little_slot_2_x(), colored);
}

// master_first_john is last so the four positional callers in src/Full_Turtle.scad
// (rot, suppress+, suppress-, colored) are unaffected.
module eco_centered_rectangle(rot = [0, 0, 0],
                              suppress_positive_port_pressers = false,
                              suppress_negative_port_pressers = false,
                              colored = true,
                              master_first_john = false,
                              aid_label = false, aid_flip = false) {
    fc = eco_frame_center();
    translate(fc) rotate(rot) translate([-fc[0], -fc[1], -fc[2]])
        eco_john_rectangle(suppress_positive_port_pressers,
                           suppress_negative_port_pressers, colored,
                           master_first_john = master_first_john,
                           aid_label = aid_label, aid_flip = aid_flip);
}

module eco_inserted_final_key(x_offset, z_offset, colored = true) {
    fc = eco_frame_center();
    translate([fc[0] + x_offset - eco_final_key_width() / 2,
               fc[1] - eco_final_key_length() / 2,
               fc[2] + z_offset - eco_slat_t() / 2])
        multmatrix([[0, 1, 0, 0], [1, 0, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]])
            eco_final_key(colored);
}

// ---- the standalone artifact --------------------------------------
module eco_ecojoiner_only(colored = true, labels = true) {
    eco_assert_valid();
    eco_centered_rectangle([0, 0, 0], colored = colored,
                           aid_label = labels, aid_flip = true);   // front, faces the bow
    eco_centered_rectangle([0, 90, 90], colored = colored);
    // Third (last-seated) rectangle: its first standing John is the Master John.
    eco_centered_rectangle([90, 0, 90], colored = colored, master_first_john = true,
                           aid_label = labels);
    for (x = [-eco_final_key_x_offset(), eco_final_key_x_offset()])
        for (z = [-eco_final_key_z_offset(), eco_final_key_z_offset()])
            eco_inserted_final_key(x, z, colored);

    echo("ECOJOINER: John L/H = ", eco_john_length(), eco_john_height(),
         " | slot depth std/master = ", eco_slot_depth(), eco_master_slot_depth(),
         " | slot w = ", eco_slot_width());
    echo("ECOJOINER: final key L/W/T = ", eco_final_key_length(),
         eco_final_key_width(), eco_slat_t());
    eco_echo_clamp();
}

module eco_echo_clamp() {
    echo("ECOJOINER M5 clamp: black M5x", p_m5_bolt_len(), " cap screw, 1 per John end, centred",
         " | bite hole d = ", p_m5_hole_d(),
         " | port gap = ", eco_port_gap(), " | acorn reach = ", eco_clamp_reach(),
         " | head stand-off = ", eco_clamp_head_standoff(),
         " | fin/ballast ports: tip past slat = ", eco_through_tip(),
         ", head stand-off = ", eco_through_head_standoff());
    echo("ECOJOINER M5 collar lock: black M5x", p_eco_lock_bolt_len(), " cap screw, 1 per John end, centred, ",
         p_eco_lock_x(), " mm from the John end (neck ", eco_neck_x0(), "..", eco_neck_x1(), ")",
         " | reach to neck = ", eco_lock_reach(), " | tip = ", eco_lock_tip(),
         " | ring overlap = ", eco_lock_ring_overlap(),
         " | head stand-off = ", eco_lock_head_standoff());
}
