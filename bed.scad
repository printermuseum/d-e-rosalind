include <lib/Fractional_T-Slot_20x_mm_OpenSCAD_Library/T-Slot.scad>
include <general-values.scad>
include <calculated-values.scad>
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

lx=_bed_platform_length;
ly=bed_platform_width=="auto"?autoy:bed_platform_width;

half_nema=nema17_size(nema_length)[0]/2;
disty=bed_platform_supports==2?
    min(autoy,bed_platform_width):
    external-profile_width-nema17_size()[0]-bed_profile-leadscrew[0]*2;

if (bed_platform_width<autoy) echo("Warning: build platform too small");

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

module bed(){
    l = lx+2*bed_profile;
    w = bed_platform_supports==2?disty:disty-(disty-heated_bed_width)/2;
    echo(str("Bed wood size: ", l,"x",w));
    
    translate([0,0,-bed_profile/2]){
        xprofile(true); 
        if (bed_platform_supports==2) mirror([0,1,0]) xprofile();
        yprofile(); mirror() yprofile();
    }
    
    x_offset = (l - heated_bed_length)/2 - bed_profile - screw3_angle_center;
    
    color("LightGrey") translate([0,0,heated_bed_thickness/2+insulation_thickness+bed_levelling_tolerance]) heated_bed_pcb();

    module bed_screw(){
        translate([heated_bed_length/2-bed_screws*1.5,heated_bed_width/2-bed_screws*1.5, -bed_assembly_thickness]){
                cylinder(d=bed_screws, h=bed_assembly_thickness*2); //let's have more than enough height
        } 
    }
    module heated_bed_pcb(){
        difference(){
            cube([heated_bed_length,heated_bed_width,heated_bed_thickness], center=true);
            // 3 screws
            bed_screw(); mirror() bed_screw();
            mirror([0,1,0]) {translate([-bed_platform_length/2 - 3*bed_screws,0,0]) bed_screw();}
        }
    }
    
    if ((bed_platform_length>250 || bed_platform_width>250) && bed_platform_width-heated_bed_width > 50 && bed_platform_length-heated_bed_length > 50) {
        support_beam();
        mirror([0,1,0]) support_beam();
    }
    //TODO: the beam overlaps one side of the bed assembly
    
    insulation_translation = [0, -(disty-heated_bed_width)/4, insulation_thickness/2 + bed_levelling_tolerance];

    support_brick_1_offset = [lx/2, (ly-disty-bed_clamps_size_back()[1]-3*profile_width)/2, -profile_width];
    support_brick_2_offset = [-lx/2-profile_width, -disty/2, -profile_width];
    support_brick_3_offset = [-lx/2-profile_width, ly-disty/2-bed_clamps_size_back()[1]-3*profile_width, -profile_width];

    color("peru") difference(){
        translate(insulation_translation) cube([l, w, insulation_thickness], center=true);
        translate(support_brick_1_offset) bed_screws();
        translate(support_brick_2_offset) bed_screws();
        translate(support_brick_3_offset) bed_screws();
    } 

    glass_translation = [0, 0, insulation_thickness+glass_thickness/2+heated_bed_pcb_thickness+bed_levelling_tolerance];
    % color("white") translate(glass_translation) cube([heated_bed_length,heated_bed_width-6*bed_screws,glass_thickness], center=true);
    //The glass needs to not be over the bed screws otherwise the bolts have nowhere to go when the springs are compressed.
    //2 bed screws (one on each side) and another for tolerance and all this x2 so that we can fit the heads.

    translate(support_brick_1_offset) bed_support_brick();
    //the y of the above statement is the average y dimension of the following statements (simplified)
    translate(support_brick_2_offset) bed_support_brick();
    translate(support_brick_3_offset) bed_support_brick();
}

module bed_support_brick(){
    difference(){
        cube([profile_width,profile_width*3,profile_width]);
        bed_screws();
        translate([-e, profile_width/2, profile_width/2]) rotate([0,90,0]) {
            cylinder(d=frame_bolts, h=2*profile_width);
            cylinder(d=2*frame_bolts, h=frame_bolts);
        }
        translate([-e, 5*profile_width/2, profile_width/2]) rotate([0,90,0]) {
            cylinder(d=frame_bolts, h=2*profile_width);
            cylinder(d=2*frame_bolts, h=frame_bolts);
        }
    }
}

module bed_screws(){
    translate([profile_width/2, 3*profile_width/2, -e]) {
        cylinder(d=bed_screws, h=profile_width+insulation_thickness+bed_levelling_tolerance+2e);
        translate([0, 0, profile_width+insulation_thickness+bed_levelling_tolerance+2e-bed_screws]) cylinder(d1=bed_screws, d2=2*bed_screws, h=bed_screws );
        cylinder(d=3*bed_screws, h=2*bed_screws);
    }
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
    color("silver") translate([(lx-bed_profile)/2, ly/2-disty/2-bed_clamps_size_back()[1], 0]) rotate([0,90,90]) bed_profile(ly); 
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