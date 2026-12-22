// ==========================================================================
//  Turtle Body -- rear fin + solar-panel support  (lib module)
// --------------------------------------------------------------------------
//  One yellow vertical fin, two green bottle-holder shafts and one red solar
//  crossbar. v7.9.0: the panel is centred on the crossbar and screwed down
//  through its two long-side centre holes (the v7.3.0-v7.8.0 front solar
//  holder is gone). In the standalone the panel + bottle are %-reference only
//  and excluded from F6/STL. See CLAUDE.md s11.
//
//  Shaft length = 298 reach + 71 = 369 (v8.8.0: ends against the core's crossing
//  boards, p_eco_slat_depth(); was 406.3, 37 mm into them) (v5.3.0: + the fin
//  overlap, so the bottle base abuts the fin's front edge at X = 0; v5.7.0:
//  the fin is one board wide, so that overlap is 93 - 24 = 69, was 84).
//  Half-lap and solar-joint clearances are 0.2 mm TOTAL, centred on the
//  12 mm board (slot opening 12.2 mm, not 12.4). TB-07: the green-slat
//  M5 mounting-hole pair is p_rear_shaft_hole_from_front() (77 mm at defaults),
//  matching the assembled Turtle -- not the old fixed 50 mm.
//
//  Definitions only. Geometry is emitted by rear_fin_assembly() or the
//  individual part modules.
// ==========================================================================

use <params.scad>
use <util.scad>
use <fin_ruler.scad>

function rf_t()             = p_wood_t();
function rf_fin_width()     = p_fin_board_w();   // 95 -- one board wide (v5.7.0; was +15 mm tab = 108)
// v7.8.0: the fin top follows the (now full-board) solar holder so the panel
// rests on fin + holder in one plane. The shafts keep their old datum,
// 3d - 3t (the pre-v7.8.0 fin top less the old 3t holder).
// v7.10.0: the panel plane is tilted (rf_panel_z_at()); rf_fin_height() is
// now its height over the red crossbar's centre line (the pivot). The fin
// top is cut to that plane: since v7.13.0 higher at its front edge (toward
// the body), lower at its rear -- the panel's rear edge is lowest.
function rf_fin_height()    = rf_solar_holder_z0() + rf_solar_holder_h();         // 301
function rf_diag()          = (2/3) * p_bottle_d();                              // 54.667
function rf_shaft_length()  = p_rear_shaft_len();                               // 369 (406.3 before v8.8.0)
function rf_shaft_width()   = p_rear_shaft_width();                             // 60 (== John height)
function rf_solar_holder_len() = p_solar_panel_w();                            // 148
function rf_solar_holder_h()   = p_solar_holder_h();                            // 73 (85 v7.10.3-v8.5.10)
// v8.6.0: the crossbar rests on the upper shaft's top face
function rf_solar_holder_z0()  = rf_upper_shaft_z0() + rf_t();                  // 228 (216 before)
// v7.10.2: T profile -- band under the panel + stem around the fin slot.
// Height of the band's underside, and the stem's half-width.
function rf_solar_band_z()     = rf_solar_holder_h() - p_solar_holder_band_h();    // 49
function rf_solar_stem_half(clear) = (rf_t() + clear) / 2 + p_solar_holder_stem_margin(); // 30.1
// Half the holder height, but always ending >= t/2 below the band (thick stock).
function rf_solar_slot_depth() = min(rf_solar_holder_h() / 2,
                                     rf_solar_band_z() - rf_t() / 2);           // 36.5
// v8.6.0: 2t of fin behind the slot; no longer tied to the shafts' rear end
function rf_solar_notch_x0()   = rf_fin_width() - p_solar_slot_rear_wood() - rf_t(); // 59 (71 before)
function rf_shaft_rear_x()     = p_rear_shaft_rear_x();                          // 71
function rf_shaft_front_x()    = rf_shaft_rear_x() - rf_shaft_length();
function rf_joint_meet_x()     = rf_shaft_rear_x() / 2;
function rf_upper_shaft_z0()   = 3 * p_bottle_d() - 3 * rf_t();                  // 216, unchanged by v7.8.0
// v7.11.1: the shafts clamp the bottle at the PORT height (bottle + the
// builder's connection fit), flush with the Little Johns they bolt to -- the
// website generator's rule, lifted here. Equal to p_bottle_d() at defaults.
function rf_lower_shaft_z0()   = rf_upper_shaft_z0() - p_port_height() - rf_t();
function rf_solar_meet_z()     = rf_solar_holder_z0() + rf_solar_slot_depth();

