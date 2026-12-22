// ==========================================================================
//  Turtle Body -- control cap  (lib module)
// --------------------------------------------------------------------------
//  The large stationary disk. Its insert enters the cut bottle body; the
//  rotating cage sits above its flat outer face. NOT the bottle's Ø31 screw
//  cap. See CLAUDE.md s7 / s8.
//
//  TB-03: 5 mm roof + 2 mm internal boss (7 mm axle bearing length).
//  v6.5.1: boss removed by default (p_cap_boss_depth() = 0) -- the inside
//  of the cap is flat; the axle bears over the 5 mm roof only.
//  The boss is joined to the roof with a Boolean overlap and survives the
//  cavity subtraction; the central bore passes through both.
//
//  The bore carries an O-RING GLAND (`oring_gland`, on by default): an
//  annular groove in the bore wall that seats a round-section rotary-seal
//  O-ring against the spinning axle round section, waterproofing the bore.
//  The O-ring is cast in lib/silicone_ring_mold.scad; its ID is tied to the
//  axle shaft (p_axle_oring_id() = p_axle_round_d()).
//
//  Optional SIDE TABS (`side_tabs`, off by default in this module but ON in
//  the wrapper): two internal ribs on the hollow insert cavity's inner wall,
//  rooted at the cavity floor, that continue past the top lip as a free
//  full-wall-thickness post with a gradual inward taper near the free tip.
//  Both tabs slide sideways together by `tab_side_offset_p` (the same
//  real-world direction, not mirrored) instead of rotating about the cap
//  axis; the flat inner face sits at `r_inner`, measured INWARD from the
//  insert's TRUE outer wall by `tab_wall_inset_p` (not from the cavity
//  wall the rib's outer face clips to). See cap_side_tabs() below. Not
//  validated -- a fit/registration experiment.
//
//  Optional TAB WIRE HOLE (`tab_wire_hole`, off by default, ON in the
//  wrapper alongside side_tabs): a round channel drilled down each side
//  tab from its exposed free tip to a point inside the cap body, breaking
//  through the tab's inner face into the hollow cavity -- for routing
//  button wires from outside, down through the tab, into the cap interior.
//
//  Optional REFERENCE ETCH LINE (`etch_line`, off by default): a shallow,
//  narrow groove recessed into the cavity ceiling marking the diameter
//  axis that runs through the centre bore and both button centres --
//  a visual alignment mark only, no structural role. See
//  cap_axis_etch_line() below.
//
//  Button holes can carry an off-axis slide (`button_offset`, 0 by
//  default) -- both holes move the same real-world direction, mirroring
//  the tab slide convention -- so they can sit off the etched axle line.
//  See cap_button_holes_cut() below.
//
//  Optional USB-C PORT HOLE (`usbc_hole`, off by default): a single round
//  through-hole on the same circle as the two button holes, centred on
//  the short arc between them (off button_axis entirely). See
//  cap_usbc_hole_cut() below.
//
//  Three opt-out flags (all default to the production cap) let the same
//  module make the experimental CONTROL PLUG for the PVC-pipe control
//  tower (lib/control_tower.scad): `button_holes = false` drops the
//  two button holes, `axle_bore = false` drops the shaft bore (and with it
//  the O-ring gland), and `usbc_center = true` moves the USB-C hole onto the
//  cap axis, where the shaft bore was.
//
//  Definitions only. Geometry is emitted by control_cap().
// ==========================================================================

use <params.scad>
use <util.scad>

function cap_taper_od_at(z_local, top_od, bot_od, insert_len) =
    top_od + (bot_od - top_od) * (z_local / insert_len);

// solid outer form: disk + straight insert + entry chamfer, less the seal grooves
module cap_plug_outer(disk_od, roof_t, insert_len, insert_od,
                      chamfer_h, chamfer_delta,
                      band_enable, band_count, band_z1, band_z2,
                      band_w, band_depth, band_chamfer = 0, band_depth2 = undef) {
    top_od = insert_od;
    bot_od = insert_od;
    straight_h = insert_len - chamfer_h;

    module base_body() {
        union() {
            cylinder(h = roof_t, d = disk_od);
            translate([0, 0, roof_t])
                cylinder(h = straight_h, d1 = top_od,
                         d2 = cap_taper_od_at(straight_h, top_od, bot_od, insert_len));
            if (chamfer_h > 0)
                translate([0, 0, roof_t + straight_h])
                    cylinder(h = chamfer_h,
                             d1 = cap_taper_od_at(straight_h, top_od, bot_od, insert_len),
                             d2 = max(0.1, bot_od - chamfer_delta));
        }
    }

    // One groove. band_chamfer > 0 (v7.7.1) breaks both OUTER edges of the
    // groove (where its walls meet the insert surface) with a 45-deg chamfer
    // of that size, so an O-ring rolled on / pushed past is not nicked. The
    // chamfer is skipped on an edge that sits flush with the shoulder or the
    // insert end. Built as one rotate_extrude profile.
    module one_groove(center_z, depth = band_depth) {
        z0 = clamp(center_z - band_w / 2, 0, insert_len);
        z1 = clamp(center_z + band_w / 2, 0, insert_len);
        r0 = cap_taper_od_at(z0, top_od, bot_od, insert_len) / 2;   // insert surface radius
        r1 = cap_taper_od_at(z1, top_od, bot_od, insert_len) / 2;
        c0 = z0 >= band_chamfer ? band_chamfer : 0;
        c1 = insert_len - z1 >= band_chamfer ? band_chamfer : 0;
        e  = p_eps();
        if (z1 > z0)
            translate([0, 0, roof_t])
                rotate_extrude()
                    polygon([[max(0.05, r0 - depth), z0], [r0 - c0, z0],
                             [r0 + e, z0 - c0 - e],
                             [r1 + e, z1 + c1 + e],
                             [r1 - c1, z1], [max(0.05, r1 - depth), z1]]);
    }

    difference() {
        base_body();
        if (band_enable) {
            if (band_count >= 1) one_groove(band_z1);
            if (band_count >= 2) one_groove(band_z2, is_undef(band_depth2) ? band_depth : band_depth2);
        }
    }
}

