include <Fractional_T-Slot_20x_mm_OpenSCAD_Library/T-Slot.scad>
use <alu-profile-40.scad>
use <angle-fastener.scad>
use <x-axis-clamp.scad>
use <z-axis-clamp-and-leadscrew-pillow-block.scad>
include <lib/PRZutility.scad>
use <lib/utl.NEMA.scad>
use <bed.scad>
use <XY-motor-mount.scad>
use <x-carriage.scad>
use <y-axis-clamp.scad>
use <mechanical.scad>
include <calculated-values.scad>
include <general-values.scad>
use <compact_direct_drive_extruder.scad>

internal = external-profilewidth*2;
internalZ = externalZ-profilewidth*2;

positionY = 200;
positionX = 100;
zposition = 0;

echo (str("Z Home: ",z_home));

half_nema = nema17_size(nema_length)[0]/2;

// Z motor
module Zmotor() {
    
        translate([0,0,nema_length]) nema17(height=nema_length);
        translate([0,0,nema_length+nema_shaft/2]) coupler();
        rotate(90) translate([0,0,externalZ-profilewidth/2-z_axis_clamp_size()[2]/2]) z_axis_screw_clamp();
        color("Gainsboro") translate([0,0,nema_length+nema_shaft]) cylinder(d=leadscrew[0], h=leadscrew[2]);
}

translate([external/2,half_nema+profilewidth,0]) Zmotor();
translate([external/2,-half_nema+profilewidth+internal,0]) mirror([0,1,0]) Zmotor();





//2020Profile(100);
//
//translate([0,260,30]) rotate([0,-90,180]) cube([130,240,70]);
//

frame();
//Y axis clamps
y_axis_clamps();

//z axes
zclamps();

//x-carriage
x_carriage_positioned();
acrylic_and_angles();
motors();
bed_positioned();

extruder_motor_x = profilewidth+compact_extruder_mount_plate_length()/2+FrameAngleFastenerLength;
extruder_motor_y = profilewidth;
extruder_motor_z = external-profilewidth-nema17_size()[0];

translate([extruder_motor_x, extruder_motor_y, extruder_motor_z]) rotate([-90,0,0]) rotate(90) compact_extruder(true, true);

translate([external-extruder_motor_x, extruder_motor_y, extruder_motor_z]) mirror([1,0,0]) rotate([-90,0,0]) rotate(90)  compact_extruder(true, true);

module frame(){
    translate([0,0,externalZ/2]){
        //Z
        AluProfile40(externalZ);
        translate([0,external-profilewidth,0]) AluProfile40(externalZ);
        translate([external-profilewidth,external-profilewidth,0]) AluProfile40(externalZ);
        translate([external-profilewidth,0,0]) AluProfile40(externalZ);
    }
    translate([(external)/2,0,externalZ]) rotate([0,90,0]){
        //X
        XYframe();
    }
    XYangles();
    translate([(external),(external)/2,externalZ]) rotate([0,90,90]){
        //Y
        XYframe();
    }
    translate([0,0,externalZ-profilewidth]){
        XYangles();
    }
}


module y_axis_clamps(){
    2YaxisClamps(endstop=true);
    translate([external,0,0]) mirror([1,0,0]) 2YaxisClamps(0);

    //Y rods

    translate([profilewidth,profilewidth,external-YClampOffset]){
        translate([y_axis_clamp_offset(), 0, 0]) rotate([-90,0,0]) cylinder(d=10, h=430);
        translate([internal-y_axis_clamp_offset(), 0, 0]) rotate([-90,0,0]) cylinder(d=Yrods, h=430);
        //x-axis clamp    
        translate([y_axis_clamp_offset(), positionY+y_min(), 0]) {
            x_axis_clamp(side="left");
            translate([0,-x_axis_clamp_y_offset(),0]) rotate([-90,0,0]) LM10LUU();
        }
        translate([internal-y_axis_clamp_offset(), positionY+y_min(), 0]) {
            mirror([1,0,0]) x_axis_clamp(side="right");
            translate([0,-x_axis_clamp_y_offset(),0]) rotate([-90,0,0]) LM10LUU();
        }
    }
}

//motors

module motors(){ //translate([profilewidth*1.5+bigAngleFastenerThickness,internal+profilewidth/2-bigAngleFastenerThickness,internal+2*profilewidth/3]) rotate([0,180,0]) nema17(height=nema_length);
    translate([0,0,0]) XYmotor();
    translate([external,0,-minimum_thickness-2]) mirror() XYmotor();
}



