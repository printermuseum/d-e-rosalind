include <general-values.scad>
use <mechanical.scad>
use <lib/nutsnbolts/cyl_head_bolt.scad>
use <x-axis-clamp.scad>

use <lib/functions.scad>

sthick = minimum_thickness;
length = 60;

width = Xrods+2*sthick;
height = x_carriage_rod_distance+width+2*sthick;

_height = x_carriage_rod_distance;

tensioner_thickness = 8;
tensioner_screw = 3;

screws = 4;

if (tensioner_thickness>width/2) echo("<font color=red><b>ERROR:</b> x-carriage too thin</font>");

e = 0.01;
2e = 2*e;

print();

module x_carriage(){
    front();
    back();    
    %translate([120,0,0]) x_rails();
}

module print(){
    rotate([90,0,0]) front();
    translate([length+10,0,0]) rotate([-90,0,0]) back();
}

module back(){
    intersection() {
        whole();
        cut();
    }
}

module front(){
    difference() {
        whole();
        cut();
    }
}

module cut(){
    translate([-e,-e,-height/2-e]) cube([length+2*e, width/2+2*e, height+2*e]);
}

module whole(){
    difference() { 
        union(){
            translate([0,-width/2,-height/2]) cube([length,width,height]);
            translate([0,0,-height/2]) cube([length,width/2,height]);
//            mirror([0,0,1]) roundness();
//            roundness();
        } 
        translate([120,0,0]) x_rails(ctol);
        
        
        translate([0-e,0,-height/8]) tensioner();
        translate([0-e,0,-height/4]) tensioner();
        
        translate([length,0,0]) mirror([1,0,0]){
            translate([0-e,0,-height/8]) tensioner();
            translate([0-e,0,-height/4]) tensioner();
        }
        screws();
        bushings(ctol);
        
        //positioning spheres
        translate([0,0,2*height/5]) two_spheres();
        two_spheres();
        
        //single_bolt
        translate([length/2, width/2+e, 0]) rotate([90,0,0]) cylinder(d=modular_x_bolt+mtol, h=width+2e);
    }
    module two_spheres(){
        translate([length/4,width/2,-height/5]) sphere(d=modular_x_bolt);
        translate([3*length/4,width/2,-height/5]) sphere(d=modular_x_bolt);
    }
}

module bushings(tolerance=0){
    two_bushings(tolerance);
    mirror([0,0,1]) two_bushings(tolerance);
    
    module two_bushings(tolerance=0){
        translate([length/2,0,0]) {
            bushing(tolerance);
            mirror([1,0,0]) bushing(tolerance);
        }    
    }
    module bushing(tolerance=0){
        translate([length/2-bushings_h-sthick,0,-x_carriage_rod_distance/2]) rotate([0,90,0]) cylinder(d=bushings_d+tolerance, h=bushings_h+tolerance*2);
    }
}

module tensioner(){
    belt_thickness = belt_thickness*1.1;
    belt_width = belt_width*1.1;
    l = 0.45*length;
    lrect = l - tensioner_thickness/2;
    w = tensioner_thickness;
    h = belt_width;
    //slot
        translate([0,-w,0]) cube([ l, belt_thickness, h]);
        //tensioner space
        translate([sthick,-w,0]) cube([ lrect-sthick, w, h]);
        translate([lrect,-w/2,0]) cylinder(d=w, h=h);
        //belt clamp
        translate([0,-belt_thickness/2,0]) cube([ l/2, belt_thickness/2, h]);
        //screw hole (maybe add a nutrap)
        translate([0,-w/2,h/2]) rotate([0,90,0]) cylinder(d=tensioner_screw, h=sthick+2e);
}


module screws(){
    two_screws();
    translate([0,0,height/2-sthick]) two_screws();
    translate([0,0,-(height/2-sthick)]) two_screws();
    
    module two_screws(){
        translate([length/2,0,0]) screw();
        screw();
    }
    module screw(){
        translate([length/4,width/2-e,0]) rotate([90,0,0]) {
            cylinder(d=screws, h=width);
            //head space
            translate([0,0,width-screws]) cylinder(d=screws+3, h=screws);
            //nuts
            nut_h = nut_height(str("M",screws));
            translate([0,0,nut_h-2e]) nutcatch_parallel(str("M",screws), l=nut_h);
        }
    }
}

module roundness(){
   translate([0,0,_height/2]) rotate([0,90,0]) cylinder(d=width, h=length);
}