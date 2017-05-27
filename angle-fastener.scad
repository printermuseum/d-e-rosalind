
size = [2.5,50,36];

AngleFastener(size,33,8);

tol=1;

module AngleFastener(size, hole_position, hole_diameter, hole_diameter2 = undef, stiffeners = 0){
    hole_diameter2 = hole_diameter2==undef ? hole_diameter : hole_diameter2;
    translate([-size[0],0,0]) face(size, hole_position, hole_diameter);
    echo(hole_diameter2);
    rotate([0,0,90]) face(size, hole_position, hole_diameter2);
    if (stiffeners > 0) {
        linear_extrude(height = 2) polygon([[-size[1],0],[0,0],[0,size[1]]]);
        translate([0,0,size[2]-stiffeners]) linear_extrude(height = stiffeners) polygon([[-size[1],0],[0,0],[0,size[1]]]);
    }
}

module face(size, hole_position, hole_diameter){
    difference(){
        cube(size);
        translate([-tol, hole_position,size[2]/2]) rotate([0,90,0]) cylinder(d=hole_diameter, h=10);
    }
}

function AngleFastenerSize() = size;