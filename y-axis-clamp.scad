//2.15
rod_diameter = 10.2;
bolt_diameter = 8;
height = 25;

thickness = 9;
clamp_wall_thickness = 3;
clamp_wall_height = 15;

bottom_thickness = 8/2;
width = 81.5;

//calc

r = rod_diameter/2;
M = bolt_diameter/2;
t = clamp_wall_thickness;
h = clamp_wall_height;
tol = 1;

rotate([0,-90,0]) {
    YAxisClamp(width, height, rod_diameter, bolt_diameter, thickness, clamp_wall_thickness, clamp_wall_height, bottom_thickness);
    //translate([0,0,-36/2]) translate([0,-50+width/3,0]) rotate([180,180,90]) AngleFastener([2.5,50,36],33,8);
}

use <angle-fastener.scad>

module YAxisClamp(width = width, height = height, rod_diameter = rod_diameter, bolt_diameter = bolt_diameter, thickness = thickness, clamp_wall_thickness = clamp_wall_thickness, clamp_wall_height = clamp_wall_height, bottom_thickness = bottom_thickness){
    w = width;
    difference(){
        translate([0,0,-12.5]) difference(){
            cube([thickness,w,25]);
            cube([2.5,YAxisClampAngleOverlap(),35]); 
        }
        //screw holes
        translate([0,10,0]) rotate([0,90,0]) cylinder(h=20,r=M+1);
        translate([0,w-10,0]) rotate([0,90,0]) cylinder(h=20,r=M+1);
        
        //rod hole
        translate([-tol+bottom_thickness,w/2,0]) rotate([0,90,0]) cylinder(h=thickness+2*tol,r=r);
    }

    //rod clamp
    difference(){
        translate([thickness,w/2,0]) rotate([0,90,0]) cylinder(h=h,d=height,r2=r+t);
        translate([-tol+bottom_thickness,w/2,0]) rotate([0,90,0]) cylinder(h=h+thickness+2*tol,r=r);
    }
     
}

function YAxisClampSize() = [width, thickness, height];
function YAxisClampAngleOverlap() = width/3;
