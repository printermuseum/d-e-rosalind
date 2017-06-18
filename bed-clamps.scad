include <general-values.scad>
use <mechanical.scad>
use <z-axis-screw-clamp.scad>
use <lib/utl.NEMA.scad>
use <lib/nutsnbolts/cyl_head_bolt.scad>

//for bigger structures add more stiffness by clamping at
//the bottom of the bed too.

rigid = external>400?true:false;

sthick = 6;
thicker = 3;

thickness = LM8UUsize()[1]/2+sthick+thicker;
height = bedprofile;
width = bedprofile*2;

bolts = 5;

print();
//print(screw_nut=true);
//back();
//front();
//rotate([90,0,0]) thickener();

//bed_clamps(true);


module print(screw_nut = false){
    if (!screw_nut)  translate([0,0,0]) back(screw_nut);
    translate([0,10, 0])  front(screw_nut);
}

module front(screw_nut = false){
    half_nema = nema17_size(nema_length)[0]/2;
    thickness2 = screw_nut?z_axis_clamp_x_mountpoint_offset()+thickness-half_nema+thickness:thickness;
    height=rigid&&!screw_nut?height*2:height;
    mv = screw_nut?[0,-thicker*2,0]:0;
    translate([0,0,rigid?-height/2:0]) difference(){
        translate(mv) union() {
            rounded_corner(thickness2, screw_nut);
            mirror([1,0,0]) rounded_corner(thickness2, screw_nut);;
            translate([-width/4,0,0]) cube([width/2,thickness2,height]);
            translate([-width/2,0,0]) cube([width,thickness2/2,height]);
        }
        hole(screw_nut);
        screws();
        more=screw_nut?thicker*2:0;
        translate([-width/2,-thickness2-more,0]) cube([width,thickness2,height]);
    }
}

module bed_clamps(screw_nut=false){
    front(screw_nut);
    if (!screw_nut) back();
}

function bed_clamps_size() = [width,thickness*2,height];

module rounded_corner(size = thickness, screw_nut = false){
    height=rigid&&!screw_nut?height*2:height;
    difference(){
        hull() {
            translate([width/4,size-width/4,0]) cylinder(d=width/2, h=height);
            translate([-width/2,0,0]) cube([width/4, width/4/2, height]);
        }
        back();
    }
}

module back(screw_nut = false){
    //this is actually never true because now the screw nut
    //clamp is always one piece, but I leave it here in case
    //anybody needs to make a two-part leadscrew nut clamp
    half_nema = nema17_size(nema_length)[0]/2;
    thickness = screw_nut?z_axis_clamp_x_mountpoint_offset()+thickness-half_nema:thickness;
    height=rigid&&!screw_nut?height*2:height;
    translate([0,0,rigid?-height/2:0]) difference(){
        union(){
            translate([-width/2,-thickness,0]) cube([width,thickness,height]);
            if (rigid){
                //extra part
                translate([-width/2,-thickness-bedprofile,0]) cube([width,bedprofile,height/2]);
            }
        }
        hole(screw_nut);
        screws();
    }
    
    
}


module screws(){
    l = rigid?25:100;
    mirror([1,0,0]) screw(l);
    screw(l);
    if (rigid) translate([0,0,height]){
        //second pair of screws, with nutcatch
        mirror([1,0,0]) screw();
        screw();
        nutcatch();
        mirror([1,0,0]) nutcatch();
        
        //vertical screws
        yoffset=-bedprofile+bolts/2;
        translate([0,yoffset,0]) rotate([90,0,0]) screw();
        mirror([1,0,0]) translate([0,yoffset,0]) rotate([90,0,0]) screw();
    }
}

module screw(length = 100){
    translate([width/3,thickness,height/2]) rotate([90,0,0]) {
        translate([0,0,bolts]) cylinder(d=bolts+mtol, h=length);
        cylinder(d=9+mtol, h=bolts);
    }   
}

module nutcatch(){
    translate([width/3,-thickness,-height/2]) rotate([90,0,0]) nutcatch_sidecut(str("M",bolts), l=width/3, clh=0.2, clsl=0.2);
}

module hole(screw_nut = false, tolerance = 1){
    if (screw_nut){
        screw_nut_hole(tolerance);
    } else {
        if (rigid)
            translate([0,0,height]) LM8UU(tolerance);
        LM8UU(tolerance);
            
    }
}

module screw_nut(tolerance = 1){
    cylinder(d=10.2+tolerance, h=14.90);
    translate([0,0,1.30]) cylinder(d=21.82+tolerance, h=3.60);
}

module screw_nut_hole(tolerance = 1){
    cylinder(d=10.2+tolerance, h=40);
}

module thickener(amount=thicker*2){
    difference(){
        translate([-width/2,-thickness,0]) cube([width,amount,height]);
        screws();
    }
}