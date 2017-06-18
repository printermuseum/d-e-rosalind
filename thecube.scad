include <Fractional_T-Slot_20x_mm_OpenSCAD_Library/T-Slot.scad>
use <alu-profile-40.scad>
use <angle-fastener.scad>
use <x-axis-clamp.scad>
use <z-axis-clamp.scad>
include <lib/PRZutility.scad>
use <lib/utl.NEMA.scad>
use <bed.scad>
use <XY-motor-mount.scad>

include <general-values.scad>

internal = external-profilewidth*2;


half_nema = nema17_size(nema_length)[0]/2;
translate([external/2-half_nema,half_nema+profilewidth,nema_length]) {
    nema17();
    translate([0,0,nema_shaft]) cylinder(d=leadscrew[0], h=leadscrew[2]);
}

translate([0,0,external/2]){
    //Z
    AluProfile40(external);
    translate([0,external-profilewidth,0]) AluProfile40(external);
    translate([external-profilewidth,external-profilewidth,0]) AluProfile40(external);
    translate([external-profilewidth,0,0]) AluProfile40(external);
}

translate([(external)/2,0,external]) rotate([0,90,0]){
    //X
    XYframe();
}
XYangles();

translate([(external),(external)/2,external]) rotate([0,90,90]){
    //Y
    XYframe();
}

translate([0,0,external-profilewidth]){
    XYangles();
}
//2020Profile(100);
//
//translate([0,260,30]) rotate([0,-90,180]) cube([130,240,70]);
//


//Y axis clamps

use <y-axis-clamp.scad>

YClampOffset = (max(nema_length+1/3*profilewidth+x_axis_clamp_height()/2+10,profilewidth+smallAngleFastenerHeight));
2YaxisClamps();
translate([external-profilewidth,0,0]) rotate([0,0,180]) translate([-profilewidth,-external,0]) 2YaxisClamps(0);

//Y rods
use <mechanical.scad>
translate([profilewidth,profilewidth,external-YClampOffset]){
    translate([y_axis_clamp_offset(), 0, 0]) rotate([-90,0,0]) cylinder(d=10, h=430);
    translate([internal-y_axis_clamp_offset(), 0, 0]) rotate([-90,0,0]) cylinder(d=Yrods, h=430);
    //x-axis clamp    
    translate([y_axis_clamp_offset(), profilewidth+xcarriageposition, 0]) {
        x_axis_clamp(side="left");
        rotate([-90,0,0]) LM10LUU();
    }
    translate([internal-y_axis_clamp_offset(), profilewidth+xcarriageposition, 0]) {
        mirror([1,0,0]) x_axis_clamp(side="right");
        rotate([-90,0,0]) LM10LUU();
    }
    
    
}

//motors

//translate([profilewidth*1.5+bigAngleFastenerThickness,internal+profilewidth/2-bigAngleFastenerThickness,internal+2*profilewidth/3]) rotate([0,180,0]) nema17(nema_length);

translate([3*profilewidth/4,internal+profilewidth/2-bigAngleFastenerThickness,internal-y_axis_clamp_offset()-y_axis_clamp_size()[2]]) rotate([0,0,0]) {
        nema17(nema_length);
        translate([0,0,8.5]) cylinder(d=12, h=10);
        rotate(90) XY_motor_mount();
    }

//z axes
zclamps();


//LM8LUU


//acrylic and angles
translate([profilewidth,acrylic_position,internal]) rotate([0,0,0]) mirror() AngleFastener([3,profilewidth-acrylic_position,20],profilewidth/4,8,4, stiffeners = 2);

z_home = external-YClampOffset-x_carriage_rod_distance/2;

translate([external/2,external/2,z_home-zposition]) bed();


//translate([profilewidth+y_axis_clamp_offset(), profilewidth+xcarriageposition, external - profilewidth/2-YClampOffset]) x_axis_clamp();
//translate([external-YClampOffset, profilewidth+xcarriageposition, external - profilewidth/2]) rotate([0,0,0]) x_axis_clamp();
module zclamps(){
    zclampz = profilewidth/2-z_axis_clamp_size()[2]/2;
    translate([0,0,zclampz]) zclampslevel(true);
    translate([0,0,zclampz+internal+profilewidth]) zclampslevel();
}

module zclampslevel(rods=false){
    translate([external/2,0,0]){
        zclampsaxis(rods);
        translate([0,external,0]) mirror([0,1,0]){
           zclampsaxis(rods); 
        }
    }
}

module zclampsaxis(rods=false){
    zclamp(rods);
    mirror() zclamp(rods);
}

module zclamp(rod=false){
    zclampx = profilewidth+z_axis_clamp_x_mountpoint_offset();
    translate([-bed_x_clamps_offset(),zclampx,0]) rotate([0,0,90]) {
        z_axis_clamp();
        if (rod) cylinder(d=Zrods, h=external-profilewidth/2);
    }
}

module XYframe(){
    AluProfile40(external-2*profilewidth);
    translate([0,external-profilewidth,0]) AluProfile40(external-2*profilewidth);
    translate([external-profilewidth,external-profilewidth,0]) AluProfile40(external-2*profilewidth);
    translate([external-profilewidth,0,0]) AluProfile40(external-2*profilewidth);
    
    //angles
    // rotate([0,90,0]) translate([external/2-profilewidth,profilewidth,0]) AngleFastener([2.5,50,36],33,8);
    
}



module XYangles(){
    rotate([0,0,-90]) translate([-profilewidth,profilewidth,0]) AngleFastener([2.5,50,36],33,8);
    rotate([0,0,90]) translate([external-profilewidth,profilewidth-external,0]) AngleFastener([2.5,50,36],33,8);
    rotate([0,0,180]) translate([-profilewidth,profilewidth-external,0]) AngleFastener([2.5,50,36],33,8);
    rotate([0,0,0]) translate([external-profilewidth,profilewidth,0]) AngleFastener([2.5,50,36],33,8);
}
    

module YAxisClampP(rotY=0,rotZ){
    translate([profilewidth+y_axis_clamp_offset(),profilewidth/2,external-YClampOffset]) rotate([0,rotY,0]) rotate(rotZ) y_axis_clamp();
}

module 2YaxisClamps(rotY){
    YAxisClampP(rotY, rotZ=0);
    translate([0,external,0]) mirrory() YAxisClampP(rotY, rotZ=0);  
}

