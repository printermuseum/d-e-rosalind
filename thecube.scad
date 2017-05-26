include <Fractional_T-Slot_20x_mm_OpenSCAD_Library/T-Slot.scad>

external=500;
profilewidth=25;

bed=300;

translate([0,0,external/2]){
    //Z
    2525Profile(external);
    translate([0,external-profilewidth,0]) 2525Profile(external);
    translate([external-profilewidth,external-profilewidth,0]) 2525Profile(external);
    translate([external-profilewidth,0,0]) 2525Profile(external);
}
translate([(external-profilewidth)/2,0,external-profilewidth/2]) rotate([0,90,0]){
    //X
    XYframe();
}
translate([(external-profilewidth),(external-profilewidth)/2,external-profilewidth/2]) rotate([0,90,90]){
    //Y
    XYframe();
}
//2020Profile(100);

translate([0,260,30]) rotate([0,-90,180]) cube([130,240,70]);
translate([external/2-150,50,50]) rotate([0,0,0]) cube([300,300,10]);

l = external-2*(45+5);
translate([bed/2+(external-bed)/2,25+5,50]) rotate([0,90,0]) 2020Profile(bed+50);
translate([bed/2+(external-bed)/2,l+40+5,50]) rotate([0,90,0]) 2020Profile(bed+50);


translate([(external-bed)/2+10,l/2+45-profilewidth/2+5,50]) rotate([0,90,90]) 2020Profile(l);
translate([(external-bed)/2+bed-10,l/2+45-profilewidth/2+5,50]) rotate([0,90,90]) 2020Profile(l);

module XYframe(){
    2525Profile(external-2*profilewidth);
    translate([0,external-profilewidth,0]) 2525Profile(external-2*profilewidth);
    translate([external-profilewidth,external-profilewidth,0]) 2525Profile(external-2*profilewidth);
    translate([external-profilewidth,0,0]) 2525Profile(external-2*profilewidth);
}