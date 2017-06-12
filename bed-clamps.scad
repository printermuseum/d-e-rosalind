include <general-values.scad>
use <mechanical.scad>

sthick = 6;

thickness = LM8UUsize()[1]/2+sthick;
height = bedprofile;
width = bedprofile*2;

print();
//back();
//front();

module print(){
    translate([0,0,thickness]) rotate([90,0,0]) back();
    translate([0,10, 0]) rotate([-90,0,0]) rotate([90,0,0]) front();
    
}

module front(){
    difference(){
        union() {
            rounded_corner();
            mirror([1,0,0]) rounded_corner();;
            translate([-width/4,0,0]) cube([width/2,thickness,height]);
        }
        LM8UU(tolerance=1);
        screws();
        
    }
}

module bed_clamps(){
    front();
    back();
}

function bed_clamps_size() = [width,thickness*2,height];

module rounded_corner(){
    difference(){
        hull() {
            translate([width/4,thickness-width/4,0]) cylinder(d=width/2, h=height);
            translate([-width/2,0,0]) cube([width/4, width/4/2, height]);
        }
        back();
    }
}

module back(){
    difference(){
        translate([-width/2,-thickness,0]) cube([width,thickness,height]);
        LM8UU(tolerance=1);
        screws();
    }
}


module screws(){
    mirror([1,0,0]) screw();
    screw();
}

module screw(){
    translate([-thickness,thickness,height/2]) rotate([90,0,0]) {
        cylinder(d=4+mtol, h=100);
        cylinder(d=7+mtol, h=3);
    }
    
}