// ---- solar panel (v7.9.0: centred on the red crossbar) ----
// The panel's centre line (its two long-side mounting holes) sits over the
// red crossbar's centre; it overhangs equally fore and aft.
function rf_panel_cx()         = rf_solar_notch_x0() + rf_t() / 2;                   // 65 (crossbar centre = tilt pivot)
function rf_panel_hole_y()     = p_solar_panel_w() / 2 - p_solar_panel_hole_inset(); // 69
function rf_panel_pilot_depth() = p_solar_panel_screw_len() - p_solar_panel_t() + 2; // 15.5
// v7.10.0 tilt: panel underside plane. rf_panel_tilt() is the SIGNED slope
// angle, positive rising toward +X (aft). v7.13.0: p_solar_panel_tilt_dir()
// = -1, so it falls toward the rear (-15) and the panel faces away from the
// sails; +1 restores the v7.10.0 front-down tilt.
function rf_panel_tilt()       = p_solar_panel_tilt_dir() * p_solar_panel_tilt();   // -15
function rf_panel_z_at(x)      = rf_fin_height() + (x - rf_panel_cx()) * tan(rf_panel_tilt());
// The screws are square to the panel, so they lean 15 deg inside the 12 mm
// crossbar. The hole line is set off the crossbar centre by half the pilot's
// horizontal drift (aft of it when the rear is low), so each pilot crosses
// the centre at mid-depth.
function rf_panel_pilot_drift() = rf_panel_pilot_depth() * sin(rf_panel_tilt());    // -3.1 (signed; M3 x 12 pilot)
function rf_panel_hole_x()     = rf_panel_cx() - rf_panel_pilot_drift() / 2;        // 66.6
function rf_panel_x0()         = rf_panel_hole_x() - p_solar_panel_h() / 2 * cos(rf_panel_tilt()); // front edge (plan)
function rf_fin_top_front()    = rf_panel_z_at(0);                                   // 318.4
function rf_fin_top_rear()     = rf_panel_z_at(rf_fin_width());                      // 293.0
// the fin's top over the solar slot (the slot must open through it)
function rf_fin_top_at_slot(clear = 0) =
    max(rf_panel_z_at(rf_solar_notch_x0() - clear / 2),
        rf_panel_z_at(rf_solar_notch_x0() + rf_t() + clear / 2));
// the panel's lowest edge, whichever end it is (plan X, and height)
function rf_panel_x1()         = rf_panel_x0() + p_solar_panel_h() * cos(rf_panel_tilt()); // rear edge (plan)
function rf_panel_low_z()      = min(rf_panel_z_at(rf_panel_x0()), rf_panel_z_at(rf_panel_x1()));

// Place children in the panel's own frame: origin on its underside at the
// middle of its hole line, X along the panel (aft), Z normal to it (up).
module rf_panel_frame() {
    translate([rf_panel_hole_x(), 0, rf_panel_z_at(rf_panel_hole_x())])
        rotate([0, -rf_panel_tilt(), 0]) children();
}

function rf_ruler_zero() = rf_lower_shaft_z0() + rf_t() + p_port_height()/2;

