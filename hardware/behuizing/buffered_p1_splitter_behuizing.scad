// Copyright Jacco Bezemer 2026. SPDX-License-Identifier: CERN-OHL-W-2.0 (zie hardware/LICENSE)
// Bron: https://github.com/jaccobezemer/buffered-p1-splitter

// Wandbehuizing voor de Buffered P1 Splitter (print v3.0, 79,9 x 27,7 mm). Maten in mm.
// Onderbak met ophanggaten + deksel (klikt vast). Printbaar zonder support.
//
// De leds zitten op de soldeerzijde. De print ligt dus met de componenten naar de muur en
// de soldeerzijde naar het deksel.
// x en y zoals de SOLDEERZIJDE gezien, RJ12-poorten onder (oorsprong linksonder); z = 0 is de muur.
// Posities komen uit Buffered_P1_Splitter.kicad_pcb: x = 193,82 - x_kicad, y = 118,438 - y_kicad.

part = "samen"; // [samen, open, achterkant, onderbak, deksel, print, controle_bak, controle_deksel, controle_sluiting]

/* [Hoogtes, gemeten vanaf de print] */
rj_top     = 16.0;   // bovenkant RJ12-bus vanaf de SOLDEERZIJDE (nagemeten bij de P1-zender, zelfde bus)
usb_hart   = 1.65;   // hart van de USB-C-bus vanaf de COMPONENTZIJDE (aanname: bus van 3,3 mm hoog)
soldeer    = 4.0;    // vrije ruimte voor soldeerpunten en schroefkoppen, tussen print en deksel

/* [Behuizing] */
wand       = 2.6;
vloer      = 2.4;
dak        = 2.0;
speling    = 0.5;    // tussen print en wand
achter     = 6.0;    // tussen RJ12-bus en vloer: vingerruimte voor de klipjes, die naar de muur wijzen
schroef    = 1.9;    // voorboorgat voor zelftappende M2,3 (gaten in de print zijn 2,6)
pas        = 0.15;   // passing tussen bak en deksel, per kant

/* [Openingen] */
rj_vrij    = 0.4;    // rondom de RJ12-bus
usb_b      = 13;     // breed genoeg voor de kunststof stekkerbehuizing
usb_h      = 7.5;
led_d      = 3.0;
led_vlies  = 0;      // 0 = open gat; 0.4 = dun dicht laagje (alleen met wit of doorzichtig filament)
updi_open  = false;  // gat in de achterkant om te programmeren zonder het deksel te openen
kop_d      = 8;      // ophanggat: schroefkop
hals_d     = 4.2;    // ophanggat: schroefdraad

/* [Opschrift] */
titel      = "Buffered P1 Splitter";
namen      = ["P1 in", "P2 out", "P3 out", "P4 out", "P5 out"];
tekst_draai = 0;     // [0, 180] 180 = leesbaar met de poorten naar boven

/* [Hidden] */
$fn = 48;
pcb   = [79.883, 27.686];
pcb_t = 1.6;
gaten = [[2.413, 7.239], [77.597, 7.239], [77.597, 25.4], [2.413, 25.4]];
rj_x  = [69.458, 54.726, 39.994, 25.262, 10.530];           // P1 t/m P5
rj_b  = 12;  rj_l = 12.8;
rj_y  = -1.934;                      // voorkant bus steekt zoveel buiten de print
led   = [69.577, 54.845, 40.113, 25.381, 10.649];           // STORED1, DR2 t/m DR5
led_y = 13.186;
usb_x = 54.521;
updi  = [10.35, 21.21];

