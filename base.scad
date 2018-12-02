/**
* Representation of the bottom of the printer along with all electronics
* 
*
*/

include <general-values.scad>
include <lib/functions.scad>
include <lib/utl.NEMA.scad>

/* Constants */
spacer = profile_width/2;
$fn = 64;

/* Print or Preview */

// base();
holes_plan();

/**
* Show the base without electronics and vitamis so that 
* it can be exported to dxf and 2D printed
* The resulting paper can be used as a guide to drill the
* holes on a piece of plywood
*
*/
module holes_plan(){
    projection() base(solo = true);
}

/**
* The wooden base of the printer with holes wherever needed
*
*/
module base(solo = false){
    usb_plug_space = 40;
    arduino_position = [profile_width+psu_size[0]+spacer+4.5, profile_width+usb_plug_space+nema17_size()[0]+2];
    psu_screw_edge_distance = (psu_size - psu_screw_distance)/2;
    difference(){
        wood() cube([external, external, base_plate_thickness]);
        frame_bolts();
        translate([profile_width*1.5 + psu_screw_edge_distance[0], profile_width*1.5 + psu_screw_edge_distance[1], -e]) psu_bolts();
        translate(arduino_position+[-5,-2.5,0]) arduino_bolts();
        translate([external/2,nema17_size()[0]/2+profile_width,base_plate_thickness+2e]) nema_holes( nema17_holes()[0]+mtol, nema17_holes()[1]+mtol,nema_length*2);
    }
    if (!solo){
        translate(arduino_position+[0, 0, base_plate_thickness]) arduino();
        translate([profile_width*1.5, profile_width*1.5, base_plate_thickness]) psu();
        translate([external/2,nema17_size()[0]/2+profile_width,base_plate_thickness+2e+nema_length]) nema17(nema_length);
    }
}

/**
* A cylinder representing one sheet metal screw that will 
* mount the frame to the base of the printer
*
*/
module frame_bolt(){
    cylinder(d=frame_bolts*1.5, h=base_plate_thickness+2e);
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
    module psu_bolt(){cylinder(d=psu_bolts, h=base_plate_thickness+2e);}
    translate([0, 0, 0]) psu_bolt();
    translate([psu_screw_distance[0], 0, 0]) psu_bolt();
    translate([0, psu_screw_distance[1], 0]) psu_bolt();
    translate([psu_screw_distance[0], psu_screw_distance[1], 0]) psu_bolt();
}

/**
* Arduino mounting holes
*
*/
module arduino_bolts(){
    translate([7.3,18.2,-e]) cylinder(h=base_plate_thickness+2e, d=3);  
    translate([56,16.7,-e]) cylinder(h=base_plate_thickness+2e, d=3); 
    translate([7.3,93.6,-e]) cylinder(h=base_plate_thickness+2e, d=3); 
    translate([56,101,-e]) cylinder(h=base_plate_thickness+2e, d=3);  
}

/**
* Show the arduino mega and ramps 
* Arduino stl: https://www.thingiverse.com/thing:34174/files (CC-BY-SA)
*
*/
module arduino(){
    translate([13.1,55,10]) rotate(90) import("lib/RAMPS1_4_decimated.stl");
}

/**
* Show a cube representing the power supply unit
* (WIP)
* Arduino stl: https://www.thingiverse.com/thing:34174/files (CC-BY-SA)
*
*/
module psu(){
    vitamin() cube(psu_size);
}