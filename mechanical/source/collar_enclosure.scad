// =====================================================================
//  Dog-collar node enclosure — XIAO nRF52840 + 502535 LiPo
//  Stenlund Industries — parametric OpenSCAD, units = mm, material PETG
// ---------------------------------------------------------------------
//  Orientation (assembly coords):
//    Z = 0      floor outer face  -> sits AGAINST THE DOG'S NECK
//    +Z         outward (lid side; collar strap passes over the lid)
//    X          along the collar
//  Stack:  floor (neck) | LiPo + vibration motor | XIAO + buzzer hang from lid | lid
//  Seal:   face-seal O-ring in a groove on the base rim, 4x M2 screws outside the groove
//  Strap:  e-collar style — strap runs through the two end lugs and over the lid,
//          so the floor (and the motor behind it) is pressed directly onto the neck.
// =====================================================================

/* [Output] */
part = "assembly";        // [assembly, base, lid, boot, print_plate]
show_components = true;   // ghost components in assembly view
$fn = 64;

/* [XIAO nRF52840] */
xiao_l       = 21.0;
xiao_w       = 17.8;
xiao_pcb     = 1.2;
xiao_top_h   = 3.4;    // tallest top-side part (USB-C shell)
usb_overhang = 1.5;    // USB-C lip past the board edge (USB end faces -X)

/* [502535 LiPo] */
batt_l     = 35.0;
batt_w     = 25.0;
batt_t     = 5.0;
batt_swell = 0.4;      // headroom for pouch swelling
batt_clr   = 0.5;      // end clearance in X

/* [Vibration motor — cylindrical ERM, lies along Y on the floor] */
motor_d        = 6.0;  // body diameter  (CHECK your part)
motor_l        = 10.0; // body length
motor_weight_l = 3.0;  // eccentric mass length past the body (needs free spin room)
motor_press    = 0.25; // clip interference pushing motor into the floor
finger_t       = 1.2;
finger_gap     = 0.3;
finger_len     = 2.5;  // finger width along the motor axis
lip_w          = 1.0;  // clip lip overhang

/* [Piezo buzzer — hangs from lid] */
buzzer_d      = 12.0;
buzzer_h      = 5.5;
buzzer_port   = "membrane"; // [membrane, holes, none]
membrane_t    = 0.6;        // lid skin over buzzer
buzzer_port_d = 8.0;

/* [Slide switch — SS12D00 style, on +Y wall] */
sw_body_l   = 8.6;
sw_body_w   = 3.6;     // depth into the case
sw_body_h   = 3.5;
sw_lever_w  = 1.5;
sw_lever_h  = 1.5;
sw_lever_len= 4.0;     // lever length past the body face
sw_travel   = 2.0;
sw_wall_t   = 1.6;     // wall thickness where the lever passes through
sw_x        = 8.0;     // position along X

/* [Switch boot — TPU, glued into outer recess] */
boot_margin = 2.0;
boot_clr    = 0.15;
boot_wall   = 1.0;
boot_skin   = 0.8;

/* [Magnetic pogo connector — 2 pin, on +Y wall] */
pogo_w = 10.0;
pogo_h = 4.5;
pogo_x = -12.0;

/* [Shell] */
floor_t       = 1.6;   // neck-side wall
motor_floor_t = 1.0;   // thinned neck wall under the motor
lid_t         = 2.6;
cav_r         = 2.0;   // cavity corner radius
bot_ch        = 1.0;   // comfort chamfer on neck-side edge
foam_gap      = 1.0;   // between battery and lid-mounted parts
clr           = 0.15;

/* [Lid internals] */
lip_h   = 1.5;         // alignment / stiffening lip
lip_t   = 1.2;
lip_gap = 0.3;
frame_t = 1.2;         // XIAO pocket wall
pad     = 2.0;         // XIAO standoff pads
ring_t  = 1.0;         // buzzer locating ring