//LM8LUU


//acrylic and angles
module acrylic_and_angles(){
    translate([profilewidth,acrylic_position,internal]) rotate([0,0,0]) mirror() AngleFastener([3,profilewidth-acrylic_position,20],profilewidth/4,8,4, stiffeners = 2);
}


module bed_positioned(){
    translate([external/2,external/2,z_home-zposition]) bed();
}

//translate([profilewidth+y_axis_clamp_offset(), profilewidth+positionY, external - profilewidth/2-YClampOffset]) x_axis_clamp();
//translate([external-YClampOffset, profilewidth+positionY, external - profilewidth/2]) rotate([0,0,0]) x_axis_clamp();


module x_carriage_positioned(){
    translate([profilewidth+y_axis_clamp_offset()+positionX, profilewidth+positionY+y_min(), external -YClampOffset]) x_carriage(rails=false);
}

module XYmotor(){
    translate([3*profilewidth/4,internal+profilewidth/2-bigAngleFastenerThickness,external-smallAngleFastenerHeight-profilewidth-y_axis_clamp_size()[2]-minimum_thickness]) rotate([0,0,0]) {
            nema17(height=nema_length);
            translate([0,0,teeth_offset-2]) cylinder(d=idler_diameter, h=10);
            rotate(90) XY_motor_mount();
            %translate([idler_diameter/2,-positionY,teeth_offset]) cube([belt_thickness,positionY,belt_width]);
            %translate([-idler_diameter/2,half_nema-internal,teeth_offset]) cube([belt_thickness,internal-half_nema,belt_width]);
        %rotate(90) translate([half_nema-internal,half_nema-internal,teeth_offset]) cube([belt_thickness,internal-half_nema,belt_width]);
//            cube(30);
        }
}

module zclamps(){
    zclampz = profilewidth/2-z_axis_clamp_size()[2]/2;
    translate([0,0,zclampz]) zclampslevel(true);
    translate([0,0,zclampz+internalZ+profilewidth+z_axis_clamp_size()[2]]) mirror([0,0,1]) zclampslevel(endstop=true);
}

module zclampslevel(rods=false, endstop=false){
    translate([external/2,0,0]){
        zclampsaxis(rods);
        translate([0,external,0]) mirror([0,1,0]){
           zclampsaxis(rods,endstop); 
        }
    }
}

module zclampsaxis(rods=false, endstop=false){
    zclamp(rods, endstop);
    mirror() zclamp(rods);
}

module zclamp(rod=false, endstop=false){
    zclampx = profilewidth+z_axis_clamp_x_mountpoint_offset();
    translate([-bed_x_clamps_offset(),zclampx,0]) rotate([0,0,90]) {
        z_axis_clamp(endstop);
        if (rod) color("silver") cylinder(d=Zrods, h=externalZ-profilewidth/2);
    }
}

module XYframe(){
    AluProfile40(external-2*profilewidth);
    translate([0,external-profilewidth,0]) AluProfile40(external-2*profilewidth);
    translate([externalZ-profilewidth,external-profilewidth,0]) AluProfile40(external-2*profilewidth);
    translate([externalZ-profilewidth,0,0]) AluProfile40(external-2*profilewidth);
    
    //angles
    // rotate([0,90,0]) translate([external/2-profilewidth,profilewidth,0]) AngleFastener([2.5,50,36],33,8);
    
}



module XYangles(){
    l = FrameAngleFastenerLength;
    rotate([0,0,-90]) translate([-profilewidth,profilewidth,0]) AngleFastener([2.5,l,36],33,8);
    rotate([0,0,90]) translate([external-profilewidth,profilewidth-external,0]) AngleFastener([2.5,l,36],33,8);
    rotate([0,0,180]) translate([-profilewidth,profilewidth-external,0]) AngleFastener([2.5,l,36],33,8);
    rotate([0,0,0]) translate([external-profilewidth,profilewidth,0]) AngleFastener([2.5,l,36],33,8);
}
    

module YAxisClampP(rotY=0,rotZ,idler = false, endstop = false){
    translate([profilewidth+y_axis_clamp_offset(),profilewidth/2,external-YClampOffset]) rotate([0,rotY,0]) rotate(rotZ) y_axis_clamp(idler, endstop=endstop);
}

module 2YaxisClamps(rotY, endstop=false){
    YAxisClampP(rotY, rotZ=0, idler = true, endstop);
    translate([0,external,0]) mirrory() YAxisClampP(rotY, rotZ=0, endstop = endstop);  
}

