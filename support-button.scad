// =========================================================================
// FLUSH-MOUNT SINGLE-PIECE BUTTON CAP (FOR 1.0mm SHORT-ACTUATOR 6x6 SWITCHES)
// Cuts full 6.2x6.2mm square holes all the way through the front face so
// the 6x6mm switch top sits flush with the outside and the 1mm actuator
// sticks out completely!
// =========================================================================

pod_w = 38.0;            // Fits cleanly on your 40mm wide existing lid
pod_l = 34.0;            // Fits below your OLED screen
wall = 2.0;              // Outer gluing skirt thickness
cap_face_t = 1.2;        // Front panel thickness
cap_height = 5.2;        // Total height (leaves wire clearance underneath)
corner_r = 2.5;

switch_hole = 6.2;       // Full 6.2x6.2mm square through-hole for 6x6mm switch
collar_h = 3.6;          // Total depth of switch pocket (including front face)

// Button Row Positions (relative to pod center)
nav_y = 8.5;             // Top row inside pod: [<] [OK] [>]
pin_y = -6.5;            // Bottom row inside pod: [1] [2] [3] [4]

$fn = 36;

module rounded_box(w, l, h, r) {
    hull() {
        for (x = [-w/2 + r, w/2 - r]) {
            for (y = [-l/2 + r, l/2 - r]) {
                translate([x, y, 0]) cylinder(h = h, r = r);
            }
        }
    }
}

module switch_collar(x_pos, y_pos) {
    // Internal support collar around each 6.2x6.2mm square through-hole
    translate([x_pos, y_pos, cap_face_t])
        difference() {
            translate([0, 0, (collar_h - cap_face_t) / 2])
                cube([8.4, 8.4, collar_h - cap_face_t], center = true);
            // Square through-cut matching the front hole
            translate([0, 0, (collar_h - cap_face_t) / 2])
                cube([switch_hole, switch_hole, collar_h + 1], center = true);
            // Side slots for the metal switch pins & wires
            translate([0, 0, (collar_h - cap_face_t) / 2])
                cube([9.2, 4.8, collar_h + 1], center = true);
        }
}

module single_button_cap() {
    difference() {
        union() {
            // Outer shell
            rounded_box(pod_w, pod_l, cap_height, corner_r);
        }

        // Hollow interior starting at Z = cap_face_t
        translate([0, 0, cap_face_t])
            rounded_box(pod_w - wall*2, pod_l - wall*2, cap_height + 1, corner_r - 1.0);
    }

    // Add internal collars first so the through-cuts carve both face & collar cleanly
    difference() {
        union() {
            for (x = [-11.0, 0, 11.0]) switch_collar(x, nav_y);
            for (i = [0 : 3]) switch_collar(-13.5 + i * 9.0, pin_y);
        }

        // Cut full 6.2x6.2mm square holes all the way through front face & collars
        for (x = [-11.0, 0, 11.0]) {
            translate([x, nav_y, 2.0])
                cube([switch_hole, switch_hole, 8.0], center = true);
            translate([x, nav_y, 3.0])
                cube([9.2, 4.8, 5.0], center = true);
        }
        for (i = [0 : 3]) {
            x = -13.5 + i * 9.0;
            translate([x, pin_y, 2.0])
                cube([switch_hole, switch_hole, 8.0], center = true);
            translate([x, pin_y, 3.0])
                cube([9.2, 4.8, 5.0], center = true);
        }
    }
}

// Final combined cap with clean 6.2x6.2mm square holes & embossed labels
difference() {
    single_button_cap();

    // 1. Cut 6.2x6.2mm square holes through the front face plate
    for (x = [-11.0, 0, 11.0]) {
        translate([x, nav_y, 0])
            cube([switch_hole, switch_hole, 4.0], center = true);
    }
    for (i = [0 : 3]) {
        x = -13.5 + i * 9.0;
        translate([x, pin_y, 0])
            cube([switch_hole, switch_hole, 4.0], center = true);
    }

    // 2. Embossed Labels on Front Face (0.5mm deep, mirrored for face-down print)
    labels_pin = ["1", "2", "3", "4"];
    for (i = [0 : 3]) {
        x = -13.5 + i * 9.0;
        translate([x, pin_y - 5.4, -0.01])
            mirror([1, 0, 0])
            linear_extrude(0.5)
                text(labels_pin[i], size = 3.2, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
    }

    labels_nav = ["<", "OK", ">"];
    nav_xs = [-11.0, 0, 11.0];
    for (i = [0 : 2]) {
        translate([nav_xs[i], nav_y - 5.4, -0.01])
            mirror([1, 0, 0])
            linear_extrude(0.5)
                text(labels_nav[i], size = 2.8, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
    }
}
