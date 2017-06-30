include <general-values.scad>
use <lib/nutsnbolts/cyl_head_bolt.scad>
use <mechanical.scad>
use <lib/utl.NEMA.scad>

thickness = 6;
rod = 8;
bolt = 8;

mtol = 1;

save_material = true;

//z_axis_clamp();
//translate([-40,0,0]) z_axis_screw_clamp();



//print();


_height = bolt+8;
fastener_width=_height*3+bolt*2;
rodt = rod + mtol/2;
boltt = bolt+mtol;

fins = thickness*2;

lead_screw_clamp_height = externalZ - nema_length - nema_shaft - lead_screw_length - (profilewidth-_height)/2;



print_leadscrew_clamp(height=lead_screw_clamp_height, pillow_thickness=3);


module print(){
    rotate ([0,-90,0]) translate([thickness+rodt/2,0,0]) z_axis_clamp();
}

module print_leadscrew_clamp(height, pillow_thickness){
    rotate([180,0,0]) z_axis_screw_clamp(height, pillow_thickness);
}

module z_axis_clamp(){
    z_axis_clamp_internal();
}

function z_axis_clamp_size() = [thickness+rodt+fins,fastener_width,_height];
function z_axis_clamp_x_mountpoint_offset() = rodt/2+thickness;

module z_axis_clamp_internal(){
    difference(){
        //clamp
        union() {
            //fins
            translate([rodt/2,-3*thickness/2,0]) cube([fins,thickness,_height]);
            translate([rodt/2,1*thickness/2,0]) cube([fins,thickness,_height]);
            //pocket
            difference(){
                cylinder(d=rodt+thickness*2, h=_height );
                cylinder(d=rodt, h=_height);
                translate([0,-thickness/2,0]) cube([thickness*2,thickness,_height]);
            }
        }
        //screw
        h=(thickness*2+rodt)*2;
        translate([rodt/2+thickness,h/2,_height/2]) rotate([90,0,0]) cylinder(d=3+mtol, h=h);
        
        //nut & head traps
        translate([rodt/2+thickness,thickness,_height/2]) rotate([90,0,0]) nutcatch_parallel("M3", l=3);
        translate([rodt/2+thickness,-thickness,_height/2]) rotate([90,0,0]) cylinder(d=6, h=3);
    }
    plate();
}

module plate(offset=rodt){
    difference(){
        translate([-offset/2-thickness,-fastener_width/2,0]) cube([thickness, fastener_width, _height]);
        //screw
translate([-offset/2-thickness,fastener_width/4+thickness/2+bolt/3,_height/2]) rotate([0,90,0]) cylinder(d=boltt, h=thickness);
        translate([-offset/2-thickness,-fastener_width/4-thickness/2-bolt/3,_height/2]) rotate([0,90,0]) cylinder(d=boltt, h=thickness);

    }
}

module z_axis_screw_clamp(height=_height, pillow_thickness=3){
    plate(nema17_size(nema_length)[0]/2);
    bearing = bearing_size(lead_screw_bearing);
    bod = bearing[1];
    bh = bearing[2];
    height_diff = _height-height;
    translate([0,0,height_diff]) difference(){
        union(){
            cylinder(d=bod+pillow_thickness,h=height);
            translate([-bod/2,0,_height/2-height_diff]) cube([bod, bod+pillow_thickness, _height], center=true);
        }
        cylinder(d=bod+0.5,h=save_material?height:bh);
    }
}