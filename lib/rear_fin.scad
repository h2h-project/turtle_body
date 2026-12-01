// ==========================================================================
//  Turtle Body -- rear fin + solar-panel support  (lib module)
// --------------------------------------------------------------------------
//  One yellow vertical fin, two green bottle-holder shafts, one red solar
//  crossbar, plus (v7.3.0) an orange-red front solar holder under the
//  panel's front edge, straddling the upper shaft. In the standalone the panel + bottle are %-reference only and
//  excluded from F6/STL. See CLAUDE.md s11.
//
//  Shaft length = 305 + (2/3)(93-24) - 17 + 69 = 403 (v5.3.0: + the fin
//  overlap, so the bottle base abuts the fin's front edge at X = 0; v5.7.0:
//  the fin is one board wide, so that overlap is 93 - 24 = 69, was 84).
//  Half-lap and solar-joint clearances are 0.2 mm TOTAL, centred on the
//  12 mm board (slot opening 12.2 mm, not 12.4). TB-07: the green-slat
//  M5 mounting-hole pair is p_rear_shaft_hole_from_front() (113 mm at defaults),
//  matching the assembled Turtle -- not the old fixed 50 mm.
//
//  Definitions only. Geometry is emitted by rear_fin_assembly() or the
//  individual part modules.
// ==========================================================================

use <params.scad>
use <util.scad>
use <fin_ruler.scad>

function rf_t()             = p_wood_t();
function rf_fin_width()     = p_fin_board_w();   // 93 -- one board wide (v5.7.0; was +15 mm tab = 108)
function rf_fin_height()    = 3 * p_bottle_d();                                  // 246
function rf_diag()          = (2/3) * p_bottle_d();                              // 54.667
function rf_shaft_length()  = p_rear_shaft_len();                               // 403 (418 v5.3.0-v5.6.0)
function rf_shaft_width()   = p_rear_shaft_width();                             // 60 (== John height)
function rf_solar_holder_len() = p_solar_panel_w();                            // 148
function rf_solar_holder_h()   = 3 * rf_t();                                    // 36
function rf_solar_chamfer()    = 1.5 * rf_t();                                  // 18
function rf_solar_slot_depth() = rf_solar_holder_h() / 2;                       // 18
function rf_solar_notch_x0()   = rf_fin_width() - 2 * rf_t();                    // 69 == p_rear_shaft_rear_x()
function rf_shaft_rear_x()     = rf_solar_notch_x0();                            // 69
function rf_shaft_front_x()    = rf_shaft_rear_x() - rf_shaft_length();
function rf_joint_meet_x()     = rf_shaft_rear_x() / 2;
function rf_upper_shaft_z0()   = rf_fin_height() - 3 * rf_t();
function rf_lower_shaft_z0()   = rf_upper_shaft_z0() - p_bottle_d() - rf_t();
function rf_solar_meet_z()     = rf_upper_shaft_z0() + rf_solar_slot_depth();

// ---- front solar holder (v7.3.0) ----
// Same 148 x 3t x t board as the red crossbar, under the panel's FRONT edge
// (front face flush with it, as the crossbar's rear face is flush with the
// panel's rear edge). Its bottom notch straddles the upper shaft: shaft width
// + the fit clearance (total, centred) wide, t + clearance/2 deep, leaving a
// 2t bridge between the shaft top and the panel.
function rf_panel_front_x()    = rf_solar_notch_x0() + rf_t() - p_solar_panel_h();   // -142
function rf_front_holder_x0()  = rf_panel_front_x();
function rf_front_holder_cx()  = rf_front_holder_x0() + rf_t() / 2;                 // -136
function rf_front_holder_notch_w(clear) = rf_shaft_width() + clear;                 // 60.2
function rf_front_holder_notch_h(clear) = rf_t() + clear / 2;                       // 12.1
function rf_panel_m3_y()       = p_solar_panel_w() / 2 - p_solar_panel_m3_inset();  // 66
// distance from the shaft FRONT to the holder-screw pilots (centre)
function rf_front_pilot_from_front() = rf_front_holder_cx() - rf_shaft_front_x();   // 198