rj_h  = rj_top - pcb_t;
pc    = vloer + achter + rj_h;       // componentzijde van de print
ps    = pc + pcb_t;                  // soldeerzijde van de print
naad  = pc + 0.3;                    // de RJ12-bussen zakken van bovenaf in de open sleuven
binnen = ps + soldeer;               // binnenkant deksel
top   = binnen + dak;
usb_z = pc - usb_hart;
lip   = 3.0;  lip_t = 1.2;           // lip van de bak valt in het deksel
rj_l0 = rj_x[4] - rj_b/2 - rj_vrij;  // linkerrand eerste sleuf
rj_r0 = rj_x[0] + rj_b/2 + rj_vrij;  // rechterrand laatste sleuf
hang  = [[19.94, pcb[1]/2], [59.94, pcb[1]/2]];

module vlak(uit) {                   // printomtrek + speling + uit
    a = speling + uit;
    translate([-a, -a]) offset(1.5 + uit) offset(-1.5 - uit) square([pcb[0] + 2*a, pcb[1] + 2*a]);
}

// klikrandjes op de lip; niet bij de openingen
module klik(r) {
    o = speling + lip_t - 0.15;
    for (p = [[14, pcb[1] + o, 14, 0], [36, pcb[1] + o, 12, 0], [70, pcb[1] + o, 10, 0],
              [-o, 11, 14, 90], [pcb[0] + o, 11, 14, 90]])
        translate([p[0], p[1], naad + 1.6]) rotate([0, 0, p[3]]) rotate([0, 90, 0])
            cylinder(r = r, h = p[2], center = true, $fn = 24);
}

// strook boven de RJ12-poorten: daar heeft de bak geen lip
module voorstrook(ruim = 0)
    translate([rj_l0 + ruim, -10, naad]) cube([rj_r0 - rj_l0 - 2*ruim, 10.2, 20]);

module usb_opening()
    translate([usb_x, pcb[1] + 6, usb_z]) rotate([90, 0, 0]) linear_extrude(6)
        offset(2) square([usb_b - 4, usb_h - 4], center = true);

module onderbak() {
    difference() {
        union() {
            difference() {
                union() {
                    linear_extrude(naad) vlak(wand);
                    difference() {
                        linear_extrude(naad + lip) vlak(lip_t);
                        voorstrook();
                    }
                    klik(0.55);
                }
                translate([0, 0, vloer]) linear_extrude(100) vlak(0);
            }
            // poten, vast aan de zijwand; onder is maar 4 mm vrij naast de buitenste RJ12-bus
            intersection() {
                linear_extrude(pc) vlak(1);
                union() {
                    for (x = [-2, rj_r0]) translate([x, 3.2, 1]) cube([x < 0 ? rj_l0 + 2 : 10, 8, pc]);
                    for (x = [-2, pcb[0] - 5.4]) translate([x, 22.4, 1]) cube([x < 0 ? 7.4 : 10, 10, pc]);
                }
            }
        }
        for (g = gaten) translate([g[0], g[1], pc - 9]) cylinder(d = schroef, h = 20);
        // RJ12-sleuven, open naar boven
        for (x = rj_x) translate([x - rj_b/2 - rj_vrij, -10, pc - rj_h - rj_vrij])
            cube([rj_b + 2*rj_vrij, 10.2, 40]);
        usb_opening();
        // ophanggaten: kop in het midden, hals naar boven en naar beneden
        for (h = hang) translate([h[0], h[1], -1]) linear_extrude(vloer + 2) {
            circle(d = kop_d);
            hull() for (s = [-8, 8]) translate([0, s]) circle(d = hals_d);
        }
        if (updi_open) translate([updi[0] - 5, updi[1] - 3.75, -1]) cube([10, 7.5, vloer + 2]);
    }
}

module schrift(x, y, t, s) translate([x, y, top - 0.4]) rotate([0, 0, tekst_draai]) linear_extrude(1)
    text(t, size = s, halign = "center", valign = "center", font = "Liberation Sans:style=Bold", $fn = 12);

