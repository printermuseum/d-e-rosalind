use <lib/ISOThreadUM2.scad>
use <lib/nutsnbolts/cyl_head_bolt.scad>
include <general-values.scad>
 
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

//print();

y_axis_clamp_internal(false);
//y_axis_clamp();

module print(){
    translate([thickness+rodt/2,0,0]) y_axis_clamp_internal(true);
}

module y_axis_clamp(){
    translate([0,bolt_Z,0]) rotate([90,0,0]) y_axis_clamp_internal(false);
}

module y_axis_clamp_internal(print){
    
    rod_clamp();
    
    slab();
        
    
}

module slab(angle=true, slab_height=slab_height, slab_width=slab_width){
    //angle
    if (angle) translate([-profilewidth/3-rod/2-slab_thickness,-slab_width+thickness,0]) hull(){
        translate([profilewidth/3,0,0]) cube([0.01,slab_width,thickness]);
        translate([0,0,angle_height]) cube([profilewidth/3,slab_width,0.01]);
    }
    
    
    translate([-slab_thickness-rod/2,center?-slab_width/2:-slab_width+thickness,0]) {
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
}

module rod_clamp(){
        difference(){
        //rod holder
        union() {
            //ears
            translate([rodt/2,-3*thickness/2,0]) cube([thickness*2,thickness,height]);
            translate([rodt/2,1*thickness/2,0]) cube([thickness*2,thickness,height]);
            //circle
            difference(){
                cylinder(d=rodt+thickness*2, h=height );
                cylinder(d=rodt, h=height);
                translate([0,-thickness/2,0]) cube([thickness*2,thickness,height]);
            }
            
            //stiffness triangle
            translate([-thickness/2,0-rodt,0])  cylinder(r=thickness, h=height, $fn=3);
        }
        //screw
        h=(thickness*2+rodt)*2;
        translate([rodt/2+thickness,h/2,height/2]) rotate([90,0,0]) cylinder(d=3+mtol, h=h);
        
        //nut & head traps
        translate([rodt/2+thickness,thickness,height/2]) rotate([90,0,0]) nutcatch_parallel("M3", l=3);
        translate([rodt/2+thickness,-thickness,height/2]) rotate([90,0,0]) cylinder(d=6, h=3);
    }
}

module bolts(){
    translate([25,slab_width/4,slab_height/2]) rotate([0,90,0]) rotate([0,180,0]) hex_bolt(dia=boltt, hi=height);
    translate([25,3*slab_width/4,slab_height/2]) rotate([30,0,0]) rotate([0,90,0]) rotate([0,180,0]) hex_bolt(dia=boltt, hi=height);
}

function y_axis_clamp_thickness() = thickness;
function y_axis_slab_thickness() = slab_thickness;
function y_axis_clamp_size() = [thickness*2+rodt+slab_thickness*2.5,slab_width,slab_height];
function y_axis_clamp_offset() = rod/2+slab_thickness;