function rf_ruler_zero() = rf_lower_shaft_z0() + rf_t() + p_bottle_d()/2;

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
    assert(2 * rf_solar_chamfer() + t + solar_clear < rf_solar_holder_len(),
           "rear_fin: panel width leaves too little red-board material beside the slot.");
    assert(hole_d > 0 && hole_d < rf_shaft_width(),
           "rear_fin: M5 hole wider than the shaft.");
    assert(hole_from_front - p_eco_lock_from_clamp() > hole_d / 2
           && rf_shaft_front_x() + hole_from_front + hole_d / 2 < 0,
           "rear_fin: shaft clamp + collar-lock holes must stay in the forward, unjointed portion.");
    // front solar holder
    assert(rf_front_holder_x0() > rf_shaft_front_x() + hole_from_front + p_screw_side_offset(),
           "rear_fin: front solar holder must sit aft of the Little John the shaft bolts to.");
    assert(rf_front_holder_x0() + t < rf_joint_meet_x() - half_lap / 2,
           "rear_fin: front solar holder must sit forward of the shaft's half-lap slot.");
    assert(rf_front_holder_notch_w(solar_clear) + 2 * rf_solar_chamfer() < rf_solar_holder_len(),
           "rear_fin: front solar holder legs too narrow beside the shaft notch.");
    assert(p_solar_front_hole_y() + p_solar_m3_cbore_d() / 2 < rf_shaft_width() / 2,
           "rear_fin: front holder screws must land on the shaft.");
    assert(p_solar_m3_cbore_d() < t,
           "rear_fin: M3 counterbore wider than the holder board.");
    assert(rf_panel_m3_y() > rf_front_holder_notch_w(solar_clear) / 2 + p_solar_m3_clear_d(),
           "rear_fin: panel front-corner screws must land on the holder legs, not the notch.");
    // M3 bite into the shaft: at least half the shaft, at least 1 mm short of its underside
    let(into = p_solar_front_screw_len()
               - (rf_solar_holder_h() - p_solar_m3_cbore_depth() - rf_front_holder_notch_h(solar_clear)))
    assert(into >= t / 2 && into <= t - 1,
           str("rear_fin: front holder M3 must bite into the shaft without exiting its underside (",
               into, " mm in)."));
}

module rear_fin_blank(half_lap = p_fit_clearance(), solar_clear = p_fit_clearance(),
                fn = undef, colored = true) {
    t = rf_t(); eps = p_eps();
    nn = fn == undef ? p_fn_wood() : fn;
    // colour code: yellow fin. Neutral: p_wood_shade_fin(), shared with the
    // ballast fin so the two large fins read as a pair.
    wood_color([1, 0.72, 0.05], colored, p_wood_shade_fin()) rotate([90, 0, 0])
        linear_extrude(height = t, center = true, $fn = nn) difference() {
            polygon([[0, rf_diag()], [rf_diag(), 0],
                     [rf_fin_width(), 0], [rf_fin_width(), rf_fin_height()],
                     [0, rf_fin_height()]]);
            for (z = [rf_upper_shaft_z0(), rf_lower_shaft_z0()])
                translate([-eps, z - half_lap / 2])
                    square([rf_joint_meet_x() + half_lap / 2 + eps, t + half_lap]);
            translate([rf_solar_notch_x0() - solar_clear / 2,
                       rf_solar_meet_z() - solar_clear / 2])
                square([t + solar_clear,
                        rf_fin_height() - rf_solar_meet_z() + solar_clear / 2 + eps]);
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
        // v7.3.0: M3 pilots for the front solar holder. Drilled through on
        // BOTH shafts so the two stay interchangeable (only the upper one
        // carries the holder).
        for (y = [-1, 1])
            translate([rf_shaft_front_x() + rf_front_pilot_from_front(),
                       y * p_solar_front_hole_y(), z0 - eps])
                cylinder(d = p_solar_m3_pilot_d(), h = t + 2 * eps, $fn = 16);
        translate([rf_joint_meet_x() - half_lap / 2, -(t + half_lap) / 2, z0 - eps])
            cube([rf_shaft_rear_x() - rf_joint_meet_x() + half_lap / 2 + eps,
                  t + half_lap, t + 2 * eps]);
    }
}

