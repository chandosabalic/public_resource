// =========================================================================
// TAI'S USB VAULT ENCLOSURE (ESP32-S3 25.5x55mm + 0.96" OLED + 7x 6x6mm Buttons)
// =========================================================================
// Print both parts flat as arranged (zero supports needed).
// Render mode: "both", "base", or "lid"
part_to_render = "both"; 

// Main Shell Parameters
board_w = 25.8;       // 25.5mm board + 0.3mm tolerance
board_l = 55.5;       // 55.0mm board + 0.5mm tolerance
wall = 2.0;           // Outer wall thickness
corner_r = 3.0;       // Rounded corner radius

inner_w = 36.0;       // Wide enough for 4x 6x6mm PIN buttons + wiring
inner_l = 76.0;       // Long enough for ESP32-S3 + OLED + button rows
base_h = 11.5;        // Lower tray height
lid_h = 9.5;          // Top cover height (fits 6x6mm tactile switches inside)

outer_w = inner_w + wall * 2;
outer_l = inner_l + wall * 2;

// 0.96" OLED Window (Active Display Area)
oled_win_w = 23.5;
oled_win_h = 13.5;
oled_y_offset = 24.5; // Distance above center

// Button Cap Cutouts (for 6x6mm switches with 3.2mm round plungers/caps)
btn_hole_d = 3.7;     // 3.2mm stem + 0.5mm clearance
nav_y = 7.0;          // Y position for [<] [OK] [>] row
pin_y = -11.0;        // Y position for [1] [2] [3] [4] row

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

module base_tray() {
    difference() {
        // Outer shell
        rounded_box(outer_w, outer_l, base_h, corner_r);

        // Main hollow cavity
        translate([0, 0, wall])
            rounded_box(inner_w, inner_l, base_h, corner_r - 1.0);

                        // Two Separate USB-C Port Cutouts at bottom edge (-Y)
        // Spaced 14.0mm center-to-center (-7.0mm and +7.0mm), each 9.8mm wide x 4.6mm tall
        for (port_x = [-7.0, 7.0]) {
            translate([port_x, -outer_l/2 + wall/2, wall + 3.0])
                hull() {
                    translate([-2.6, 0, 0]) rotate([90, 0, 0]) cylinder(h = wall + 2, d = 4.6, center = true);
                    translate([ 2.6, 0, 0]) rotate([90, 0, 0]) cylinder(h = wall + 2, d = 4.6, center = true);
                }
        }


    }

    // Internal Guide Rails to center the 25.5mm wide ESP32-S3 DevKit
    rail_x = board_w / 2 + 0.8;
    for (side = [-1, 1]) {
        translate([side * rail_x, -inner_l/2 + board_l/2, wall])
            cube([1.4, board_l - 4, 3.0], center = true);
    }

    // 4 Corner Screw Posts (for M2 self-tapping screws)
    post_x = inner_w/2 - 2.2;
    post_y = inner_l/2 - 2.2;
    for (x = [-post_x, post_x]) {
        for (y = [-post_y, post_y]) {
            translate([x, y, wall])
                difference() {
                    cylinder(h = base_h - wall, d = 4.4);
                    translate([0, 0, 1.5]) cylinder(h = base_h, d = 1.8); // M2 pilot hole
                }
        }
    }
}

module top_lid() {
    difference() {
        union() {
            // Top face & outer skirt
            rounded_box(outer_w, outer_l, lid_h, corner_r);

            // Keychain Loop on top-left corner
            translate([-outer_w/2 + 4, outer_l/2 + 2.5, 0])
                difference() {
                    cylinder(h = 4.0, d = 9.0);
                    translate([0, 0, -0.5]) cylinder(h = 5.0, d = 4.2);
                }
        }

        // Hollow interior of lid
        translate([0, 0, wall])
            rounded_box(inner_w, inner_l, lid_h, corner_r - 1.0);

        // 1. OLED Screen Cutout
        translate([0, oled_y_offset, -0.5])
            cube([oled_win_w, oled_win_h, wall + 1], center = true);

        // 2. Three Navigation Button Holes: [<] [OK] [>]
        for (x = [-11.0, 0, 11.0]) {
            translate([x, nav_y, -0.5])
                cylinder(h = wall + 1, d = btn_hole_d);
        }

        // 3. Four PIN Button Holes: [1] [2] [3] [4]
        for (i = [0 : 3]) {
            x = -13.5 + i * 9.0;
            translate([x, pin_y, -0.5])
                cylinder(h = wall + 1, d = btn_hole_d);
        }

        // 4. Embossed Labels on Front Face (0.6mm deep)
        // Note: Mirrored on X because lid prints face-down on bed
        labels_pin = ["1", "2", "3", "4"];
        for (i = [0 : 3]) {
            x = -13.5 + i * 9.0;
            translate([x, pin_y - 5.2, -0.01])
                mirror([1, 0, 0])
                linear_extrude(0.6)
                    text(labels_pin[i], size = 3.6, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
        }

        labels_nav = ["<", "OK", ">"];
        nav_xs = [-11.0, 0, 11.0];
        for (i = [0 : 2]) {
            translate([nav_xs[i], nav_y - 5.2, -0.01])
                mirror([1, 0, 0])
                linear_extrude(0.6)
                    text(labels_nav[i], size = 3.2, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
        }

        // 5. Four Corner Countersunk Screw Holes (M2)
        post_x = inner_w/2 - 2.2;
        post_y = inner_l/2 - 2.2;
        for (x = [-post_x, post_x]) {
            for (y = [-post_y, post_y]) {
                translate([x, y, -0.5]) cylinder(h = lid_h + 1, d = 2.3);
                translate([x, y, -0.01]) cylinder(h = 1.4, d1 = 4.2, d2 = 2.3);
            }
        }
    }

    // Internal Standoffs around OLED PCB (27.5mm x 27.5mm typical module)
    for (x = [-12.0, 12.0]) {
        for (y = [oled_y_offset - 11.5, oled_y_offset + 11.5]) {
            translate([x, y, wall])
                cylinder(h = 2.2, d = 3.0);
        }
    }
}

// Render Layout
if (part_to_render == "both") {
    translate([-outer_w/2 - 4, 0, 0]) base_tray();
    translate([ outer_w/2 + 4, 0, 0]) top_lid();
} else if (part_to_render == "base") {
    base_tray();
} else if (part_to_render == "lid") {
    top_lid();
}
