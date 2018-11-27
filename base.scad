/**
* Representation of the bottom of the printer along with all electronics
* 
*
*/

include <general-values.scad>
include <lib/functions.scad>

/* Constants */
spacer = profile_width/2;

base();

/**
* The wooden base of the printer with holes wherever needed
*
*/
module base(){
    usb_plug_space = 40;
    difference(){
        wood() cube([external, external, bottom_plate_thickness]);
        frame_bolts();
        psu_bolts();
        translate([profile_width+psu_size[0]+spacer, profile_width+usb_plug_space, 0]) arduino_bolts();
    }
    translate([profile_width+psu_size[0]+spacer+4.5, profile_width+usb_plug_space+2, bottom_plate_thickness]) arduino();
    translate([profile_width*1.5, profile_width*1.5, bottom_plate_thickness]) psu();
}

/**
* A cylinder representing one sheet metal screw that will 
* mount the frame to the base of the printer
*
*/
module frame_bolt(){
    cylinder(d=frame_bolts*1.5, h=bottom_plate_thickness+2e);
}

/**
* Cylinders representing the sheet metal screws that will 
* mount the frame to the base of the printer positioned
* at the four corners of the base
*
*/
module frame_bolts(){
    translate([0, 0, -e]) {
        translate([profile_width/2, profile_width/2, 0]) frame_bolt();
        translate([external-profile_width/2, external-profile_width/2, 0]) frame_bolt();

        translate([external-profile_width/2, profile_width/2, 0]) frame_bolt();
        translate([profile_width/2, external-profile_width/2, 0]) frame_bolt();
    }
}

/**
* Cylinders representing the 4 bolts that mount the psu to the 
* wooden floor of the printer
*
*/
module psu_bolts(){
    module psu_bolt(){cylinder(d=psu_bolts, h=bottom_plate_thickness+2e);}
    translate([profile_width*1.5, profile_width*1.5, -e]) psu_bolt();
    translate([profile_width*1.5 + psu_screw_distance[0], profile_width*1.5, -e]) psu_bolt();
    translate([profile_width*1.5, profile_width*1.5 + psu_screw_distance[1], -e]) psu_bolt();
    translate([profile_width*1.5 + psu_screw_distance[0], profile_width*1.5 + psu_screw_distance[1], -e]) psu_bolt();
}

/**
* Arduino mounting holes
*
*/
module arduino_bolts(){
    translate([7.3,18.2,-e]) cylinder(h=bottom_plate_thickness+2e, d=3);  
    translate([56,16.7,-e]) cylinder(h=bottom_plate_thickness+2e, d=3); 
    translate([7.3,93.6,-e]) cylinder(h=bottom_plate_thickness+2e, d=3); 
    translate([56,101,-e]) cylinder(h=bottom_plate_thickness+2e, d=3);  
}

/**
* Show the arduino mega and ramps
* Arduino stl: https://www.thingiverse.com/thing:34174/files (CC-BY-SA)
*
*/
module arduino(){
    translate([13.1,55,0]) rotate(90) import("lib/RAMPS1_4_decimated.stl");
}

module psu(){
    vitamin() cube(psu_size);
}