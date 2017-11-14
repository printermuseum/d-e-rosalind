use <lib/ISOThreadUM2.scad>
use <lib/nutsnbolts/cyl_head_bolt.scad>
include <general-values.scad>
use <mechanical.scad>
 
//2.15
rod = 10;
bolt = 8;
mtol = 1; //hole tolerance
height = 30;



center = false;


thickness = clamp_thickness;

slab_thickness = 10;

angle_height = y_clamps_angle_height;
slab_height = y_clamps_slab_height;

bolt_min_dist = 22;


//calc

slab_width=max(bolt*4,bolt_min_dist*1.75);
rodt = rod + mtol;
boltt = bolt+mtol;
ifcenter = center ? slab_width/2 : 0;
bolt_Z = angle_height+profilewidth/2; //bolt position on slab

print();

//y_axis_clamp_internal(false);
//y_axis_clamp();

module print(){
    translate([thickness+rodt/2,0,0]) y_axis_clamp_internal(true);
}

module y_axis_clamp(){
    translate([0,bolt_Z,0]) rotate([90,0,0]) y_axis_clamp_internal(false);
}

module y_axis_clamp_internal(print){
    
    
    slab();
    translate([slab_thickness,0,0]) hslab();
        
    
}

module hslab(){
    b_d = bearing_size(idler_bearing)[0];
    b_r = bearing_size(idler_bearing)[0]/2;
    b_h = bearing_size(idler_bearing)[2];
    b_or = bearing_size(idler_bearing)[1];
    w = slab_height/2;
    intersection(){
        difference(){ 
            union(){
                cube([w,minimum_thickness,w]);
                translate([0,slab_width/2-minimum_thickness/2,0]) cube([w,minimum_thickness,w]);
                translate([0,slab_width-minimum_thickness,0]) cube([w,minimum_thickness,w]);
            }
            //screw for bearing axis
             translate([w/2,slab_width,w/2]) rotate([90,0,0]) {
                cylinder(slab_width,b_r,b_r);
                //head and nut space
                cylinder(2.1,b_d,b_d);
                translate([0,0,slab_width]) nutcatch_parallel(str("M",b_d), l=2.1);
            }
        }
         union(){
            translate([w/2,slab_width,w/2]) rotate([90,0,0]) cylinder(slab_width,w/2,w/2);
            cube([w/2,slab_width,w]);
        }
    }
//    #translate([w/2,b_h/2+2*slab_width/3,w/2]) rotate([90,0,0]) bearing(name="627", hq=true);
//    #translate([w/2,b_h/2+slab_width/3,w/2]) rotate([90,0,0]) bearing(name="627", hq=true);
}

module slab(angle=true, slab_height=slab_height, slab_width=slab_width){
    //angle
    if (angle) translate([-profilewidth/3,0,0]) hull(){
        translate([profilewidth/3,0,0]) cube([0.01,slab_width,thickness]);
        translate([0,0,angle_height]) cube([profilewidth/3,slab_width,0.01]);
    }
    
    
    difference(){
        //slab
        translate([0,0,0]) cube([slab_thickness, slab_width, slab_height]);
        //bolts
        translate([0,0,bolt_Z]){
            translate([0,slab_width/4,0]) rotate([0,90,0]) cylinder(d=boltt, h=height);
            translate([0,3*slab_width/4,0]) rotate([0,90,0]) cylinder(d=boltt, h=height);
        }
    }
    //if (print==false) translate([-7,0,0]) bolts();
}


module bolts(){
    translate([25,slab_width/4,slab_height/2]) rotate([0,90,0]) rotate([0,180,0]) hex_bolt(dia=boltt, hi=height);
    translate([25,3*slab_width/4,slab_height/2]) rotate([30,0,0]) rotate([0,90,0]) rotate([0,180,0]) hex_bolt(dia=boltt, hi=height);
}

function y_axis_clamp_thickness() = thickness;
function y_axis_slab_thickness() = slab_thickness;
function y_axis_clamp_size() = [thickness*2+rodt+slab_thickness*2.5,slab_width,slab_height];
function y_axis_clamp_offset() = rod/2+slab_thickness;