/* [O-ring face seal] */
cord_d    = 1.5;
groove_w  = 2.0;
groove_d  = 1.15;      // ~23 % squeeze on 1.5 cord
groove_off= 1.2;       // cavity wall -> groove inner edge

/* [Screws — M2] */
screw_s      = 3.2;    // screw centre offset from cavity corner (diagonal)
boss_r       = 2.6;
screw_pilot  = 1.7;    // M2 self-tap into PETG (3.2 for heat-set insert)
screw_clear  = 2.4;
screw_head_d = 4.2;
screw_head_h = 1.4;
screw_depth  = 7.0;

/* [Collar strap — 1 inch] */
strap_w     = 25.4;
strap_t     = 3.5;
strap_clr   = 0.8;
strap_lift  = 0.6;     // strap clearance above lid
lug_t       = 4.0;
lug_side    = 2.5;
lug_bridge  = 2.2;
lug_gap     = 0.4;     // lug post to lid edge

// =====================================================================
//  Derived layout
// =====================================================================
motor_zone = motor_d + 2*(finger_gap + finger_t) + 1.0;
motor_tot  = motor_l + motor_weight_l;
in_x = batt_l + 2*batt_clr + motor_zone;
in_y = max(batt_w + 2, motor_tot + 2);

batt_x0  = -in_x/2 + batt_clr;
batt_top = floor_t + batt_t + batt_swell;

motor_cx = in_x/2 - motor_zone/2;
motor_r  = motor_d/2;
motor_cz = motor_floor_t + motor_r + 0.1;
motor_y0 = -motor_tot/2;

scr_x = in_x/2 + screw_s;
scr_y = in_y/2 + screw_s;
out_x = scr_x + boss_r;
out_y = scr_y + boss_r;
wall_y = out_y - in_y/2;

slot_l = sw_lever_w + sw_travel + 2*clr*2;
slot_h = sw_lever_h + 2*clr*2;
rec_l  = slot_l + 2*boot_margin;
rec_h  = slot_h + 2*boot_margin;
rec_depth = wall_y - sw_wall_t;

side_feat_h = max(sw_body_h, pogo_h);
side_cz = batt_top + 0.4 + side_feat_h/2;
sw_top  = side_cz + sw_body_h/2 + clr + 1.2;
pogo_top= side_cz + pogo_h/2 + clr;

hang = max(xiao_top_h + xiao_pcb, buzzer_h);
base_top = max(batt_top + foam_gap + hang,
               side_cz + rec_h/2 + groove_d + 1.0,
               max(sw_top, pogo_top) + lip_h + 0.3);
lid_top = base_top + lid_t;

// XIAO (components toward lid, USB toward -X)
xa  = -in_x/2 + lip_gap + lip_t + usb_overhang;
xy0 = -in_y/2 + lip_gap + lip_t + frame_t + clr;
// buzzer
bz_x = xa + xiao_l + clr + frame_t + 1.0 + ring_t + clr + buzzer_d/2;
bz_y = 0;

// strap lugs
slot_w  = strap_w + 1.0;
slot_hh = strap_t + strap_clr;
lug_y   = slot_w + 2*lug_side;
slot_z0 = lid_top + strap_lift;
lug_top = slot_z0 + slot_hh + lug_bridge;

// O-ring sizing
g_c   = groove_off + groove_w/2;
g_per = 2*((in_x - 2*cav_r) + (in_y - 2*cav_r)) + 2*PI*(cav_r + g_c);
oring_id = g_per/PI - cord_d;

// sanity checks
assert(bz_x + buzzer_d/2 + clr + ring_t < in_x/2 - lip_gap - lip_t, "Buzzer hits lid lip — shrink buzzer or move it");
assert(xy0 + xiao_w + clr + frame_t < in_y/2 - sw_body_w - 0.5, "XIAO pocket hits side-wall parts");
assert(sw_lever_len > sw_wall_t + 0.5, "Switch lever too short for sw_wall_t");
assert(side_cz + rec_h/2 < base_top - groove_d - 0.8, "Switch recess cuts into O-ring groove");

