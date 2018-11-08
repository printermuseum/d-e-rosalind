/*

     Rosalind: A parametric CoreXY 3D printer
     Copyright (C) 2017  Michael Demetriou

     This file is part of Rosalind.

     Rosalind is free software: you can redistribute it and/or modify
     it under the terms of the GNU General Public License as published by
     the Free Software Foundation, either version 2 of the License, or
     (at your option) any later version.

     Rosalind is distributed in the hope that it will be useful,
     but WITHOUT ANY WARRANTY; without even the implied warranty of
     MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
     GNU General Public License for more details.

     You should have received a copy of the GNU General Public License
     along with Rosalind. If not, see <http://www.gnu.org/licenses/>.   

                                                                            */

use <vitamins/aluminium-profile.scad>
use <angle-fastener.scad>
use <x-axis-clamp.scad>
use <z-axis-clamp.scad>
include <lib/PRZutility.scad>
use <lib/utl.NEMA.scad>
use <bed.scad>
use <xy-motor-mount.scad>
use <x-carriage.scad>
use <y-axis-clamp.scad>
use <mechanical.scad>
include <calculated-values.scad>
include <general-values.scad>
use <extruder-drive-geared.scad>
use <extruder-drive-direct.scad>
use <bowden-extruder.scad>
include <vitamins/belt.scad>
use <LCD-cover-ORIGINAL-MK3.scad>
use <lcd-supports.scad>
use <lib/lcd_case.scad>

internal = external-profile_width*2;
internalZ = externalZ-profile_width*2;

positionY = 0; //max: 229
positionX = 100;
zposition = 0;

Y = flip_secondary_axis?-positionY:positionY;

//echo (str("Z Home: ",z_home));
half_nema = nema17_size(nema_length)[0]/2;

// Z motor
translate([external/2,half_nema+profile_width,0]) Zmotor();
if (bed_platform_supports==2) translate([external/2,-half_nema+profile_width+internal,0]) mirror([0,1,0]) Zmotor();

//powerbrick
translate([profile_width,profile_width+nema_length,0]) cube([240,130,50]);

frame();

//Y axis clamps
y_axis_clamps();

//z axes
zclamps();

//x-carriage
x_carriage_positioned();
//acrylic_and_angles();
motors();
bed_positioned();

extruder_motor_x = profile_width+extruder_drive_size()[1]/2+frame_angle_fastener_side;
extruder_motor_y = profile_width;
extruder_motor_z = externalZ-profile_width-nema17_size()[0]/2;

translate([extruder_motor_x, extruder_motor_y, extruder_motor_z]) rotate(90) extruder_drive(true, true);

translate([external-extruder_motor_x, extruder_motor_y, extruder_motor_z]) mirror([1,0,0]) rotate(90)  extruder_drive(true, true);

lcd_display_assembly();

module extruder_drive() {
    if (extruder_drive == "geared")
        extruder_drive_geared();
    else if (extruder_drive == "direct")
        extruder_drive_direct();
}

module Zmotor() {
        translate([0,0,nema_length]) nema17(height=nema_length);
        translate([0,0,nema_length+nema_shaft/2]) coupler();
        rotate(90) translate([0,0,externalZ-profile_width/2-z_axis_clamp_size()[2]/2]) z_axis_screw_clamp(externalZ-nema_length-nema_shaft-leadscrew[2]+bearing_size(leadscrew_bearing)[2], save_material=true);
        color("Gainsboro") translate([0,0,nema_length+nema_shaft]) cylinder(d=leadscrew[0], h=leadscrew[2]);
}

