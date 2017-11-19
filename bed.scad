include <Fractional_T-Slot_20x_mm_OpenSCAD_Library/T-Slot.scad>
include <general-values.scad>
use <bed-clamps.scad>
use <leadscrew-nut-clamp.scad>
use <z-axis-clamp-and-leadscrew-pillow-block.scad>
use <lib/utl.NEMA.scad>

//This is the max Y dimension when the constraining factor are the Z rails, which probably never is
//autoy=external-2*profilewidth-2*z_axis_clamp_x_mountpoint_offset()-bed_clamps_size()[1];

//This is the max Y dimension when the constraining factor is the Z leadscrews
autoy=external-2*profilewidth-nema17_size(nema_length)[0]-leadscrew_nut_d;

lx=bed_platform_length=="auto"?external-2*(45+5):bed_platform_length;
ly=bed_platform_width=="auto"?autoy:bed_platform_width;

disty=min(autoy,bed_platform_width);

if (bed_platform_width<autoy) echo("Warning: build platform too small");

bed();

function bed_x_clamps_offset() = lx/3;

module bed(assembly_on_top = true){
    l = assembly_on_top ? lx+2*bedprofile     : bed_platform_length+bedprofile/4;
    w = assembly_on_top ? disty : disty-bedprofile*2+bedprofile/4;
    assy = assembly_on_top ? "on top" : "sandwiched" ;
    echo(str("Bed wood size (",assy,"): ", l,"x",w));
    
    translate([0,0,-bedprofile/2]){
        xprofile(true); mirror([0,1,0]) xprofile();
        yprofile(); mirror() yprofile();
    }
    color("peru") translate([0,0,assembly_on_top?bed_assembly_thickness/2:-bedprofile/2]) cube([l,w,bed_assembly_thickness], center=true);
}

module xprofile(endstop_adjuster=false) { 
    color("silver") translate([0,-disty/2+bedprofile/2,0]) rotate([0,90,0]) 2020Profile(lx); 
    xclamps(); mirror() xclamps(endstop_adjuster);
}
module yprofile() {
    color("silver") translate([-lx/2-bedprofile/2,0,0]) rotate([0,90,90]) 2020Profile(ly); 
//    yclamps(); mirror([0,1,0]) yclamps();
}

module xclamps(endstop_adjuster=false) {
    inner_clamp = bed_clamps_size()[1]-bed_clamps_size_outer();
    translate([lx/3,disty/2+inner_clamp,-bed_clamps_size()[2]/2]) bed_clamps(endstop_adjuster);
    internal = external - profilewidth*2;
    translate([0,internal/2-nema17_size(nema_length)[0]/2,0]) leadscrew_nut_clamp();
}

module yclamps() {
    inner_clamp = bed_clamps_size()[1]-bed_clamps_size_outer();
    translate([lx/2+inner_clamp+bedprofile,ly/3,-bed_clamps_size()[2]/2]) rotate([0,0,-90]) bed_clamps();
}

function bed_size() = [lx,disty,0];