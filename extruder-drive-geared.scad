include <general-values.scad>
include <extruder-mount.scad>

module extruder_drive_geared(){
    import("lib/bwadestruder/geared-bstruder-wades_v2.stl");
}



//compact_extruder(with_nema=false);
//mirror([0,1,0]) 
//    print(filler_block=false);



extruder_drive_geared();