echo(str("Outer body  : ", 2*out_x, " x ", 2*out_y, " x ", lid_top, " mm"));
echo(str("Over lugs   : ", 2*(out_x + lug_gap + lug_t), " x ", 2*out_y, " x ", lug_top, " mm"));
echo(str("Cavity      : ", in_x, " x ", in_y, " x ", base_top - floor_t, " mm"));
echo(str("O-ring path : ", g_per, " mm  -> use ", cord_d, " mm cord, ~", round(oring_id*0.97*10)/10,
         " mm ID (3% stretch) or a spliced cord ring"));
echo(str("Groove fill : ", round(100*PI*cord_d*cord_d/4/(groove_w*groove_d)), " %   squeeze: ",
         round(100*(cord_d-groove_d)/cord_d), " %"));

// =====================================================================
//  2D helpers
// =====================================================================
module rrect(x, y, r) {
    rr = max(r, 0.01);
    offset(r = rr) square([max(x - 2*rr, 0.01), max(y - 2*rr, 0.01)], center = true);
}
module cav2d()   { rrect(in_x, in_y, cav_r); }
module shell2d() { hull() for (sx=[-1,1], sy=[-1,1]) translate([sx*scr_x, sy*scr_y]) circle(r = boss_r); }
module groove2d(){ difference() { offset(r = groove_off + groove_w) cav2d(); offset(r = groove_off) cav2d(); } }
module screw_pos(){ for (sx=[-1,1], sy=[-1,1]) translate([sx*scr_x, sy*scr_y, 0]) children(); }

// =====================================================================
//  Base
// =====================================================================
module lug() {
    L = lug_gap + lug_t;
    hull() {
        translate([out_x - 0.01, -lug_y/2 + bot_ch, 0]) cube([L - bot_ch, lug_y - 2*bot_ch, 0.01]);
        translate([out_x - 0.01, -lug_y/2, bot_ch]) cube([L + 0.01, lug_y, base_top - bot_ch]);
    }
    difference() {
        translate([out_x + lug_gap, -lug_y/2, base_top - 0.01]) cube([lug_t, lug_y, lug_top - base_top + 0.01]);
        translate([out_x + lug_gap - 1, -slot_w/2, slot_z0]) cube([lug_t + 2, slot_w, slot_hh]);
    }
}

module motor_clips() {
    dx_lip = motor_r + finger_gap - lip_w;
    lip_z  = motor_cz + sqrt(motor_r*motor_r - dx_lip*dx_lip) - motor_press;
    for (yf = [0.2, 0.8], s = [-1, 1]) {
        fy = motor_y0 + motor_l*yf - finger_len/2;
        fx = motor_cx + s*(motor_r + finger_gap + finger_t/2);
        translate([fx - finger_t/2, fy, floor_t - 0.01]) cube([finger_t, finger_len, lip_z + 1.0 - floor_t]);
        // lip reaching over the motor
        lx = (s > 0) ? motor_cx + dx_lip : motor_cx - dx_lip - (lip_w + finger_gap);
        translate([lx, fy, lip_z]) cube([lip_w + finger_gap + 0.01, finger_len, 1.0]);
    }
}

