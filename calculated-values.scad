include <general-values.scad>
use <x-axis-clamp.scad>
use <y-axis-clamp.scad>
use <x-carriage.scad>
use <extruder.scad>

//y_carriage_block_height = bearing_size(y_linear_bearing)[1] + 5 * ceil(minimum_thickness/2);

YClampOffset = (max(nema_length+1/3*profilewidth+x_axis_clamp_height()/2+10,profilewidth+smallAngleFastenerHeight));
z_home = external-YClampOffset-x_carriage_size()[2]/2-extruder_offset-bed_assembly_thickness;
y_home = y_axis_clamp_y_min()+x_carriage_size()[1]/2+extruder_size()[1]+extruder_drive_thickness;
x_home = x_axis_clamp_size()[1]/2+x_carriage_size()[0]/2; //this starts from the center of the Y rods

//echo(extruder_drive_size());

echo(str("Z home = ", z_home));
echo(str("Y home = ", y_home));


//unused
//bottom_Y_rail_Z = external-YClampOffset-x_carriage_rod_distance/2-bedprofile/2;