module cap_cavity_cut(roof_t, insert_len, insert_od, insert_wall_t,
                      chamfer_h, chamfer_delta) {
    inner_top_od = max(1, insert_od - 2 * insert_wall_t);
    inner_bot_od = inner_top_od;
    inner_tip_od = max(0.5, inner_bot_od - max(0, chamfer_delta));
    straight_h = insert_len - chamfer_h;
    union() {
        translate([0, 0, roof_t - p_eps()])
            cylinder(h = straight_h + 2 * p_eps(), d1 = inner_top_od, d2 = inner_bot_od);
        if (chamfer_h > 0)
            translate([0, 0, roof_t + straight_h])
                cylinder(h = chamfer_h + p_eps(), d1 = inner_bot_od, d2 = inner_tip_od);
    }
}

// Button holes can carry an off-axis slide (`offset`, 0 by default): both
// holes move the same real-world direction and magnitude, off the nominal
// button axis -- mirrors the tab-pair slide convention in cap_side_tabs(),
// so holes and tabs can be slid off the same etched reference line
// together.
module cap_button_holes_cut(roof_t, button_d, axis, radius, offset = 0) {
    module hole(x, y)
        translate([x, y, -p_eps()]) cylinder(h = roof_t + 2 * p_eps(), d = button_d);
    if (axis == "x") { hole(radius, offset); hole(-radius, offset); }
    else             { hole(offset, radius); hole(offset, -radius); }
}

// Two internal ribs ("side tabs") on the hollow insert cavity's inner
// wall, one on each side along the button axis. Each tab has two stacked
// segments. Only the OUTER face (the one that would otherwise poke past
// the cap's own round wall) is curved to match that wall; the INNER face
// and the two tangential SIDE faces stay flat/straight, parallel-sided,
// exactly as in the original flat-cube tab:
//   - RIB (Z = roof_t .. roof_t + lip_h): rooted at the cavity floor (the
//     "inside bottom" where the hollow meets the solid roof/boss), thin --
//     spans from the flat inner face (r_inner) out to the cavity wall
//     radius (r_outer), i.e. filling in the sides of the circular interior
//     locally. r_inner is measured INWARD from the insert's TRUE outer
//     wall (r_wall) by tab_wall_inset -- not from the cavity wall r_outer
//     the rib's own outer face clips to. Built as a flat
//     tab_width x (r_outer - r_inner) block, then INTERSECTED with a
//     cylinder at the cavity-wall radius -- this only clips the block's
//     far outer corners back onto the wall's arc; the flat inner face and
//     flat parallel sides are untouched (the intersection doesn't reach
//     them).
//   - LIP EXTENSION (Z = roof_t + lip_h .. + tab_overhang): above the top
//     lip (chamfer tip) there is no cap material at all, so this segment
//     is widened to run out to the insert's own TRUE outer wall (r_wall)
//     -- same flat parallel sides as the rib -- then intersected with a
//     cylinder at that radius, so only ITS outer corners get clipped onto
//     that (larger) arc.
// Above tab_taper_start_offset mm BELOW the lip, the INNER face stops being
// flat: from that Z up to the free tip it leans inward (radially), gaining
// tab_taper_gain (total, radially) by the tip, as ONE continuous linear
// slope -- the widening step at the lip only changes which cylinder the
// OUTER face is clipped to (r_outer inside the cavity, r_wall above it), it
// does not break the taper. Below the taper-start Z the inner face is still
// the plain flat rib. Each tapered stretch is a hull() of two thin end
// slices, so it stays a single flat sloped face -- a shallow, gradual,
// self-supporting overhang, not a step -- while the outer face and the two
// tangential side faces stay flat/vertical exactly as before.
// The two bottom edges of the rib (where its flat SIDE faces meet the
// cavity floor) are rounded with a tab_fillet_r quarter-round, cut with a
// corner-sliver subtraction (only the floor-facing edges; the lip
// extension doesn't touch the floor, so it stays unrounded).
// The finished pair is placed along the button axis (axis "x"/"y") and
// then BOTH slid sideways together by tab_side_offset (the same real-world
// direction and magnitude -- not mirrored, and NOT a rotation about the
// cap axis). Because the outer-face clip cylinders stay centred on the
// true cap axis while the tab's own flat footprint moves off that centre,
// the curved outer face naturally sits a little closer to the true wall
// on the side nearer the slide direction and a little farther on the
// other -- that asymmetry is "matching the curve of a wall you're not
// centred on," not a defect.
// Not a cut: this ADDS material into the cavity (and, above the lip, past
// the cap's normal outer profile).
//
// WIRE HOLE (`wire_hole`, off by default here): a round channel drilled
// down each tab for routing button wires. It runs from the exposed free
// tip (open air above the cap, where a wire is fed in) down to a point
// `wire_hole_exit_from_lip` mm below the lip, comfortably inside the cap
// body -- not straight, but angled so its lower end sits at least one hole
// diameter inboard of the tab's own inner face at that height, breaking
// through into the real hollow cavity rather than dead-ending in solid
// rib/lip material. Modelled as a hull of two spheres (a capsule) between
// the entry and exit points -- simplest way to get a smooth round tunnel
// between two off-axis points. Only ever removes tab material (the
// breakout point is already inside the cavity's own empty radius, so nothing
// else needs cutting).
module cap_side_tabs(wall_d, outer_wall_d, roof_t, lip_h, tab_width, tab_wall_inset, tab_overhang, axis, tab_fillet_r = 0, tab_taper_gain = 0, tab_taper_start_offset = 0, tab_side_offset = 0, wire_hole = false, wire_hole_d = 5, wire_hole_exit_from_lip = 15, fn = 48) {
    r_outer = wall_d / 2;         // cavity wall radius -- rib's outer clip radius
    r_wall  = outer_wall_d / 2;   // insert's TRUE outer wall radius -- lip-extension's outer clip radius
    r_inner = r_wall - tab_wall_inset; // rib's flat inner face, measured INWARD from the true outer wall
    x_off   = tab_side_offset;    // same real-world slide for both tabs -- not mirrored, not a rotation

    lip_z    = roof_t + lip_h;                                   // top of the rooted rib
    tip_z    = lip_z + tab_overhang;                              // free tip
    taper0_z = max(roof_t, lip_z - tab_taper_start_offset);       // where the inward lean begins
    taper_span = tip_z - taper0_z;                                // > 0 whenever tab_overhang > 0

