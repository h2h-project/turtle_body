// ==========================================================================
//  Turtle Body -- silicone O-ring mold  (lib module)
// --------------------------------------------------------------------------
//  ONE two-part pressed mold that casts, in a single session, `ring_count`
//  STATIONS. Each station casts two round-section O-rings, nested:
//
//    * a PIPE-SEAL O-RING  -- 74 ID x 3 CS (80 OD) by default, the ring the
//      master cap (2 grooves) and the control plug (1 groove) seal the PVC
//      control-tower pipe with. Tied to p_cap_seal_oring_id() /
//      p_cap_seal_oring_cs(). Replaced the flat Ø75/Ø85 silicone rings in
//      v7.5.0 (turtle v1.1): the flat rings fitted the cut bottle; the
//      cylindrical pipe takes a standard O-ring.
//    * an AXLE O-RING      -- 5 ID x 2 CS (9 OD), in the centre of every
//      station. ID tied to the steel sail shaft, p_axle_oring_id() =
//      p_axle_round_d().
//
//  One turtle needs THREE pipe-seal rings (cap 2 + plug 1) and ONE axle
//  ring. The default 2-station mold fits a 220 mm bed; cast twice for a
//  turtle plus a spare of each.
//
//  Each torus is split on the parting face: the bottom plate holds the
//  LOWER halves and three male alignment pegs; the top plate holds the
//  UPPER halves, three female holes, and fill/vent holes over every
//  cavity. Process: fill both halves of each cavity slightly proud, press
//  the top plate on (pegs into holes) so the excess squeezes out of the
//  vents, cure, split, peel, trim the parting-line flash.
//
//  part = "mold"        PRINTABLE layout -- both plates flat on the bed,
//                       working faces UP, side by side, one STL / one job.
//  part = "mold_bottom" the bottom plate alone (half-tori + pegs up)
//  part = "mold_top"    the top plate alone (half-tori + holes up)
//  part = "rings"       every cast ring, as cast (all stations)
//  part = "seal_oring"  one bare pipe-seal O-ring torus
//  part = "oring"       one bare axle O-ring torus
//
//  Nominal dimensions; no shrinkage compensation. NOT validated: cure of a
//  3 mm-section caulk/RTV ring in a closed mold, final hardness (caulk is
//  ~20-25 Shore A against the 70 A of a bought ring), flash on the parting
//  line, and the seal itself (CLAUDE.md s8).
//
//  Definitions only. Geometry is emitted by silicone_ring_molds().
// ==========================================================================

use <params.scad>

// ---- cast shapes ------------------------------------------------------
// round cross-section torus, centred on its mid-plane (Z = 0)
module oring_torus(mean_r = p_axle_oring_mean_r(),
                   tube_r = p_axle_oring_cs() / 2, fn = 240) {
    rotate_extrude($fn = fn)
        translate([mean_r, 0]) circle(r = tube_r, $fn = max(24, floor(fn / 4)));
}

// ---- layout -----------------------------------------------------------
function _srm_press_wall() = 8;      // rim outside the seal ring, carries the pegs
function _srm_top_floor()  = 3;      // top-plate floor over the half-tori
function _srm_station_d(seal_od) = seal_od + 2 * _srm_press_wall();          // 96 at 80 OD
function _srm_centres(n, spacing, seal_od) =
    [for (i = [0 : n - 1])
        [_srm_station_d(seal_od) / 2 + i * (_srm_station_d(seal_od) + spacing),
         _srm_station_d(seal_od) / 2]];
function _srm_align_r(seal_od, peg_d) = seal_od / 2 + peg_d / 2 + 2;       // pegs in the rim

