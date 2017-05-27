use <mechanical.scad>
use <lib/nutsnbolts/cyl_head_bolt.scad>

mtol = 0.5;

sthick = 5;
bearingHeight = 7;
nuth = 5;

lpw = 30; //left part width
lph = 75;
lpl = 55;
bearingRoom = 20;

clamp_screws = 3;
lmuPos = 20;
lmuHeight = 20;
lmuZ = bearingHeight*2 + sthick*7 + 3*mtol + 1/4*lmuHeight;

bearing2Z = sthick+mtol+bearingHeight+mtol+sthick+mtol;

screw_end = bearingHeight+2*mtol+sthick+sthick+nuth;
screw_end2 = bearing2Z+bearingHeight+sthick+2*mtol;

preview();

//print();

module print(){
    rotate([0,-90,0]) body();
    translate([10,0,0]) rotate([0,90,0]) translate([-lpw,0,-screw_end2]) clamp();
}

module preview(){
    translate([7,7,sthick+mtol]) 627ZZ();
    translate([lpw-7,7,bearing2Z]) 627ZZ();

    body();
    translate([1,0,1]) clamp();
}

module body(){
    difference(){
        whole();
        clamp_cut();
    }
}

module clamp(){
    intersection(){
        whole();
        clamp_cut();
    }
}

module whole(){
    difference() {
        nut_h=5;
        cube([lpw,lpl,lph]);
        translate([0,0,sthick]) cube([bearingRoom,bearingRoom,2*mtol+bearingHeight]); //bearing room
        
        translate([7,7,0]) cylinder(d=7,h=screw_end); //bearing screw
        translate([7,7,screw_end]) nutcatch_parallel("M6", l=nut_h);;//nut
        
        translate([lpw-bearingRoom,0,2*sthick+bearingHeight+2*mtol]) cube([20,20,2*mtol+bearingHeight]); //bearing room
        translate([lpw-7,7,0]) cylinder(d=7,h=screw_end2);//screw
        translate([lpw-7,7,screw_end2]) nutcatch_parallel("M8", l=nut_h);//nut
        
        translate([lpw/2,0,lmuZ]) rotate([-90,0,0]) LM10LUU();
        
        translate([0,0,lph-5]) clamp_screws();
        translate([0,0,bearing2Z+bearingHeight+mtol+sthick+5]) clamp_screws();

    }
}


module clamp_screws(){
            //clamp screws
        translate([-mtol,10,0]) rotate([0,90,0]) cylinder(d=clamp_screws+mtol, h=lpw+2*mtol);
        translate([-mtol,lpl-10,0]) rotate([0,90,0]) cylinder(d=clamp_screws+mtol, h=lpw+2*mtol);
        //nut traps
        m3_h=2;
        translate([m3_h,10,0]) rotate([0,90,0]) nutcatch_parallel("M3", l=m3_h);
        translate([m3_h,lpl-10,0]) rotate([0,90,0]) nutcatch_parallel("M3", l=m3_h);
        //head cones
        translate([lpw-m3_h,10,0]) rotate([0,90,0]) cylinder(d=5+mtol, h=m3_h);
        translate([lpw-m3_h,lpl-10,0]) rotate([0,90,0]) cylinder(d=5+mtol, h=m3_h);
}

module clamp_cut(){
    translate([lpw/2,0,screw_end2]) cube([lpw/2,lpl,lph]); //other part
}