    // linear inner-face radius at height z, valid for z in [taper0_z, tip_z]
    function r_at(z) = r_inner - tab_taper_gain * (z - taper0_z) / taper_span;
    r_lip = r_at(lip_z);          // inner-face radius exactly at the lip (the r1 hand-off point)
    r_tip = r_inner - tab_taper_gain;

    // wire-hole entry (top, at the tip) / exit (breaking into the cavity)
    wire_exit_z    = lip_z - wire_hole_exit_from_lip;
    wire_entry_r   = (r_tip + r_wall) / 2;                  // centred in the tip's radial thickness
    wire_inner_r_at_exit = (wire_exit_z >= taper0_z) ? r_at(wire_exit_z) : r_inner;
    wire_exit_r    = max(0, wire_inner_r_at_exit - wire_hole_d);  // a full diameter past the inner face

    // flat, parallel-sided block: X in [-tab_width/2 + x_off, tab_width/2 + x_off],
    // radial coordinate (named Y here) in [r0,r1], axial in [z0,z1].
    // Built along the local +Y axis; one_tab() places it at +/-Y (or, for
    // axis="x", the whole pair is rotated 90 deg afterwards).
    module raw_block(sign, r0, r1, z0, z1) {
        translate([-tab_width / 2 + x_off, sign > 0 ? r0 : -r1, z0])
            cube([tab_width, r1 - r0, z1 - z0]);
    }

    // Same footprint as raw_block, but the inner face (r0) moves linearly
    // from r0_bot at z0 to r0_top at z1 while the outer face (r1) stays
    // put -- a single flat sloped inner face, built as a hull of two thin
    // end slices so it stays a plain linear taper (no bulge).
    module raw_block_tapered(sign, r0_bot, r0_top, r1, z0, z1) {
        hull() {
            translate([-tab_width / 2 + x_off, sign > 0 ? r0_bot : -r1, z0])
                cube([tab_width, max(p_eps(), r1 - r0_bot), p_eps()]);
            translate([-tab_width / 2 + x_off, sign > 0 ? r0_top : -r1, z1 - p_eps()])
                cube([tab_width, max(p_eps(), r1 - r0_top), p_eps()]);
        }
    }

    // clips a solid to a circle of radius r_clip (only trims material that
    // sticks out past that radius -- flat faces already inside it are
    // untouched, so this only rounds the far/outer corners of raw_block).
    // Always centred on the true cap axis (never offset) -- this is what
    // makes the outer face follow the wall's own curvature even though the
    // tab's own footprint is slid off-centre by x_off.
    module curved_clip(r_clip, z0, z1) {
        translate([0, 0, z0])
            cylinder(r = r_clip, h = z1 - z0);
    }

    // corner-sliver cutter: rounds the edge where local X=0 meets local
    // Z=0 (material assumed at X>0, Z>0) over length `len` along Y, to a
    // quarter-round of radius r.
    module side_sliver(len, r, fn = 48) {
        difference() {
            cube([r, len, r]);
            translate([r, -0.5, r])
                rotate([-90, 0, 0])
                    cylinder(r = r, h = len + 1, $fn = fn);
        }
    }

    // capsule-shaped wire channel: a hull of two spheres between the tip
    // entry point and the cavity-breakout exit point, both at local
    // X = x_off, Y = sign * radius (matching the raw_block sign convention
    // above, slid the same x_off as the rest of the tab).
    // v7.13.1: the Ø5 channel's spheres use their own 24 segments, not the
    // tab's fn (120 on the master cap): it is a wire passage, not a fit, and
    // at 120 the two capsules were about half of the cap's render time.
    module wire_channel(sign) {
        hull() {
            translate([x_off, sign * wire_entry_r, tip_z])
                sphere(d = wire_hole_d, $fn = 24);
            translate([x_off, sign * wire_exit_r, wire_exit_z])
                sphere(d = wire_hole_d, $fn = 24);
        }
    }

    module one_tab(sign) {
        rib_y0 = sign > 0 ? r_inner : -r_outer; // start of the rib's radial span
        difference() {
            union() {
                // A: plain flat rib, floor up to the taper start (skipped
                // when the taper starts at/below the floor).
                if (taper0_z - roof_t > p_eps())
                    intersection() {
                        raw_block(sign, r_inner, r_outer, roof_t, taper0_z + p_eps());
                        curved_clip(r_outer, roof_t - p_eps(), taper0_z + 2 * p_eps());
                    }
                // B: taper begins, still inside the cavity (outer face still
                // clipped to the cavity wall, r_outer) -- skipped when the
                // taper starts exactly at the lip (tab_taper_start_offset = 0).
                if (lip_z - taper0_z > p_eps())
                    intersection() {
                        raw_block_tapered(sign, r_inner, r_lip, r_outer, taper0_z, lip_z + p_eps());
                        curved_clip(r_outer, taper0_z - p_eps(), lip_z + 2 * p_eps());
                    }
                // C: lip extension proper -- outer face widens to the
                // insert's own true outer wall (r_wall); taper continues
                // from r_lip (whatever it reached at the lip) to r_tip.
                intersection() {
                    raw_block_tapered(sign, r_lip, r_tip, r_wall, lip_z, tip_z);
                    curved_clip(r_wall, lip_z - p_eps(), tip_z + p_eps());
                }
            }
            if (tab_fillet_r > 0) {
                // left side (X = -tab_width/2 + x_off): material at X > that
                translate([-tab_width / 2 + x_off, rib_y0, roof_t])
                    side_sliver(r_outer - r_inner, tab_fillet_r);
                // right side (X = +tab_width/2 + x_off): material at X < that -> mirror
                translate([tab_width / 2 + x_off, rib_y0, roof_t])
                    mirror([1, 0, 0])
                        side_sliver(r_outer - r_inner, tab_fillet_r);
            }
            if (wire_hole)
                wire_channel(sign);
        }
    }

    base_rot = (axis == "x") ? 90 : 0;
    rotate([0, 0, base_rot]) { one_tab(1); one_tab(-1); }
}