// bottom plate: lower half of every torus, three male pegs on the parting
// face.
//
// PEG ANGLES ARE MIRRORED (-90/-210/-330, i.e. 270/150/30) RELATIVE TO THE
// TOP PLATE'S HOLE ANGLES (90/210/330) ON PURPOSE. srm_top_plate is modelled
// parting-face-down (its natural "as used" pose); to print it without
// support it is Z-mirrored into a face-up pose (see "mold_top" below), and
// the user then has to physically turn that printed part back over to seat
// it on the bottom plate. A physical 180 deg turn is a rotation about an
// in-plane (X or Y) axis, not a pure Z-mirror -- it also negates Y, which a
// software mirror(0,0,1) does not. So the top plate's holes land at
// (-90,-210,-330) once the printed part is actually turned over. The bottom
// plate's pegs are placed at that same mirrored set of angles so the two
// physically line up; using the *unmirrored* angles (matching the raw SCAD
// coordinates of both modules) looks right on screen but the printed pegs
// and holes end up diametrically misaligned.
module srm_bottom_plate(ring_count, floor_t, spacing,
                        seal_mean_r, seal_tube_r,
                        axle_mean_r, axle_tube_r,
                        peg_d = 4, peg_h = 4, fn = 240) {
    seal_od = 2 * (seal_mean_r + seal_tube_r);
    cs      = _srm_centres(ring_count, spacing, seal_od);
    sd      = _srm_station_d(seal_od);
    part_z  = floor_t + max(seal_tube_r, axle_tube_r);   // parting face
    align_r = _srm_align_r(seal_od, peg_d);

    difference() {
        union() {
            hull() for (c = cs) translate(c) cylinder(d = sd, h = part_z, $fn = fn);
            for (a = [-90, -210, -330])
                translate(cs[0] + align_r * [cos(a), sin(a), 0])
                    translate([0, 0, part_z - p_eps()])
                        cylinder(d = peg_d, h = peg_h + p_eps(), $fn = 32);
        }
        for (c = cs) translate([c[0], c[1], part_z]) {
            oring_torus(seal_mean_r, seal_tube_r, fn);
            oring_torus(axle_mean_r, axle_tube_r, fn);
        }
    }
}

// top plate: upper half of every torus, three female holes, fill + vent
// holes over every cavity. Built parting-face-DOWN (Z = 0); "mold_top"
// flips it for printing. Hole angles (90/210/330) are the "as modelled"
// pose -- see the note on srm_bottom_plate for the mirrored peg set.
module srm_top_plate(ring_count, spacing,
                     seal_mean_r, seal_tube_r,
                     axle_mean_r, axle_tube_r,
                     top_floor = _srm_top_floor(),
                     peg_d = 4, peg_h = 4, peg_fit = 0.35,
                     seal_fill_d = 2.5, axle_fill_d = 2, fn = 240) {
    seal_od = 2 * (seal_mean_r + seal_tube_r);
    cs      = _srm_centres(ring_count, spacing, seal_od);
    sd      = _srm_station_d(seal_od);
    plate_t = top_floor + max(seal_tube_r, axle_tube_r);
    align_r = _srm_align_r(seal_od, peg_d);

    difference() {
        hull() for (c = cs) translate(c) cylinder(d = sd, h = plate_t, $fn = fn);
        for (c = cs) translate([c[0], c[1], 0]) {
            oring_torus(seal_mean_r, seal_tube_r, fn);
            oring_torus(axle_mean_r, axle_tube_r, fn);
        }
        // 3 female alignment holes
        for (a = [90, 210, 330])
            translate(cs[0] + align_r * [cos(a), sin(a), 0])
                translate([0, 0, -p_eps()])
                    cylinder(d = peg_d + peg_fit, h = peg_h + 0.5, $fn = 32);
        for (c = cs) {
            // seal ring: one fill + three vents, 90 deg apart, so the
            // squeeze-out escapes all round the long cavity
            for (a = [0, 90, 180, 270])
                translate([c[0], c[1], -p_eps()])
                    rotate([0, 0, a + 45]) translate([seal_mean_r, 0, 0])
                        cylinder(d = seal_fill_d, h = plate_t + 2 * p_eps(), $fn = 24);
            // axle ring: fill + vent, 180 deg apart
            for (a = [45, 225])
                translate([c[0], c[1], -p_eps()])
                    rotate([0, 0, a]) translate([axle_mean_r, 0, 0])
                        cylinder(d = axle_fill_d, h = plate_t + 2 * p_eps(), $fn = 24);
        }
    }
}

