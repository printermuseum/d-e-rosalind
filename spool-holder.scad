include <general-values.scad>

d = 48;
h = 100;
t = 6;

fh = profile_width-acrylic_position; //flange height
flange_thickness = 10;

profile_width=40;
frame_bolts=8;

side_mounted();

module plain(h=h){
    translate([0,0,h]) mirror([0,0,1]) difference(){
        cylinder(d=d, h=h);
        translate([0,0,-0.05]) cylinder(d=d-2*t, h=h+.1-40+12);
        cylinder(d=frame_bolts+1,  h=h+.1);
    }
}

module side_mounted(){
    plain(h+fh);
    hull(){
        cylinder(d=d, h=fh);
        translate([d/2,0,fh/2]) cube([d,d,fh],true);
    }
    tt=flange_thickness+d/2; hh=10;
    difference(){
        translate([d-tt,-fh*2,0]) cube([tt,fh*4,fh]);
        subtracted();
        mirror([0,1,0]) subtracted();
        hole(); mirror([0,1,0]) hole();
    }
    module subtracted(){
        translate([d-tt,-d,-1]) cylinder(d=d, h=h);
        translate([-tt+d/2,-2*d,-1]) cube([d,d,h]);
    }
    module hole(){
        translate([d-tt,fh*1.5,fh-acrylic_position]) rotate([0,90,0]) cylinder(d=frame_bolts, h=50);
        translate([d-tt,fh*1.5,fh-acrylic_position]) rotate([0,90,0]) cylinder(d=frame_bolts*2, h=d/2);
    }
}


