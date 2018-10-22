include <general-values.scad>
include <calculated-values.scad>
use <z-axis-clamp.scad>
use <y-axis-clamp.scad>
use <lib/utl.NEMA.scad>

origin = [0,0,0];
origin_inside = origin + [profile_width, profile_width, profile_width];
xyspot = [profile_width+y_axis_clamp_x_offset()+0+x_home, y_home+profile_width, external -y_axis_clamp_z_offset]; //intersection of x and y axes
zaxisy = origin_inside[1]+z_axis_clamp_x_mountpoint_offset();
home = xyspot+[0,0,0]; //nozzle_home