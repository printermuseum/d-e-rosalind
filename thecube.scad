include <Fractional_T-Slot_20x_mm_OpenSCAD_Library/T-Slot.scad>
use <alu-profile-40.scad>
use <angle-fastener.scad>
use <x-axis-clamp.scad>
include <lib/PRZutility.scad>

include <general-values.scad>

internal = external-profilewidth*2;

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

translate([0,260,30]) rotate([0,-90,180]) cube([130,240,70]);
translate([external/2-150,50,50]) rotate([0,0,0]) cube([300,300,10]);

l = external-2*(45+5);
translate([bed/2+(external-bed)/2,25+5,50]) rotate([0,90,0]) 2020Profile(bed+50);
translate([bed/2+(external-bed)/2,l+40+5,50]) rotate([0,90,0]) 2020Profile(bed+50);


translate([(external-bed)/2+10,l/2+45-profilewidth/2+5,50]) rotate([0,90,90]) 2020Profile(l);
translate([(external-bed)/2+bed-10,l/2+45-profilewidth/2+5,50]) rotate([0,90,90]) 2020Profile(l);


//Y axis clamps

use <y-axis-clamp.scad>

YClampOffset = (profilewidth+smallAngleFastenerHeight);
2YaxisClamps();
translate([external-profilewidth,0,0]) rotate([0,0,180]) translate([-profilewidth,-external,0]) 2YaxisClamps(0);

//Y rods
use <mechanical.scad>
translate([profilewidth,profilewidth,external-YClampOffset]){
    translate([y_axis_clamp_offset(), 0, 0]) rotate([-90,0,0]) cylinder(d=10, h=430);
    translate([internal-y_axis_clamp_offset(), 0, 0]) rotate([-90,0,0]) cylinder(d=10, h=430);
        
    translate([y_axis_clamp_offset(), profilewidth+xcarriageposition, 0]) rotate([-90,0,0]) LM10LUU();
    translate([internal-y_axis_clamp_offset(), profilewidth+xcarriageposition, 0]) rotate([-90,0,0]) LM10LUU();
}

//LM8LUU


//x-axis

//translate([YClampOffset, profilewidth+xcarriageposition, external - profilewidth/2]) x_axis_clamp();
//translate([external-YClampOffset, profilewidth+xcarriageposition, external - profilewidth/2]) rotate([0,0,0]) x_axis_clamp();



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
    translate([profilewidth+y_axis_clamp_offset(),profilewidth/2,external-profilewidth-smallAngleFastenerHeight]) rotate([0,rotY,0]) rotate(rotZ) y_axis_clamp();
}

module 2YaxisClamps(rotY){
    YAxisClampP(rotY, rotZ=0);
    translate([0,external,0]) mirrory() YAxisClampP(rotY, rotZ=0);  
}