module switch_cuts() {
    translate([sw_x, 0, side_cz]) {
        translate([-slot_l/2, in_y/2 - 1, -slot_h/2]) cube([slot_l, wall_y + 2, slot_h]);
        translate([-rec_l/2, in_y/2 + sw_wall_t, -rec_h/2]) cube([rec_l, wall_y, rec_h]);
    }
}
module switch_stops() {
    y0 = in_y/2 - sw_body_w;
    for (s = [-1, 1])
        translate([sw_x + s*(sw_body_l/2 + clr + 0.6) - 0.6, y0, side_cz - sw_body_h/2])
            cube([1.2, sw_body_w + 0.01, sw_body_h]);
    translate([sw_x - sw_body_l/2 - clr - 1.2, y0, side_cz + sw_body_h/2 + clr])
        cube([sw_body_l + 2*clr + 2.4, sw_body_w + 0.01, 1.2]);
}
module pogo_cut() {
    translate([pogo_x, in_y/2 - 1, side_cz]) rotate([-90, 0, 0])
        linear_extrude(wall_y + 2) rrect(pogo_w + 2*clr, pogo_h + 2*clr, pogo_h/2);
}

module base() {
    difference() {
        union() {
            hull() {
                linear_extrude(0.01) offset(delta = -bot_ch) shell2d();
                translate([0, 0, bot_ch]) linear_extrude(base_top - bot_ch) shell2d();
            }
            for (m = [0, 1]) mirror([m, 0, 0]) lug();
        }
        translate([0, 0, floor_t]) linear_extrude(base_top) cav2d();
        translate([0, 0, base_top - groove_d]) linear_extrude(groove_d + 1) groove2d();
        screw_pos() translate([0, 0, base_top - screw_depth]) cylinder(d = screw_pilot, h = screw_depth + 1);
        // motor saddle: thins the neck wall to motor_floor_t under the motor
        translate([motor_cx, 0, motor_cz]) rotate([90, 0, 0])
            cylinder(r = motor_r + 0.1, h = motor_tot + 1, center = true);
        switch_cuts();
        pogo_cut();
    }
    motor_clips();
    switch_stops();
}

// =====================================================================
//  Lid (modelled in assembly position)
// =====================================================================
module xiao_holder() {
    fh = xiao_top_h + xiao_pcb;
    z0 = base_top - fh;
    L  = xiao_l + 2*clr + frame_t;
    translate([xa - clr, xy0 - clr - frame_t, z0]) cube([L, frame_t, fh + 0.01]);
    translate([xa - clr, xy0 + xiao_w + clr,  z0]) cube([L, frame_t, fh + 0.01]);
    translate([xa + xiao_l + clr, xy0 - clr - frame_t, z0]) cube([frame_t, xiao_w + 2*clr + 2*frame_t, fh + 0.01]);
    for (sy = [0, 1])   // standoff pads at the far (non-USB) end
        translate([xa + xiao_l - pad, xy0 + sy*(xiao_w - pad), base_top - xiao_top_h])
            cube([pad, pad, xiao_top_h + 0.01]);
}
module buzzer_ring() {
    rh = min(2.5, buzzer_h);
    translate([bz_x, bz_y, base_top - rh]) difference() {
        cylinder(r = buzzer_d/2 + clr + ring_t, h = rh + 0.01);
        translate([0, 0, -1]) cylinder(r = buzzer_d/2 + clr, h = rh + 2);
    }
}
module lid() {
    difference() {
        union() {
            translate([0, 0, base_top]) linear_extrude(lid_t) shell2d();
            translate([0, 0, base_top - lip_h]) linear_extrude(lip_h + 0.01) difference() {
                rrect(in_x - 2*lip_gap, in_y - 2*lip_gap, cav_r - lip_gap);
                rrect(in_x - 2*(lip_gap + lip_t), in_y - 2*(lip_gap + lip_t), cav_r - lip_gap - lip_t);
            }
            xiao_holder();
            buzzer_ring();
        }
        screw_pos() {
            translate([0, 0, base_top - 1]) cylinder(d = screw_clear, h = lid_t + 2);
            translate([0, 0, lid_top - screw_head_h]) cylinder(d = screw_head_d, h = screw_head_h + 1);
        }
        if (buzzer_port != "none")
            translate([bz_x, bz_y, base_top - 0.01]) cylinder(d = buzzer_port_d, h = lid_t - membrane_t + 0.01);
        if (buzzer_port == "holes")   // needs an adhesive acoustic vent membrane inside
            for (a = [0:60:359]) translate([bz_x + 2.2*cos(a), bz_y + 2.2*sin(a), base_top]) cylinder(d = 1.0, h = lid_t + 1, $fn = 16);
    }
}

