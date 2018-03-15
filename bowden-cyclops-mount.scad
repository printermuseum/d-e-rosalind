include <general-values.scad>
use <lib/mendel90/vitamins/e3d_hot_end.scad>
use <x-carriage.scad>
use <lib/nutsnbolts/cyl_head_bolt.scad>
include <lib/mendel90/conf/config.scad>
use <lib/e3d_cyclops.scad>
use <lib/fan_duct_V3.scad>

length = 50;
height = 90;

min_length = x_carriage_size()[0]/2+2*modular_x_bolt;
min_height = 2*x_carriage_size()[2]/3+2*modular_x_bolt;

clamp_thickness = 15.375;
clamp_length = 25.625;
clamp_width = 14.350;


if (length<min_length) echo("<font color=red>WARNING: extruder length smaller than positioning spheres distance</font>");
if (height<min_height) echo("<font color=red>WARNING: extruder height smaller than positioning spheres distance</font>");

l = max(min_length, length);
h = max(min_height, height);
w = minimum_thickness;


bowden_extruder(cyclops=true);
//translate([0,-x_carriage_size()[1]/2,0]) x_carriage();
//print();

screw_l = 50;
cap_l = 40.7;
cap_w = 31;
cap_h = 5.5;

z_position = 39;
z_offset = 0;

module print(cyclops=true){
    rotate([-90,0,0]) slab(cyclops);
}

module bowden_extruder(cyclops=true){
    translate([0,0,-x_carriage_size()[2]/2]) {
        slab();
        single();
        translate([0,w,30+z_offset]) nozzle_cooling();
    }
   
}

module single(){
    
    connector();
    translate([0,w+6,z_offset]) rotate([0,0,180]) print_part();;

//    color("DarkGrey") translate([0,w+19/2+cap_w*1.5,z_offset+15]) rotate([90,0,0]) fan(fan50x14);
//    translate([-27.5,18.5+w,z_offset-12.5]) import("lib/50to30.STL");
}

module cyclops_mount_screws(){
    translate([-30/2,0,0]){
        translate([10.5,20,0]) cylinder(d=3+mtol, h=30);
        translate([15,10,0]) cylinder(d=3+mtol, h=30);
        translate([19.5,20,0]) cylinder(d=3+mtol, h=30);
        //cap space
        h=3;
        translate([10.5,20,30-h]) cylinder(d=6, h=h);
        translate([15,10,30-h]) cylinder(d=6, h=h);
        translate([19.5,20,30-h]) cylinder(d=6, h=h);
    }
}

module nozzle_cooling(){
    csize = [20,18,4];
    difference() {
        cube(csize);
        translate([0,3,0]) cylinder(d=3+mtol, h=10);
        translate([8.5,15,0]) cylinder(d=3+mtol, h=10);
    }
    csize2 = [2,40,50];
    translate(csize - csize2 - [0,-20,0]) cube(csize2);
    translate(csize - csize2 + [5,20,0]) cube(csize2+[0,0,10]);
    translate([0,20,14]) rotate([180,0,0]) base();
//    translate([l/2+5,-40/6,-3.5]) cube([5,40,10.5]);
//    translate([l+2.4,40/3,-10]) rotate([0,210,0]) rotate(90) nozzle_cooling_fan_duct();

}

module slab(cyclops){
    x_offset = 0;
    bolt_z = x_carriage_size()[2]/2;
    difference(){
        union(){
            translate([-l/2,0,0]) cube([l+(dual?l:0),w,h]);
            translate([x_offset,0,bolt_z]) positioning_spheres(tolerance=-0.6);
        }
        translate([x_offset,-e,bolt_z]) rotate([-90,0,0]) cylinder(d=modular_x_bolt+mtol, h=30+2e);
        y = max(w-minimum_thickness+e,w/2+e);
        translate([x_offset,y,bolt_z]) rotate([90,0,0]) nutcatch_parallel(str("M",modular_x_bolt), l=minimum_thickness);
        translate([0,30-e,z_offset]) rotate([90,0,0]) cyclops_mount_screws();
    }
}

module chamfer(){
    a=clamp_length/2;
    d=(cap_l-clamp_length)/2;
    linear_extrude(cap_h*2) polygon(points=[[a,0-e],[a+d+e,0-e],[a+d,cap_w/2]]);
}