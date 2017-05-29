use <mechanical.scad>
use <lib/nutsnbolts/cyl_head_bolt.scad>
use <x-clamp-bolts.scad>

mtol = 1;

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

alu_rod_d = 10;
alu_rod_dist = 40;

lmuZ = bearingHeight*2 + sthick*7 + 3*mtol + 1/4*lmuHeight;
bearing2Z = sthick+mtol+bearingHeight+mtol+sthick+mtol;

screw_end = bearingHeight+2*mtol+sthick+sthick+nuth;
screw_end2 = bearing2Z+bearingHeight+sthick+2*mtol;

alurodZ = screw_end2-alu_rod_d/2-sthick;
alurodY = lpl/2;

bottom = alurodZ-alu_rod_d-alu_rod_dist;

x_axis_clamp(true);

//print();

function x_axis_clamp_size() = [lpw,lpl,lph];

module print(){
    translate([0,0,lpw]) rotate([90,90,90]) body();
    translate([-60,0,-bottom]) lower_rail_clamp();
    
    translate([20,110,lpw]) rotate([0,-90,90]) translate([-lpw,0,-screw_end2]) clamp();
    translate([40,40,lpw/2]) rotate([90,90,90]) upper_rail_clamp();
    
}
//preview
module x_axis_clamp(original_coords=false){
    trans = original_coords?[0,0,0]:[-lpw/2,0,-lmuZ];
    translate(trans){
        translate([7,7,sthick+mtol]) 627ZZ();
        translate([lpw-7,7,bearing2Z]) 627ZZ();
        translate([7,7,-3.6]) scale([0.95,0.95,1]) shortBearingBolt(screw_end+3.5);
        translate([lpw-7,7,screw_end2]) rotate([0,180,0]) scale([0.95,0.95,1]) longBearingBolt(screw_end2);
        

        % body();
        translate([-1,0,1]) clamp();
        
        translate([-1,1,-1]) upper_rail_clamp();
        
        //x_rails();
        
        translate([0,0,-1]) lower_rail_clamp();
    }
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
        translate([lpw-7,7,screw_end2]) nutcatch_parallel("M6", l=nut_h);//nut
        
        translate([lpw/2,0,lmuZ]) rotate([-90,0,0]) LM10LUU();
        
        translate([0,0,lph-5]) clamp_screws();
        translate([0,0,bearing2Z+bearingHeight+mtol+sthick+5]) clamp_screws();
    
        x_rails(2*mtol);
        
        //upper rail clamp
        upper_rail_clamp_cut();
        
        upper_rail_clamp_screws();
    }
    //rod support
    difference(){
        cube_height = alu_rod_dist-alurodZ;
        translate([lpw/2,0,-cube_height]) cube([lpw/2,lpl,cube_height]);
        x_rails();
        //nut traps
        translate([3*lpw/4,2*sthick,alurodZ+alu_rod_d-alu_rod_dist]) nutcatch_sidecut("M3", l=10, clh=0.2);

        translate([3*lpw/4,lpl-2*sthick,alurodZ+alu_rod_d-alu_rod_dist]) nutcatch_sidecut("M3", l=10, clh=0.2);
        lower_rail_clamp_screw_holes(alurodZ-alu_rod_d-alu_rod_dist);
    }
    
}

module x_rails(tolerance=0){
    translate([-1,alurodY,alurodZ]) rotate([0,90,0]) cylinder(d=alu_rod_d+tolerance, h=200+lpw/2+1); //x-rail
    translate([lpw/2,alurodY,alurodZ-alu_rod_dist]) rotate([0,90,0]) cylinder(d=alu_rod_d+tolerance, h=400/2); //x-rail
}

module upper_rail_clamp(){
    difference(){
        upper_rail_clamp_cut();
        upper_rail_clamp_screws();
        x_rails();
    }
}

module upper_rail_clamp_screws(){
    //vertical screw
    translate([5*lpw/16,lpl-2*sthick,0]) {
        cylinder(d=3+mtol, h= screw_end2);
        cylinder(d=6,h=3);
        translate([0,0,screw_end2]) nutcatch_parallel("M3",l=3);
    }
    //horizontal screw
    translate([3*lpw/16,bearingRoom,sthick+bearingHeight/2]) {
        rotate([-90,0,0]) {
            cylinder(d=3+mtol,h=lpl-bearingRoom);
            translate([0,0,3]) nutcatch_parallel("M3",l=3);
            translate([0,0,lpl-bearingRoom]) cylinder(d=6,h=3);
        }
    }
    
}

module upper_rail_clamp_cut(){
    translate([0,alurodY,0]) cube([lpw/2,lpl-alurodY,alurodZ+alu_rod_d/2]);
}
    

module lower_rail_clamp(){
    difference(){
        translate([lpw/2,0,bottom]) cube([lpw/2,lpl,alu_rod_d]);
        translate([lpw/2,alurodY,alurodZ-alu_rod_dist]) rotate([0,90,0]) cylinder(d=alu_rod_d, h=lpw/2); //x-rail
        
        //screw holes & head traps
         lower_rail_clamp_screw_holes(bottom);

    }
}

module lower_rail_clamp_screw_holes(bottom){
    nut_h=3;
    translate([3*lpw/4,2*sthick,bottom]) {
        cylinder(d=3+mtol, h= alu_rod_d*2);
        cylinder(d=6,h=3);
    }
    translate([3*lpw/4,lpl-2*sthick,bottom]) {
        cylinder(d=3+mtol, h= alu_rod_d*2);
        cylinder(d=6,h=3);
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
    translate([0,0,screw_end2]) cube([lpw/2,lpl,lph]); //other part
}

