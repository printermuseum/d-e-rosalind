use <lib/nutsnbolts/cyl_head_bolt.scad>

thickness = 6;
rod = 8;
bolt = 8;

mtol = 1;

z_axis_clamp();

//print();


height = bolt+8;
fastener_width=height*3+bolt*2;
rodt = rod + mtol/2;
boltt = bolt+mtol;

fins = thickness*2;

module print(){
    rotate ([0,-90,0]) translate([thickness+rodt/2,0,0]) z_axis_clamp();
}

module z_axis_clamp(){
    z_axis_clamp_internal();
}

function z_axis_clamp_size() = [thickness+rodt+fins,fastener_width,height];
function z_axis_clamp_x_mountpoint_offset() = rodt/2+thickness;

module z_axis_clamp_internal(){
    difference(){
        //clamp
        union() {
            //fins
            translate([rodt/2,-3*thickness/2,0]) cube([fins,thickness,height]);
            translate([rodt/2,1*thickness/2,0]) cube([fins,thickness,height]);
            //pocket
            difference(){
                cylinder(d=rodt+thickness*2, h=height );
                cylinder(d=rodt, h=height);
                translate([0,-thickness/2,0]) cube([thickness*2,thickness,height]);
            }
        }
        //screw
        h=(thickness*2+rodt)*2;
        translate([rodt/2+thickness,h/2,height/2]) rotate([90,0,0]) cylinder(d=3+mtol, h=h);
        
        //nut & head traps
        translate([rodt/2+thickness,thickness,height/2]) rotate([90,0,0]) nutcatch_parallel("M3", l=3);
        translate([rodt/2+thickness,-thickness,height/2]) rotate([90,0,0]) cylinder(d=6, h=3);
    }
    
    
    //plate
    difference(){
        translate([-rodt/2-thickness,-fastener_width/2,0]) cube([thickness, fastener_width, height]);
        //screw
translate([-rodt/2-thickness,fastener_width/4+thickness/2+bolt/3,height/2]) rotate([0,90,0]) cylinder(d=boltt, h=thickness);
        translate([-rodt/2-thickness,-fastener_width/4-thickness/2-bolt/3,height/2]) rotate([0,90,0]) cylinder(d=boltt, h=thickness);

    }
    
}