module rf_assert_valid(half_lap, solar_clear, hole_from_front, hole_d) {
    t = rf_t();
    assert(t > 0 && p_bottle_h() > p_bottle_cap_h() && p_bottle_cap_d() > 0);
    assert(p_bottle_d() > 0 && p_fin_board_w() > 2 * t);
    assert(p_solar_panel_w() > 0 && p_solar_panel_h() > 0 && p_solar_panel_t() > 0);
    assert(half_lap >= 0 && solar_clear >= 0);
    assert(rf_shaft_front_x() < 0 && rf_joint_meet_x() > half_lap / 2);
    assert(rf_shaft_width() > t + half_lap);
    assert(half_lap < t && half_lap < p_bottle_d());
    assert(rf_lower_shaft_z0() - half_lap / 2 >= rf_diag(),
           "rear_fin: lower joint intersects the diagonal fin edge.");
    assert(rf_fin_width() > rf_diag());
    assert(solar_clear < t && rf_solar_notch_x0() > solar_clear / 2);
    assert(rf_solar_band_z() > rf_solar_slot_depth()
           && 2 * rf_solar_stem_half(solar_clear) < rf_solar_holder_len(),
           "rear_fin: solar crossbar T: slot must end below the band, stem narrower than the bar.");
    assert(hole_d > 0 && hole_d < rf_shaft_width(),
           "rear_fin: M5 hole wider than the shaft.");
    assert(hole_from_front - p_eco_lock_from_clamp() > hole_d / 2
           && rf_shaft_front_x() + hole_from_front + hole_d / 2 < 0,
           "rear_fin: shaft clamp + collar-lock holes must stay in the forward, unjointed portion.");
    // panel centre-hole M3s (v7.9.0): land on the crossbar's top edge, clear
    // of its ends, and the pilot stays above the bottom chamfers
    assert(rf_panel_hole_y() + p_solar_m3_pilot_d() / 2 < rf_solar_holder_len() / 2 - 1,
           "rear_fin: panel centre holes fall off the end of the solar crossbar.");
    assert(rf_panel_pilot_depth() < p_solar_holder_band_h(),
           "rear_fin: panel M3 pilot runs out of the crossbar's band.");
    // v7.10.3 band-end cuts + inside radii
    let(c = p_solar_holder_end_cut(), r = p_solar_holder_corner_r(),
        arm = rf_solar_holder_len() / 2 - rf_solar_stem_half(solar_clear),
        d = rf_solar_holder_len() / 2 - rf_panel_hole_y() - p_solar_m3_pilot_d() / 2)
    assert(c < p_solar_holder_band_h() && c + r < arm,
           "rear_fin: band-end cut + inside radius do not fit the band arm.")
    assert(rf_panel_pilot_depth() * cos(rf_panel_tilt()) <= p_solar_holder_band_h() - c + d - 2,
           str("rear_fin: panel M3 pilot comes within 2 mm of the band-end cut (pilot ",
               rf_panel_pilot_depth(), " deep, ", d, " mm from the end)."));
    assert(p_solar_m3_pilot_d() < t / 2,
           "rear_fin: panel M3 pilot too wide for the crossbar edge.");
    // tilt: the leaning pilot keeps >= 2 mm of wood each side in the crossbar
    assert(p_solar_panel_tilt() >= 0 && p_solar_panel_tilt() < 45, "rear_fin: panel tilt out of range.");
    assert(abs(p_solar_panel_tilt_dir()) == 1, "rear_fin: p_solar_panel_tilt_dir() must be +1 or -1.");
    assert(abs(rf_panel_pilot_drift()) / 2 + p_solar_m3_pilot_d() / 2 <= t / 2 - 2,
           "rear_fin: tilted panel M3 pilot breaks out of the crossbar faces.");
    // the panel's low edge stays clear above the upper green shaft
    assert(rf_panel_low_z() > rf_upper_shaft_z0() + t + 10,
           "rear_fin: tilted panel's low edge comes down onto the upper shaft.");
}

module rear_fin_blank(half_lap = p_fit_clearance(), solar_clear = p_fit_clearance(),
                fn = undef, colored = true) {
    t = rf_t(); eps = p_eps();
    nn = fn == undef ? p_fn_wood() : fn;
    // colour code: yellow fin. Neutral: p_wood_shade_fin(), shared with the
    // ballast fin so the two large fins read as a pair.
    wood_color([1, 0.72, 0.05], colored, p_wood_shade_fin()) rotate([90, 0, 0])
        linear_extrude(height = t, center = true, $fn = nn) difference() {
            // v7.10.0: top edge cut to the tilted panel plane
            polygon([[0, rf_diag()], [rf_diag(), 0],
                     [rf_fin_width(), 0], [rf_fin_width(), rf_fin_top_rear()],
                     [0, rf_fin_top_front()]]);
            for (z = [rf_upper_shaft_z0(), rf_lower_shaft_z0()])
                translate([-eps, z - half_lap / 2])
                    square([rf_joint_meet_x() + half_lap / 2 + eps, t + half_lap]);
            translate([rf_solar_notch_x0() - solar_clear / 2,
                       rf_solar_meet_z() - solar_clear / 2])
                square([t + solar_clear,
                        rf_fin_top_at_slot(solar_clear) - rf_solar_meet_z() + solar_clear / 2 + eps]);
        }
}

module rear_fin(half_lap = p_fit_clearance(), solar_clear = p_fit_clearance(),
                fn = undef, colored = true) {
    difference() {
        rear_fin_blank(half_lap, solar_clear, fn, colored);
        fin_ruler_recess("rear", rf_ruler_zero(), rf_t());
    }
}

module bottle_holder_shaft(z0 = 0, half_lap = p_fit_clearance(),
                           hole_from_front = undef, hole_d = undef, fn = undef,
                           colored = true) {
    t = rf_t(); eps = p_eps();
    nn  = fn == undef ? p_fn_wood() : fn;
    hff = hole_from_front == undef ? p_rear_shaft_hole_from_front() : hole_from_front;
    hd  = hole_d == undef ? p_m5_hole_d() : hole_d;
    wood_color([0.2, 0.38, 0.05], colored, p_wood_shade_rear_fin()) difference() {
        translate([rf_shaft_front_x(), -rf_shaft_width() / 2, z0])
            cube([rf_shaft_length(), rf_shaft_width(), t]);
        // v7.0.0: centred M5 clamp hole + centred collar-lock hole, matching
        // the Little John (the lock sits p_eco_lock_from_clamp() nearer the core)
        for (x = [hff, hff - p_eco_lock_from_clamp()])
            translate([rf_shaft_front_x() + x, 0, z0 - eps])
                cylinder(d = hd, h = t + 2 * eps, $fn = 16);
        translate([rf_joint_meet_x() - half_lap / 2, -(t + half_lap) / 2, z0 - eps])
            cube([rf_shaft_rear_x() - rf_joint_meet_x() + half_lap / 2 + eps,
                  t + half_lap, t + 2 * eps]);
    }
}

