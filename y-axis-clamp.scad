use <lib/ISOThreadUM2.scad>
use <lib/nutsnbolts/cyl_head_bolt.scad>
include <general-values.scad>
 
//2.15
rod = 10;
bolt = 8;
mtol = 1; //hole tolerance
height = 10;

center = false;
bolt_offset = -rod/2-2*mtol; //bolt position on slab

thickness = 6;

slab_thickness = profilewidth;

bolt_min_dist = 22;


//calc

fastener_width=max(bolt*4,bolt_min_dist*1.75);
rodt = rod + mtol;
boltt = bolt+mtol;
ifcenter = center ? fastener_width/2 : 0;

//print();

y_axis_clamp_internal(false);

module print(){
    translate([thickness+rodt/2,0,0]) y_axis_clamp_internal(true);
}

module y_axis_clamp(){
    translate([bolt/2,height,0]) rotate([90,0,0]) y_axis_clamp_internal(false);
}

module y_axis_clamp_internal(print){
    difference(){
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
        }
    //screw
    h=(thickness*2+rodt)*2;
    translate([rodt/2+thickness,h/2,height/2]) rotate([90,0,0]) cylinder(d=3, h=h);
    
    //nut & head traps
    translate([rodt/2+thickness,thickness,height/2]) rotate([90,0,0]) nutcatch_parallel("M3", l=3);
    translate([rodt/2+thickness,-thickness,height/2]) rotate([90,0,0]) cylinder(d=6, h=3);
    }
    
    
    
    translate([-slab_thickness-rodt/2-mtol,center?-fastener_width/2:-fastener_width+thickness,height]) rotate([0,90,0]) {
        difference(){
            //slab
            translate([0,0,0]) cube([height, fastener_width, slab_thickness]);
            //bolts
            translate([0,fastener_width/4,slab_thickness/2+bolt_offset]) rotate([0,90,0]) cylinder(d=boltt, h=height);
            translate([0,3*fastener_width/4,slab_thickness/2+bolt_offset]) rotate([0,90,0]) cylinder(d=boltt, h=height);
        }
        //if (print==false) translate([-7,0,0]) bolts();
    }
        
    
}

module bolts(){
    translate([25,fastener_width/4,slab_thickness/2]) rotate([0,90,0]) rotate([0,180,0]) hex_bolt(dia=boltt, hi=height);
    translate([25,3*fastener_width/4,slab_thickness/2]) rotate([30,0,0]) rotate([0,90,0]) rotate([0,180,0]) hex_bolt(dia=boltt, hi=height);
}

function y_axis_clamp_thickness() = thickness;