module frame(){
    translate([0,0,externalZ/2]){
        //Z
        aluminium_profile(externalZ);
        translate([0,external-profile_width,0]) aluminium_profile(externalZ);
        translate([external-profile_width,external-profile_width,0]) aluminium_profile(externalZ);
        translate([external-profile_width,0,0]) aluminium_profile(externalZ);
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
    translate([0,0,externalZ-profile_width]){
        XYangles();
    }
}

module y_carriage(flip=false){
    x1 = flip?internal-y_axis_clamp_x_offset():y_axis_clamp_x_offset();
    x2 = flip?y_axis_clamp_x_offset():internal-y_axis_clamp_x_offset();
    pos = flip?positionX+x_home:x2-positionX-x_home;
    alurodY = (x_axis_clamp_size()[0]-x_axis_clamp_y_offset());
    translate([0,Y+y_home,0]){
        translate([x2, 0, 0]) {
            rotate(flip?180:0) x_axis_clamp(side="left", position=pos);
        }
        translate([x1, 0, 0]) {
            rotate(flip?180:0) x_axis_clamp(side="right", position=pos);
        }
    }
    
}

module y_axis_clamps(){
    2YaxisClamps();
    translate([external,0,0]) mirror([1,0,0]) 2YaxisClamps(endstop=true);

    //Y rods
    translate([profile_width,profile_width,externalZ-y_axis_clamp_z_offset]){
        color("Gainsboro") translate([y_axis_clamp_x_offset(), -profile_width/2, 0]) rotate([-90,0,0]) cylinder(d=y_rod_d, h=external-profile_width);
        color("Gainsboro") translate([internal-y_axis_clamp_x_offset(), -profile_width/2, 0]) rotate([-90,0,0]) cylinder(d=y_rod_d, h=external-profile_width);
        //x-axis clamp  (y-carriage)
        y_carriage(flip=flip_secondary_axis);
    }
}

module motors(){ //translate([profile_width*1.5+angle_fastener_thickness,internal+profile_width/2-angle_fastener_thickness,internal+2*profile_width/3]) rotate([0,180,0]) nema17(height=nema_length);
    translate([0,0,0]) XYmotor();
    translate([external,0,-belt_distance-belt_width]) mirror() XYmotor("down");
}

module acrylic_and_angles(){
    translate([profile_width,acrylic_position,internal]) rotate([0,0,0]) mirror() angle_fastener([3,profile_width-acrylic_position,20],profile_width/4,8,4, stiffeners = 2);
}


module bed_positioned(){
    translate([external/2,external/2,z_home-zposition]) bed();
}

module x_carriage_positioned(){
    translate([profile_width+y_axis_clamp_x_offset()+positionX+x_home, Y+y_home+profile_width, externalZ -y_axis_clamp_z_offset]) {
        x_carriage(rails=false, bearings=true);
        if (flip_secondary_axis) translate([0,x_carriage_size()[1]/2,0]) bowden_extruder();
        else translate([0,-x_carriage_size()[1]/2,0]) mirror([0,1,0]) bowden_extruder();
    }
}

module XYmotor(side="up"){
    nema_offset = [ -half_nema+profile_width+XY_motor_mount_slab_thickness(),
                    external-half_nema-profile_width,
                    externalZ-y_axis_clamp_z_offset-teeth_offset-x_axis_clamp_size()[2]/2-idler_height+idler_flange_thickness ];
    
    translate(nema_offset) rotate([0,0,0]) {
        nema17(height=nema_length);
        translate([0,0,teeth_offset-2]) cylinder(d=idler_diameter, h=10);
        rotate(90) XY_motor_mount();
    }
    belts(side);
    
    module belts(){
        y_clamp_idler = [ profile_width+y_axis_clamp_x_offset()+y_axis_clamp_idler_offset()[0],
                      5*profile_width/4 ];
    
        x_clamp_idler = [ profile_width+y_axis_clamp_x_offset()-x_axis_clamp_width()/2-idler_diameter/3+belt_thickness, 
                          positionY+y_home+profile_width+x_axis_clamp_idler_center()[0] ];

        // color("red") translate([0, positionY+y_home+profile_width, externalZ-50]) cube(10);
        