module solar_panel_holder(solar_clear = p_fit_clearance(), fn = undef,
                          colored = true) {
    t = rf_t(); eps = p_eps();
    nn = fn == undef ? p_fn_wood() : fn;
    L = rf_solar_holder_len(); H = rf_solar_holder_h();
    Ht = H + t * abs(tan(rf_panel_tilt()));       // before the top bevel
    zt = rf_solar_band_z(); f = rf_solar_stem_half(solar_clear);
    c = p_solar_holder_end_cut(); r = p_solar_holder_corner_r();
    wood_color("red", colored, p_wood_shade_rear_fin()) difference() {
        translate([rf_solar_notch_x0(), 0, rf_solar_holder_z0()]) difference() {
            rotate([90, 0, 90]) translate([-L / 2, 0, 0])
                linear_extrude(height = t, $fn = nn) difference() {
                    // v7.10.2: T -- stem around the fin slot, band on top.
                    // v7.10.3: 45 deg cuts off the band ends' bottom corners
                    // and a radius r in the two inside corners.
                    union() {
                        polygon([[L / 2 - f, 0], [L / 2 + f, 0], [L / 2 + f, zt],
                                 [L - c, zt], [L, zt + c], [L, Ht], [0, Ht],
                                 [0, zt + c], [c, zt], [L / 2 - f, zt]]);
                        for (s = [-1, 1])
                            translate([L / 2 + s * f, zt - r]) difference() {
                                translate([s > 0 ? 0 : -r, 0]) square([r, r + eps]);
                                translate([s * r, 0]) circle(r = r, $fn = 48);
                            }
                    }
                    translate([(L - t - solar_clear) / 2, -eps])
                        square([t + solar_clear, rf_solar_slot_depth() + solar_clear / 2 + eps]);
                }
            // v7.10.0: top edge bevelled to the tilted panel plane (pivot at
            // the crossbar centre line, rf_fin_height())
            translate([t / 2, 0, H]) rotate([0, -rf_panel_tilt(), 0])
                translate([-2 * t, -L, 0]) cube([4 * t, 2 * L, 2 * t]);
        }
        rf_panel_pilots();
    }
}

// v7.9.0 pilots for the panel's two centre-hole M3s, in the crossbar's top
// edge; v7.10.0: square to the tilted panel. World (rear-fin local) frame.
module rf_panel_pilots() {
    for (y = [-1, 1])
        rf_panel_frame() translate([0, y * rf_panel_hole_y(), -rf_panel_pilot_depth()])
            cylinder(d = p_solar_m3_pilot_d(), h = rf_panel_pilot_depth() + p_eps(), $fn = 16);
}

module rear_fin_assembly(half_lap = p_fit_clearance(), solar_clear = p_fit_clearance(),
                         exploded = 0, fn = undef, colored = true) {
    rf_assert_valid(half_lap, solar_clear,
                    p_rear_shaft_hole_from_front(), p_m5_hole_d());
    rear_fin(half_lap, solar_clear, fn, colored);
    translate([-exploded, 0,  exploded]) bottle_holder_shaft(rf_upper_shaft_z0(), half_lap, fn = fn, colored = colored);
    translate([-exploded, 0, -exploded]) bottle_holder_shaft(rf_lower_shaft_z0(), half_lap, fn = fn, colored = colored);
    translate([ exploded, 0,  exploded]) solar_panel_holder(solar_clear, fn, colored);

    echo("REAR FIN: shaft length = ", rf_shaft_length(),
         " | hole from front (TB-07) = ", p_rear_shaft_hole_from_front(),
         " | slot opening = ", rf_t() + half_lap);
    echo("REAR FIN: solar crossbar h = ", rf_solar_holder_h(), " | fin h = ", rf_fin_height(),
         " | panel centred at X = ", rf_panel_cx(), " (", rf_panel_x0(), " .. ",
         rf_panel_x0() + p_solar_panel_h(), ") | panel M3 x ", p_solar_panel_screw_len(),
         " at Y = +-", rf_panel_hole_y(), ", pilot ", rf_panel_pilot_depth(), " deep");
}