module solar_panel_holder(solar_clear = p_fit_clearance(), fn = undef,
                          colored = true) {
    t = rf_t(); eps = p_eps();
    nn = fn == undef ? p_fn_wood() : fn;
    L = rf_solar_holder_len(); H = rf_solar_holder_h(); ch = rf_solar_chamfer();
    wood_color("red", colored, p_wood_shade_rear_fin())
        translate([rf_solar_notch_x0(), 0, rf_upper_shaft_z0()])
        rotate([90, 0, 90]) translate([-L / 2, 0, 0])
            linear_extrude(height = t, $fn = nn) difference() {
                square([L, H]);
                polygon([[0, 0], [ch, 0], [0, ch]]);
                polygon([[L, 0], [L - ch, 0], [L, ch]]);
                translate([(L - t - solar_clear) / 2, -eps])
                    square([t + solar_clear, rf_solar_slot_depth() + solar_clear / 2 + eps]);
            }
}

// v7.3.0: holds the panel's FRONT edge. Same board as the red crossbar; its
// bottom notch straddles the upper green shaft. Two counterbored M3
// clearance holes run down through the 2t bridge into the shaft; the panel's
// front-corner M3s bite into the tops of the legs.
module front_solar_panel_holder(solar_clear = p_fit_clearance(), fn = undef,
                                colored = true) {
    t = rf_t(); eps = p_eps();
    nn = fn == undef ? p_fn_wood() : fn;
    L = rf_solar_holder_len(); H = rf_solar_holder_h(); ch = rf_solar_chamfer();
    nw = rf_front_holder_notch_w(solar_clear); nh = rf_front_holder_notch_h(solar_clear);
    wood_color([0.95, 0.45, 0.25], colored, p_wood_shade_rear_fin())
        translate([rf_front_holder_x0(), 0, rf_upper_shaft_z0()]) difference() {
            rotate([90, 0, 90]) translate([-L / 2, 0, 0])
                linear_extrude(height = t, $fn = nn) difference() {
                    square([L, H]);
                    polygon([[0, 0], [ch, 0], [0, ch]]);
                    polygon([[L, 0], [L - ch, 0], [L, ch]]);
                    translate([(L - nw) / 2, -eps]) square([nw, nh + eps]);
                }
            for (y = [-1, 1]) translate([t / 2, y * p_solar_front_hole_y(), 0]) {
                translate([0, 0, nh - eps])
                    cylinder(d = p_solar_m3_clear_d(), h = H - nh + 2 * eps, $fn = 16);
                translate([0, 0, H - p_solar_m3_cbore_depth()])
                    cylinder(d = p_solar_m3_cbore_d(), h = p_solar_m3_cbore_depth() + eps, $fn = 24);
            }
        }
}

module rear_fin_assembly(half_lap = p_fit_clearance(), solar_clear = p_fit_clearance(),
                         exploded = 0, fn = undef, colored = true) {
    rf_assert_valid(half_lap, solar_clear,
                    p_rear_shaft_hole_from_front(), p_m5_hole_d());
    rear_fin(half_lap, solar_clear, fn, colored);
    translate([-exploded, 0,  exploded]) bottle_holder_shaft(rf_upper_shaft_z0(), half_lap, fn = fn, colored = colored);
    translate([-exploded, 0, -exploded]) bottle_holder_shaft(rf_lower_shaft_z0(), half_lap, fn = fn, colored = colored);
    translate([ exploded, 0,  exploded]) solar_panel_holder(solar_clear, fn, colored);
    translate([-exploded, 0, 2 * exploded]) front_solar_panel_holder(solar_clear, fn, colored);

    echo("REAR FIN: shaft length = ", rf_shaft_length(),
         " | hole from front (TB-07) = ", p_rear_shaft_hole_from_front(),
         " | slot opening = ", rf_t() + half_lap);
    echo("REAR FIN: front solar holder at X = ", rf_front_holder_x0(),
         " | notch = ", rf_front_holder_notch_w(solar_clear), " x ", rf_front_holder_notch_h(solar_clear),
         " | M3 pilots in shaft ", rf_front_pilot_from_front(), " from front at Y = +-",
         p_solar_front_hole_y());
}
