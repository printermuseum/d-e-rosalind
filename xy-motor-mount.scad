/**
* This part mounts the x and y motors on the aluminium frame
*
*/
include <general-values.scad>
include <calculated-values-2.scad> 
use <angle-fastener.scad>
use <lib/utl.NEMA.scad>
use <y-axis-clamp.scad>

/* Constants */

left=false;
mi = left?[0,0,0]:[1,0,0];

/* Print or Preview */

mirror(mi) print();
//preview();
//translate([-nema17_size(nema_length)[0]/2,-nema17_size(nema_length)[0]/2,0])

/* Calculated Values */

taper=tapered_angle_fastener_bolts?4.5:0;
hole=tapered_angle_fastener_bolts?11:angle_fastener_bolts+mtol*2;
slab_height = y_clamps_slab_height;

mx=-nema17_size(nema_length)[0]/2;
my=nema17_size(nema_length)[0]/2;
mz=nema17_size(nema_length)[2];

/* Modules */

/**
* Render the xy motor mount along with the motor for
* previewing purposes
*
*/
module preview(){
    XY_motor_mount();
    nema17(nema_length);
}

/**
* Render the xy motor mount in a way best suited for
* inclusion in the general assembly
*
*/
module XY_motor_mount(){
    translate([-mx,-my,-mz]){
        XY_motor_mount_internal(top=true);
        XY_motor_mount_internal(top=false);
    }
}

/**
* Render the xy motor mount in a way best suited for
* 3D printing without supports
*
*/
module print(){
    rotate([0,0,0]) XY_motor_mount_internal();
    rotate([0,180,0]) translate([0,nema17_size(nema_length)[0]+20,-nema_length]) XY_motor_mount_internal(true);
}

/**
* Render the xy motor mount without transformations i.e.
* best suited for develompent
*
*/
module XY_motor_mount_internal(top=false){
    txx = nema17_size(nema_length)[0]/2;
    tzz = top?(nema_length)/2:-minimum_thickness/2;
    tz_hole = top?3*nema_length/4:nema_length/4;

    difference(){
        translate([0,0,tzz]) cube([profile_width-acrylic_position,y_axis_slab_thickness(),(nema_length+minimum_thickness)/2]);
        translate([profile_width/2, 0-e, tz_hole]) rotate([-90,0,0]) cylinder(d=frame_bolts+mtol, h=15+e);
        if (top) pin(0.1);
    }
    if (!top) pin();

    //plates
    translate([mx,my,0]) plate(top=top);
}

/**
* Plate above or below the motor with mounting holes
*
* @param top       bool   Whether to render the plate for the top
*                         of the motor or the one below
* @param zeroz     bool   One of the two motors is slightly above
*                         the other so the belts are parallel and
*                         one on top of the other. When zeroz is 
*                         true this instance is moved upwards 
* @param thickness float  The thickness of the plate
*
*/
module plate(top=true, zeroz=false, thickness=minimum_thickness/2){
    difference(){
        XY_motor_mount_plate(top=top, zeroz=zeroz, thickness=thickness);
        //holes
        translate([0,0,nema_length*1.5]) nema_holes( nema17_holes()[0]+mtol, nema17_holes()[1]+mtol,nema_length*2);
    }
}

/**
* This is a pin that connects the top and the bottom parts.
* It is not strictly necessary and it is prone to breakage but
* if it stays in place it makes for a sturdier result.
*
* @param tolerance float The pin protrudes from the bottom part 
*                        and fits into a hole in the top part. 
*                        The tolerance makes for an easier fit. 
*/
module pin(tolerance=0){
    d=y_axis_slab_thickness()/2+tolerance;
    translate([3*profile_width/4-d, d, nema_length/2]) cylinder(d=d, h=10);
}

/**
* Plate above or below the motor, without holes
*
* @param top       bool   Whether to render the plate for the top
*                         of the motor or the one below
* @param zeroz     bool   One of the two motors is slightly above
*                         the other so the belts are parallel and
*                         one on top of the other. When zeroz is 
*                         true this instance is moved upwards 
* @param thickness float  The thickness of the plate
*
*/
module XY_motor_mount_plate(top=true, zeroz=false, thickness=minimum_thickness/2){
    xy = nema17_size(nema_length)[0];
    h = thickness;
    tz = zeroz?0:mz+h/2;
    echo ("tz",tz);
    if (top)
        translate([0,0,tz]) difference(){    
            cube([xy,xy,h], center=true);
            translate([0,0,-5]) cylinder(d=motor_shaft_hole, h=20);
        }
    else
        translate([0,0,-h/2]) cube([xy,xy,h], center=true);
}

/**
* Return the thickness of the mounting slab (the part that fastens to the
* aluminium profile) of the xy motor mount
*
* @return float The thickness of the slab
*/
function XY_motor_mount_slab_thickness() = y_axis_slab_thickness();