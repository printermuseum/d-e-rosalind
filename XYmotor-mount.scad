include <general-values.scad>
use <angle-fastener.scad>
use <lib/utl.NEMA.scad>


size = [2.5,50,36];
size2 = size + [5,2,2];

//difference(){
//    AngleFastener(size2,33,11, taper=5);
//    translate([0,0,1]) AngleFastener(size,33,10.9);
//}

taper=tapered_angle_fastener_bolts?4.5:0;
hole=tapered_angle_fastener_bolts?11:angle_fastener_bolts+mtol*2;

mx=nema17_size(nema_length)[0]/2+size[0]+mtol*2;
mz=-nema17_size(nema_length)[2]+size[2];

print();

module preview(){
    XY_motor_mount();
    translate([mx,mx,mz]) rotate([0,180,0]) nema17(nema_length);
}

module print(){
    rotate([0,-90,0]) XY_motor_mount();
}

module XY_motor_mount(){
    difference(){
        XY_motor_mount_angle();
        translate([mx,mx,nema_length]) nema_holes( nema17_holes()[0], nema17_holes()[1],nema_length);
    }
}

module XY_motor_mount_angle(){
    rotate(-90) AngleFastener(size,33,hole, taper=taper);
    translate([0,0,size[2]]) cube([size[1],size[1],size[0]]);
    
}