// CHANNEL LEGS (v7.14.0, the master cap's default): the leg shape of the
// earlier printed cap "stls_v1.2/gear_housing/6. ctrl-cap.stl", rebuilt
// from measurements of that mesh. Each leg (same footprint and slide as
// cap_side_tabs: tab_width wide, slid `side_offset` along X, on +/-Y) is
//   * a U in plan: an open wire GROOVE (Ø groove_d, axis on the flat inner
//     face plane at r = inner_r, centred on the leg) runs the full height,
//     from the cavity ceiling to the tip, between two side walls whose
//     inner face is that flat plane. The groove floor is the cavity wall
//     (r = cavity_d / 2), so past the lip a plate of insert wall stays
//     behind it, out to the insert's outer wall;
//   * cut back by one surface of revolution about the cap axis, r_in(h)
//     (h = height past the lip): r = land_r inside the cavity, an R relief_r
//     arc peaking at relief_crest_r relief_crest_h past the lip, then
//     straight tapers through `relief_taper` ([h, r] points) and on, until
//     the flat inner face takes over. The arc clears the circuit boards'
//     top M3 screws (7 mm past the lip, r 30 +- 1.6).
// The walls only look uneven because the +X wall is further from the axis.
// No wire hole, no fillets (the old cap had neither). Not fitted or tested.
module cap_channel_legs(cavity_d, insert_od, roof_t, insert_len, tab_width, tab_overhang,
                        axis, side_offset, inner_r, groove_d, land_r,
                        relief_r, relief_crest_r, relief_crest_h, relief_arc_end_h,
                        relief_taper, fn = 48) {
    e      = p_eps();
    r_cav  = cavity_d / 2;
    r_wall = insert_od / 2;
    lip_z  = roof_t + insert_len;
    tip_z  = lip_z + tab_overhang;
    x0     = side_offset - tab_width / 2;

    // revolved relief profile, h measured past the lip
    rc     = relief_crest_r - relief_r;                      // arc centre radius
    h_a0   = relief_crest_h - sqrt(relief_r * relief_r - (land_r - rc) * (land_r - rc));
    arc_n  = 24;
    arc    = [for (i = [0 : arc_n])
                 let(h = h_a0 + (relief_arc_end_h - h_a0) * i / arc_n)
                 [rc + sqrt(max(0, relief_r * relief_r - (h - relief_crest_h) * (h - relief_crest_h))), h]];
    tn     = len(relief_taper);
    pa     = relief_taper[tn - 2];
    pb     = relief_taper[tn - 1];
    h_end  = tip_z - lip_z + 1;                               // carry the last taper past the tip
    r_end  = max(0, pb[1] + (pb[1] - pa[1]) / (pb[0] - pa[0]) * (h_end - pb[0]));
    z_lo   = roof_t - 1 - lip_z;
    profile = concat([[0, z_lo], [land_r, z_lo]],
                     arc,
                     [for (p = relief_taper) [p[1], p[0]]],
                     [[r_end, h_end], [0, h_end]]);

    assert(land_r - rc >= 0 && land_r < relief_crest_r,
           "cap_channel_legs: the relief arc must rise from the land radius to its crest.");
    assert(relief_crest_r < r_cav,
           "cap_channel_legs: the relief crest must stay inside the cavity wall, or it cuts the plate behind the groove.");
    assert(land_r < r_cav, "cap_channel_legs: the land radius must be inside the cavity wall.");
    assert(groove_d / 2 + 1 <= tab_width / 2,
           "cap_channel_legs: the groove leaves less than 1 mm of side wall.");
    assert(inner_r < land_r && inner_r + groove_d / 2 > r_cav,
           "cap_channel_legs: the groove must reach from the inner face to the cavity wall.");
    assert(sqrt(pow(max(abs(x0), abs(x0 + tab_width)), 2) + inner_r * inner_r) < r_cav,
           "cap_channel_legs: the legs' inner corners must be inside the cavity.");

    module leg(sign) {
        difference() {
            intersection() {
                translate([x0, sign > 0 ? inner_r : -(r_wall + 1), roof_t - e])
                    cube([tab_width, r_wall + 1 - inner_r, tip_z - roof_t + e]);
                union() {
                    // rib: out to the cavity wall (overlapping it), floor to lip
                    translate([0, 0, roof_t - e])
                        cylinder(r = r_cav + e, h = insert_len + 2 * e);
                    // past the lip: out to the insert's own outer wall
                    translate([0, 0, lip_z])
                        cylinder(r = r_wall, h = tab_overhang);
                }
            }
            // the walls' cut-back, revolved about the cap axis
            translate([0, 0, lip_z])
                rotate_extrude($fn = fn) polygon(profile);
            // the open groove, stopping at the cavity wall
            intersection() {
                translate([side_offset, sign * inner_r, roof_t - 1])
                    cylinder(d = groove_d, h = tip_z - roof_t + 2);
                translate([0, 0, roof_t - 1])
                    cylinder(r = r_cav, h = tip_z - roof_t + 2);
            }
        }
    }

    rotate([0, 0, axis == "x" ? 90 : 0]) { leg(1); leg(-1); }
}

// USB-C port hole: a single round through-hole in the roof, automatically
// positioned on the SAME circle as the two button holes (radius =
// hypot(radius, offset), i.e. the button holes' own true centre distance)
// and centred on the SHORT arc between them -- i.e. on the axis
// PERPENDICULAR to button_axis, on the same side as the sign of `offset`
// (offset == 0 defaults to the positive side, where both arcs are equal).
// This keeps it off the button_axis entirely, clear of the side tabs
// which run along that axis.
// center = true: the hole goes on the cap axis instead (control plug --
// replaces the shaft bore).
module cap_usbc_hole_cut(roof_t, hole_d, axis, radius, offset, center = false) {
    r = center ? 0 : sqrt(radius * radius + offset * offset);
    s = offset < 0 ? -1 : 1;
    pos = (axis == "x") ? [0, s * r] : [s * r, 0];
    translate([pos[0], pos[1], -p_eps()])
        cylinder(h = roof_t + 2 * p_eps(), d = hole_d);
}

// Reference etch line: a shallow groove recessed into the cavity ceiling
// (roof underside, z = roof_t), running the full cavity diameter along the
// given axis and centred on the cap axis -- i.e. it passes through the
// centre bore and (for axis == button_axis) both button centres. Purely a
// faint alignment mark for assembly, not a functional/structural feature.
module cap_axis_etch_line(span_r, roof_t, width, depth, axis) {
    len = 2 * span_r;
    translate([0, 0, roof_t - depth])
        if (axis == "x")
            translate([-len / 2, -width / 2, 0])
                cube([len, width, depth + p_eps()]);
        else
            translate([-width / 2, -len / 2, 0])
                cube([width, len, depth + p_eps()]);
}