module deksel() {
    difference() {
        union() {
            difference() {
                translate([0, 0, naad]) linear_extrude(top - naad) vlak(wand);
                translate([0, 0, naad - 1]) linear_extrude(binnen - naad + 1) vlak(0);
                difference() {
                    translate([0, 0, naad - 1]) linear_extrude(lip + 1.2) vlak(lip_t + pas);
                    translate([0, 0, -2]) voorstrook(pas);
                }
                klik(0.65);
            }
            // lichtschachten: houden het licht van de leds gescheiden
            for (x = led) translate([x, led_y, ps + 1.2]) cylinder(d = led_d + 2.4, h = binnen - ps - 0.7);
        }
        for (x = led) translate([x, led_y, 0]) cylinder(d = led_d, h = led_vlies > 0 ? top - led_vlies : 100);
        usb_opening();
        for (i = [0:4]) schrift(rj_x[i], 6.2, namen[i], 2.8);
        schrift(pcb[0]/2, 21.5, titel, 4.6);
        // inkeping om het deksel open te wippen
        translate([pcb[0] + speling + wand - 0.8, 20.5, naad - 0.01]) cube([3, 6, 1.2]);
    }
}

// Print met onderdelen (vereenvoudigd), voor beeld en botsingscontrole
module print_() {
    color("navy") difference() {
        translate([0, 0, pc]) cube([pcb[0], pcb[1], pcb_t]);
        for (g = gaten) translate([g[0], g[1], 0]) cylinder(d = 2.6, h = 60);
    }
    color("silver") for (g = gaten) translate([g[0], g[1], ps]) cylinder(d = 4.5, h = 2);     // schroefkoppen
    color("dimgray") for (x = rj_x) translate([x - rj_b/2, rj_y, pc - rj_h]) cube([rj_b, rj_l, rj_h]);
    color("gold") for (x = rj_x, i = [0:5])                                                    // soldeerpunten
        translate([x - 2.7825 + 1.113*i, i % 2 == 0 ? 8.636 : 6.410, ps]) cylinder(d = 1.5, h = 2.5);
    color("dimgray") for (x = rj_x, s = [-1, 1]) translate([x + s*5.9625, 3.866, ps]) cylinder(d = 2, h = 2.5);
    color("silver") translate([usb_x - 4.47, pcb[1] - 6.2, usb_z - 1.65]) cube([8.94, 7.1, 3.3]);   // USB-C
    color("silver") for (s = [-4.32, 4.32]) translate([usb_x + s - 0.5, 24.6, ps]) cube([1, 2.6, 1.5]);
    color("silver") translate([193.82 - 130.917, 19.4, pc - 5.5]) cylinder(d = 4, h = 5.5);    // C1
    color("black") translate([193.82 - 153.277 - 3.5, 118.438 - 98.703 - 3.5, pc - 1.2]) cube([7, 7, 1.2]); // U1
    color("black") translate([updi[0] - 3.8, updi[1] - 2.54, pc - 2.5]) cube([7.6, 5.08, 2.5]);     // J1
    color("gold") for (a = [-1:1], b = [-0.5, 0.5]) translate([updi[0] + 2.54*a - 0.3, updi[1] + 2.54*b - 0.3, pc - 8.6]) cube([0.6, 0.6, 11.6]);
    for (i = [0:4]) color(i == 0 ? "lime" : "deepskyblue") translate([led[i] - 1, led_y - 0.65, ps]) cube([2, 1.3, 0.8]);
}

if (part == "onderbak") onderbak();
else if (part == "deksel") translate([0, pcb[1], top]) rotate([180, 0, 0]) deksel();
else if (part == "print") print_();
else if (part == "open") {
    color("gainsboro") onderbak(); print_();
    translate([0, 0, 28]) color("gainsboro") deksel();
}
// De drie controles horen leeg te zijn: dan raakt niets elkaar.
else if (part == "controle_bak") intersection() { onderbak(); translate([0, 0, 0.01]) print_(); }
else if (part == "controle_deksel") intersection() { deksel(); print_(); }
else if (part == "controle_sluiting") intersection() { onderbak(); translate([0, 0, 0.01]) deksel(); }
else { color("gainsboro") { onderbak(); deksel(); } print_(); }
