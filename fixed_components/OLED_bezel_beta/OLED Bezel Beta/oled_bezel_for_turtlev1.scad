/*
    Hope Turtle — OLED protective bezel
    Standalone printable model
    Units: millimetres

    Recommended orientation:
      Print with the open PCB cavity against the print bed and the decorative
      front face upward. Inspect the slicer preview for bridging around the
      screen opening.
*/

$fn = 64;

/* [Measured OLED module] */
pcb_width = 35.28;
pcb_height = 33.53;
pcb_thickness = 1.00;

glass_width = 35.00;
glass_height = 23.19;
glass_thickness = 1.50;

/* [Bezel dimensions] */
frame_border = 7.00;
face_thickness = 2.00;
outer_corner_radius = 4.00;
window_corner_radius = 1.50;

/* [Front detailing] */
outer_bevel_width = 1.50;
outer_bevel_depth = 1.00;
screen_inset_width = 3.00;
screen_inset_depth = 1.00;

/* [Fit and protection] */
pcb_xy_clearance = 0.50;
pcb_depth_clearance = 0.25;
glass_xy_clearance = 0.30;
glass_depth_clearance = 0.20;
glass_edge_overlap = 0.60;
rear_skirt_depth = 2.00;

/* [PCB mounting screw clearance] */
mount_hole_spacing_x = 30.40;
mount_hole_spacing_y = 28.50;
screw_head_diameter = 6.50;
screw_head_height = 2.50;

// Derived dimensions
outer_width = glass_width + 2 * frame_border;
outer_height = glass_height + 2 * frame_border;

window_width = glass_width - 2 * glass_edge_overlap;
window_height = glass_height - 2 * glass_edge_overlap;

pcb_pocket_width = pcb_width + pcb_xy_clearance;
pcb_pocket_height = pcb_height + pcb_xy_clearance;
pcb_pocket_depth = pcb_thickness + pcb_depth_clearance;

glass_pocket_width = glass_width + glass_xy_clearance;
glass_pocket_height = glass_height + glass_xy_clearance;
glass_pocket_depth = glass_thickness + glass_depth_clearance;

total_bezel_depth =
    rear_skirt_depth + pcb_pocket_depth + glass_pocket_depth + face_thickness;

epsilon = 0.02;

module rounded_box_2d(width, height, radius) {
    radius_safe = min(radius, min(width, height) / 2);
    offset(r = radius_safe)
        square(
            [width - 2 * radius_safe, height - 2 * radius_safe],
            center = true
        );
}

module rounded_prism(width, height, depth, radius) {
    linear_extrude(height = depth)
        rounded_box_2d(width, height, radius);
}

module beveled_rounded_prism(
    width,
    height,
    depth,
    radius,
    bevel_width,
    bevel_depth
) {
    bevel_width_safe = min(bevel_width, min(width, height) / 4);
    bevel_depth_safe = min(bevel_depth, depth);
    lower_depth = depth - bevel_depth_safe;
    top_scale = [
        (width - 2 * bevel_width_safe) / width,
        (height - 2 * bevel_width_safe) / height
    ];

    if (lower_depth > 0)
        rounded_prism(width, height, lower_depth + epsilon, radius);

    translate([0, 0, lower_depth])
        linear_extrude(
            height = bevel_depth_safe,
            scale = top_scale
        )
            rounded_box_2d(width, height, radius);
}

module rounded_ring_prism(
    outer_width,
    outer_height,
    inner_width,
    inner_height,
    depth,
    outer_radius,
    inner_radius
) {
    difference() {
        rounded_prism(
            outer_width,
            outer_height,
            depth,
            outer_radius
        );

        translate([0, 0, -epsilon])
            rounded_prism(
                inner_width,
                inner_height,
                depth + 2 * epsilon,
                inner_radius
            );
    }
}

module oled_bezel() {
    difference() {
        beveled_rounded_prism(
            outer_width,
            outer_height,
            total_bezel_depth,
            outer_corner_radius,
            outer_bevel_width,
            outer_bevel_depth
        );

        // Rear opening surrounding the PCB.
        translate([0, 0, -epsilon])
            rounded_prism(
                pcb_pocket_width,
                pcb_pocket_height,
                rear_skirt_depth + pcb_pocket_depth + 2 * epsilon,
                1.00
            );

        // Relief pocket surrounding the OLED glass.
        translate([
            0,
            0,
            rear_skirt_depth + pcb_pocket_depth - epsilon
        ])
            rounded_prism(
                glass_pocket_width,
                glass_pocket_height,
                glass_pocket_depth + 2 * epsilon,
                window_corner_radius
            );

        // Clearance above the four PCB mounting screw heads.
        for (x = [-mount_hole_spacing_x / 2, mount_hole_spacing_x / 2])
            for (y = [-mount_hole_spacing_y / 2, mount_hole_spacing_y / 2])
                translate([
                    x,
                    y,
                    rear_skirt_depth + pcb_thickness - epsilon
                ])
                    cylinder(
                        d = screw_head_diameter,
                        h = screw_head_height + pcb_depth_clearance + 2 * epsilon
                    );

        // Three-millimetre decorative recess around the screen aperture.
        translate([
            0,
            0,
            total_bezel_depth - screen_inset_depth
        ])
            rounded_ring_prism(
                window_width + 2 * screen_inset_width,
                window_height + 2 * screen_inset_width,
                window_width,
                window_height,
                screen_inset_depth + epsilon,
                window_corner_radius + screen_inset_width,
                window_corner_radius
            );

        // Screen viewing aperture.
        translate([
            0,
            0,
            rear_skirt_depth + pcb_pocket_depth + glass_pocket_depth - epsilon
        ])
            rounded_prism(
                window_width,
                window_height,
                face_thickness + 2 * epsilon,
                window_corner_radius
            );
    }
}

oled_bezel();

