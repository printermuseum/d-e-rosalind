/**
* This is a hacky camera mount that fits rosalind #1.
* and a raspberry pi camera.
* It should fit Rosalind#2 with minor modifications.
*
*/

thickness = 4;
e = 0.01;
2e = 2*e;
d = 3;
$fn=32;
bed_assy_t = 17;
bed_profile = 20;

translate([0,-bed_profile-bed_assy_t,0]) difference(){
    cube([25,24+bed_assy_t,thickness]);
    translate([2,2,-e]) cylinder(d=3, h=2*thickness);
    translate([23,2,-e]) cylinder(d=3, h=2*thickness);
    translate([23,14.5,-e]) cylinder(d=3, h=2*thickness);
    translate([2,14.5,-e]) cylinder(d=3, h=2*thickness);
}
difference(){
    cube([25, bed_profile, 13]);
    translate([25/2, bed_profile/2, -e]) cylinder(d=5, h=13+2e);
}