module control_cap(disk_od       = p_cap_disk_d(),
                   roof_t        = p_cap_roof_t(),
                   boss_d        = p_cap_boss_d(),
                   boss_depth    = p_cap_boss_depth(),
                   insert_len    = p_cap_insert_len(),
                   insert_od     = p_insert_shaft_d(),
                   insert_wall_t = p_cap_insert_wall_t(),
                   chamfer_h     = p_cap_entry_chamfer_h(),
                   chamfer_delta = p_cap_entry_chamfer_delta(),
                   axle_bore_d   = p_cap_axle_bore_d(),
                   button_d      = p_button_upper_d(),
                   button_axis   = p_button_axis(),
                   button_radius = p_button_radius(),
                   button_offset = 0,      // off-axis slide, both holes, same direction (0 = on-axis)
                   band_enable   = true,
                   band_count    = undef,
                   band_z1       = p_seal_groove1_from_shoulder(),
                   band_z2       = p_seal_groove2_from_shoulder(),
                   band_w        = p_seal_groove_axial_h(),
                   band_depth    = p_seal_groove_radial_depth(),
                   band_depth2   = undef,  // groove 2's own depth; undef = band_depth (v8.3.0)
                   band_chamfer  = 0,      // 45-deg break on the groove's outer edges (v7.7.1)
                   oring_gland   = true,   // rotary seal on the axle round section
                   oring_gland_od = p_cap_oring_gland_od(),
                   oring_gland_w  = p_cap_oring_gland_w(),
                   oring_gland_z  = p_cap_oring_gland_from_face(),
                   side_tabs      = false,  // two internal cavity ribs + lip extension
                   tab_width_p    = 22,
                   tab_wall_inset_p = 6,   // tab's inner face, measured INWARD from the insert's
                                           // TRUE outer wall (r_wall) -- not from the cavity wall
                   tab_overhang_p = 14,    // how far the lip extension runs past the top lip
                   tab_fillet_p   = 0,     // rounds the rib's two bottom (floor) edges
                   tab_taper_gain_p = 0,   // total inward (radial) lean of the inner face by
                                           // the free tip, vs. the plain rib thickness
                   tab_taper_start_p = 0,  // taper begins this far BELOW the lip (0 = at the lip)
                   tab_side_offset_p = 0,  // both tabs slide this far sideways, same real-world
                                           // direction (not mirrored, not a rotation about the axis)
                   tab_wire_hole    = false, // drill a wire-routing channel down each tab
                   tab_wire_hole_d  = 5,
                   tab_wire_hole_exit_from_lip = 15, // how far below the lip the channel breaks
                                                      // through into the hollow cavity
                   tab_style       = "solid", // "solid" (cap_side_tabs) | "channel" (cap_channel_legs)
                   leg_inner_r     = p_cap_leg_inner_r(),   // channel legs only (v7.14.0)
                   leg_groove_d    = p_cap_leg_groove_d(),
                   leg_land_r      = p_cap_leg_land_r(),
                   leg_relief_r    = p_cap_leg_relief_r(),
                   leg_relief_crest_r = p_cap_leg_relief_crest_r(),
                   leg_relief_crest_h = p_cap_leg_relief_crest_h(),
                   leg_relief_arc_end_h = p_cap_leg_relief_arc_end_h(),
                   leg_relief_taper = p_cap_leg_relief_taper(),
                   etch_line       = false, // faint reference groove on the cavity ceiling
                   etch_line_w     = 0.6,
                   etch_line_d     = 0.2,
                   usbc_hole       = false, // USB-C port hole, on the button circle, between the buttons
                   usbc_hole_d     = 12,
                   usbc_center     = false, // true: USB-C hole on the cap axis (control plug)
                   button_holes    = true,  // false: no button holes (control plug)
                   axle_bore       = true,  // false: no shaft bore and no O-ring gland (control plug)
                   fn            = undef) {
    bc = band_count == undef ? p_seal_groove_count() : band_count;
    nn = fn == undef ? p_fn_plastic() : fn;
    inner_top_od = max(1, insert_od - 2 * insert_wall_t);

    // ---- tab / reference-line geometry (shared by the asserts and cuts below) ----
    r_outer_true = inner_top_od / 2;           // cavity wall radius
    r_wall_true  = insert_od / 2;               // insert's TRUE outer wall radius
    r_inner      = r_wall_true - tab_wall_inset_p; // tab's flat inner face
    button_center_dist = sqrt(button_radius * button_radius + button_offset * button_offset);

    // ---- fit / sanity asserts (kept from the standalone) ----
    assert(disk_od > insert_od && insert_od > 2 * insert_wall_t);
    assert(roof_t > 0 && insert_len > chamfer_h && chamfer_h >= 0);
    assert(insert_wall_t > band_depth && band_depth >= 0);
    assert(is_undef(band_depth2) || (insert_wall_t > band_depth2 && band_depth2 > band_chamfer),
           "control_cap: groove 2 depth must be between the edge chamfer and the wall thickness.");
    assert(band_chamfer >= 0 && band_chamfer < band_depth,
           "control_cap: the groove edge chamfer must be smaller than the groove depth.");
    assert(band_w > 0 && bc >= 0 && bc <= 2);
    if (band_enable)
        for (z = bc == 2 ? [band_z1, band_z2] : bc == 1 ? [band_z1] : [])
            assert(z - band_w / 2 >= 0 && z + band_w / 2 < insert_len - chamfer_h,
                   "control_cap: seal groove must stay inside the straight insert body (it may start flush at the shoulder, z - band_w/2 == 0).");
    if (band_enable && bc == 2)
        assert(abs(band_z2 - band_z1) > band_w, "control_cap: seal grooves overlap.");
    // Button holes can carry an off-axis slide (button_offset); clearance
    // checks use the true centre distance, not just the nominal radius.
    if (axle_bore && button_holes)
    assert(axle_bore_d > 0 && button_center_dist - button_d / 2 > axle_bore_d / 2,
           "control_cap: button hole overlaps the centre axle bore -- increase button_radius/reduce button_d, or reduce button_offset.");
    if (button_holes)
        assert(button_center_dist + button_d / 2 < disk_od / 2);
    assert(button_axis == "x" || button_axis == "y");
    // boss_depth = 0 -> no boss: the cavity ceiling (inner surface of the
    // roof) is flat right up to the axle bore (default since v6.5.1).
    assert(boss_depth >= 0 && boss_depth < insert_len);
    if (boss_depth > 0) {
        assert(boss_d > axle_bore_d && boss_d < inner_top_od);
        assert(boss_d / 2 < button_center_dist - button_d / 2,
               "control_cap: centre boss must clear the button openings.");
    }
    gland = oring_gland && axle_bore;
    if (gland) {
        assert(oring_gland_od > axle_bore_d
               && (boss_depth == 0 || oring_gland_od < boss_d - 1),
               "control_cap: O-ring gland OD must sit between the bore and the boss wall.");
        assert(oring_gland_z - oring_gland_w / 2 > 0.5
               && oring_gland_z + oring_gland_w / 2 < roof_t + boss_depth - 0.5,
               "control_cap: O-ring gland + lands do not fit the axle bore column (deepen the boss or move the gland).");
    }
    if (side_tabs) {
        assert(tab_wall_inset_p > 0 && tab_wall_inset_p < r_wall_true,
               "control_cap: side tab wall inset must be positive and less than the insert's true outer wall radius.");
        assert(r_inner > boss_d / 2,
               "control_cap: side tab inner face must stay clear of the centre boss -- reduce tab_wall_inset or the boss diameter.");
        assert(tab_width_p > 0 && tab_width_p < inner_top_od,
               "control_cap: side tab width does not fit the cavity wall.");
        assert(tab_overhang_p > 0,
               "control_cap: side tab overhang must be positive.");
        assert(tab_fillet_p >= 0,
               "control_cap: side tab fillet radius cannot be negative.");
        assert(tab_taper_gain_p >= 0 && tab_taper_gain_p < r_inner - boss_d / 2,
               "control_cap: side tab taper gain must stay clear of the centre boss.");
        assert(tab_taper_start_p >= 0,
               "control_cap: side tab taper start offset cannot be negative.");
        // The rib runs the full insert_len (floor to top lip); the lip
        // extension then continues tab_overhang_p further, widened to the
        // insert's own true outer wall (see cap_side_tabs). Both tabs slide
        // tab_side_offset_p mm sideways together -- no rotation about the
        // cap axis. The inner face tapers inward by tab_taper_gain_p (total,
        // by the free tip) starting tab_taper_start_p mm below the lip.
        if (tab_wire_hole) {
            assert(tab_wire_hole_d > 0, "control_cap: wire hole diameter must be positive.");
            assert(tab_wire_hole_exit_from_lip > 0
                   && roof_t + insert_len - tab_wire_hole_exit_from_lip > roof_t,
                   "control_cap: wire hole exit point must land inside the cap body, above the floor.");
        }
    }
    if (etch_line)
        assert(etch_line_d > 0 && etch_line_d < roof_t,
               "control_cap: etch line depth must be positive and less than the roof thickness.");
    if (usbc_hole && usbc_center) {
        assert(usbc_hole_d > 0 && usbc_hole_d < inner_top_od,
               "control_cap: centred USB-C hole must be positive and fit inside the cavity.");
        assert(!axle_bore,
               "control_cap: centred USB-C hole would land on the shaft bore -- set axle_bore = false.");
        assert(!button_holes || button_center_dist - button_d / 2 > usbc_hole_d / 2,
               "control_cap: centred USB-C hole overlaps the button holes.");
    }
    if (usbc_hole && !usbc_center) {
        assert(usbc_hole_d > 0, "control_cap: USB-C hole diameter must be positive.");
        assert(button_center_dist - usbc_hole_d / 2 > boss_d / 2,
               "control_cap: USB-C hole overlaps the centre boss -- increase button_radius/button_offset or reduce the hole diameter.");
        assert(button_center_dist + usbc_hole_d / 2 < disk_od / 2,
               "control_cap: USB-C hole runs past the disk edge.");
    }

    $fn = nn;
    difference() {
        union() {
            difference() {
                cap_plug_outer(disk_od, roof_t, insert_len, insert_od,
                               chamfer_h, chamfer_delta,
                               band_enable, bc, band_z1, band_z2, band_w, band_depth,
                               band_chamfer, band_depth2);
                cap_cavity_cut(roof_t, insert_len, insert_od, insert_wall_t,
                               chamfer_h, chamfer_delta);
            }
            // boss, overlapped into the roof so it is one solid body
            // (omitted when boss_depth = 0: flat cavity ceiling)
            if (boss_depth > 0)
            translate([0, 0, roof_t - 2 * p_eps()])
                cylinder(d = boss_d, h = boss_depth + 2 * p_eps());
            // internal cavity side tabs, rooted at the cavity floor,
            // widening into a full-thickness lip extension past the top lip
            if (side_tabs && tab_style == "channel")
                cap_channel_legs(inner_top_od, insert_od, roof_t, insert_len,
                                 tab_width_p, tab_overhang_p, button_axis, tab_side_offset_p,
                                 leg_inner_r, leg_groove_d, leg_land_r,
                                 leg_relief_r, leg_relief_crest_r, leg_relief_crest_h,
                                 leg_relief_arc_end_h, leg_relief_taper, nn);
            if (side_tabs && tab_style != "channel")
                cap_side_tabs(inner_top_od, insert_od, roof_t, insert_len,
                              tab_width_p, tab_wall_inset_p, tab_overhang_p, button_axis,
                              tab_fillet_p, tab_taper_gain_p, tab_taper_start_p, tab_side_offset_p,
                              tab_wire_hole, tab_wire_hole_d, tab_wire_hole_exit_from_lip, nn);
        }
        // central bore through roof + boss
        if (axle_bore)
        translate([0, 0, -p_eps()])
            cylinder(h = roof_t + boss_depth + 2 * p_eps(), d = axle_bore_d);
        // O-ring gland: an annular groove in the bore wall, centred oring_gland_z
        // below the cap outer face, that seats the axle rotary-seal O-ring.
        if (gland)
            translate([0, 0, oring_gland_z - oring_gland_w / 2])
                rotate_extrude($fn = nn)
                    translate([axle_bore_d / 2 - p_eps(), 0])
                        square([oring_gland_od / 2 - axle_bore_d / 2 + p_eps(),
                                oring_gland_w]);
        if (button_holes)
            cap_button_holes_cut(roof_t, button_d, button_axis, button_radius, button_offset);
        if (etch_line)
            cap_axis_etch_line(r_outer_true, roof_t, etch_line_w, etch_line_d, button_axis);
        if (usbc_hole)
            cap_usbc_hole_cut(roof_t, usbc_hole_d, button_axis, button_radius, button_offset,
                              usbc_center);
    }

    echo("CAP: disk / insert dia / total height = ",
         disk_od, insert_od, roof_t + insert_len);
    echo("CAP: roof / boss depth / axle bearing length = ",
         roof_t, boss_depth, roof_t + boss_depth);
    echo("CAP: buttons -- dia ", button_d, ", nominal radius ", button_radius,
         ", off-axis offset ", button_offset, " (same direction, not mirrored) -> true centre dist ",
         button_center_dist, " mm, ", 2 * button_radius,
         " mm centre-to-centre along the axis, ", 2 * button_center_dist, " mm true straight-line.");
    if (gland)
        echo("CAP: axle O-ring gland -- bore ", axle_bore_d, " -> groove OD ",
             oring_gland_od, " x ", oring_gland_w, " wide, centred ", oring_gland_z,
             " mm below the outer face. Seals a ", p_axle_oring_cs(),
             " mm-CS O-ring (ID ", p_axle_oring_id(), ") on the axle round section.");
    if (side_tabs)
        assert(tab_style == "solid" || tab_style == "channel",
               "control_cap: tab_style must be \"solid\" or \"channel\".");
    if (side_tabs && tab_style == "channel")
        echo(str("CAP: channel legs (v7.14.0, copied from 6. ctrl-cap) -- ", tab_width_p,
                 " wide, slid ", tab_side_offset_p, ", inner face r ", leg_inner_r,
                 ", open Ø", leg_groove_d, " wire groove, walls r ", leg_land_r,
                 " in the cavity, cut back to r ", leg_relief_crest_r, " ", leg_relief_crest_h,
                 " mm past the lip, tip ", tab_overhang_p, " mm past the lip, cavity Ø",
                 inner_top_od, "."));
    if (side_tabs && tab_style != "channel")
        echo("CAP: side tabs -- width ", tab_width_p, ", inner face r_inner=", r_inner,
             " (= true outer wall ", r_wall_true, " - tab_wall_inset_p ", tab_wall_inset_p, ")",
             ", rib height ", insert_len, " (floor to lip) + ", tab_overhang_p,
             " mm full-thickness lip extension, inner face tapers +", tab_taper_gain_p,
             " mm radially starting ", tab_taper_start_p, " mm below the lip, ",
             tab_fillet_p, " mm bottom-edge fillet, on the ", button_axis,
             " axis, both tabs slid ", tab_side_offset_p, " mm the same direction (no rotation).");
    if (side_tabs && tab_style != "channel" && tab_wire_hole)
        echo("CAP: tab wire hole -- ", tab_wire_hole_d,
             " mm dia, from the tip down to ", tab_wire_hole_exit_from_lip,
             " mm below the lip, where it breaks into the cavity.");
    if (etch_line)
        echo("CAP: reference etch line -- ", etch_line_w, " x ", etch_line_d,
             " mm groove on the cavity ceiling, spanning the full ", 2 * r_outer_true,
             " mm cavity diameter along the ", button_axis,
             " axis -- passes through the centre bore and both button centres.");
    if (usbc_hole && usbc_center)
        echo("CAP: USB-C hole -- ", usbc_hole_d, " mm dia, centred on the cap axis (no shaft bore).");
    if (usbc_hole && !usbc_center)
        echo("CAP: USB-C hole -- ", usbc_hole_d,
             " mm dia, on the button circle (r=", button_center_dist,
             " mm), centred on the SHORT arc between the two button holes.");
}

