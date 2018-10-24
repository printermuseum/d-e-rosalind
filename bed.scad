include <lib/Fractional_T-Slot_20x_mm_OpenSCAD_Library/T-Slot.scad>
include <general-values.scad>
use <bed-clamps.scad>
use <leadscrew-nut-clamp.scad>
use <z-axis-clamp.scad>
use <lib/utl.NEMA.scad>
use <lib/nutsnbolts/cyl_head_bolt.scad>
use <angle-fastener.scad>
use <aluminium-profile.scad>

//This is the max Y dimension when the constraining factor are the Z rails, which probably never is
//autoy=external-2*profile_width-2*z_axis_clamp_x_mountpoint_offset()-bed_clamps_size()[1];

//This is the max Y dimension when the constraining factor is the Z leadscrews
autoy=external-2*profile_width-nema17_size(nema_length)[0]-leadscrew_nut_d;

lx=bed_platform_length=="auto"?external-2*(45+5):bed_platform_length;
ly=bed_platform_width=="auto"?autoy:bed_platform_width;

half_nema=nema17_size(nema_length)[0]/2;
disty=bed_platform_supports==2?min(autoy,bed_platform_width):external-profile_width-nema17_size()[0]-bed_profile-leadscrew[0]*2;

if (bed_platform_width<autoy) echo("Warning: build platform too small");

bed_level_slack = 12;
screw3_angle_center = 10; //the distance from the center of the hole to the edge of the aluminum extrusion for the angle that holds the bed on the right.

//print_support_beams();
bed();
// print_bed_clamps();

/** 
 *
 *
 */

// module print_bed_clamps(){
//     difference() {
//         union(){ xclamps(); mirror() xclamps(endstop_adjuster);}
//         yprofile();
//         mirror() yprofile();
//     }
// }

module print_support_beams(){
    support_beam();
    translate([-150,150,0]) rotate(90) mirror([0,1,0]) support_beam();
}

module bed(assembly_on_top = true){
    l = assembly_on_top ? lx+2*bed_profile     : bed_platform_length+bed_profile/4;
    w = assembly_on_top ? disty : disty-bed_profile*2+bed_profile/4;
    assy = assembly_on_top ? "on top" : "sandwiched" ;
    echo(str("Bed wood size (",assy,"): ", l,"x",w));
    
    translate([0,0,-bed_profile/2]){
        xprofile(true); 
        if (bed_platform_supports==2) mirror([0,1,0]) xprofile();
        yprofile(); mirror() yprofile();
    }
    
    x_offset = (l - heated_bed_length)/2 - bed_profile - screw3_angle_center;
    
    color("LightGrey") translate([0,0,heated_bed_thickness/2+bed_level_slack]) cube([heated_bed_length,heated_bed_width,heated_bed_thickness], center=true);
    
    if ((bed_platform_length>250 || bed_platform_width>250) && bed_platform_width-heated_bed_width > 50 && bed_platform_length-heated_bed_length > 50) {
        support_beam();
        mirror([0,1,0]) support_beam();
    }
    //TODO: the beam overlaps one side of the bed assembly
    
//    color("peru") translate([0,0,assembly_on_top?bed_assembly_thickness/2:-bed_profile/2]) cube([l,w,bed_assembly_thickness], center=true);
}

module xprofile(endstop_adjuster=false) { 
    module bed_angle_fasterer(){
        translate([(lx-2*bed_profile)/2,bed_profile/2,-bed_profile/2])
            angle_fastener(size=[2.5,1.5*bed_profile,bed_profile],hole_position=1.5*bed_profile);
    }
    translate([0,-disty/2+bed_profile/2,0]){
        rotate([0,90,0]) color("silver") bed_profile(lx-2*bed_profile); 
        bed_angle_fasterer(); mirror() bed_angle_fasterer();
    }
    xclamps(); mirror() xclamps(endstop_adjuster);
}
module yprofile() {
    color("silver") translate([(lx-bed_profile)/2,ly/2-disty/2-bed_clamps_size_back()[1],0]) rotate([0,90,90]) 2020Profile(ly); 
//    yclamps(); mirror([0,1,0]) yclamps();
}

module xclamps(endstop_adjuster=false) {
    inner_clamp = bed_clamps_size()[1]-bed_clamps_size_outer();
    translate(bed_x_clamps_position()) mirror([0,1,0]) bed_clamps(endstop_adjuster);
    internal = external - profile_width*2;
    translate([0,-internal/2+nema17_size(nema_length)[0]/2,0]) mirror([0,1,0]) leadscrew_nut_clamp();
}

module yclamps() {
    inner_clamp = bed_clamps_size()[1]-bed_clamps_size_outer();
    translate([lx/2+inner_clamp+bed_profile,ly/3,-bed_clamps_size()[2]/2]) rotate([0,0,-90]) bed_clamps();
}

module support_beam() {
    
    dist = 4; //distance of holes from the edge of the bed.
    
    bed_corner = [(bed_platform_length)/2 - heated_bed_length - screw3_angle_center, heated_bed_width/2];
    support_hole = bed_corner + [dist, -dist];
    
    o = bed_profile/6;
    2o = 2*o;
    
    beam_polygon = [
        [beam_line_x(disty/2-bed_profile, o) , disty/2-bed_profile],
        [beam_line_x(disty/2-bed_profile, -2o), disty/2-bed_profile],
        [-bed_platform_length/2             , beam_line(-bed_platform_length/2,-2o)],
        [-bed_platform_length/2             , beam_line(-bed_platform_length/2, o)],
    ];
    
    difference(){
        translate([0,0,-bed_profile]) linear_extrude(bed_profile) 
            polygon(beam_polygon);
        translate([-bed_profile/2,-0,-bed_profile/2]) translate(beam_polygon[1]) rotate([90,0,0]){
            screw_hole();
        }
        translate([0,bed_profile/2,-bed_profile/2]) translate(beam_polygon[2]) rotate([0,90,0]){
            screw_hole();
        }
        translate([support_hole[0],support_hole[1], -bed_profile/2]) rotate(-45) {
            nutcatch_sidecut(str("M",bed_screws));
            cylinder(d=bed_screws, h=bed_profile);
        }
    }
    module screw_hole() {
        cylinder(d=bed_screws+1, h=bed_profile);
        translate([0, 0, bed_profile/2-bed_screws]) cylinder(d=bed_screws+4, h=bed_profile);
    }
    //Linear equation angled 45° 
    function beam_line_general(x, x1, y1, offset) = (x - x1+offset)+y1+offset;

    //Linear equation angled 45° that starts from an inside edge of the bed to its perpendicular edge, 
    //and passes from the support hole of the bed.
    function beam_line(x, offset=0) = beam_line_general(x, support_hole[0], support_hole[1], offset);

    //This call is equivalent to calling this: 
    //function beam_line_general_x(y, x1, y1, offset) = (y - y1-offset)+x1-offset;
    //solves the linear equation as per x
    //The slope=1 so the equation is symmetrical
    function beam_line_x(y, offset=0) = beam_line_general(y, support_hole[1], support_hole[0], -offset);
}


function bed_size() = [lx,disty,0];
function bed_x_clamps_position() = [lx/2-bed_clamps_size()[0],
                                    -disty/2-bed_clamps_size()[1]+bed_clamps_size_outer(),
                                    -bed_clamps_size()[2]/2];