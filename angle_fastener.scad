


AngleFastener([2.5,50,36],33,8);

tol=1;

module AngleFastener(size, hole_position, hole_diameter){
    translate([-size[0],0,0]) face(size, hole_position, hole_diameter);
    rotate([0,0,90]) face(size, hole_position, hole_diameter);
}

module face(size, hole_position, hole_diameter){
    difference(){
        cube(size);
        translate([-tol, hole_position,size[2]/2]) rotate([0,90,0]) cylinder(d=hole_diameter, h=10);
    }
}