// The MASTER control cap: the production cap with its side tabs ("legs"),
// wire channels, offset buttons, USB-C hole, etch line and two O-ring
// pipe-seal grooves (v7.4.0; a single wide silicone band groove before), all from the p_cap_*() contract in params.scad. Used by the
// standalone cap wrapper (which overrides from its customizer), the full
// turtle (control tower top end) and anything else that needs "the"
// cap. Same local frame as control_cap(): outer face on Z = 0, insert +Z.
module control_cap_master(disk_od          = p_cap_master_disk_d(),   // 93 (v8.0.0; was 102)
                          roof_t           = p_cap_master_roof_t(),   // 6.5 (v8.3.0; was 7)
                          boss_d           = p_cap_boss_d(),
                          boss_depth       = p_cap_boss_depth(),
                          insert_len       = p_cap_insert_len(),
                          insert_od        = p_cap_master_insert_d(),  // 79.5 = p_insert_shaft_d() (v7.14.2)
                          insert_wall_t    = p_cap_master_wall_t(),    // 3.55: Ø72.4 cavity (v8.2.2)
                          // no entry chamfer on the master cap (v7.5.1): the legs'
                          // lip extension is clipped at the full insert wall, so a
                          // narrowed lip left a step / gash all round where the
                          // legs meet the body. The control plug keeps its chamfer.
                          chamfer_h        = 0,
                          chamfer_delta    = 0,
                          axle_bore_d      = p_cap_axle_bore_d(),
                          button_d         = p_cap_button_d(),
                          button_axis      = p_button_axis(),
                          button_center_r  = p_cap_button_center_r(),
                          button_offset    = p_cap_button_offset(),
                          band_enable      = true,  // the two O-ring grooves (v7.4.0)
                          band_count       = p_cap_seal_groove_count(),
                          band_z1          = p_cap_seal_groove1_z(),
                          band_z2          = p_cap_seal_groove2_z(),
                          band_w           = p_cap_seal_groove_w(),
                          band_depth       = p_cap_master_seal_groove_depth(),  // groove 1 (disk side): 1.9 -> root Ø75.7 (v8.2.2)
                          band_depth2      = p_cap_master_seal_groove2_depth(), // groove 2 (lip side): 1.5 -> root Ø76.5 (v8.3.0)
                          band_chamfer     = p_cap_seal_groove_chamfer(),
                          oring_gland      = true,
                          oring_gland_od   = p_cap_oring_gland_od(),
                          oring_gland_w    = p_cap_oring_gland_w(),
                          oring_gland_z    = p_cap_master_oring_gland_from_face(),   // mid-roof
                          side_tabs        = true,
                          tab_width        = p_cap_tab_width(),
                          tab_wall_inset   = p_cap_tab_wall_inset(),
                          tab_overhang     = p_cap_tab_overhang(),
                          tab_fillet       = p_cap_tab_fillet(),
                          tab_taper_gain   = p_cap_tab_taper_gain(),
                          tab_taper_start  = p_cap_tab_taper_start(),
                          tab_side_offset  = p_cap_tab_side_offset(),
                          tab_wire_hole    = false,  // solid legs only; the channel legs have an open groove
                          tab_wire_hole_d  = p_cap_tab_wire_hole_d(),
                          tab_wire_exit    = p_cap_tab_wire_exit(),
                          tab_style        = p_cap_leg_style(),
                          leg_inner_r      = p_cap_leg_inner_r(),
                          leg_groove_d     = p_cap_leg_groove_d(),
                          leg_land_r       = p_cap_leg_land_r(),
                          etch_line        = true,
                          etch_line_w      = 0.6,
                          etch_line_d      = 0.2,
                          usbc_hole        = false, // removed in v8.3.0 (user); the plug keeps its own
                          usbc_hole_d      = p_cap_usbc_d(),
                          fn               = undef) {
    // on-axis component of the button position, so the TRUE radius stays
    // button_center_r whatever the offset (23.2 / 6 -> 22.41)
    axis_r = sqrt(button_center_r * button_center_r - button_offset * button_offset);

    // ---- pipe seal: two bought-in O-rings in the insert grooves (v7.4.0) ----
    // Checks the DEFAULT O-ring (p_cap_seal_*()) against the grooves actually
    // being cut, so a customizer override that breaks the fit is flagged.
    seal_root_d  = insert_od - 2 * band_depth;
    seal_cs      = p_cap_seal_oring_cs();
    seal_squeeze = 1 - (p_ctrl_pipe_id() - seal_root_d) / (2 * seal_cs);
    seal_stretch = seal_root_d / p_cap_seal_oring_id() - 1;
    if (band_enable && band_count > 0) {
        assert(band_depth > 0 && band_depth < seal_cs,
               "control_cap_master: O-ring groove must be shallower than the O-ring cross-section, or the ring sits below the insert surface.");
        assert(seal_squeeze >= 0.10 && seal_squeeze <= 0.30,
               str("control_cap_master: O-ring squeeze in the pipe bore is ", seal_squeeze * 100,
                   " % -- keep 10-30 % (static seal target 15-25 %)."));
        assert(seal_stretch >= 0 && seal_stretch <= 0.06,
               str("control_cap_master: O-ring ID stretch onto the groove root is ", seal_stretch * 100,
                   " % -- keep 0-6 % (target 1-5 %)."));
        assert(band_w >= 1.2 * seal_cs,
               "control_cap_master: O-ring groove is too narrow for the squeezed ring to spread (keep >= 1.2 x CS).");
        echo(str("CAP: pipe seal -- ", band_count, " x O-ring ", p_cap_seal_oring_id(), " ID x ", seal_cs,
                 " CS in ", band_w, " mm-wide grooves, root Ø", seal_root_d, " (", band_depth,
                 " mm deep in the Ø", insert_od, " insert), centred ", band_z1,
                 band_count >= 2 ? str(" and ", band_z2) : "", " mm below the shoulder; squeeze ",
                 seal_squeeze * 100, " % in the Ø", p_ctrl_pipe_id(), " bore, ID stretch ",
                 seal_stretch * 100, " %."));
        if (band_count >= 2 && band_depth2 != band_depth)
            echo(str("CAP: groove 2 (lip side) has its own depth, ", band_depth2, " mm -> root Ø",
                     insert_od - 2 * band_depth2, "; the figures above are groove 1's."));
    }

    // v7.14.0: the cavity leaves (root Ø - cavity Ø) / 2 of wall under each O-ring groove
    groove_wall = insert_wall_t - (band_count >= 2 ? max(band_depth, band_depth2) : band_depth);   // the thinner one
    if (band_enable && band_count > 0) {
        assert(groove_wall >= p_cap_master_groove_min_wall() - 1e-6,
               str("control_cap_master: only ", groove_wall, " mm of wall under the O-ring grooves -- keep >= ",
                   p_cap_master_groove_min_wall(), "."));
        echo(str("CAP: NOTE -- ", groove_wall, " mm of insert wall under the deepest O-ring groove (Ø",
                 insert_od - 2 * insert_wall_t, " cavity)."));
    }

    control_cap(disk_od = disk_od, roof_t = roof_t,
                boss_d = boss_d, boss_depth = boss_depth,
                insert_len = insert_len, insert_od = insert_od,
                insert_wall_t = insert_wall_t,
                chamfer_h = chamfer_h, chamfer_delta = chamfer_delta,
                axle_bore_d = axle_bore_d,
                button_d = button_d, button_axis = button_axis,
                button_radius = axis_r, button_offset = button_offset,
                band_enable = band_enable, band_count = band_count,
                band_z1 = band_z1, band_z2 = band_z2,
                band_w = band_w, band_depth = band_depth, band_depth2 = band_depth2,
                band_chamfer = band_chamfer,
                oring_gland = oring_gland, oring_gland_od = oring_gland_od,
                oring_gland_w = oring_gland_w, oring_gland_z = oring_gland_z,
                side_tabs = side_tabs, tab_width_p = tab_width,
                tab_wall_inset_p = tab_wall_inset, tab_overhang_p = tab_overhang,
                tab_fillet_p = tab_fillet, tab_taper_gain_p = tab_taper_gain,
                tab_taper_start_p = tab_taper_start, tab_side_offset_p = tab_side_offset,
                tab_wire_hole = tab_wire_hole, tab_wire_hole_d = tab_wire_hole_d,
                tab_wire_hole_exit_from_lip = tab_wire_exit,
                tab_style = tab_style, leg_inner_r = leg_inner_r,
                leg_groove_d = leg_groove_d, leg_land_r = leg_land_r,
                etch_line = etch_line, etch_line_w = etch_line_w, etch_line_d = etch_line_d,
                usbc_hole = usbc_hole, usbc_hole_d = usbc_hole_d,
                fn = fn);
}
