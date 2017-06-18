include <Fractional_T-Slot_20x_mm_OpenSCAD_Library/T-Slot.scad>
include <general-values.scad>
use <bed-clamps.scad>
use <z-axis-clamp.scad>
use <lib/utl.NEMA.scad>

autoy=external-2*profilewidth-2*z_axis_clamp_x_mountpoint_offset()-bed_clamps_size()[1];

lx=bed_platform_length=="auto"?external-2*(45+5):bed_platform_length;
ly=bed_platform_width=="auto"?autoy:bed_platform_width;

disty=min(autoy,bed_platform_width);

if (bed_platform_width<autoy) echo("Warning: build platform too small");

bed();

function bed_x_clamps_offset() = lx/3;

module bed(){
    xprofile(); mirror([0,1,0]) xprofile();
    yprofile(); mirror() yprofile();
    rotate([0,0,0]) cube([300,300,10], center=true);
}

module xprofile() { 
    translate([0,-disty/2+bedprofile/2,0]) rotate([0,90,0]) 2020Profile(lx); 
    xclamps(); mirror() xclamps();
}
module yprofile() {
    translate([-lx/2-bedprofile/2,0,0]) rotate([0,90,90]) 2020Profile(ly); 
//    yclamps(); mirror([0,1,0]) yclamps();
}

module xclamps() {
    translate([lx/3,disty/2+bed_clamps_size()[1]/2,-bed_clamps_size()[2]/2]) bed_clamps();
    internal = external - profilewidth*2;
    translate([0,internal/2-nema17_size(nema_length)[0]/2,0]) bed_clamps(screw_nut=true);
}

module yclamps() {
    translate([lx/2+bed_clamps_size()[1]/2+bedprofile,ly/3,-bed_clamps_size()[2]/2]) rotate([0,0,-90]) bed_clamps();
}