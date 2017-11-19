include <general-values.scad>
use <x-axis-clamp.scad>
use <x-carriage.scad>

//y_carriage_block_height = bearing_size(y_linear_bearing)[1] + 5 * ceil(minimum_thickness/2);

YClampOffset = (max(nema_length+1/3*profilewidth+x_axis_clamp_height()/2+10,profilewidth+smallAngleFastenerHeight));
z_home = external-YClampOffset-x_carriage_size()[2]/2-extruder_offset-bed_assembly_thickness;
//echo(str("Z home = ", z_home));


//unused
//bottom_Y_rail_Z = external-YClampOffset-x_carriage_rod_distance/2-bedprofile/2;