// ---- dispatch --------------------------------------------------------
// seal_id / seal_cs override the pipe-seal O-ring's cast size (default:
// p_cap_seal_oring_*(), the size the cap and plug grooves are cut for).
// The axle O-ring always follows p_axle_oring_*().
module silicone_ring_molds(part = "mold", ring_count = 2,
                           floor_t = 3, spacing = 8,
                           fn = 240,
                           seal_id = p_cap_seal_oring_id(),
                           seal_cs = p_cap_seal_oring_cs()) {
    seal_tube_r = seal_cs / 2;
    seal_mean_r = seal_id / 2 + seal_tube_r;
    seal_od     = seal_id + 2 * seal_cs;
    axle_tube_r = p_axle_oring_cs() / 2;
    axle_mean_r = p_axle_oring_mean_r();
    max_tube_r  = max(seal_tube_r, axle_tube_r);
    y_gap       = 20;   // bed gap between the two plates in the "mold" layout
    sd          = _srm_station_d(seal_od);
    cs          = _srm_centres(ring_count, spacing, seal_od);
    layout_x    = ring_count * sd + (ring_count - 1) * spacing;
    layout_y    = 2 * sd + y_gap;

    assert(ring_count >= 1 && ring_count == floor(ring_count),
           "silicone_ring_molds: ring_count must be a positive integer.");
    assert(seal_id > 0 && seal_cs > 0 && floor_t > 0 && spacing > 0);
    assert(p_axle_oring_id() > 0 && p_axle_oring_cs() > 0);
    assert(p_axle_oring_od() + 10 < seal_id,
           "silicone_ring_molds: the axle O-ring cavity must sit well inside the seal ring (5 mm wall each side).");
    assert(seal_cs > p_cap_seal_groove_depth(),
           "silicone_ring_molds: the cast seal ring would sit below the cap insert surface (CS <= groove depth).");
    // the cast ring is what goes in the cap / plug grooves -- keep it in the
    // same fit window control_cap_master() enforces for the default ring
    seal_squeeze = 1 - (p_ctrl_pipe_id() - p_cap_seal_groove_root_d()) / (2 * seal_cs);
    seal_stretch = p_cap_seal_groove_root_d() / seal_id - 1;
    assert(seal_squeeze >= 0.10 && seal_squeeze <= 0.30,
           str("silicone_ring_molds: cast seal ring squeeze in the pipe would be ", seal_squeeze * 100, " % (keep 10-30 %)."));
    assert(seal_stretch >= 0 && seal_stretch <= 0.06,
           str("silicone_ring_molds: cast seal ring stretch onto the groove root would be ", seal_stretch * 100, " % (keep 0-6 %)."));

    if (part == "mold") {
        // PRINTABLE layout: both plates flat on the bed, working faces UP,
        // side by side -- one STL, one print job, no support.
        srm_bottom_plate(ring_count, floor_t, spacing,
                         seal_mean_r, seal_tube_r, axle_mean_r, axle_tube_r, fn = fn);
        translate([0, sd + y_gap, 0])
            translate([0, 0, _srm_top_floor() + max_tube_r]) mirror([0, 0, 1])
                srm_top_plate(ring_count, spacing,
                              seal_mean_r, seal_tube_r, axle_mean_r, axle_tube_r, fn = fn);
    }
    else if (part == "mold_bottom")
        srm_bottom_plate(ring_count, floor_t, spacing,
                         seal_mean_r, seal_tube_r, axle_mean_r, axle_tube_r, fn = fn);
    else if (part == "mold_top")
        // flip about Z so the half-tori + holes face up for printing; Y stays positive
        translate([0, 0, _srm_top_floor() + max_tube_r]) mirror([0, 0, 1])
            srm_top_plate(ring_count, spacing,
                          seal_mean_r, seal_tube_r, axle_mean_r, axle_tube_r, fn = fn);
    else if (part == "rings") {
        for (c = cs) translate([c[0], c[1], max_tube_r]) {
            oring_torus(seal_mean_r, seal_tube_r, fn);
            oring_torus(axle_mean_r, axle_tube_r, fn);
        }
    }
    else if (part == "seal_oring")
        oring_torus(seal_mean_r, seal_tube_r, fn);
    else if (part == "oring")
        oring_torus(axle_mean_r, axle_tube_r, fn);
    else
        assert(false, str("silicone_ring_molds: unknown part '", part, "'"));

    echo(str("MOLD: two-part pressed O-ring mold, ", ring_count, " station(s). Each casts one pipe-seal O-ring ",
             seal_id, " ID x ", seal_cs, " CS (", seal_od, " OD; squeeze ", seal_squeeze * 100,
             " % in the Ø", p_ctrl_pipe_id(), " pipe, stretch ", seal_stretch * 100,
             " % on the Ø", p_cap_seal_groove_root_d(), " groove root) and one axle O-ring ",
             p_axle_oring_id(), " ID x ", p_axle_oring_cs(), " CS. One turtle needs 3 seal + 1 axle. ",
             "Print layout ", layout_x, " x ", layout_y, " mm; 3 pegs (bottom) + 3 holes (top) align the halves."));
}
