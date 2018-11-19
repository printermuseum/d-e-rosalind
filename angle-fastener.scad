/**
* Angles that mount the frame together. Can be
* replaced with off the shelf metal fasteners
*
*/

use <lib/angle-fastener.scad>
include <general-values.scad>

/* Print or Preview */

print_frame_angles();

/* Modules */

/**
* Convenience module for a single angle with all it's parameters for the 
* particlular frame
*
*/
module frame_angle() {
    l = frame_angle_fastener_side;
    angle_fastener([2.5,l,profile_width],l,frame_bolts,stiffeners=1);
}

/**
* Lay out enough frame angles for one printer, for printing
* Big printers (>400mm) need 28 angles, small ones 26
* We are printing 30 because simplicity
*
*/
module print_frame_angles(){
    for (i= [0:4]){
        translate([frame_angle_fastener_side*1.1*i,0,0]) for (i= [0:5]){
            translate([0,profile_width*1.1*i,0]) rotate([90,0,0]) frame_angle();
        }
    }
}