        %translate([0,0,nema_offset[2]+teeth_offset]) {
            belt([[ nema_offset[0]-idler_diameter/2, nema_offset[1] ],  y_clamp_idler-[idler_diameter/2,0]]);
            
            rad = (idler_diameter/2 + belt_thickness/2);
            
            belt([y_clamp_idler-[0, rad],
                 [external-y_clamp_idler[0], y_clamp_idler[1]-rad]]);
            
            belt([nema_offset+[idler_diameter/2,0],x_clamp_idler]);
        }
        sig = side=="down"?-1:1;
        %translate([0,0,nema_offset[2]+teeth_offset+(-belt_distance-belt_width)*sig]) {
            belt([x_clamp_idler,
                 [profile_width+y_axis_clamp_x_offset()+y_axis_clamp_idler_offset()[0]-idler_diameter/2,
                  -y_axis_clamp_idler_offset()[0]]]);
        }
    }
}

module zclamps(){
    zclampz = profile_width/2-z_axis_clamp_size()[2]/2;
    translate([0,0,zclampz]) zclampslevel(true);
    translate([0,0,zclampz+internalZ+profile_width+z_axis_clamp_size()[2]]) mirror([0,0,1]) zclampslevel(endstop=true);
}

module zclampslevel(rods=false, endstop=false){
    translate([external/2,0,0]){
        zclampsaxis(rods, endstop);
        if (bed_platform_supports==2) translate([0,external,0]) mirror([0,1,0]){
           zclampsaxis(rods); 
        }
    }
}

module zclampsaxis(rods=false, endstop=false){
    zclamp(rods, endstop);
    mirror() zclamp(rods);
}

module zclamp(rod=false, endstop=false){
    zclampx = profile_width+z_axis_clamp_x_mountpoint_offset();
    translate([-bed_x_clamps_position()[0],zclampx,0]) rotate([0,0,90]) {
        z_axis_clamp(endstop);
        if (rod) color("silver") cylinder(d=z_rod_d, h=externalZ-profile_width/2);
    }
}

module XYframe(){
    aluminium_profile(external-2*profile_width);
    translate([0,external-profile_width,0]) aluminium_profile(external-2*profile_width);
    translate([externalZ-profile_width,external-profile_width,0]) aluminium_profile(external-2*profile_width);
    translate([externalZ-profile_width,0,0]) aluminium_profile(external-2*profile_width);
    
    //angles
    // rotate([0,90,0]) translate([external/2-profile_width,profile_width,0]) angle_fastener([2.5,50,36],33,8);
}

module XYangles(){
    l = frame_angle_fastener_side;
    rotate([0,0,-90]) translate([-profile_width,profile_width,0]) angle_fastener([2.5,l,profile_width],l,frame_bolts,stiffeners=1);
    rotate([0,0,90]) translate([external-profile_width,profile_width-external,0]) angle_fastener([2.5,l,profile_width],l,frame_bolts,stiffeners=1);
    rotate([0,0,180]) translate([-profile_width,profile_width-external,0]) angle_fastener([2.5,l,profile_width],l,frame_bolts,stiffeners=1);
    rotate([0,0,0]) translate([external-profile_width,profile_width,0]) angle_fastener([2.5,l,profile_width],l,frame_bolts,stiffeners=1);
}

module YAxisClampP(rotY=0,rotZ,idler = false, endstop = false){
    translate([profile_width+y_axis_clamp_x_offset(),profile_width/2,externalZ-y_axis_clamp_z_offset]) rotate([0,rotY,0]) rotate(rotZ) y_axis_clamp(idler, endstop=endstop);
}

module 2YaxisClamps(rotY, endstop=false){
    YAxisClampP(rotY, rotZ=0, idler = true, endstop = endstop?flip_secondary_axis:false);
    translate([0,external,0]) mirrory() YAxisClampP(rotY, rotZ=0, endstop = endstop?!flip_secondary_axis:false);  
}

module lcd_display_assembly(){
    // translate([external-lcd_cover_size()[0]/2-profile_width, external+lcd_cover_size()[1], 0]) rotate([120, 0, 0]) lcd_cover();
    translate([external-profile_width, external, 0]) lcd_supports();

    translate([external-profile_width-105, external+38, 20]) rotate([270+45, 0, 0]) rotate(180) lcd_display();
    translate([external-profile_width-105, external+45, 55]) rotate([135, 0, 0]) rotate(180) lcd_cover();
}