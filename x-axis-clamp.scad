use <mechanical.scad>
include <general-values.scad>
use <lib/nutsnbolts/cyl_head_bolt.scad>
use <x-carriage.scad>

mtol = 1; //bolt tolerance
rail_tolerance = 0.2;

sthick = ceil(minimum_thickness/2);
bearingHeight = bearing_size(y_carriage_bearing)[2];
bearingOD = bearing_size(y_carriage_bearing)[1];
bearingID = bearing_size(y_carriage_bearing)[0];
nuth = 5;

lpw = 30; //left part width

lpl = 55;
bearingRoom = 20;

clamp_screws = 3;
lmuPos = 20;
lmuHeight = bearing_size(y_linear_bearing)[1];

alu_rod_d = 10;
alu_rod_dist = x_carriage_rod_distance;

lmuZ = 0;
bearing2Z = sthick+mtol+bearingHeight+mtol+sthick+mtol;

screw_end = bearingHeight+2*mtol+sthick+sthick+nuth;
screw_end2 = bearing2Z+bearingHeight+sthick+2*mtol;

alurodZ = x_carriage_rod_distance/2;
lph = lmuHeight+5*sthick; //violating the thickness rule so that the belt stays horizontal

//I could have just made it equal in height with the clamp (lmuHeight+5*sthick) but this way assembly is easier (there's a slot so you don't need to hold the linear bearing while you screw the clamp

alurodY = lpl-alu_rod_d-sthick;

bottom = alurodZ-alu_rod_d-alu_rod_dist;

pulley_d = 12; //motor pulley diameter (controls how far apart should the bearings be)

clamp_slot_height = 2;
clamp_bolts = 3; //M3
clamp_bolt_head = 5.5; //M3

clamp_width = lpl-alurodY+alu_rod_d/2+sthick;

print("right", clamp=true);
//translate([100,0,0]) print("right");
//x_axis_clamp(false);

function x_axis_clamp_size() = [lpw,lpl,lph];

module print(side="left", clamp=true, body=true){
    if (body) translate([0,0,lpw]) rotate([90,90,90]) body(side);
    if (clamp) translate([20,60,lpw]) rotate([0,-90,90]) translate([-lpw,0,-screw_end2]) clamp();
}
//preview
module x_axis_clamp(original_coords=false, side="left"){
    trans = original_coords?[0,0,0]:[lpw/2,alurodY,0];
    rot = original_coords?[0,0,0]:[0,0,180];
    translate(trans) rotate(rot){
        body(side);
        translate([-1,0,0]) clamp();
        x_rails_positioned();
        
        

        //bearings
//        translate([(lpw+pulley_d)/2,lpw/4,lph/2]) 627ZZ();
//        translate([(lpw-pulley_d)/2,lpw/4,-lph/2-bearingHeight]) 627ZZ();
    }
}

module body(side="left"){
    xone = (lpw-pulley_d)/2;
    xtwo = (lpw+pulley_d)/2;
    //x = side=="right"?xone:xtwo;
    x = xtwo;
    sig = side=="right"?1:-1;
    notchY = alurodY-bearingOD/2-x_carriage_size()[1]/2-tensioner_thickness;
    difference(){
        whole();
        clamp_cut(tolerance=0.2);
        //bearing screw notch
        off = side=="right"?bearingHeight:0;
        echo (off);
        translate([x,notchY,sig*(lph/2+0.1)-off]) { 
            cylinder(d=bearingID, h=bearingHeight);
        }
    }
    %translate([x,notchY,-lph/2-0.1-bearingHeight]) { 
        bearing(name="623");
        translate([0,0,-bearingHeight]) bearing(name="623");
        translate([0,0,-belt_distance - bearingHeight]) bearing(name="623");
        translate([0,0,-belt_distance - 2*bearingHeight]) bearing(name="623");
        //belt
        belt_length = (external-2*profilewidth)/2;
        translate([-belt_length,bearingOD/2+belt_thickness,-(belt_width-bearingHeight+1)]) rotate([90,0,0]) cube([belt_length, belt_width, belt_thickness]);
        translate([-belt_length,bearingOD/2+belt_thickness,-belt_distance-belt_width-1]) rotate([90,0,0]) cube([belt_length, belt_width, belt_thickness]);
    }
        

    //bearing shafts
//    translate([side=="left"?xone:xtwo,lpw/4,lph/2]) { 
//        difference(){
//            cylinder(d=7, h=bearingHeight);
//            cylinder(d=4, h=bearingHeight);
//        }
//    }
//    translate([side=="right"?xone:xtwo,lpw/4,-lph/2-bearingHeight]) { 
//        difference(){
//            cylinder(d=7, h=bearingHeight);
//            cylinder(d=4, h=bearingHeight);
//        }
//    }
}

module clamp(){
    intersection(){
        whole();
        clamp_cut(tolerance=-0.5);
    }
}

module whole(){
    mirror([0,0,1]) half(); 
    half();
}

module half(){
    difference() {
        nut_h=5;
        vch=alu_rod_d*2;
        union(){
            cube([lpw,lpl,lph/2]);
            h=alurodZ-lph/2;
            hull(){
                t=clamp_width;
                translate([0,lpl-t,lph/2]) cube([lpw,t,h]);
                d=alu_rod_d+sthick*2;
                translate([0,alurodY,lph/2+h]) rotate([0,90,0]) cylinder(d=d, h=lpw);
            }
            //vertical clamp screw support
            translate([lpw/2,lpl-(clamp_bolts+sthick)/2,alurodZ+7-vch]) cylinder(d=clamp_bolts+sthick, h=vch);
        }
        
        //vertical clamp screw holes
        translate([lpw/2,lpl-(clamp_bolts+sthick)/2,alurodZ-alu_rod_d*1.5]) {
        //replace with         
        //translate([lpw/2,lpl-(clamp_bolts+sthick)/2,alurodZ+vch-25]) { //25mm screws
            cylinder(d=clamp_bolts, h=alu_rod_d*2);
            translate([0,0,vch]) cylinder(d=clamp_bolt_head, h=13);
            
            //nut traps
            rotate([0,0,90]) nutcatch_sidecut("M3", l=10, clh=0.2, clsl=0.2);
        }
        
        
        translate([lpw/2,0,lmuZ]) rotate([-90,0,0]) LM10LUU();
        
        translate([0,0,lmuHeight/2+sthick]) clamp_screws();
//        translate([0,0,bearing2Z+bearingHeight+mtol+sthick+5]) clamp_screws();
    
        //x_rails_positioned(rail_tolerance);
        
        //upper rail clamp slot
        translate([0,alurodY,alurodZ]) cube([lpw,lpl-alurodY,clamp_slot_height]);
        
        //rod support
        x_rails_positioned(rail_tolerance);
        
    }
}

module x_rails_positioned(rail_tolerance=0){
    translate([0,alurodY,0]) x_rails(rail_tolerance);   
}
module x_rail(tolerance=0){
    length = external/2+lpw/2+1;
    translate([lpw+1-length,0,alurodZ]) rotate([0,90,0]) cylinder(d=alu_rod_d+tolerance, h=length); 
}

module x_rails(tolerance=0){
    mirror([0,0,1]) x_rail(tolerance); x_rail(tolerance);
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

module clamp_cut(tolerance=0){
    translate([0,0,-lmuHeight/2-sthick*2-tolerance/2]) cube([lpw/2,lpl,lmuHeight+4*sthick+tolerance]); //other part
}

function x_axis_clamp_height() = lph;
function x_axis_clamp_y_offset() = lpl-alurodY;
