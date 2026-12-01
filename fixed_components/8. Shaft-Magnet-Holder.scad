// ==========================================================================
//  Turtle Body -- shaft magnet holder  (gear-housing part, standalone)
// --------------------------------------------------------------------------
//  Tiny printed plug that joins the hollow Ø5 aluminium sail shaft to the
//  Ø4 × 2 mm diametric (dipole) magnet read by the AS5600.
//
//      +-----------+   <- magnet cup:  Ø5.4 OD, Ø4.4 pocket, 2.5 deep;
//      |           |      magnet face 0.5 below the rim
//      |  magnet   |
//      +===========+   <- seat:        Ø5.4, 2 thick; butts on the tube end
//          |   |
//          |   |       <- plug:        Ø3 (bore) - fit, enters the tube
//          +---+
//
//  Local frame: Z = 0 is the plug tip, +Z toward the magnet. The seat's
//  underside (Z = plug_len) sits on the shaft end face.
//
//  Clearances are DIAMETRAL (total across the diameter).
//  NOT a build/ bundle: this folder is outside build/build.py; edit directly.
//  2026-11-26: the printed Ø4.2 pocket would not take the magnet, so the
//  pocket is now Ø4.4 and the body Ø5.4 (0.2 mm proud of the tube per
//  side), keeping a 0.5 mm cup wall. Not yet re-printed or fitted.
//
//  SPDX-License-Identifier: CERN-OHL-S-2.0
// ==========================================================================

/* [Part] */
part = "print";            // [print, installed]

/* [Shaft (hollow aluminium tube)] */
shaft_od    = 5.0;         // tube outside diameter (reference)
shaft_bore  = 3.0;         // tube hole diameter

/* [Magnet (AS5600 diametric)] */
magnet_d    = 4.0;
magnet_h    = 2.0;

/* [Holder] */
body_d      = 5.4;         // seat + magnet cup outside diameter (was = shaft_od 5.0)
plug_len    = 6.0;         // length that goes into the tube
plug_fit    = 0.10;        // diametral undersize of the plug vs the bore (press fit; raise if it will not go in)
plug_chamfer= 0.30;        // lead-in on the plug tip
seat_t      = 2.0;         // solid seat between tube end and magnet
pocket_fit  = 0.40;        // diametral oversize of the magnet pocket -> Ø4.4 (0.10 and 0.20 printed too tight)
pocket_extra= 0.5;         // extra pocket depth: magnet face sits this far below the rim (0 = flush)

/* [Render] */
$fn = 64;

// ---- derived ------------------------------------------------------------
outer_d   = body_d;
plug_d    = shaft_bore - plug_fit;
pocket_d  = magnet_d + pocket_fit;
pocket_h  = magnet_h + pocket_extra;
cup_wall  = (outer_d - pocket_d) / 2;
total_h   = plug_len + seat_t + pocket_h;
eps       = 0.01;

assert(plug_d > 0 && plug_d < outer_d, "plug must be narrower than the body");
assert(pocket_d < outer_d,             "magnet pocket breaks through the body wall");
assert(cup_wall >= 0.3,                "magnet cup wall below 0.3 mm -- unprintable");
assert(plug_chamfer < plug_d / 2 && plug_chamfer < plug_len, "plug chamfer too large");

echo(str("magnet holder: plug Ø", plug_d, " × ", plug_len,
         ", seat Ø", outer_d, " × ", seat_t,
         ", pocket Ø", pocket_d, " × ", pocket_h,
         ", cup wall ", cup_wall, ", overall ", total_h));

module shaft_magnet_holder() {
    difference() {
        union() {
            // plug, with a lead-in chamfer on the tip
            cylinder(d1 = plug_d - 2 * plug_chamfer, d2 = plug_d, h = plug_chamfer);
            translate([0, 0, plug_chamfer - eps])
                cylinder(d = plug_d, h = plug_len - plug_chamfer + 2 * eps);
            // seat + magnet cup body
            translate([0, 0, plug_len])
                cylinder(d = outer_d, h = seat_t + pocket_h);
        }
        // magnet pocket
        translate([0, 0, plug_len + seat_t])
            cylinder(d = pocket_d, h = pocket_h + 1);
    }
}

// F5-only reference: tube end and magnet
module installed_refs() {
    %translate([0, 0, -20 + plug_len])
        difference() {
            cylinder(d = shaft_od, h = 20);
            translate([0, 0, -1]) cylinder(d = shaft_bore, h = 22);
        }
    %translate([0, 0, plug_len + seat_t]) color("silver") cylinder(d = magnet_d, h = magnet_h);
}

if (part == "installed") {
    shaft_magnet_holder();
    installed_refs();
} else {
    // print plug-down: tip on the bed, pocket open to the top (no supports)
    shaft_magnet_holder();
}
