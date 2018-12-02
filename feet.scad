/**
* Plastic feet for the printer to stand on. Required unless
* you use countersunk bolts to fasten electronics on the base.
*
*/
include <general-values.scad>

/* Print and preview */

foot();

module foot(){
    height = profile_width/3;
    translate([profile_width/2,profile_width/2,0]) rotate([180,0,0]) difference(){
        cylinder(d=profile_width, h=height); 
        translate([0,0,height-frame_bolts]) cylinder(d=profile_width/2, h=height); 
        translate([0,0,-e]) cylinder(d=frame_bolts+0.5, h=10+2e); 
    }
}