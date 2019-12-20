/**
* Assembly for mounting an e3d v6 on the Rosalind
* in bowden configuration
*
*/
include <../general-values.scad>
use <../lib/mendel90/vitamins/e3d_hot_end.scad>
use <x-carriage.scad>
use <../lib/nutsnbolts/cyl_head_bolt.scad>
include <../lib/mendel90/conf/config.scad>

/* Constants */

length = 55;
height = 60;
// how much further up should the mounting panel begin
// compared to the x-carriage
crop_bottom = 10;

clamp_thickness = 15.375;
clamp_length = 25.625;
clamp_width = 14.350;

screw_l = 50;
cap_l = 40.7;
cap_w = 31;
cap_h = 5.5;

nozzle_fan_size = 40;
nozzle_fan_thickness = 10;

z_position = 39;

/* Calculated Values */

min_length = x_carriage_size()[0]/2+2*modular_x_bolt;
min_height = x_carriage_size()[2]/3+3*modular_x_bolt;

if (length<min_length) echo("<font color=red>WARNING: extruder length smaller than positioning spheres distance</font>");
if (height<min_height) echo("<font color=red>WARNING: extruder height smaller than positioning spheres distance</font>");

l = max(min_length, length);
h = max(min_height, height);
w = minimum_thickness*2;

/* Print or Preview */

// bowden_extruder(dual=false);
// translate([0,-x_carriage_size()[1]/2,0]) rotate(180) x_carriage();
print(false);

// translate([0,0,-57]) cube(7); // this helps measure `extruder_offset`


/**
* Lay out the e3d v6 bowden mount for printing
*
* @param dual bool Whether the mount should fit one
*                  or two e3d v6's 
*/
module print(dual=true){
    translate([(dual?-l:0),-60,w]) rotate([-90,0,0]) slab(dual);
    translate([0, -w+20, -z_position+cap_h/2]) connector();
    //translate([cap_l/2+30, -w-40, cap_w*2-1.4-6]) 
    translate([0,-cap_w, cap_l/2]) rotate([0,90,90]) funnel();
}

/**
* Preview module for the bowden extruder.
* Shows the extruder assembled on the mount
* in single or dual configuration
*
* @param dual bool Whether to preview the single 
*                  or the dual configuration
*/
module bowden_extruder(dual=false){
    translate([0,0,-x_carriage_size()[2]/2+crop_bottom]) {
        slab(dual);
        single();
        if (dual){
            translate([l,0,0]){
                mirror() single();
            }
        }
    }
}

/**
* Preview a single e3d extruder
*
*/
module single(){
    z_offset = z_position+2.7;
    connector();
    %translate([0,w+clamp_thickness,z_offset]) rotate([0,0,180]) e3d_hot_end([e3d,   "HEE3DCLNB: E3D clone aliexpress",66,  6.8, 16,    46, "lightgrey", 12,    5.6,  15, [1, 5,  -4.5], 14.5, 21]);
    funnel();
    color("DarkGrey") translate([cap_l/2,cap_w+nozzle_fan_thickness,z_offset-nozzle_fan_size]) rotate([0,180,0]) rotate([-90,0,0]) import("../lib/40mm_Blower_Fan.stl");
}

/**
* The funnel of the nozzle cooling fan
* was too hard to create in OpenCSG so
* I modelled it in blender. Here the 
* stl file is imported and previewed
*
*/
module funnel(){
    difference(){
        union(){
            // vertical slab that mounts the nozzle fan
            translate([-cap_l/2,w+cap_w,z_position-nozzle_fan_size+cap_h/2]) cube([cap_l,2,nozzle_fan_size]);
            translate([0, cap_w*1.5-1.5, 1.8]) import("../lib/blower_fan_funnel.stl");
            translate([0,w+cap_w/2,z_position-cap_h/2]) {
                difference(){
                    // horizontal slab that clamps the heatsink
                    translate([ cap_l/2, cap_w/2, e]) rotate([0,0,180]) cube([cap_l,cap_w/2,cap_h]);
                    cylinder(d=12+ctol, h=30);
                    
                }
            }
        }
        screw(); mirror([1,0,0]) screw();
        screwcaps(); mirror([1,0,0]) screwcaps();
    }   
    module screwcaps() {
        c = 7;
        translate([9.75-c/2,screw_l-e,z_position-c/2]) cube([c,screw_l-cap_w,c]);
    }
}

/**
* This is the horizontal slab that clamps the extruder in place
* (The "back" part, the one without the funnel)
*
* @param tol float This part is also used for subtraction to create 
*                  a slot for the actual part to fit in. For an easy
*                  fit the slot needs to be a little bit bigger. The
*                  tolerance argument allows just that.
*/
module connector(tol=0){
    difference(){
        translate([-cap_l/2-tol/2, w-3-tol/2, z_position-cap_h/2-tol/2]) cube([cap_l+tol, cap_w/2+3+tol, cap_h+tol]);
        screw(); mirror([1,0,0]) screw();
        translate([0,w+cap_w/2,z_position-cap_h/2-e]) cylinder(d=12+ctol, h=30);
    }
}

/**
* The main mounting slab, with a hole for the single mounting block
* and positioning spheres
*
* @param dual bool Whether this slab will accomodate one or two extruders 
*
*/
module slab(dual){
    x_offset = dual?l/2:0;
    bolt_z = x_carriage_size()[2]/2-crop_bottom;
    difference(){
        union(){
            translate([-l/2,0,0]) cube([l+(dual?l:0),w,h]);
            translate([x_offset,0,bolt_z]) positioning_spheres(tolerance=-0.6);
        }
        //single bolt
        translate([x_offset,-e,bolt_z]) rotate([-90,0,0]) cylinder(d=modular_x_bolt+mtol, h=30+2e);
        //single bolt nut
        translate([x_offset,w-minimum_thickness+e,bolt_z]) rotate([90,0,0]) nutcatch_parallel(str("M",modular_x_bolt), l=minimum_thickness);
        //small nutcatches
        nutcatch(); mirror([1,0,0]) nutcatch();
        screw(); mirror([1,0,0]) screw();
        connector(0.5);
        if (dual){
            translate([l,0,0]){
                nutcatch(); mirror([1,0,0]) nutcatch();
                screw(); mirror([1,0,0]) screw();
                connector(0.5);
            }
        }
    }
}

/**
* Positioned nutcatch. Convenience module
*
*/
module nutcatch(){translate([9.75,-e-4,z_position]) rotate([90,0,0]) nutcatch_parallel("M3", l=7.5);}

/**
* Positioned screw. Convenience module
*
*/
module screw()  translate([9.75,0,z_position]) rotate([-90,0,0]) cylinder(d=4, h=screw_l);

/**
* Linear extrusion of a chamfered cube. Unused.
*
*/
module chamfer(){
    a=clamp_length/2;
    d=(cap_l-clamp_length)/2;
    linear_extrude(cap_h*2) polygon(points=[[a,0-e],[a+d+e,0-e],[a+d,cap_w/2]]);
}