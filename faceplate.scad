cube([100,40,2]);
color("white") translate([10,10,2]) {
    linear_extrude(height = 2) text("rosalind",font = "OpenGost Type A TT:style=Regular", size=14, center=true);
    translate([50,0,0]) linear_extrude(height = 2)  text("v1.0",font = "OpenGost Type A TT:style=Regular", size=8, center=true);
}