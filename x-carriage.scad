include <general-values.scad>
use <mechanical.scad>
use <lib/nutsnbolts/cyl_head_bolt.scad>
use <x-axis-clamp.scad>

sthick = minimum_thickness;
length = 60;

width = Xrods+2*sthick;
height = x_carriage_rod_distance+width;

_height = x_carriage_rod_distance;

translate([0,-width/2,-_height/2]) cube([length,width,_height]);
translate([0,0,-height/2]) cube([length,width/2,height]);
mirror([0,0,1]) roundness();
roundness();
translate() x_rails();


module roundness(){
   translate([0,0,_height/2]) rotate([0,90,0]) cylinder(d=width, h=length);
}