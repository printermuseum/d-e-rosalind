include <general-values.scad>
include <lib/Fractional_T-Slot_20x_mm_OpenSCAD_Library/T-Slot.scad>


rotate([90,180,90]) custom_alu_profile(30);
rotate([90,180,90]) translate([profile_width,profile_width,0]) custom_alu_profile(30);

module aluminium_profile(length){
    if (custom_profile!="") custom_alu_profile(length);
    else if (profile_width==20) translate([10,10,0]) 2020Profile(length); 
}

module custom_alu_profile(height){
    color("silver") linear_extrude(height = height, center = true, convexity = 0)
        import(custom_profile);
}

module bed_profile(length){
    if (bed_profile==20) /*translate([10,10,0])*/ 2020Profile(length); //TODO: make consistent
}