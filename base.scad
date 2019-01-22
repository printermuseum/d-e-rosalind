/**
* Representation of the bottom of the printer along with all electronics
* 
*
*/

include <general-values.scad>
include <lib/functions.scad>
include <lib/utl.NEMA.scad>
use <z-axis-clamp.scad>
use <angle-fastener.scad>

/* Constants */
spacer = profile_width/2;
$fn = 64;

/* Print or Preview */

// base();
holes_plan();

/* Calculated Values */
psu_screw_diff = [12, -frame_angle_fastener_side, -e-base_plate_thickness*2];
_psu_screw_distance = psu_type=="ATX"?psu_size - psu_screw_diff:psu_screw_distance;

/**
* Show the base without electronics and vitamis so that 
* it can be exported to dxf and 2D printed
* The resulting paper can be used as a guide to drill the
* holes on a piece of plywood
*
*/
module holes_plan(){
    projection() difference(){
        base(solo = false);
        translate([profile_width,profile_width,0]) cube([150,1,10]);
    }
}

/**
* The wooden base of the printer with holes wherever needed
*
*/
module base(solo = false){
    usb_plug_space = 40;
    arduino_position = [profile_width+psu_size[0]+spacer+4.5, profile_width+usb_plug_space+nema17_size()[0]+2];
    psu_position = [profile_width, max(profile_width*1.5, nema17_size()[1], z_axis_clamp_size()[0]) + frame_angle_fastener_side, base_plate_thickness];
    difference(){
        wood() cube([external, external, base_plate_thickness]);
        frame_bolts();
        translate(psu_position) psu_bolts();
        translate(arduino_position+[-5,-2.5,0]) arduino_bolts();
        translate([external/2,nema17_size()[0]/2+profile_width,base_plate_thickness+2e]) nema_holes( nema17_holes()[0]+mtol, nema17_holes()[1]+mtol,nema_length*2);
    }
    if (!solo){
        translate(arduino_position+[0, 0, base_plate_thickness]) arduino();
        translate(psu_position) {
            psu();
            atx_psu_mount();
        }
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
    // if the psu is a computer power supply then it doesn't 
    // have screw holes on the bottom so we will mount it using
    // printed angles. Thus the screws will be outside the boundary
    // of the PSU
    module psu_bolt(){cylinder(d=psu_bolts, h=base_plate_thickness+2e);}
    translate(psu_screw_diff/2) {
        psu_bolt();
        translate([_psu_screw_distance[0], 0, 0]) psu_bolt();
        translate([0, _psu_screw_distance[1], 0]) psu_bolt();
        translate([_psu_screw_distance[0], _psu_screw_distance[1], 0]) psu_bolt();
    }
}

/**
* Angle fasteners to mount an atx psu to the 
* wooden floor of the printer
*
* @param  
*
* @return  
*/
module atx_psu_mount(){
    a = -profile_width/2+6;
    translate([a,0,0]) rotate(90) atx_psu_angle();
    translate([a+_psu_screw_distance[0], 0, 0]) rotate(90) atx_psu_angle();
    translate([a+profile_width, _psu_screw_distance[1]-frame_angle_fastener_side, 0]) rotate([0,-90,0]) rotate(-90) frame_angle();
    translate([a+profile_width+_psu_screw_distance[0], _psu_screw_distance[1]-frame_angle_fastener_side, 0]) rotate([0,-90,0]) rotate(-90) frame_angle();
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