// =====================================================================
//  TPU switch boot (print skin-down in TPU 95A, glue into the recess)
// =====================================================================
module boot() {
    bl = rec_l - 2*boot_clr;
    bh = rec_h - 2*boot_clr;
    sock_h = rec_depth - boot_skin - (sw_lever_len - sw_wall_t) + 1.0;  // grabs ~1 mm of lever tip
    difference() {
        translate([-bl/2, -bh/2, 0]) cube([bl, bh, rec_depth]);
        translate([-bl/2 + boot_wall, -bh/2 + boot_wall, boot_skin]) cube([bl - 2*boot_wall, bh - 2*boot_wall, rec_depth]);
    }
    // lever socket
    translate([0, 0, boot_skin - 0.01]) difference() {
        translate([-(sw_lever_w + 0.1)/2 - 0.8, -(sw_lever_h + 0.1)/2 - 0.8, 0]) cube([sw_lever_w + 1.7, sw_lever_h + 1.7, sock_h]);
        translate([-(sw_lever_w + 0.1)/2, -(sw_lever_h + 0.1)/2, -1]) cube([sw_lever_w + 0.1, sw_lever_h + 0.1, sock_h + 2]);
    }
    // grip ridge on the outer face
    translate([-0.6, -bh/2 + 1, -0.8]) cube([1.2, bh - 2, 0.81]);
}

// =====================================================================
//  Component ghosts
// =====================================================================
module components() {
    color("SteelBlue", 0.5) translate([batt_x0, -batt_w/2, floor_t]) cube([batt_l, batt_w, batt_t]);
    color("OrangeRed", 0.6) translate([motor_cx, motor_y0, motor_cz]) rotate([-90, 0, 0]) {
        cylinder(r = motor_r, h = motor_l);
        translate([0, 0, motor_l]) cylinder(r = motor_r*0.7, h = motor_weight_l);
    }
    color("DarkGreen", 0.6) translate([xa, xy0, base_top - xiao_top_h - xiao_pcb]) cube([xiao_l, xiao_w, xiao_pcb]);
    color("Silver", 0.6) translate([xa - usb_overhang, xy0 + xiao_w/2 - 4.5, base_top - xiao_top_h]) cube([7.5, 9, 3.2]);
    color("Black", 0.6) translate([bz_x, bz_y, base_top - buzzer_h]) cylinder(d = buzzer_d, h = buzzer_h);
    color("Gold", 0.6) translate([sw_x - sw_body_l/2, in_y/2 - sw_body_w, side_cz - sw_body_h/2]) cube([sw_body_l, sw_body_w, sw_body_h]);
    color("Gold", 0.6) translate([pogo_x, in_y/2 - 0.2, side_cz]) rotate([-90, 0, 0])
        linear_extrude(wall_y + 0.2) rrect(pogo_w, pogo_h, pogo_h/2);
}

// =====================================================================
//  Output
// =====================================================================
if (part == "assembly") {
    color("LightGray") base();
    color("Gainsboro", 0.85) lid();
    color("DimGray") translate([sw_x, out_y, side_cz]) rotate([90, 0, 0]) translate([0, 0, -0.01]) boot();
    if (show_components) components();
} else if (part == "base") {
    base();
} else if (part == "lid") {
    translate([0, 0, lid_top]) rotate([180, 0, 0]) lid();   // top face on the bed
} else if (part == "boot") {
    boot();
} else if (part == "print_plate") {
    base();
    translate([0, 2*out_y + 8, lid_top]) rotate([180, 0, 0]) lid();
    translate([out_x + 15, 0, 0.8]) boot();
}
